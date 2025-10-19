#+build linux
#+private
package wayland_odin

import "core:c/libc"

Object :: struct {
    interface : ^Interface,
    implementation : Implementation,
    id : u32
}

// Destroy proxy after marshalling
MARSHAL_FLAG_DESTROY :: 1

Implementation :: proc ()

// represents a protocol object on the client side
Proxy :: struct {}

wl_event_queue :: struct {}

FIXED_T :: i32

Message :: struct {
	name, signature : cstring,
	types           : [^]^Interface,
}

Interface :: struct {
	name                  : cstring,
	version, method_count : i32,
	methods               : [^]Message,
	event_count           : i32,
	events                : [^]Message,
}

List :: struct {
	prev, next : ^List,
}

Array :: struct {
	size, alloc : uint,
	data : rawptr,
}

Argument :: struct #raw_union {
	i : u32,              /*< `int`    */
	u : u32,              /*< `uint`    */
	f : FIXED_T, fixed_t, /*< `fixed`  */
	s : cstring,          /*< `string` */
	o : ^Object,       /*< `object` */
	n : u32,              /*< `new_id` */
	a : ^Array,        /*< `array`  */
	h : i32               /*< `fd` */
}

dispatcher_func_t :: proc "c" (user_data, target : rawptr, opcode : u32, msg : ^Message, args : ^Argument)

log_func_t :: proc "c" (fmt : cstring, args : ^libc.va_list)

