#+build linux
package wl_egl

import "../../bindings/client"
import "core:sys/posix"

PLATFORM :: 1
WINDOW_VERSION :: 3

window :: struct {
	version : int,

	width, height,
	dx, dy : i32,

	attached_width,
	attached_height : i32,

	driver_private : rawptr,
	resize_callback : proc "c" (^window, rawptr),
	destroy_window_callback : proc "c" (rawptr),

	surface : ^client.wl_surface
}

window_create :: proc "c" (wl_surface : ^client.wl_surface, width : i32, height: i32) -> ^window
{
	egl_window : ^window

	if width <= 0 || height <= 0 do return nil

	egl_window = cast(^window)posix.calloc(1, size_of(window))
	if egl_window == nil do return nil

	version := cast(^int)&egl_window.version

	version^ = WINDOW_VERSION;

	egl_window.surface = wl_surface;

	egl_window.width  = width;
	egl_window.height = height;

	return egl_window;
}

window_destroy :: proc "c" (egl_window : ^window) {
	if egl_window.destroy_window_callback != nil {
		egl_window.destroy_window_callback(egl_window.driver_private)
	}
	posix.free(egl_window)
}

window_resize :: proc "c" (egl_window : ^window, width, height, dx, dy : i32) {
	if width <=0 || height <=0 do return

	egl_window.width  = width;
	egl_window.height = height;
	egl_window.dx     = dx;
	egl_window.dy     = dy;

	if egl_window.resize_callback != nil {
		egl_window.resize_callback(egl_window, egl_window.driver_private)
	}
}

window_get_attached_size :: proc "c" (egl_window : ^window, width, height : ^i32) {
	if width != nil do width^ = egl_window.attached_width
	if height != nil do height^ = egl_window.attached_height
}
