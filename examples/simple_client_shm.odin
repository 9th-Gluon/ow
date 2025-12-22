#+build linux

// yanked from https://wayland-book.com/xdg-shell-basics/example-code.html
package examples

import "core:sys/posix"
import "core:strings"
import "core:mem"
import "core:math/rand"
import "base:runtime"

import client "../bindings/client"

@(private="file")
my_application :: struct {
	wl : client.wayland_protocol,
	xdg : client.xdg_shell_protocol,

	// double buffering
	buffers		: [2]Buffer,

	pixels_data : [^]u32,
	str_builder : strings.Builder,

	callback : ^client.wl_callback,
	width, height					: i32,
	prev_width, prev_height			: i32,
	running, maximized, fullscreen	: bool,
	wait_for_configure				: bool,
	fd_name							: cstring,
	needs_update	: bool
}

@(private="file")
Buffer :: struct {
	buffer		: ^client.wl_buffer,
	data		: rawptr,
	width, height, size : i32,
	busy : bool,
}

main :: proc () {
	app := new(my_application)
	defer free(app)

	wl := &app.wl
	xdg := &app.xdg

	// setup application state
	client.init()
	client.init_wayland(wl)
	client.init_xdg_shell(xdg)

	app.str_builder = strings.builder_make_len(20)
	app.width, app.prev_width = 640, 640
	app.height, app.prev_height = 640, 640
	app.running = true

	wl.display->connect(nil)

	wl.display->get_registry()
	assert(wl.registry.type != nil, "registry is nil")

	// this can be decalred in global scope instead
	app_registry_listener : client.wl_registry_listener
	app_registry_listener.global = app_registry_global
	app_registry_listener.global_remove = app_registry_global_remove
	app.wl.registry->add_listener(&app_registry_listener, app)

	wl.display->roundtrip()
	assert(wl.shm.type != nil, "found null shm")
	wl.display->roundtrip()

	wl.compositor->create_surface()

	xdg.wm_base->get_xdg_surface(wl.surface.type)

	assert(xdg.surface.type != nil, "found null xdg_surface")
	app_xdg_surface_listener := new(client.xdg_surface_listener)
	app_xdg_surface_listener.configure = app_xdg_surface_configure
	xdg.surface->add_listener(app_xdg_surface_listener, app)

	xdg.surface->get_toplevel()
	assert(xdg.toplevel.type != nil, "found null toplevel")

	app_toplevel_listener : client.xdg_toplevel_listener
	app_toplevel_listener.configure = app_xdg_toplevel_configure
	app_toplevel_listener.close = app_xdg_close
	xdg.toplevel->add_listener(&app_toplevel_listener, app)
	xdg.toplevel->set_title("my application")

	wl.surface->commit()

	app.wait_for_configure = true

	wl.surface->damage(0, 0, app.width, app.height)

	if !app.wait_for_configure do draw(app, nil, 0)

	for app.running {
		if wl.display->dispatch() < 0 do break
	}

	strings.builder_destroy(&app.str_builder)

	app.wl.compositor->destroy()
	app.xdg.wm_base->destroy()

	wl.display->disconnect()
	wl.display->flush()
}

@(private="file")
app_toplevel_listener : client.xdg_toplevel_listener = {
	app_xdg_toplevel_configure, app_xdg_close, nil, nil
}

@(private="file")
app_xdg_toplevel_configure :: proc "c" (data : rawptr, xdg_toplevel : ^client.xdg_toplevel, width : i32, height : i32, states : ^client.Array){
	app := cast(^my_application)data

	app.fullscreen, app.maximized = false, false

	p : = cast([^]u32)states.data
	for i in 0..<states.size / size_of(u32) {
		switch p[i] {
		case u32(client.XDG_SHELL_TOPLEVEL_STATE.FULLSCREEN):
			app.fullscreen = true
			break
		case u32(client.XDG_SHELL_TOPLEVEL_STATE.MAXIMIZED):
			app.maximized = true
			break
		case u32(client.XDG_SHELL_TOPLEVEL_STATE.RESIZING):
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

@(private="file")
app_xdg_close :: proc "c" (data : rawptr, xdg_toplevel : ^client.xdg_toplevel){
	app := cast(^my_application)data
	app.running = false
}

@(private="file")
app_xdg_surface_configure :: proc "c" (data : rawptr, xdg_surface : ^client.xdg_surface, serial : u32){
	app := cast(^my_application)data

	client.xdg_surface_ack_configure(xdg_surface, serial)

	if app.wait_for_configure {
		draw(app, nil, 0)
		app.wait_for_configure = false
	}
}

@(private="file")
draw :: proc "c" (data : rawptr, callback : ^client.wl_callback, time : u32) {
	app := cast(^my_application)data

	stride := app.width * 4
	if app.height <= 0 do app.height = 200
	size := stride * app.height

	// posix.printf("width : %d, height : %d\n", app.width, app.height)

	// destroy buffer
	for &buffer, i in app.buffers {
		if !buffer.busy && (buffer.width != app.width ||
							buffer.height != app.height) {
			if buffer.buffer != nil {
				client.wl_buffer_destroy(buffer.buffer)
				buffer.buffer = nil
			}
			posix.munmap(buffer.data, uint(buffer.size))
			buffer.data = nil
			mem.set(&buffer, 0, size_of(app.buffers))
			break
		} else { /* the buffer is busy */ }
	}

	b : ^Buffer
	for &buffer, i in app.buffers {
		if !buffer.busy {
			b = &buffer
			break
		}
	}

	if app.needs_update {
		b.width = app.width
		b.height = app.height
		app.needs_update = false
	}

	fd : posix.FD

	// create shm_file_name
	{
		context = runtime.default_context()
		strings.builder_reset(&app.str_builder)
		strings.write_string(&app.str_builder, "/wl_shm-")
		for i in 0..<12 {
			strings.write_int(&app.str_builder, rand.int_max(49))
		}
		app.fd_name = strings.clone_to_cstring(strings.to_string(app.str_builder))
	}

	if b.data == nil {
		fd = posix.shm_open(app.fd_name, {.RDWR, .CREAT, .EXCL}, posix.S_IRWXU)
		if fd >= 0 do posix.shm_unlink(app.fd_name)
		else do posix.printf("failed to shm_open")

		ret := posix.ftruncate(posix.FD(fd), posix.off_t(size))
		if ret != .OK {
			posix.printf("Failed to ftruncate")
			posix.close(posix.FD(fd))
		}

		// err : linux.Errno

		b.data = posix.mmap(nil, uint(size), {.READ, .WRITE}, {.SHARED}, posix.FD(fd), 0)
		if b.data == nil {
			posix.close(posix.FD(fd))
			posix.printf("Failed to mmap")
		}

		pool : = client.wl_shm_create_pool(app.wl.shm.type, i32(fd), size)
		b.buffer =
			client.wl_shm_pool_create_buffer(pool, 0, app.width, app.height, stride, 1)
		client.wl_buffer_add_listener(b.buffer, &app_buffer_listener, b)
		client.wl_shm_pool_destroy(pool)
		posix.close(posix.FD(fd))

		b.size = size
	}

	if b.buffer == nil {
		posix.printf("Failed to create buffer")
		posix.exit(1)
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

	app.wl.surface->attach( b.buffer, 0, 0)
	app.wl.surface->damage(20, 20, app.width - 40 , app.height - 40)

	if callback != nil {
		app.wl.callback->destroy()
	}

	app.callback = app.wl.surface->frame()
	app.wl.callback->add_listener(&frame_listener, app)
	app.wl.surface->commit()

	b.busy = true
}

@(private="file")
frame_listener : client.wl_callback_listener = { draw }

@(private="file")
app_buffer_release :: proc "c" (data : rawptr, wl_buffer : ^client.wl_buffer){
	b := cast(^Buffer)data
	b.busy = false
}

@(private="file")
app_buffer_listener : client.wl_buffer_listener = { app_buffer_release }

@(private="file")
app_registry_global :: proc "c" (data : rawptr, _registry : ^client.wl_registry, name : u32, interface : cstring, version : u32) {
	app := cast(^my_application)data

	wl := &app.wl

	using client
	if interface == wl.compositor.interface.name {
		// min_version := version < 4 ? version : 4
		wl.compositor.type = cast(^client.wl_compositor)wl.registry->bind(name,
																		  wl.compositor.interface, 4)
	}
	else if interface == wl.shm.interface.name {
		wl.shm.type = cast(^wl_shm)wl.registry->bind(name, wl.shm.interface, 1)
	}
	else if interface == app.xdg.wm_base.interface.name {
		app.xdg.wm_base.type = cast(^xdg_wm_base)wl.registry->bind(name, &app.xdg.wm_base.interface, 1)
		app.xdg.wm_base->add_listener(&app_xdg_wm_base_listener, app)
	}
}

@(private="file")
app_xdg_wm_base_listener : client.xdg_wm_base_listener = { app_ping }

@(private="file")
app_ping :: proc "c" (data : rawptr, xdg_wm_base : ^client.xdg_wm_base, serial : u32){
	client.xdg_wm_base_pong(xdg_wm_base, serial)
}

@(private="file")
app_registry_global_remove :: proc "c" (data : rawptr, wl_registry : ^client.wl_registry, name : u32) {}
