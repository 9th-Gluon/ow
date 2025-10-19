package examples

// This example simply prints output region(usually a monitor) info

import "../bindings/client"
import "core:fmt"
import "base:runtime"

OutputDevice :: struct {
	x, y,
	physical_width,
	physical_height,
	width, height,
	refresh_rate : i32,
	scale : i32,
	maker : cstring,
	name : string,
	model : cstring,
	description : string,
	subpixel : client.WAYLAND_OUTPUT_SUBPIXEL,
	transform : client.WAYLAND_OUTPUT_TRANSFORM,
	mode : client.WAYLAND_OUTPUT_MODE
}

@(private="file")
my_application :: struct {
	wl : ^client.wayland_protocol,
	output : OutputDevice,
}

main :: proc () {
	app : my_application
	app.wl = new(client.wayland_protocol)
	
	client.init()
	client.init_wayland(app.wl)

	wl := app.wl
	
	wl.display->connect(nil)
	assert(wl.display.type != nil, "Failed to connect to wl_display")
	defer wl.display->disconnect()

	wl.display->get_registry()
	assert(wl.registry.type != nil, "Got nil registry")
	
    registry_listener := new(client.wl_registry_listener)
    registry_listener.global = registry_global
    registry_listener.global_remove = registry_global_remove
    wl.registry->add_listener(registry_listener, &app)

	wl.display->roundtrip()
	wl.display->roundtrip()
	
	wl.registry->destroy()
}

registry_global :: proc "c" (data : rawptr, _registry : ^client.wl_registry, name : u32, interface_name : cstring, version : u32) {
	app := cast(^my_application)data

	if interface_name == app.wl.output.interface.name {
		min_version := version > 4? 4 : version
		app.wl.output.type = cast(^client.wl_output)app.wl.
			registry->bind(name, app.wl.output.interface, min_version)
		app.wl.output->add_listener(&output_listener, &app.output)
	}
}

registry_global_remove :: proc "c" (data : rawptr, wl_registry : ^client.wl_registry, name : u32){}

output_listener := client.wl_output_listener {geometry, mode, done, scale, name, description}

geometry :: proc "c" (data : rawptr, wl_output : ^client.wl_output, x : i32, y : i32, physical_width : i32, physical_height : i32, subpixel : i32, maker : cstring, model : cstring, transform : i32) {
	output := cast(^OutputDevice)data
	output.x = x
	output.y = y
	output.physical_width = physical_width
	output.physical_height = physical_height
	output.subpixel = client.WAYLAND_OUTPUT_SUBPIXEL(subpixel)
	output.maker = maker
	output.model = model
	output.transform = client.WAYLAND_OUTPUT_TRANSFORM(transform)
}

mode :: proc "c" (data : rawptr, wl_output : ^client.wl_output, flags : u32, width : i32, height : i32, refresh : i32) {
	output := cast(^OutputDevice)data
	output.mode = client.WAYLAND_OUTPUT_MODE(flags)
	output.width = width
	output.height = height
}

done :: proc "c" (data : rawptr, wl_output : ^client.wl_output) {
	output := cast(^OutputDevice)data
	context = runtime.default_context()
	fmt.println(output^)
}

scale :: proc "c" (data : rawptr, wl_output : ^client.wl_output, factor : i32) {
	output := cast(^OutputDevice)data
	output.scale = factor
}

name :: proc "c" (data : rawptr, wl_output : ^client.wl_output, name : cstring) {
	output := cast(^OutputDevice)data
	output.name = string(name)
}
	
description :: proc "c" (data : rawptr, wl_output : ^client.wl_output, description : cstring) {
	output := cast(^OutputDevice)data
	output.description = string(description)
}
