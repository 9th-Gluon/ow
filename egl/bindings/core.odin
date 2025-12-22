#+build linux
package wl_egl

import "../../bindings/client"
import "core:dynlib"
import "core:fmt"

PLATFORM :: 1
WINDOW_VERSION :: 3

window :: struct {}

Wl_Egl :: struct {
	_wl_egl_lib : dynlib.Library,
	window_create : proc "c" (surface : ^client.wl_surface,
							  width, height : i32) -> ^window,
	window_destroy : proc "c" (egl_window : ^window),

	window_resize : proc "c" (egl_window : ^window,
							  width, height, dx, dy : i32),
	window_get_attached_size : proc "c" (egl_window : ^window,
										 width, height : ^i32),
}

init :: proc (wl_egl : ^Wl_Egl) -> bool {
	count, ok := dynlib.initialize_symbols(wl_egl, "libwayland-egl.so",
										   "wl_egl_", "_wl_egl_lib")
	return ok && count == 4
}

/* expected usage
main :: proc () {
	w : Wl_Egl
	init(&w)
}
*/
