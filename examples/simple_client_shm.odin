// NOTE: not working. I only updated Vulkan example to work with current vendor collection.
// I don't want to fix this.

//+build linux
// yanked from https://wayland-book.com/xdg-shell-basics/example-code.html
package examples

import "core:testing"
import "core:dynlib"
import "core:log"
import "core:fmt"
import "core:sys/linux"
import "core:c/libc"
import "core:strings"
import "core:mem"
import "core:math/rand"
import "base:runtime"

import client "../bindings/client"

foreign import examples_libc "system:c"

@(default_calling_convention="c")
foreign examples_libc {
    shm_open :: proc (name : cstring, oflag : i32, mode : u32) -> i32 ---
    shm_unlink :: proc(name : cstring) ---
    ftruncate :: proc(fd : i32, length : i64) -> i32 ---
}

// a gobal pointer to client_protocol
wl : ^client.client_protocol
global_buffer : ^client.wl_buffer

O_RDWR  :: 0002
O_CREAT :: 0100
O_EXCL  :: 0200

buffers :: struct {
    buffer      : ^client.wl_buffer,
    data        : rawptr,
    width, height, size : i32,
    busy : bool,
}

my_application :: struct {
	wl : client.wayland_protocol,
	xdg : client.xdg_shell_protocol,

	// initially defining all objects like below was necessary.
	// I later encapsulated all wayland request and event objects, along
	// with their messages inside their repsective protocol struct.
	// and having to name all these can be avoided now.
	// Only defining one protocol instance like above and initializing them is enough.
	// The only issue is that only one instead of an object per protocol
	// can be utilized. So manually calling proc name is needed sometimes.
	// This is the drawback of going with one big arse encapsulation design.

	// NOTE: The rest of the code won't be updated. This is where my elaboration ends.

    // display     : ^client.wl_display,
    // registry    : ^client.wl_registry,
    // shm         : ^client.wl_shm,
    // compositor  : ^client.wl_compositor,
    // shell       : ^client.xdg_wm_base,

    // wl_surface  : ^client.wl_surface,
    // xdg_surface : ^client.xdg_surface,
    // toplevel    : ^client.xdg_toplevel,

    buffers     : [2]buffers,
    pixels_data : [^]u32,
    str_builder : strings.Builder,
    cxt         : runtime.Context,

    callback : ^client.wl_callback,
    width, height                   : i32,
    prev_width, prev_height         : i32,
    running, maximized, fullscreen  : bool,
    wait_for_configure              : bool,
    fd_name                         : cstring,
    needs_update    : bool
}

@(test)
shm_black_screen :: proc (t : ^testing.T) {
    when ODIN_DEBUG do context.logger = log.create_console_logger()
    app := new(my_application)
    defer free(app)

    // setup application state
    wl = client.init()
    app.cxt = context
    app.str_builder = strings.builder_make_len(20, app.cxt.allocator)
    app.width, app.prev_width = 640, 640
    app.height, app.prev_height = 640, 640
    app.running = true

    app.display = wl.display.connect(nil)
    app.registry = client.display_get_registry(app.display)
    assert(app.registry != nil, "found null registry")

    // this can be decalred in global scope instead
    app_registry_listener := new(client.registry_listener)
    app_registry_listener.global = registry_global
    app_registry_listener.global_remove = registry_global_remove
    client.registry_add_listener(app.registry, app_registry_listener, app)

    wl.display.roundtrip(app.display)
    assert(app.shm != nil, "found null shm")
    wl.display.roundtrip(app.display)

    app.wl_surface = client.compositor_create_surface(app.compositor)

    app.xdg_surface = client.xdg_wm_base_get_xdg_surface(app.shell, app.wl_surface)
    assert(app.xdg_surface != nil, "found null xdg_surface")
    app_xdg_surface_listener := new(client.xdg_surface_listener)
    app_xdg_surface_listener.configure = app_xdg_surface_configure
    client.xdg_surface_add_listener(app.xdg_surface, app_xdg_surface_listener, app)

    app.toplevel = client.xdg_surface_get_toplevel(app.xdg_surface)
    assert(app.toplevel != nil, "found null toplevel")

    app_toplevel_listener := new(client.xdg_toplevel_listener)
    app_toplevel_listener.configure = app_xdg_toplevel_configure
    app_toplevel_listener.close = app_xdg_close
    client.xdg_toplevel_add_listener(app.toplevel, app_toplevel_listener, app)
    client.xdg_toplevel_set_title(app.toplevel, "my application")
    client.surface_commit(app.wl_surface)

    app.wait_for_configure = true

    client.surface_damage(app.wl_surface, 0, 0, app.width, app.height)

    for app.running {
        if wl.display.dispatch(app.display) < 0 do break
    }

    strings.builder_destroy(&app.str_builder)
    wl.display.disconnect(app.display)

    log.info("exitting")
}

app_toplevel_listener : client.xdg_toplevel_listener = {
    app_xdg_toplevel_configure, app_xdg_close, nil, nil
}

app_xdg_toplevel_configure :: proc "c" (data : rawptr, xdg_toplevel : ^client.xdg_toplevel, width : i32, height : i32, states : ^client.wl_array){
    app := cast(^my_application)data

    app.fullscreen, app.maximized = false, false

    p : = cast([^]u32)states.data
    for i in 0..<states.size / size_of(u32) {
        switch p[i] {
        case u32(client.XDG_TOPLEVEL_STATE.FULLSCREEN):
            app.fullscreen = true
            break
        case u32(client.XDG_TOPLEVEL_STATE.MAXIMIZED):
            app.maximized = true
            break
        case u32(client.XDG_TOPLEVEL_STATE.RESIZING):
            break
        }
    }

    if width > 0 && height > 0 {
        if !app.fullscreen && !app.maximized {
            app.prev_width = width
            app.prev_height = height
        }
        app.width = width
        app.height = height
    } else if !app.fullscreen && !app.maximized {
        app.width = app.prev_width
        app.height = app.prev_height
    }

    app.needs_update = true
}

app_xdg_close :: proc "c" (data : rawptr, xdg_toplevel : ^client.xdg_toplevel){
    app := cast(^my_application)data
    app.running = false
}

app_xdg_surface_configure :: proc "c" (data : rawptr, xdg_surface : ^client.xdg_surface, serial : u32){
    app := cast(^my_application)data

    client.xdg_surface_ack_configure(xdg_surface, serial)

    if app.wait_for_configure {
        draw(app, nil, 0)
        app.wait_for_configure = false
    }
}

draw :: proc "c" (data : rawptr, callback : ^client.wl_callback, time : u32){
    app := cast(^my_application)data
    stride := app.width * 4
    if app.height <= 0 do app.height = 200
    size := stride * app.height

    libc.printf("width : %d, height : %d\n", app.width, app.height)
    // destroy buffer
    for &buffer, i in app.buffers {
        if !buffer.busy && (buffer.width != app.width ||
                            buffer.height != app.height) {
            if buffer.buffer != nil {
                client.buffer_destroy(buffer.buffer)
                buffer.buffer = nil
            }
            linux.munmap(buffer.data, uint(buffer.size))
            buffer.data = nil
            mem.set(&buffer, 0, size_of(buffers))

            libc.printf("deleting buffer %d\n",i)
            break
        }else {
            libc.printf("buffer %d is busy\n", i)
        }
    }

    b : ^buffers
    for &buffer, i in app.buffers {
        if !buffer.busy {
            libc.printf("picked %d buffer", i)
            b = &buffer
            break
        }
    }

    if b == nil do libc.printf("Found nil buffer\n")

    if app.needs_update {
        b.width = app.width
        b.height = app.height
        app.needs_update = false
    }

    fd : i32
    context = app.cxt

    // create shm_file_name
    {
        strings.builder_reset(&app.str_builder)
        strings.write_string(&app.str_builder, "/wl_shm-")
        for i in 0..<12 {
            strings.write_int(&app.str_builder, rand.int_max(49))
        }
        app.fd_name = strings.clone_to_cstring(strings.to_string(app.str_builder))
    }

    if b.data == nil {
        fd = shm_open(app.fd_name, O_RDWR | O_CREAT | O_EXCL, 0600)
        if fd >= 0 {
            shm_unlink(app.fd_name)
            log.info("shm is good")
        }else{
            log.error("failed to shm_open")
        }

        ret := ftruncate(i32(fd), i64(size))
        if ret < 0 {
            log.error("Failed to ftruncate")
            linux.close(linux.Fd(fd))
            // os.exit(20)
        } else {
            log.info("ftruncate is good")
        }

        err : linux.Errno

        b.data, err = linux.mmap(0, uint(size), {.READ, .WRITE}, {.SHARED}, linux.Fd(fd), 0)
        if b.data == nil || err < .NONE {
            linux.close(linux.Fd(fd))
            log.error("Failed to mmap")
        } else {
            log.info("mmap is good")
        }

        pool : = client.shm_create_pool(app.shm, i32(fd), size)
        b.buffer =
            client.shm_pool_create_buffer(pool, 0, app.width, app.height, stride, 1)
        client.buffer_add_listener(b.buffer, &app_buffer_listener, b)
        client.shm_pool_destroy(pool)
        linux.close(linux.Fd(fd))

        b.size = size
    }

    if b.buffer == nil {
        log.error("Failed to create buffer")
        // os.exit(1)
    }else {
        log.info("buffer data is good")
    }

    // paint
    d := cast([^]u32)b.data
    for y := 0; y < int(app.height); y+=1 {
        for x := 0; x < int(app.width); x+=1 {
            if ((x + y / 8 * 8) % 16 < 8) {
                d[y * int(app.width) + x] = 0xFF666666;
            }
            else {
                d[y * int(app.width) + x] = 0xFFEEEEEE;
            }
        }
    }

    client.surface_attach(app.wl_surface, b.buffer, 0, 0)
    client.surface_damage(app.wl_surface, 20, 20, app.width - 40 , app.height - 40)

    if callback != nil {
        client.callback_destroy(callback)
    }

    app.callback = client.surface_frame(app.wl_surface)
    client.callback_add_listener(app.callback, &frame_listener, app)
    client.surface_commit(app.wl_surface)

    b.busy = true
    log.info("exitting draw")
}

frame_listener : client.callback_listener = { draw }

app_buffer_release :: proc "c" (data : rawptr, wl_buffer : ^client.wl_buffer){
    b := cast(^buffers)data
    libc.printf("buffer is released!")
    b.busy = false
}

app_buffer_listener : client.buffer_listener = { app_buffer_release }

registry_global :: proc "c" (data : rawptr, _registry : ^client.wl_registry, name : u32, interface : cstring, version : u32) {
    app := cast(^my_application)data

    using client
    if interface == wl.compositor.interface.name {
        app.compositor = cast(^wl_compositor)registry_bind(_registry, name, wl.compositor.interface, 4)
    }
    else if interface == wl.shm.interface.name {
        app.shm = cast(^wl_shm)registry_bind(_registry, name, wl.shm.interface, 1)
    }
    else if interface == wl.xdg_wm_base.interface.name {
        app.shell = cast(^xdg_wm_base)registry_bind(_registry, name, &wl.xdg_wm_base.interface, 1)
        client.xdg_wm_base_add_listener(app.shell, &app_xdg_wm_base_listener, app)
    }
}

app_xdg_wm_base_listener : client.xdg_wm_base_listener = { app_ping }

app_ping :: proc "c" (data : rawptr, xdg_wm_base : ^client.xdg_wm_base, serial : u32){
    client.xdg_wm_base_pong(xdg_wm_base, serial)
}

registry_global_remove :: proc "c" (data : rawptr, wl_registry : ^client.wl_registry, name : u32) {}
