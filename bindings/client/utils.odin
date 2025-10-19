#+build linux
package wayland_odin

import "core:c/libc"

Object :: struct {
    interface : ^Interface,
    implementation : Implementation,
    id : u32
}

// Destroy proxy after marshalling
MARSHAL_FLAG_DESTROY :: 1

Implementation :: proc "c" ()

// represents a protocol object on the client side
Proxy :: struct {}

EventQueue :: struct {}

FIXED_T :: u32

fixed_to_i32 :: #force_inline proc (n : FIXED_T) -> i32 {
    return i32(n / 256)
}

fixed_from_i32 :: #force_inline proc (n : i32) -> FIXED_T {
    return FIXED_T(n * 256)
}

fixed_to_u32 :: #force_inline proc (n : FIXED_T) -> u32 {
    return u32(n) / 256
}

fixed_from_u32 :: #force_inline proc (n : u32) -> FIXED_T {
    return FIXED_T(n * 256)
}

fixed_to_f64 :: #force_inline proc (n : FIXED_T) -> f64 {
    return f64(n) / 256.0
}

fixed_from_f64 :: #force_inline proc (n : f64) -> FIXED_T {
    return FIXED_T(n * 256.0)
}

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

