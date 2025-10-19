#+build linux
package wayland_odin
import "core:reflect"
G : ^Client

Client :: struct {
	_proxy : ProxyObject,
	_utils : UtilsProcs,

	wayland : ^wayland_protocol,
	xdg_shell : ^xdg_shell_protocol,
}
init :: proc (client : ^Client) {
	load_symbols(client._proxy)
	load_symbols(client.utils)
}

load_symbols :: proc (lib : rawptr, _struct : ^any) {
    S := reflect.struct_field_offsets(_struct.id)
    pptr : rawptr
    for func , index in reflect.struct_fields_zipped(_struct.id) {
        if func.tag != "" {
            pptr = os.dlsym(lib, string(func.tag))
            fp := rawptr(uintptr(_struct.data) + uintptr(S[index]))
            (^rawptr)(fp)^ = pptr
            if (^rawptr)(fp)^ == nil {
                log.error("Failed to load \"", func.tag, " \"")
            } else {
                log.info("Successfully loaded \"", func.tag, "\"")
            }
            continue
        }
        if reflect.is_struct(func.type) {
            value := reflect.struct_field_value(_struct^, func)
            load_symbols_in_cxt_struct(lib, &value)
        }
    }
}
ProxyObject :: struct {
	/* Translates the request given by opcode and the extra arguments into the wire format and write it to the connection buffer. */
	marshal_flags : proc "c" (proxy: ^Proxy , opcode: u32 , interface: ^wl_interface , version, flags: u32 , #c_vararg args: ..any ) -> ^Proxy "wl_proxy_marshal_flags",

	/* Translates the request given by opcode and the extra arguments into the wire format and write it to the connection buffer. This version takes an array of the union type wl_argument */
	marshal_array_flags : proc "c" (proxy: ^Proxy , opcode: u32 , interface: ^wl_interface , version, flags: u32 , args: ^ARGUMENT ) -> ^Proxy "wl_proxy_marshal_array_flags",

	/*  This proc is similar to marshal_constructor(), except it doesn't create proxies for new-id arguments. */
	marshal : proc "c" (proxy: ^Proxy , opcode: u32 , #c_vararg args: ..any ) "wl_proxy_marshal",

	/* This function is similar to proxy.marshal_array_constructor(), except it doesn't create proxies for new-id arguments. */
	marshal_array : proc "c" (p: ^Proxy , opcode: u32 , args: ^ARGUMENT ) "wl_proxy_marshal_array",

	/* This function creates a new proxy object with the supplied interface. */
	create : proc "c" (factory: ^Proxy , interface: ^wl_interface ) -> ^Proxy "wl_proxy_create",

	/* A proxy wrapper is type of 'struct proxy' instance that can be used when sending requests instead of using the original proxy */
	create_wrapper : proc "c" (proxy: rawptr ) -> rawptr "wl_proxy_create_wrapper",

	/* Destroy a proxy wrapper */
	wrapper_destroy : proc "c" (proxy_wrapper: rawptr ) "wl_proxy_wrapper_destroy",

	/* This function translates a request given an opcode, an interface and extra arguments to the wire format and writes it to the connection buffer. */
	marshal_constructor : proc "c" (proxy: ^Proxy , opcode: u32 , interface: ^wl_interface , #c_vararg args: ..any ) -> ^Proxy "wl_proxy_marshal_constructor",

	/* Translates the request given by opcode and the extra arguments into the wire format and write it to the connection buffer. */
	marshal_constructor_versioned : proc "c" (proxy: ^Proxy , opcode: u32 , interface: ^wl_interface , version: u32 , #c_vararg args: ..any ) -> ^Proxy "wl_proxy_marshal_constructor_versioned",

	/* Translates the request given by opcode and the extra arguments into the wire format and write it to the connection buffer. This version takes an array of the union type wl_argument. */
	marshal_array_constructor : proc "c" (proxy: ^Proxy , opcode: u32 , args: ^ARGUMENT , interface: ^wl_interface ) -> ^Proxy "wl_proxy_marshal_array_constructor",

	/* Destroy a proxy wrapper */
	marshal_array_constructor_versioned : proc "c" (proxy: ^Proxy , opcode: u32 , args: ^ARGUMENT , interface: ^wl_interface , version: u32 ) -> ^Proxy "wl_proxy_marshal_array_constructor_versioned",

	/* Destroy a proxy object. */
	destroy : proc "c" (proxy: ^Proxy ) "wl_proxy_destroy",

	/* Set proxy's listener to implementation and its user data to data. If a listener has already been set, this function fails and nothing is changed. */
	add_listener : proc "c" (proxy: ^Proxy , implementation: ^[^]implementation , data: rawptr ) -> i32 "wl_proxy_add_listener",

	/* Gets the address to the proxy's listener; which is the listener set with add_listener. */
	get_listener : proc "c" (proxy: ^Proxy ) -> rawptr "wl_proxy_get_listener",

	/* Set proxy's listener to use dispatcher_func as its dispatcher and dispatcher_data as its dispatcher-specific implementation and its user data to data. */
	add_dispatcher : proc "c" (proxy: ^Proxy , dispatcher_func: dispatcher_func_t , dispather_data: rawptr , data: rawptr ) -> i32 "wl_proxy_add_dispatcher",

	/* Set the user data associated with proxy. When events for this proxy are received, user_data will be supplied to its listener. */
	set_user_data : proc "c" (proxy: ^Proxy , user_data: rawptr ) "wl_proxy_set_user_data",

	/* Get the user data associated with a proxy */
	get_user_data : proc "c" (proxy: ^Proxy ) -> rawptr "wl_proxy_get_user_data",

	/* Gets the protocol object version of a proxy object, or 0 if the proxy was created with unversioned API. */
	get_version : proc "c" (proxy: ^Proxy ) -> u32 "wl_proxy_get_version",

	/* Get the id of a proxy object */
	get_id : proc "c" (proxy: ^Proxy ) -> u32 "wl_proxy_get_id",

	/* Set the tag of a proxy object */
	set_tag : proc "c" (proxy: ^Proxy , tag: ^cstring ) -> u32 "wl_proxy_set_tag",

	/* Get the tag of a proxy object */
	get_tag : proc "c" (proxy: ^Proxy ) -> ^cstring "wl_proxy_get_tag",

	/* Get the interface name (class) of a proxy object */
	get_class : proc "c" (proxy: ^Proxy ) -> cstring "wl_proxy_get_class",

	/*  Assign proxy to event queue. Events coming from proxy will be queued in queue from now. If queue is NULL, then the display's default queue is set to the proxy. */
	set_queue : proc "c" (proxy: ^Proxy , queue: ^wl_event_queue ) "wl_proxy_set_queue",
}

UtilsProcs :: struct {
	/* Initializs the list */
	list_init : proc "c" (list: ^List ) "wl_list_init",

	/* Inserts an element into the list, after the element represented by list */
	list_insert : proc "c" (list, element: ^List ) "wl_list_insert",

	/* Removes an element from the list */
	list_remove : proc "c" (element: ^List ) "wl_list_remove",

	/* Determines the length of the list */
	list_length : proc "c" (list: ^List ) -> i32 "wl_list_length",

	/* Determines if the list is empty */
	list_empty : proc "c" (list: ^List ) -> i32 "wl_list_empty",

	/* Inserts all of the elements of one list into another */
	list_insert_list : proc "c" (list, other: ^List ) "wl_list_insert_list",

	/* Initializes the array */
	array_init : proc "c" (array: ^Array ) "wl_array_init",

	/* Releases the array data */
	array_release : proc "c" (array: ^Array ) "wl_array_release",

	/* Increases the size of the array by size bytes */
	array_add : proc "c" (array: ^Array , size: c.size_t ) -> rawptr "wl_array_add",

	/* Copies the contents of source to array */
	array_copy : proc "c" (array: ^Array ) -> i32 "wl_array_copy",
}
