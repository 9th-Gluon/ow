#+build linux
package wayland_odin

wayland_protocol :: struct {
	display : Wl_Display,
	registry : Wl_Registry,
	callback : Wl_Callback,
	compositor : Wl_Compositor,
	shm_pool : Wl_Shm_Pool,
	shm : Wl_Shm,
	buffer : Wl_Buffer,
	data_offer : Wl_Data_Offer,
	data_source : Wl_Data_Source,
	data_device : Wl_Data_Device,
	data_device_manager : Wl_Data_Device_Manager,
	shell : Wl_Shell,
	shell_surface : Wl_Shell_Surface,
	surface : Wl_Surface,
	seat : Wl_Seat,
	pointer : Wl_Pointer,
	keyboard : Wl_Keyboard,
	touch : Wl_Touch,
	output : Wl_Output,
	region : Wl_Region,
	subcompositor : Wl_Subcompositor,
	subsurface : Wl_Subsurface,
	fixes : Wl_Fixes,
}

init_wayland :: proc ( wayland : ^wayland_protocol ) {
	Client.wayland = wayland
	wayland_any := any {rawptr(Client.wayland),
                        typeid_of(type_of(Client.wayland^))}
	load_symbols(&wayland_any)

	wayland.display._methods = &Populate_Wl_Display_Methods
	wayland.registry._methods = &Populate_Wl_Registry_Methods
	wayland.callback._methods = &Populate_Wl_Callback_Methods
	wayland.compositor._methods = &Populate_Wl_Compositor_Methods
	wayland.shm_pool._methods = &Populate_Wl_Shm_Pool_Methods
	wayland.shm._methods = &Populate_Wl_Shm_Methods
	wayland.buffer._methods = &Populate_Wl_Buffer_Methods
	wayland.data_offer._methods = &Populate_Wl_Data_Offer_Methods
	wayland.data_source._methods = &Populate_Wl_Data_Source_Methods
	wayland.data_device._methods = &Populate_Wl_Data_Device_Methods
	wayland.data_device_manager._methods = &Populate_Wl_Data_Device_Manager_Methods
	wayland.shell._methods = &Populate_Wl_Shell_Methods
	wayland.shell_surface._methods = &Populate_Wl_Shell_Surface_Methods
	wayland.surface._methods = &Populate_Wl_Surface_Methods
	wayland.seat._methods = &Populate_Wl_Seat_Methods
	wayland.pointer._methods = &Populate_Wl_Pointer_Methods
	wayland.keyboard._methods = &Populate_Wl_Keyboard_Methods
	wayland.touch._methods = &Populate_Wl_Touch_Methods
	wayland.output._methods = &Populate_Wl_Output_Methods
	wayland.region._methods = &Populate_Wl_Region_Methods
	wayland.subcompositor._methods = &Populate_Wl_Subcompositor_Methods
	wayland.subsurface._methods = &Populate_Wl_Subsurface_Methods
	wayland.fixes._methods = &Populate_Wl_Fixes_Methods
}

Wl_Display :: struct {
	interface : ^Interface "wl_display_interface",
	_private : display_core,
	type : ^wl_display,

	using _methods : ^Wl_Display_Methods,
}

Wl_Display_Methods :: struct {
	using _ : GetSetters(Wl_Display),
	/* Connect to the Wayland display named "name". If name is nil, its value
           will be replaced with the WAYLAND_DISPLAY environment variable
           if it is set, otherwise display "wayland-0" will be used. */
	connect : proc "contextless" (self : ^Wl_Display, name : cstring) -> ^wl_display,

	/* Connect to Wayland display on an already open fd */
	connect_to_fd : proc "contextless" (self : ^Wl_Display, fd : i32) -> ^wl_display,

	/* Close a connection to a Wayland display */
	disconnect : proc "contextless" (self : ^Wl_Display) ,

	/* Get a display context's file descriptor */
	get_fd : proc "contextless" (self : ^Wl_Display) -> i32,

	/* Process incoming events */
	dispatch : proc "contextless" (self : ^Wl_Display) -> i32,

	/* Dispatch events in an event queue */
	dispatch_queue : proc "contextless" (self : ^Wl_Display, queue : ^EventQueue) -> i32,

	/* Dispatch pending events in an event queue */
	dispatch_queue_pending : proc "contextless" (self : ^Wl_Display, queue : ^EventQueue) -> i32,

	/* Dispatch default queue events without reading from the display fd */
	dispatch_pending : proc "contextless" (self : ^Wl_Display) -> i32,

	/* Retrieve the last error that occurred on a display */
	get_error : proc "contextless" (self : ^Wl_Display) -> i32,

	/* Retrieves the information about a protocol error */
	get_protocol_error : proc "contextless" (self : ^Wl_Display, interface : ^^Interface, id : ^u32) -> u32,

	/* Send all buffered requests on the display to the server */
	flush : proc "contextless" (self : ^Wl_Display) -> i32,

	/* Block until all pending request are processed by the server */
	roundtrip_queue : proc "contextless" (self : ^Wl_Display, queue : ^EventQueue) -> i32,

	/* Block until all pending request are processed by the server */
	roundtrip : proc "contextless" (self : ^Wl_Display) -> i32,

	/* Create a new event queue for this display */
	create_queue : proc "contextless" (self : ^Wl_Display) -> ^EventQueue,

	/* Prepare to read events from the display's file descriptor to a queue */
	prepare_read_queue : proc "contextless" (self : ^Wl_Display, queue : ^EventQueue) -> i32,

	/* Prepare to read events from the display's file descriptor */
	prepare_read : proc "contextless" (self : ^Wl_Display) -> i32,

	/* Cancel read intention on display's fd */
	cancel_read : proc "contextless" (self : ^Wl_Display) ,

	/* Read events from display file descriptor */
	read_events : proc "contextless" (self : ^Wl_Display) -> i32,


/* 
	The sync request asks the server to emit the 'done' event
	on the returned wl_callback object.  Since requests are
	handled in-order and events are delivered in-order, this can
	be used as a barrier to ensure all previous requests and the
	resulting events have been handled.

	The object returned by this request will be destroyed by the
	compositor after the callback is fired and as such the client must not
	attempt to use it after that point.

	The callback_data passed in the callback is undefined and should be ignored.
       */
	sync : proc "contextless" (self : ^Wl_Display) -> ^wl_callback,

/* 
	This request creates a registry object that allows the client
	to list and bind the global objects available from the
	compositor.

	It should be noted that the server side resources consumed in
	response to a get_registry request can only be released when the
	client disconnects, not when the client side proxy is destroyed.
	Therefore, clients should invoke get_registry as infrequently as
	possible to avoid wasting memory.
       */
	get_registry : proc "contextless" (self : ^Wl_Display) -> ^wl_registry,

	add_listener : proc "contextless" ( self : ^Wl_Display, listener : ^wl_display_listener, data : rawptr ) -> i32,
}

Populate_Wl_Display_Methods := Wl_Display_Methods {

	connect = #force_inline proc "contextless" (self : ^Wl_Display, name : cstring)-> ^wl_display {
		self.type = self._private.connect( name )
		return self.type
	},
	connect_to_fd = #force_inline proc "contextless" (self : ^Wl_Display, fd : i32)-> ^wl_display {
		self.type = self._private.connect_to_fd( fd )
		return self.type
	},
	disconnect = #force_inline proc "contextless" (self : ^Wl_Display) {
		self._private.disconnect( self.type )
	},
	get_fd = #force_inline proc "contextless" (self : ^Wl_Display)-> i32 {
		return self._private.get_fd( self.type )
	},
	dispatch = #force_inline proc "contextless" (self : ^Wl_Display)-> i32 {
		return self._private.dispatch( self.type )
	},
	dispatch_queue = #force_inline proc "contextless" (self : ^Wl_Display, queue : ^EventQueue)-> i32 {
		return self._private.dispatch_queue( self.type , queue)
	},
	dispatch_queue_pending = #force_inline proc "contextless" (self : ^Wl_Display, queue : ^EventQueue)-> i32 {
		return self._private.dispatch_queue_pending( self.type , queue)
	},
	dispatch_pending = #force_inline proc "contextless" (self : ^Wl_Display)-> i32 {
		return self._private.dispatch_pending( self.type )
	},
	get_error = #force_inline proc "contextless" (self : ^Wl_Display)-> i32 {
		return self._private.get_error( self.type )
	},
	get_protocol_error = #force_inline proc "contextless" (self : ^Wl_Display, interface : ^^Interface, id : ^u32)-> u32 {
		return self._private.get_protocol_error( self.type , interface, id)
	},
	flush = #force_inline proc "contextless" (self : ^Wl_Display)-> i32 {
		return self._private.flush( self.type )
	},
	roundtrip_queue = #force_inline proc "contextless" (self : ^Wl_Display, queue : ^EventQueue)-> i32 {
		return self._private.roundtrip_queue( self.type , queue)
	},
	roundtrip = #force_inline proc "contextless" (self : ^Wl_Display)-> i32 {
		return self._private.roundtrip( self.type )
	},
	create_queue = #force_inline proc "contextless" (self : ^Wl_Display)-> ^EventQueue {
		return self._private.create_queue( self.type )
	},
	prepare_read_queue = #force_inline proc "contextless" (self : ^Wl_Display, queue : ^EventQueue)-> i32 {
		return self._private.prepare_read_queue( self.type , queue)
	},
	prepare_read = #force_inline proc "contextless" (self : ^Wl_Display)-> i32 {
		return self._private.prepare_read( self.type )
	},
	cancel_read = #force_inline proc "contextless" (self : ^Wl_Display) {
		self._private.cancel_read( self.type )
	},
	read_events = #force_inline proc "contextless" (self : ^Wl_Display)-> i32 {
		return self._private.read_events( self.type )
	},
	set_user_data = #force_inline proc "contextless" ( self  : ^Wl_Display, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Wl_Display) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Wl_Display) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
	The sync request asks the server to emit the 'done' event
	on the returned wl_callback object.  Since requests are
	handled in-order and events are delivered in-order, this can
	be used as a barrier to ensure all previous requests and the
	resulting events have been handled.

	The object returned by this request will be destroyed by the
	compositor after the callback is fired and as such the client must not
	attempt to use it after that point.

	The callback_data passed in the callback is undefined and should be ignored.
       */
	sync = #force_inline proc "contextless" (self : ^Wl_Display) -> ^wl_callback {
		Client.wayland.callback.type = cast(^wl_callback) 	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, &Client.wayland.callback.interface^, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, nil)
		return Client.wayland.callback.type
	},

/* 
	This request creates a registry object that allows the client
	to list and bind the global objects available from the
	compositor.

	It should be noted that the server side resources consumed in
	response to a get_registry request can only be released when the
	client disconnects, not when the client side proxy is destroyed.
	Therefore, clients should invoke get_registry as infrequently as
	possible to avoid wasting memory.
       */
	get_registry = #force_inline proc "contextless" (self : ^Wl_Display) -> ^wl_registry {
		Client.wayland.registry.type = cast(^wl_registry) 	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, &Client.wayland.registry.interface^, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, nil)
		return Client.wayland.registry.type
	},

	add_listener = #force_inline proc "contextless" ( self : ^Wl_Display, 
			listener : ^wl_display_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}

Wl_Registry :: struct {
	interface : ^Interface "wl_registry_interface",
	type : ^wl_registry,

	using _methods : ^Wl_Registry_Methods,
}

Wl_Registry_Methods :: struct {
	using _ : GetSetters(Wl_Registry),
	destroy : proc "contextless" ( self : ^Wl_Registry),

/* 
	Binds a new, client-created object to the server using the
	specified name as the identifier.
       */
	bind : proc "contextless" (self : ^Wl_Registry, name : u32, interface : ^Interface, version : u32, ) -> rawptr,

	add_listener : proc "contextless" ( self : ^Wl_Registry, listener : ^wl_registry_listener, data : rawptr ) -> i32,
}

Populate_Wl_Registry_Methods := Wl_Registry_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Wl_Registry, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Wl_Registry) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Wl_Registry) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},
	destroy = proc "contextless" ( self : ^Wl_Registry) {
		Client.proxy.destroy(cast(^Proxy)self.type)
	},

/* 
	Binds a new, client-created object to the server using the
	specified name as the identifier.
       */
	bind = #force_inline proc "contextless" (self : ^Wl_Registry, name : u32, interface : ^Interface, version : u32, ) -> rawptr{
		return 	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, interface, version, 0, name, interface.name, version)
	},

	add_listener = #force_inline proc "contextless" ( self : ^Wl_Registry, 
			listener : ^wl_registry_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}

Wl_Callback :: struct {
	interface : ^Interface "wl_callback_interface",
	type : ^wl_callback,

	using _methods : ^Wl_Callback_Methods,
}

Wl_Callback_Methods :: struct {
	using _ : GetSetters(Wl_Callback),
	destroy : proc "contextless" ( self : ^Wl_Callback),

	add_listener : proc "contextless" ( self : ^Wl_Callback, listener : ^wl_callback_listener, data : rawptr ) -> i32,
}

Populate_Wl_Callback_Methods := Wl_Callback_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Wl_Callback, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Wl_Callback) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Wl_Callback) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},
	destroy = proc "contextless" ( self : ^Wl_Callback) {
		Client.proxy.destroy(cast(^Proxy)self.type)
	},

	add_listener = #force_inline proc "contextless" ( self : ^Wl_Callback, 
			listener : ^wl_callback_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}

Wl_Compositor :: struct {
	interface : ^Interface "wl_compositor_interface",
	type : ^wl_compositor,

	using _methods : ^Wl_Compositor_Methods,
}

Wl_Compositor_Methods :: struct {
	using _ : GetSetters(Wl_Compositor),
	destroy : proc "contextless" ( self : ^Wl_Compositor),

/* 
	Ask the compositor to create a new surface.
       */
	create_surface : proc "contextless" (self : ^Wl_Compositor) -> ^wl_surface,

/* 
	Ask the compositor to create a new region.
       */
	create_region : proc "contextless" (self : ^Wl_Compositor) -> ^wl_region,
}

Populate_Wl_Compositor_Methods := Wl_Compositor_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Wl_Compositor, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Wl_Compositor) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Wl_Compositor) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},
	destroy = proc "contextless" ( self : ^Wl_Compositor) {
		Client.proxy.destroy(cast(^Proxy)self.type)
	},

/* 
	Ask the compositor to create a new surface.
       */
	create_surface = #force_inline proc "contextless" (self : ^Wl_Compositor) -> ^wl_surface {
		Client.wayland.surface.type = cast(^wl_surface) 	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, &Client.wayland.surface.interface^, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, nil)
		return Client.wayland.surface.type
	},

/* 
	Ask the compositor to create a new region.
       */
	create_region = #force_inline proc "contextless" (self : ^Wl_Compositor) -> ^wl_region {
		Client.wayland.region.type = cast(^wl_region) 	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, &Client.wayland.region.interface^, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, nil)
		return Client.wayland.region.type
	},
}

Wl_Shm_Pool :: struct {
	interface : ^Interface "wl_shm_pool_interface",
	type : ^wl_shm_pool,

	using _methods : ^Wl_Shm_Pool_Methods,
}

Wl_Shm_Pool_Methods :: struct {
	using _ : GetSetters(Wl_Shm_Pool),

/* 
	Create a wl_buffer object from the pool.

	The buffer is created offset bytes into the pool and has
	width and height as specified.  The stride argument specifies
	the number of bytes from the beginning of one row to the beginning
	of the next.  The format is the pixel format of the buffer and
	must be one of those advertised through the wl_shm.format event.

	A buffer will keep a reference to the pool it was created from
	so it is valid to destroy the pool immediately after creating
	a buffer from it.
       */
	create_buffer : proc "contextless" (self : ^Wl_Shm_Pool, offset : i32, width : i32, height : i32, stride : i32, format : u32) -> ^wl_buffer,

/* 
	Destroy the shared memory pool.

	The mmapped memory will be released when all
	buffers that have been created from this pool
	are gone.
       */
	destroy : proc "contextless" (self : ^Wl_Shm_Pool),

/* 
	This request will cause the server to remap the backing memory
	for the pool from the file descriptor passed when the pool was
	created, but using the new size.  This request can only be
	used to make the pool bigger.

	This request only changes the amount of bytes that are mmapped
	by the server and does not touch the file corresponding to the
	file descriptor passed at creation time. It is the client's
	responsibility to ensure that the file is at least as big as
	the new pool size.
       */
	resize : proc "contextless" (self : ^Wl_Shm_Pool, size : i32),
}

Populate_Wl_Shm_Pool_Methods := Wl_Shm_Pool_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Wl_Shm_Pool, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Wl_Shm_Pool) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Wl_Shm_Pool) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
	Create a wl_buffer object from the pool.

	The buffer is created offset bytes into the pool and has
	width and height as specified.  The stride argument specifies
	the number of bytes from the beginning of one row to the beginning
	of the next.  The format is the pixel format of the buffer and
	must be one of those advertised through the wl_shm.format event.

	A buffer will keep a reference to the pool it was created from
	so it is valid to destroy the pool immediately after creating
	a buffer from it.
       */
	create_buffer = #force_inline proc "contextless" (self : ^Wl_Shm_Pool, offset : i32, width : i32, height : i32, stride : i32, format : u32) -> ^wl_buffer {
		Client.wayland.buffer.type = cast(^wl_buffer) 	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, &Client.wayland.buffer.interface^, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, nil, offset, width, height, stride, format)
		return Client.wayland.buffer.type
	},

/* 
	Destroy the shared memory pool.

	The mmapped memory will be released when all
	buffers that have been created from this pool
	are gone.
       */
	destroy = #force_inline proc "contextless" (self : ^Wl_Shm_Pool) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), MARSHAL_FLAG_DESTROY)
	},

/* 
	This request will cause the server to remap the backing memory
	for the pool from the file descriptor passed when the pool was
	created, but using the new size.  This request can only be
	used to make the pool bigger.

	This request only changes the amount of bytes that are mmapped
	by the server and does not touch the file corresponding to the
	file descriptor passed at creation time. It is the client's
	responsibility to ensure that the file is at least as big as
	the new pool size.
       */
	resize = #force_inline proc "contextless" (self : ^Wl_Shm_Pool, size : i32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 2, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, size)
	},
}

Wl_Shm :: struct {
	interface : ^Interface "wl_shm_interface",
	type : ^wl_shm,

	using _methods : ^Wl_Shm_Methods,
}

Wl_Shm_Methods :: struct {
	using _ : GetSetters(Wl_Shm),
	destroy : proc "contextless" ( self : ^Wl_Shm),

/* 
	Create a new wl_shm_pool object.

	The pool can be used to create shared memory based buffer
	objects.  The server will mmap size bytes of the passed file
	descriptor, to use as backing memory for the pool.
       */
	create_pool : proc "contextless" (self : ^Wl_Shm, fd : i32, size : i32) -> ^wl_shm_pool,

/* 
	Using this request a client can tell the server that it is not going to
	use the shm object anymore.

	Objects created via this interface remain unaffected.
       */
	release : proc "contextless" (self : ^Wl_Shm),

	add_listener : proc "contextless" ( self : ^Wl_Shm, listener : ^wl_shm_listener, data : rawptr ) -> i32,
}

Populate_Wl_Shm_Methods := Wl_Shm_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Wl_Shm, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Wl_Shm) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Wl_Shm) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},
	destroy = proc "contextless" ( self : ^Wl_Shm) {
		Client.proxy.destroy(cast(^Proxy)self.type)
	},

/* 
	Create a new wl_shm_pool object.

	The pool can be used to create shared memory based buffer
	objects.  The server will mmap size bytes of the passed file
	descriptor, to use as backing memory for the pool.
       */
	create_pool = #force_inline proc "contextless" (self : ^Wl_Shm, fd : i32, size : i32) -> ^wl_shm_pool {
		Client.wayland.shm_pool.type = cast(^wl_shm_pool) 	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, &Client.wayland.shm_pool.interface^, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, nil, fd, size)
		return Client.wayland.shm_pool.type
	},

/* 
	Using this request a client can tell the server that it is not going to
	use the shm object anymore.

	Objects created via this interface remain unaffected.
       */
	release = #force_inline proc "contextless" (self : ^Wl_Shm) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), MARSHAL_FLAG_DESTROY)
	},

	add_listener = #force_inline proc "contextless" ( self : ^Wl_Shm, 
			listener : ^wl_shm_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}

Wl_Buffer :: struct {
	interface : ^Interface "wl_buffer_interface",
	type : ^wl_buffer,

	using _methods : ^Wl_Buffer_Methods,
}

Wl_Buffer_Methods :: struct {
	using _ : GetSetters(Wl_Buffer),

/* 
	Destroy a buffer. If and how you need to release the backing
	storage is defined by the buffer factory interface.

	For possible side-effects to a surface, see wl_surface.attach.
       */
	destroy : proc "contextless" (self : ^Wl_Buffer),

	add_listener : proc "contextless" ( self : ^Wl_Buffer, listener : ^wl_buffer_listener, data : rawptr ) -> i32,
}

Populate_Wl_Buffer_Methods := Wl_Buffer_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Wl_Buffer, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Wl_Buffer) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Wl_Buffer) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
	Destroy a buffer. If and how you need to release the backing
	storage is defined by the buffer factory interface.

	For possible side-effects to a surface, see wl_surface.attach.
       */
	destroy = #force_inline proc "contextless" (self : ^Wl_Buffer) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), MARSHAL_FLAG_DESTROY)
	},

	add_listener = #force_inline proc "contextless" ( self : ^Wl_Buffer, 
			listener : ^wl_buffer_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}

Wl_Data_Offer :: struct {
	interface : ^Interface "wl_data_offer_interface",
	type : ^wl_data_offer,

	using _methods : ^Wl_Data_Offer_Methods,
}

Wl_Data_Offer_Methods :: struct {
	using _ : GetSetters(Wl_Data_Offer),

/* 
	Indicate that the client can accept the given mime type, or
	NULL for not accepted.

	For objects of version 2 or older, this request is used by the
	client to give feedback whether the client can receive the given
	mime type, or NULL if none is accepted; the feedback does not
	determine whether the drag-and-drop operation succeeds or not.

	For objects of version 3 or newer, this request determines the
	final result of the drag-and-drop operation. If the end result
	is that no mime types were accepted, the drag-and-drop operation
	will be cancelled and the corresponding drag source will receive
	wl_data_source.cancelled. Clients may still use this event in
	conjunction with wl_data_source.action for feedback.
       */
	accept : proc "contextless" (self : ^Wl_Data_Offer, serial : u32, mime_type : cstring),

/* 
	To transfer the offered data, the client issues this request
	and indicates the mime type it wants to receive.  The transfer
	happens through the passed file descriptor (typically created
	with the pipe system call).  The source client writes the data
	in the mime type representation requested and then closes the
	file descriptor.

	The receiving client reads from the read end of the pipe until
	EOF and then closes its end, at which point the transfer is
	complete.

	This request may happen multiple times for different mime types,
	both before and after wl_data_device.drop. Drag-and-drop destination
	clients may preemptively fetch data or examine it more closely to
	determine acceptance.
       */
	receive : proc "contextless" (self : ^Wl_Data_Offer, mime_type : cstring, fd : i32),

/* 
	Destroy the data offer.
       */
	destroy : proc "contextless" (self : ^Wl_Data_Offer),

/* 
	Notifies the compositor that the drag destination successfully
	finished the drag-and-drop operation.

	Upon receiving this request, the compositor will emit
	wl_data_source.dnd_finished on the drag source client.

	It is a client error to perform other requests than
	wl_data_offer.destroy after this one. It is also an error to perform
	this request after a NULL mime type has been set in
	wl_data_offer.accept or no action was received through
	wl_data_offer.action.

	If wl_data_offer.finish request is received for a non drag and drop
	operation, the invalid_finish protocol error is raised.
       */
	finish : proc "contextless" (self : ^Wl_Data_Offer),

/* 
	Sets the actions that the destination side client supports for
	this operation. This request may trigger the emission of
	wl_data_source.action and wl_data_offer.action events if the compositor
	needs to change the selected action.

	This request can be called multiple times throughout the
	drag-and-drop operation, typically in response to wl_data_device.enter
	or wl_data_device.motion events.

	This request determines the final result of the drag-and-drop
	operation. If the end result is that no action is accepted,
	the drag source will receive wl_data_source.cancelled.

	The dnd_actions argument must contain only values expressed in the
	wl_data_device_manager.dnd_actions enum, and the preferred_action
	argument must only contain one of those values set, otherwise it
	will result in a protocol error.

	While managing an "ask" action, the destination drag-and-drop client
	may perform further wl_data_offer.receive requests, and is expected
	to perform one last wl_data_offer.set_actions request with a preferred
	action other than "ask" (and optionally wl_data_offer.accept) before
	requesting wl_data_offer.finish, in order to convey the action selected
	by the user. If the preferred action is not in the
	wl_data_offer.source_actions mask, an error will be raised.

	If the "ask" action is dismissed (e.g. user cancellation), the client
	is expected to perform wl_data_offer.destroy right away.

	This request can only be made on drag-and-drop offers, a protocol error
	will be raised otherwise.
       */
	set_actions : proc "contextless" (self : ^Wl_Data_Offer, dnd_actions : u32, preferred_action : u32),

	add_listener : proc "contextless" ( self : ^Wl_Data_Offer, listener : ^wl_data_offer_listener, data : rawptr ) -> i32,
}

Populate_Wl_Data_Offer_Methods := Wl_Data_Offer_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Wl_Data_Offer, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Wl_Data_Offer) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Wl_Data_Offer) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
	Indicate that the client can accept the given mime type, or
	NULL for not accepted.

	For objects of version 2 or older, this request is used by the
	client to give feedback whether the client can receive the given
	mime type, or NULL if none is accepted; the feedback does not
	determine whether the drag-and-drop operation succeeds or not.

	For objects of version 3 or newer, this request determines the
	final result of the drag-and-drop operation. If the end result
	is that no mime types were accepted, the drag-and-drop operation
	will be cancelled and the corresponding drag source will receive
	wl_data_source.cancelled. Clients may still use this event in
	conjunction with wl_data_source.action for feedback.
       */
	accept = #force_inline proc "contextless" (self : ^Wl_Data_Offer, serial : u32, mime_type : cstring) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, serial, mime_type)
	},

/* 
	To transfer the offered data, the client issues this request
	and indicates the mime type it wants to receive.  The transfer
	happens through the passed file descriptor (typically created
	with the pipe system call).  The source client writes the data
	in the mime type representation requested and then closes the
	file descriptor.

	The receiving client reads from the read end of the pipe until
	EOF and then closes its end, at which point the transfer is
	complete.

	This request may happen multiple times for different mime types,
	both before and after wl_data_device.drop. Drag-and-drop destination
	clients may preemptively fetch data or examine it more closely to
	determine acceptance.
       */
	receive = #force_inline proc "contextless" (self : ^Wl_Data_Offer, mime_type : cstring, fd : i32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, mime_type, fd)
	},

/* 
	Destroy the data offer.
       */
	destroy = #force_inline proc "contextless" (self : ^Wl_Data_Offer) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 2, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), MARSHAL_FLAG_DESTROY)
	},

/* 
	Notifies the compositor that the drag destination successfully
	finished the drag-and-drop operation.

	Upon receiving this request, the compositor will emit
	wl_data_source.dnd_finished on the drag source client.

	It is a client error to perform other requests than
	wl_data_offer.destroy after this one. It is also an error to perform
	this request after a NULL mime type has been set in
	wl_data_offer.accept or no action was received through
	wl_data_offer.action.

	If wl_data_offer.finish request is received for a non drag and drop
	operation, the invalid_finish protocol error is raised.
       */
	finish = #force_inline proc "contextless" (self : ^Wl_Data_Offer) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 3, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0)
	},

/* 
	Sets the actions that the destination side client supports for
	this operation. This request may trigger the emission of
	wl_data_source.action and wl_data_offer.action events if the compositor
	needs to change the selected action.

	This request can be called multiple times throughout the
	drag-and-drop operation, typically in response to wl_data_device.enter
	or wl_data_device.motion events.

	This request determines the final result of the drag-and-drop
	operation. If the end result is that no action is accepted,
	the drag source will receive wl_data_source.cancelled.

	The dnd_actions argument must contain only values expressed in the
	wl_data_device_manager.dnd_actions enum, and the preferred_action
	argument must only contain one of those values set, otherwise it
	will result in a protocol error.

	While managing an "ask" action, the destination drag-and-drop client
	may perform further wl_data_offer.receive requests, and is expected
	to perform one last wl_data_offer.set_actions request with a preferred
	action other than "ask" (and optionally wl_data_offer.accept) before
	requesting wl_data_offer.finish, in order to convey the action selected
	by the user. If the preferred action is not in the
	wl_data_offer.source_actions mask, an error will be raised.

	If the "ask" action is dismissed (e.g. user cancellation), the client
	is expected to perform wl_data_offer.destroy right away.

	This request can only be made on drag-and-drop offers, a protocol error
	will be raised otherwise.
       */
	set_actions = #force_inline proc "contextless" (self : ^Wl_Data_Offer, dnd_actions : u32, preferred_action : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 4, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, dnd_actions, preferred_action)
	},

	add_listener = #force_inline proc "contextless" ( self : ^Wl_Data_Offer, 
			listener : ^wl_data_offer_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}

Wl_Data_Source :: struct {
	interface : ^Interface "wl_data_source_interface",
	type : ^wl_data_source,

	using _methods : ^Wl_Data_Source_Methods,
}

Wl_Data_Source_Methods :: struct {
	using _ : GetSetters(Wl_Data_Source),

/* 
	This request adds a mime type to the set of mime types
	advertised to targets.  Can be called several times to offer
	multiple types.
       */
	offer : proc "contextless" (self : ^Wl_Data_Source, mime_type : cstring),

/* 
	Destroy the data source.
       */
	destroy : proc "contextless" (self : ^Wl_Data_Source),

/* 
	Sets the actions that the source side client supports for this
	operation. This request may trigger wl_data_source.action and
	wl_data_offer.action events if the compositor needs to change the
	selected action.

	The dnd_actions argument must contain only values expressed in the
	wl_data_device_manager.dnd_actions enum, otherwise it will result
	in a protocol error.

	This request must be made once only, and can only be made on sources
	used in drag-and-drop, so it must be performed before
	wl_data_device.start_drag. Attempting to use the source other than
	for drag-and-drop will raise a protocol error.
       */
	set_actions : proc "contextless" (self : ^Wl_Data_Source, dnd_actions : u32),

	add_listener : proc "contextless" ( self : ^Wl_Data_Source, listener : ^wl_data_source_listener, data : rawptr ) -> i32,
}

Populate_Wl_Data_Source_Methods := Wl_Data_Source_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Wl_Data_Source, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Wl_Data_Source) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Wl_Data_Source) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
	This request adds a mime type to the set of mime types
	advertised to targets.  Can be called several times to offer
	multiple types.
       */
	offer = #force_inline proc "contextless" (self : ^Wl_Data_Source, mime_type : cstring) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, mime_type)
	},

/* 
	Destroy the data source.
       */
	destroy = #force_inline proc "contextless" (self : ^Wl_Data_Source) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), MARSHAL_FLAG_DESTROY)
	},

/* 
	Sets the actions that the source side client supports for this
	operation. This request may trigger wl_data_source.action and
	wl_data_offer.action events if the compositor needs to change the
	selected action.

	The dnd_actions argument must contain only values expressed in the
	wl_data_device_manager.dnd_actions enum, otherwise it will result
	in a protocol error.

	This request must be made once only, and can only be made on sources
	used in drag-and-drop, so it must be performed before
	wl_data_device.start_drag. Attempting to use the source other than
	for drag-and-drop will raise a protocol error.
       */
	set_actions = #force_inline proc "contextless" (self : ^Wl_Data_Source, dnd_actions : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 2, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, dnd_actions)
	},

	add_listener = #force_inline proc "contextless" ( self : ^Wl_Data_Source, 
			listener : ^wl_data_source_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}

Wl_Data_Device :: struct {
	interface : ^Interface "wl_data_device_interface",
	type : ^wl_data_device,

	using _methods : ^Wl_Data_Device_Methods,
}

Wl_Data_Device_Methods :: struct {
	using _ : GetSetters(Wl_Data_Device),
	destroy : proc "contextless" ( self : ^Wl_Data_Device),

/* 
	This request asks the compositor to start a drag-and-drop
	operation on behalf of the client.

	The source argument is the data source that provides the data
	for the eventual data transfer. If source is NULL, enter, leave
	and motion events are sent only to the client that initiated the
	drag and the client is expected to handle the data passing
	internally. If source is destroyed, the drag-and-drop session will be
	cancelled.

	The origin surface is the surface where the drag originates and
	the client must have an active implicit grab that matches the
	serial.

	The icon surface is an optional (can be NULL) surface that
	provides an icon to be moved around with the cursor.  Initially,
	the top-left corner of the icon surface is placed at the cursor
	hotspot, but subsequent wl_surface.offset requests can move the
	relative position. Attach requests must be confirmed with
	wl_surface.commit as usual. The icon surface is given the role of
	a drag-and-drop icon. If the icon surface already has another role,
	it raises a protocol error.

	The input region is ignored for wl_surfaces with the role of a
	drag-and-drop icon.

	The given source may not be used in any further set_selection or
	start_drag requests. Attempting to reuse a previously-used source
	may send a used_source error.
       */
	start_drag : proc "contextless" (self : ^Wl_Data_Device, source : ^wl_data_source, origin : ^wl_surface, icon : ^wl_surface, serial : u32),

/* 
	This request asks the compositor to set the selection
	to the data from the source on behalf of the client.

	To unset the selection, set the source to NULL.

	The given source may not be used in any further set_selection or
	start_drag requests. Attempting to reuse a previously-used source
	may send a used_source error.
       */
	set_selection : proc "contextless" (self : ^Wl_Data_Device, source : ^wl_data_source, serial : u32),

/* 
	This request destroys the data device.
       */
	release : proc "contextless" (self : ^Wl_Data_Device),

	add_listener : proc "contextless" ( self : ^Wl_Data_Device, listener : ^wl_data_device_listener, data : rawptr ) -> i32,
}

Populate_Wl_Data_Device_Methods := Wl_Data_Device_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Wl_Data_Device, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Wl_Data_Device) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Wl_Data_Device) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},
	destroy = proc "contextless" ( self : ^Wl_Data_Device) {
		Client.proxy.destroy(cast(^Proxy)self.type)
	},

/* 
	This request asks the compositor to start a drag-and-drop
	operation on behalf of the client.

	The source argument is the data source that provides the data
	for the eventual data transfer. If source is NULL, enter, leave
	and motion events are sent only to the client that initiated the
	drag and the client is expected to handle the data passing
	internally. If source is destroyed, the drag-and-drop session will be
	cancelled.

	The origin surface is the surface where the drag originates and
	the client must have an active implicit grab that matches the
	serial.

	The icon surface is an optional (can be NULL) surface that
	provides an icon to be moved around with the cursor.  Initially,
	the top-left corner of the icon surface is placed at the cursor
	hotspot, but subsequent wl_surface.offset requests can move the
	relative position. Attach requests must be confirmed with
	wl_surface.commit as usual. The icon surface is given the role of
	a drag-and-drop icon. If the icon surface already has another role,
	it raises a protocol error.

	The input region is ignored for wl_surfaces with the role of a
	drag-and-drop icon.

	The given source may not be used in any further set_selection or
	start_drag requests. Attempting to reuse a previously-used source
	may send a used_source error.
       */
	start_drag = #force_inline proc "contextless" (self : ^Wl_Data_Device, source : ^wl_data_source, origin : ^wl_surface, icon : ^wl_surface, serial : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, source, origin, icon, serial)
	},

/* 
	This request asks the compositor to set the selection
	to the data from the source on behalf of the client.

	To unset the selection, set the source to NULL.

	The given source may not be used in any further set_selection or
	start_drag requests. Attempting to reuse a previously-used source
	may send a used_source error.
       */
	set_selection = #force_inline proc "contextless" (self : ^Wl_Data_Device, source : ^wl_data_source, serial : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, source, serial)
	},

/* 
	This request destroys the data device.
       */
	release = #force_inline proc "contextless" (self : ^Wl_Data_Device) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 2, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), MARSHAL_FLAG_DESTROY)
	},

	add_listener = #force_inline proc "contextless" ( self : ^Wl_Data_Device, 
			listener : ^wl_data_device_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}

Wl_Data_Device_Manager :: struct {
	interface : ^Interface "wl_data_device_manager_interface",
	type : ^wl_data_device_manager,

	using _methods : ^Wl_Data_Device_Manager_Methods,
}

Wl_Data_Device_Manager_Methods :: struct {
	using _ : GetSetters(Wl_Data_Device_Manager),
	destroy : proc "contextless" ( self : ^Wl_Data_Device_Manager),

/* 
	Create a new data source.
       */
	create_data_source : proc "contextless" (self : ^Wl_Data_Device_Manager) -> ^wl_data_source,

/* 
	Create a new data device for a given seat.
       */
	get_data_device : proc "contextless" (self : ^Wl_Data_Device_Manager, seat : ^wl_seat) -> ^wl_data_device,
}

Populate_Wl_Data_Device_Manager_Methods := Wl_Data_Device_Manager_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Wl_Data_Device_Manager, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Wl_Data_Device_Manager) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Wl_Data_Device_Manager) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},
	destroy = proc "contextless" ( self : ^Wl_Data_Device_Manager) {
		Client.proxy.destroy(cast(^Proxy)self.type)
	},

/* 
	Create a new data source.
       */
	create_data_source = #force_inline proc "contextless" (self : ^Wl_Data_Device_Manager) -> ^wl_data_source {
		Client.wayland.data_source.type = cast(^wl_data_source) 	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, &Client.wayland.data_source.interface^, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, nil)
		return Client.wayland.data_source.type
	},

/* 
	Create a new data device for a given seat.
       */
	get_data_device = #force_inline proc "contextless" (self : ^Wl_Data_Device_Manager, seat : ^wl_seat) -> ^wl_data_device {
		Client.wayland.data_device.type = cast(^wl_data_device) 	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, &Client.wayland.data_device.interface^, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, nil, seat)
		return Client.wayland.data_device.type
	},
}

Wl_Shell :: struct {
	interface : ^Interface "wl_shell_interface",
	type : ^wl_shell,

	using _methods : ^Wl_Shell_Methods,
}

Wl_Shell_Methods :: struct {
	using _ : GetSetters(Wl_Shell),
	destroy : proc "contextless" ( self : ^Wl_Shell),

/* 
	Create a shell surface for an existing surface. This gives
	the wl_surface the role of a shell surface. If the wl_surface
	already has another role, it raises a protocol error.

	Only one shell surface can be associated with a given surface.
       */
	get_shell_surface : proc "contextless" (self : ^Wl_Shell, surface : ^wl_surface) -> ^wl_shell_surface,
}

Populate_Wl_Shell_Methods := Wl_Shell_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Wl_Shell, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Wl_Shell) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Wl_Shell) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},
	destroy = proc "contextless" ( self : ^Wl_Shell) {
		Client.proxy.destroy(cast(^Proxy)self.type)
	},

/* 
	Create a shell surface for an existing surface. This gives
	the wl_surface the role of a shell surface. If the wl_surface
	already has another role, it raises a protocol error.

	Only one shell surface can be associated with a given surface.
       */
	get_shell_surface = #force_inline proc "contextless" (self : ^Wl_Shell, surface : ^wl_surface) -> ^wl_shell_surface {
		Client.wayland.shell_surface.type = cast(^wl_shell_surface) 	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, &Client.wayland.shell_surface.interface^, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, nil, surface)
		return Client.wayland.shell_surface.type
	},
}

Wl_Shell_Surface :: struct {
	interface : ^Interface "wl_shell_surface_interface",
	type : ^wl_shell_surface,

	using _methods : ^Wl_Shell_Surface_Methods,
}

Wl_Shell_Surface_Methods :: struct {
	using _ : GetSetters(Wl_Shell_Surface),
	destroy : proc "contextless" ( self : ^Wl_Shell_Surface),

/* 
	A client must respond to a ping event with a pong request or
	the client may be deemed unresponsive.
       */
	pong : proc "contextless" (self : ^Wl_Shell_Surface, serial : u32),

/* 
	Start a pointer-driven move of the surface.

	This request must be used in response to a button press event.
	The server may ignore move requests depending on the state of
	the surface (e.g. fullscreen or maximized).
       */
	move : proc "contextless" (self : ^Wl_Shell_Surface, seat : ^wl_seat, serial : u32),

/* 
	Start a pointer-driven resizing of the surface.

	This request must be used in response to a button press event.
	The server may ignore resize requests depending on the state of
	the surface (e.g. fullscreen or maximized).
       */
	resize : proc "contextless" (self : ^Wl_Shell_Surface, seat : ^wl_seat, serial : u32, edges : u32),

/* 
	Map the surface as a toplevel surface.

	A toplevel surface is not fullscreen, maximized or transient.
       */
	set_toplevel : proc "contextless" (self : ^Wl_Shell_Surface),

/* 
	Map the surface relative to an existing surface.

	The x and y arguments specify the location of the upper left
	corner of the surface relative to the upper left corner of the
	parent surface, in surface-local coordinates.

	The flags argument controls details of the transient behaviour.
       */
	set_transient : proc "contextless" (self : ^Wl_Shell_Surface, parent : ^wl_surface, x : i32, y : i32, flags : u32),

/* 
	Map the surface as a fullscreen surface.

	If an output parameter is given then the surface will be made
	fullscreen on that output. If the client does not specify the
	output then the compositor will apply its policy - usually
	choosing the output on which the surface has the biggest surface
	area.

	The client may specify a method to resolve a size conflict
	between the output size and the surface size - this is provided
	through the method parameter.

	The framerate parameter is used only when the method is set
	to "driver", to indicate the preferred framerate. A value of 0
	indicates that the client does not care about framerate.  The
	framerate is specified in mHz, that is framerate of 60000 is 60Hz.

	A method of "scale" or "driver" implies a scaling operation of
	the surface, either via a direct scaling operation or a change of
	the output mode. This will override any kind of output scaling, so
	that mapping a surface with a buffer size equal to the mode can
	fill the screen independent of buffer_scale.

	A method of "fill" means we don't scale up the buffer, however
	any output scale is applied. This means that you may run into
	an edge case where the application maps a buffer with the same
	size of the output mode but buffer_scale 1 (thus making a
	surface larger than the output). In this case it is allowed to
	downscale the results to fit the screen.

	The compositor must reply to this request with a configure event
	with the dimensions for the output on which the surface will
	be made fullscreen.
       */
	set_fullscreen : proc "contextless" (self : ^Wl_Shell_Surface, method : u32, framerate : u32, output : ^wl_output),

/* 
	Map the surface as a popup.

	A popup surface is a transient surface with an added pointer
	grab.

	An existing implicit grab will be changed to owner-events mode,
	and the popup grab will continue after the implicit grab ends
	(i.e. releasing the mouse button does not cause the popup to
	be unmapped).

	The popup grab continues until the window is destroyed or a
	mouse button is pressed in any other client's window. A click
	in any of the client's surfaces is reported as normal, however,
	clicks in other clients' surfaces will be discarded and trigger
	the callback.

	The x and y arguments specify the location of the upper left
	corner of the surface relative to the upper left corner of the
	parent surface, in surface-local coordinates.
       */
	set_popup : proc "contextless" (self : ^Wl_Shell_Surface, seat : ^wl_seat, serial : u32, parent : ^wl_surface, x : i32, y : i32, flags : u32),

/* 
	Map the surface as a maximized surface.

	If an output parameter is given then the surface will be
	maximized on that output. If the client does not specify the
	output then the compositor will apply its policy - usually
	choosing the output on which the surface has the biggest surface
	area.

	The compositor will reply with a configure event telling
	the expected new surface size. The operation is completed
	on the next buffer attach to this surface.

	A maximized surface typically fills the entire output it is
	bound to, except for desktop elements such as panels. This is
	the main difference between a maximized shell surface and a
	fullscreen shell surface.

	The details depend on the compositor implementation.
       */
	set_maximized : proc "contextless" (self : ^Wl_Shell_Surface, output : ^wl_output),

/* 
	Set a short title for the surface.

	This string may be used to identify the surface in a task bar,
	window list, or other user interface elements provided by the
	compositor.

	The string must be encoded in UTF-8.
       */
	set_title : proc "contextless" (self : ^Wl_Shell_Surface, title : cstring),

/* 
	Set a class for the surface.

	The surface class identifies the general class of applications
	to which the surface belongs. A common convention is to use the
	file name (or the full path if it is a non-standard location) of
	the application's .desktop file as the class.
       */
	set_class : proc "contextless" (self : ^Wl_Shell_Surface, class_ : cstring),

	add_listener : proc "contextless" ( self : ^Wl_Shell_Surface, listener : ^wl_shell_surface_listener, data : rawptr ) -> i32,
}

Populate_Wl_Shell_Surface_Methods := Wl_Shell_Surface_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Wl_Shell_Surface, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Wl_Shell_Surface) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Wl_Shell_Surface) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},
	destroy = proc "contextless" ( self : ^Wl_Shell_Surface) {
		Client.proxy.destroy(cast(^Proxy)self.type)
	},

/* 
	A client must respond to a ping event with a pong request or
	the client may be deemed unresponsive.
       */
	pong = #force_inline proc "contextless" (self : ^Wl_Shell_Surface, serial : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, serial)
	},

/* 
	Start a pointer-driven move of the surface.

	This request must be used in response to a button press event.
	The server may ignore move requests depending on the state of
	the surface (e.g. fullscreen or maximized).
       */
	move = #force_inline proc "contextless" (self : ^Wl_Shell_Surface, seat : ^wl_seat, serial : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, seat, serial)
	},

/* 
	Start a pointer-driven resizing of the surface.

	This request must be used in response to a button press event.
	The server may ignore resize requests depending on the state of
	the surface (e.g. fullscreen or maximized).
       */
	resize = #force_inline proc "contextless" (self : ^Wl_Shell_Surface, seat : ^wl_seat, serial : u32, edges : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 2, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, seat, serial, edges)
	},

/* 
	Map the surface as a toplevel surface.

	A toplevel surface is not fullscreen, maximized or transient.
       */
	set_toplevel = #force_inline proc "contextless" (self : ^Wl_Shell_Surface) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 3, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0)
	},

/* 
	Map the surface relative to an existing surface.

	The x and y arguments specify the location of the upper left
	corner of the surface relative to the upper left corner of the
	parent surface, in surface-local coordinates.

	The flags argument controls details of the transient behaviour.
       */
	set_transient = #force_inline proc "contextless" (self : ^Wl_Shell_Surface, parent : ^wl_surface, x : i32, y : i32, flags : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 4, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, parent, x, y, flags)
	},

/* 
	Map the surface as a fullscreen surface.

	If an output parameter is given then the surface will be made
	fullscreen on that output. If the client does not specify the
	output then the compositor will apply its policy - usually
	choosing the output on which the surface has the biggest surface
	area.

	The client may specify a method to resolve a size conflict
	between the output size and the surface size - this is provided
	through the method parameter.

	The framerate parameter is used only when the method is set
	to "driver", to indicate the preferred framerate. A value of 0
	indicates that the client does not care about framerate.  The
	framerate is specified in mHz, that is framerate of 60000 is 60Hz.

	A method of "scale" or "driver" implies a scaling operation of
	the surface, either via a direct scaling operation or a change of
	the output mode. This will override any kind of output scaling, so
	that mapping a surface with a buffer size equal to the mode can
	fill the screen independent of buffer_scale.

	A method of "fill" means we don't scale up the buffer, however
	any output scale is applied. This means that you may run into
	an edge case where the application maps a buffer with the same
	size of the output mode but buffer_scale 1 (thus making a
	surface larger than the output). In this case it is allowed to
	downscale the results to fit the screen.

	The compositor must reply to this request with a configure event
	with the dimensions for the output on which the surface will
	be made fullscreen.
       */
	set_fullscreen = #force_inline proc "contextless" (self : ^Wl_Shell_Surface, method : u32, framerate : u32, output : ^wl_output) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 5, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, method, framerate, output)
	},

/* 
	Map the surface as a popup.

	A popup surface is a transient surface with an added pointer
	grab.

	An existing implicit grab will be changed to owner-events mode,
	and the popup grab will continue after the implicit grab ends
	(i.e. releasing the mouse button does not cause the popup to
	be unmapped).

	The popup grab continues until the window is destroyed or a
	mouse button is pressed in any other client's window. A click
	in any of the client's surfaces is reported as normal, however,
	clicks in other clients' surfaces will be discarded and trigger
	the callback.

	The x and y arguments specify the location of the upper left
	corner of the surface relative to the upper left corner of the
	parent surface, in surface-local coordinates.
       */
	set_popup = #force_inline proc "contextless" (self : ^Wl_Shell_Surface, seat : ^wl_seat, serial : u32, parent : ^wl_surface, x : i32, y : i32, flags : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 6, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, seat, serial, parent, x, y, flags)
	},

/* 
	Map the surface as a maximized surface.

	If an output parameter is given then the surface will be
	maximized on that output. If the client does not specify the
	output then the compositor will apply its policy - usually
	choosing the output on which the surface has the biggest surface
	area.

	The compositor will reply with a configure event telling
	the expected new surface size. The operation is completed
	on the next buffer attach to this surface.

	A maximized surface typically fills the entire output it is
	bound to, except for desktop elements such as panels. This is
	the main difference between a maximized shell surface and a
	fullscreen shell surface.

	The details depend on the compositor implementation.
       */
	set_maximized = #force_inline proc "contextless" (self : ^Wl_Shell_Surface, output : ^wl_output) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 7, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, output)
	},

/* 
	Set a short title for the surface.

	This string may be used to identify the surface in a task bar,
	window list, or other user interface elements provided by the
	compositor.

	The string must be encoded in UTF-8.
       */
	set_title = #force_inline proc "contextless" (self : ^Wl_Shell_Surface, title : cstring) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 8, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, title)
	},

/* 
	Set a class for the surface.

	The surface class identifies the general class of applications
	to which the surface belongs. A common convention is to use the
	file name (or the full path if it is a non-standard location) of
	the application's .desktop file as the class.
       */
	set_class = #force_inline proc "contextless" (self : ^Wl_Shell_Surface, class_ : cstring) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 9, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, class_)
	},

	add_listener = #force_inline proc "contextless" ( self : ^Wl_Shell_Surface, 
			listener : ^wl_shell_surface_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}

Wl_Surface :: struct {
	interface : ^Interface "wl_surface_interface",
	type : ^wl_surface,

	using _methods : ^Wl_Surface_Methods,
}

Wl_Surface_Methods :: struct {
	using _ : GetSetters(Wl_Surface),

/* 
	Deletes the surface and invalidates its object ID.
       */
	destroy : proc "contextless" (self : ^Wl_Surface),

/* 
	Set a buffer as the content of this surface.

	The new size of the surface is calculated based on the buffer
	size transformed by the inverse buffer_transform and the
	inverse buffer_scale. This means that at commit time the supplied
	buffer size must be an integer multiple of the buffer_scale. If
	that's not the case, an invalid_size error is sent.

	The x and y arguments specify the location of the new pending
	buffer's upper left corner, relative to the current buffer's upper
	left corner, in surface-local coordinates. In other words, the
	x and y, combined with the new surface size define in which
	directions the surface's size changes. Setting anything other than 0
	as x and y arguments is discouraged, and should instead be replaced
	with using the separate wl_surface.offset request.

	When the bound wl_surface version is 5 or higher, passing any
	non-zero x or y is a protocol violation, and will result in an
	'invalid_offset' error being raised. The x and y arguments are ignored
	and do not change the pending state. To achieve equivalent semantics,
	use wl_surface.offset.

	Surface contents are double-buffered state, see wl_surface.commit.

	The initial surface contents are void; there is no content.
	wl_surface.attach assigns the given wl_buffer as the pending
	wl_buffer. wl_surface.commit makes the pending wl_buffer the new
	surface contents, and the size of the surface becomes the size
	calculated from the wl_buffer, as described above. After commit,
	there is no pending buffer until the next attach.

	Committing a pending wl_buffer allows the compositor to read the
	pixels in the wl_buffer. The compositor may access the pixels at
	any time after the wl_surface.commit request. When the compositor
	will not access the pixels anymore, it will send the
	wl_buffer.release event. Only after receiving wl_buffer.release,
	the client may reuse the wl_buffer. A wl_buffer that has been
	attached and then replaced by another attach instead of committed
	will not receive a release event, and is not used by the
	compositor.

	If a pending wl_buffer has been committed to more than one wl_surface,
	the delivery of wl_buffer.release events becomes undefined. A well
	behaved client should not rely on wl_buffer.release events in this
	case. Alternatively, a client could create multiple wl_buffer objects
	from the same backing storage or use a protocol extension providing
	per-commit release notifications.

	Destroying the wl_buffer after wl_buffer.release does not change
	the surface contents. Destroying the wl_buffer before wl_buffer.release
	is allowed as long as the underlying buffer storage isn't re-used (this
	can happen e.g. on client process termination). However, if the client
	destroys the wl_buffer before receiving the wl_buffer.release event and
	mutates the underlying buffer storage, the surface contents become
	undefined immediately.

	If wl_surface.attach is sent with a NULL wl_buffer, the
	following wl_surface.commit will remove the surface content.

	If a pending wl_buffer has been destroyed, the result is not specified.
	Many compositors are known to remove the surface content on the following
	wl_surface.commit, but this behaviour is not universal. Clients seeking to
	maximise compatibility should not destroy pending buffers and should
	ensure that they explicitly remove content from surfaces, even after
	destroying buffers.
       */
	attach : proc "contextless" (self : ^Wl_Surface, buffer : ^wl_buffer, x : i32, y : i32),

/* 
	This request is used to describe the regions where the pending
	buffer is different from the current surface contents, and where
	the surface therefore needs to be repainted. The compositor
	ignores the parts of the damage that fall outside of the surface.

	Damage is double-buffered state, see wl_surface.commit.

	The damage rectangle is specified in surface-local coordinates,
	where x and y specify the upper left corner of the damage rectangle.

	The initial value for pending damage is empty: no damage.
	wl_surface.damage adds pending damage: the new pending damage
	is the union of old pending damage and the given rectangle.

	wl_surface.commit assigns pending damage as the current damage,
	and clears pending damage. The server will clear the current
	damage as it repaints the surface.

	Note! New clients should not use this request. Instead damage can be
	posted with wl_surface.damage_buffer which uses buffer coordinates
	instead of surface coordinates.
       */
	damage : proc "contextless" (self : ^Wl_Surface, x : i32, y : i32, width : i32, height : i32),

/* 
	Request a notification when it is a good time to start drawing a new
	frame, by creating a frame callback. This is useful for throttling
	redrawing operations, and driving animations.

	When a client is animating on a wl_surface, it can use the 'frame'
	request to get notified when it is a good time to draw and commit the
	next frame of animation. If the client commits an update earlier than
	that, it is likely that some updates will not make it to the display,
	and the client is wasting resources by drawing too often.

	The frame request will take effect on the next wl_surface.commit.
	The notification will only be posted for one frame unless
	requested again. For a wl_surface, the notifications are posted in
	the order the frame requests were committed.

	The server must send the notifications so that a client
	will not send excessive updates, while still allowing
	the highest possible update rate for clients that wait for the reply
	before drawing again. The server should give some time for the client
	to draw and commit after sending the frame callback events to let it
	hit the next output refresh.

	A server should avoid signaling the frame callbacks if the
	surface is not visible in any way, e.g. the surface is off-screen,
	or completely obscured by other opaque surfaces.

	The object returned by this request will be destroyed by the
	compositor after the callback is fired and as such the client must not
	attempt to use it after that point.

	The callback_data passed in the callback is the current time, in
	milliseconds, with an undefined base.
       */
	frame : proc "contextless" (self : ^Wl_Surface) -> ^wl_callback,

/* 
	This request sets the region of the surface that contains
	opaque content.

	The opaque region is an optimization hint for the compositor
	that lets it optimize the redrawing of content behind opaque
	regions.  Setting an opaque region is not required for correct
	behaviour, but marking transparent content as opaque will result
	in repaint artifacts.

	The opaque region is specified in surface-local coordinates.

	The compositor ignores the parts of the opaque region that fall
	outside of the surface.

	Opaque region is double-buffered state, see wl_surface.commit.

	wl_surface.set_opaque_region changes the pending opaque region.
	wl_surface.commit copies the pending region to the current region.
	Otherwise, the pending and current regions are never changed.

	The initial value for an opaque region is empty. Setting the pending
	opaque region has copy semantics, and the wl_region object can be
	destroyed immediately. A NULL wl_region causes the pending opaque
	region to be set to empty.
       */
	set_opaque_region : proc "contextless" (self : ^Wl_Surface, region : ^wl_region),

/* 
	This request sets the region of the surface that can receive
	pointer and touch events.

	Input events happening outside of this region will try the next
	surface in the server surface stack. The compositor ignores the
	parts of the input region that fall outside of the surface.

	The input region is specified in surface-local coordinates.

	Input region is double-buffered state, see wl_surface.commit.

	wl_surface.set_input_region changes the pending input region.
	wl_surface.commit copies the pending region to the current region.
	Otherwise the pending and current regions are never changed,
	except cursor and icon surfaces are special cases, see
	wl_pointer.set_cursor and wl_data_device.start_drag.

	The initial value for an input region is infinite. That means the
	whole surface will accept input. Setting the pending input region
	has copy semantics, and the wl_region object can be destroyed
	immediately. A NULL wl_region causes the input region to be set
	to infinite.
       */
	set_input_region : proc "contextless" (self : ^Wl_Surface, region : ^wl_region),

/* 
	Surface state (input, opaque, and damage regions, attached buffers,
	etc.) is double-buffered. Protocol requests modify the pending state,
	as opposed to the active state in use by the compositor.

	A commit request atomically creates a content update from the pending
	state, even if the pending state has not been touched. The content
	update is placed in a queue until it becomes active. After commit, the
	new pending state is as documented for each related request.

	When the content update is applied, the wl_buffer is applied before all
	other state. This means that all coordinates in double-buffered state
	are relative to the newly attached wl_buffers, except for
	wl_surface.attach itself. If there is no newly attached wl_buffer, the
	coordinates are relative to the previous content update.

	All requests that need a commit to become effective are documented
	to affect double-buffered state.

	Other interfaces may add further double-buffered surface state.
       */
	commit : proc "contextless" (self : ^Wl_Surface),

/* 
	This request sets the transformation that the client has already applied
	to the content of the buffer. The accepted values for the transform
	parameter are the values for wl_output.transform.

	The compositor applies the inverse of this transformation whenever it
	uses the buffer contents.

	Buffer transform is double-buffered state, see wl_surface.commit.

	A newly created surface has its buffer transformation set to normal.

	wl_surface.set_buffer_transform changes the pending buffer
	transformation. wl_surface.commit copies the pending buffer
	transformation to the current one. Otherwise, the pending and current
	values are never changed.

	The purpose of this request is to allow clients to render content
	according to the output transform, thus permitting the compositor to
	use certain optimizations even if the display is rotated. Using
	hardware overlays and scanning out a client buffer for fullscreen
	surfaces are examples of such optimizations. Those optimizations are
	highly dependent on the compositor implementation, so the use of this
	request should be considered on a case-by-case basis.

	Note that if the transform value includes 90 or 270 degree rotation,
	the width of the buffer will become the surface height and the height
	of the buffer will become the surface width.

	If transform is not one of the values from the
	wl_output.transform enum the invalid_transform protocol error
	is raised.
       */
	set_buffer_transform : proc "contextless" (self : ^Wl_Surface, transform : i32),

/* 
	This request sets an optional scaling factor on how the compositor
	interprets the contents of the buffer attached to the window.

	Buffer scale is double-buffered state, see wl_surface.commit.

	A newly created surface has its buffer scale set to 1.

	wl_surface.set_buffer_scale changes the pending buffer scale.
	wl_surface.commit copies the pending buffer scale to the current one.
	Otherwise, the pending and current values are never changed.

	The purpose of this request is to allow clients to supply higher
	resolution buffer data for use on high resolution outputs. It is
	intended that you pick the same buffer scale as the scale of the
	output that the surface is displayed on. This means the compositor
	can avoid scaling when rendering the surface on that output.

	Note that if the scale is larger than 1, then you have to attach
	a buffer that is larger (by a factor of scale in each dimension)
	than the desired surface size.

	If scale is not greater than 0 the invalid_scale protocol error is
	raised.
       */
	set_buffer_scale : proc "contextless" (self : ^Wl_Surface, scale : i32),

/* 
	This request is used to describe the regions where the pending
	buffer is different from the current surface contents, and where
	the surface therefore needs to be repainted. The compositor
	ignores the parts of the damage that fall outside of the surface.

	Damage is double-buffered state, see wl_surface.commit.

	The damage rectangle is specified in buffer coordinates,
	where x and y specify the upper left corner of the damage rectangle.

	The initial value for pending damage is empty: no damage.
	wl_surface.damage_buffer adds pending damage: the new pending
	damage is the union of old pending damage and the given rectangle.

	wl_surface.commit assigns pending damage as the current damage,
	and clears pending damage. The server will clear the current
	damage as it repaints the surface.

	This request differs from wl_surface.damage in only one way - it
	takes damage in buffer coordinates instead of surface-local
	coordinates. While this generally is more intuitive than surface
	coordinates, it is especially desirable when using wp_viewport
	or when a drawing library (like EGL) is unaware of buffer scale
	and buffer transform.

	Note: Because buffer transformation changes and damage requests may
	be interleaved in the protocol stream, it is impossible to determine
	the actual mapping between surface and buffer damage until
	wl_surface.commit time. Therefore, compositors wishing to take both
	kinds of damage into account will have to accumulate damage from the
	two requests separately and only transform from one to the other
	after receiving the wl_surface.commit.
       */
	damage_buffer : proc "contextless" (self : ^Wl_Surface, x : i32, y : i32, width : i32, height : i32),

/* 
	The x and y arguments specify the location of the new pending
	buffer's upper left corner, relative to the current buffer's upper
	left corner, in surface-local coordinates. In other words, the
	x and y, combined with the new surface size define in which
	directions the surface's size changes.

	The exact semantics of wl_surface.offset are role-specific. Refer to
	the documentation of specific roles for more information.

	Surface location offset is double-buffered state, see
	wl_surface.commit.

	This request is semantically equivalent to and the replaces the x and y
	arguments in the wl_surface.attach request in wl_surface versions prior
	to 5. See wl_surface.attach for details.
       */
	offset : proc "contextless" (self : ^Wl_Surface, x : i32, y : i32),

	add_listener : proc "contextless" ( self : ^Wl_Surface, listener : ^wl_surface_listener, data : rawptr ) -> i32,
}

Populate_Wl_Surface_Methods := Wl_Surface_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Wl_Surface, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Wl_Surface) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Wl_Surface) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
	Deletes the surface and invalidates its object ID.
       */
	destroy = #force_inline proc "contextless" (self : ^Wl_Surface) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), MARSHAL_FLAG_DESTROY)
	},

/* 
	Set a buffer as the content of this surface.

	The new size of the surface is calculated based on the buffer
	size transformed by the inverse buffer_transform and the
	inverse buffer_scale. This means that at commit time the supplied
	buffer size must be an integer multiple of the buffer_scale. If
	that's not the case, an invalid_size error is sent.

	The x and y arguments specify the location of the new pending
	buffer's upper left corner, relative to the current buffer's upper
	left corner, in surface-local coordinates. In other words, the
	x and y, combined with the new surface size define in which
	directions the surface's size changes. Setting anything other than 0
	as x and y arguments is discouraged, and should instead be replaced
	with using the separate wl_surface.offset request.

	When the bound wl_surface version is 5 or higher, passing any
	non-zero x or y is a protocol violation, and will result in an
	'invalid_offset' error being raised. The x and y arguments are ignored
	and do not change the pending state. To achieve equivalent semantics,
	use wl_surface.offset.

	Surface contents are double-buffered state, see wl_surface.commit.

	The initial surface contents are void; there is no content.
	wl_surface.attach assigns the given wl_buffer as the pending
	wl_buffer. wl_surface.commit makes the pending wl_buffer the new
	surface contents, and the size of the surface becomes the size
	calculated from the wl_buffer, as described above. After commit,
	there is no pending buffer until the next attach.

	Committing a pending wl_buffer allows the compositor to read the
	pixels in the wl_buffer. The compositor may access the pixels at
	any time after the wl_surface.commit request. When the compositor
	will not access the pixels anymore, it will send the
	wl_buffer.release event. Only after receiving wl_buffer.release,
	the client may reuse the wl_buffer. A wl_buffer that has been
	attached and then replaced by another attach instead of committed
	will not receive a release event, and is not used by the
	compositor.

	If a pending wl_buffer has been committed to more than one wl_surface,
	the delivery of wl_buffer.release events becomes undefined. A well
	behaved client should not rely on wl_buffer.release events in this
	case. Alternatively, a client could create multiple wl_buffer objects
	from the same backing storage or use a protocol extension providing
	per-commit release notifications.

	Destroying the wl_buffer after wl_buffer.release does not change
	the surface contents. Destroying the wl_buffer before wl_buffer.release
	is allowed as long as the underlying buffer storage isn't re-used (this
	can happen e.g. on client process termination). However, if the client
	destroys the wl_buffer before receiving the wl_buffer.release event and
	mutates the underlying buffer storage, the surface contents become
	undefined immediately.

	If wl_surface.attach is sent with a NULL wl_buffer, the
	following wl_surface.commit will remove the surface content.

	If a pending wl_buffer has been destroyed, the result is not specified.
	Many compositors are known to remove the surface content on the following
	wl_surface.commit, but this behaviour is not universal. Clients seeking to
	maximise compatibility should not destroy pending buffers and should
	ensure that they explicitly remove content from surfaces, even after
	destroying buffers.
       */
	attach = #force_inline proc "contextless" (self : ^Wl_Surface, buffer : ^wl_buffer, x : i32, y : i32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, buffer, x, y)
	},

/* 
	This request is used to describe the regions where the pending
	buffer is different from the current surface contents, and where
	the surface therefore needs to be repainted. The compositor
	ignores the parts of the damage that fall outside of the surface.

	Damage is double-buffered state, see wl_surface.commit.

	The damage rectangle is specified in surface-local coordinates,
	where x and y specify the upper left corner of the damage rectangle.

	The initial value for pending damage is empty: no damage.
	wl_surface.damage adds pending damage: the new pending damage
	is the union of old pending damage and the given rectangle.

	wl_surface.commit assigns pending damage as the current damage,
	and clears pending damage. The server will clear the current
	damage as it repaints the surface.

	Note! New clients should not use this request. Instead damage can be
	posted with wl_surface.damage_buffer which uses buffer coordinates
	instead of surface coordinates.
       */
	damage = #force_inline proc "contextless" (self : ^Wl_Surface, x : i32, y : i32, width : i32, height : i32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 2, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, x, y, width, height)
	},

/* 
	Request a notification when it is a good time to start drawing a new
	frame, by creating a frame callback. This is useful for throttling
	redrawing operations, and driving animations.

	When a client is animating on a wl_surface, it can use the 'frame'
	request to get notified when it is a good time to draw and commit the
	next frame of animation. If the client commits an update earlier than
	that, it is likely that some updates will not make it to the display,
	and the client is wasting resources by drawing too often.

	The frame request will take effect on the next wl_surface.commit.
	The notification will only be posted for one frame unless
	requested again. For a wl_surface, the notifications are posted in
	the order the frame requests were committed.

	The server must send the notifications so that a client
	will not send excessive updates, while still allowing
	the highest possible update rate for clients that wait for the reply
	before drawing again. The server should give some time for the client
	to draw and commit after sending the frame callback events to let it
	hit the next output refresh.

	A server should avoid signaling the frame callbacks if the
	surface is not visible in any way, e.g. the surface is off-screen,
	or completely obscured by other opaque surfaces.

	The object returned by this request will be destroyed by the
	compositor after the callback is fired and as such the client must not
	attempt to use it after that point.

	The callback_data passed in the callback is the current time, in
	milliseconds, with an undefined base.
       */
	frame = #force_inline proc "contextless" (self : ^Wl_Surface) -> ^wl_callback {
		Client.wayland.callback.type = cast(^wl_callback) 	Client.proxy.marshal_flags(cast(^Proxy)self.type, 3, &Client.wayland.callback.interface^, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, nil)
		return Client.wayland.callback.type
	},

/* 
	This request sets the region of the surface that contains
	opaque content.

	The opaque region is an optimization hint for the compositor
	that lets it optimize the redrawing of content behind opaque
	regions.  Setting an opaque region is not required for correct
	behaviour, but marking transparent content as opaque will result
	in repaint artifacts.

	The opaque region is specified in surface-local coordinates.

	The compositor ignores the parts of the opaque region that fall
	outside of the surface.

	Opaque region is double-buffered state, see wl_surface.commit.

	wl_surface.set_opaque_region changes the pending opaque region.
	wl_surface.commit copies the pending region to the current region.
	Otherwise, the pending and current regions are never changed.

	The initial value for an opaque region is empty. Setting the pending
	opaque region has copy semantics, and the wl_region object can be
	destroyed immediately. A NULL wl_region causes the pending opaque
	region to be set to empty.
       */
	set_opaque_region = #force_inline proc "contextless" (self : ^Wl_Surface, region : ^wl_region) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 4, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, region)
	},

/* 
	This request sets the region of the surface that can receive
	pointer and touch events.

	Input events happening outside of this region will try the next
	surface in the server surface stack. The compositor ignores the
	parts of the input region that fall outside of the surface.

	The input region is specified in surface-local coordinates.

	Input region is double-buffered state, see wl_surface.commit.

	wl_surface.set_input_region changes the pending input region.
	wl_surface.commit copies the pending region to the current region.
	Otherwise the pending and current regions are never changed,
	except cursor and icon surfaces are special cases, see
	wl_pointer.set_cursor and wl_data_device.start_drag.

	The initial value for an input region is infinite. That means the
	whole surface will accept input. Setting the pending input region
	has copy semantics, and the wl_region object can be destroyed
	immediately. A NULL wl_region causes the input region to be set
	to infinite.
       */
	set_input_region = #force_inline proc "contextless" (self : ^Wl_Surface, region : ^wl_region) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 5, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, region)
	},

/* 
	Surface state (input, opaque, and damage regions, attached buffers,
	etc.) is double-buffered. Protocol requests modify the pending state,
	as opposed to the active state in use by the compositor.

	A commit request atomically creates a content update from the pending
	state, even if the pending state has not been touched. The content
	update is placed in a queue until it becomes active. After commit, the
	new pending state is as documented for each related request.

	When the content update is applied, the wl_buffer is applied before all
	other state. This means that all coordinates in double-buffered state
	are relative to the newly attached wl_buffers, except for
	wl_surface.attach itself. If there is no newly attached wl_buffer, the
	coordinates are relative to the previous content update.

	All requests that need a commit to become effective are documented
	to affect double-buffered state.

	Other interfaces may add further double-buffered surface state.
       */
	commit = #force_inline proc "contextless" (self : ^Wl_Surface) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 6, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0)
	},

/* 
	This request sets the transformation that the client has already applied
	to the content of the buffer. The accepted values for the transform
	parameter are the values for wl_output.transform.

	The compositor applies the inverse of this transformation whenever it
	uses the buffer contents.

	Buffer transform is double-buffered state, see wl_surface.commit.

	A newly created surface has its buffer transformation set to normal.

	wl_surface.set_buffer_transform changes the pending buffer
	transformation. wl_surface.commit copies the pending buffer
	transformation to the current one. Otherwise, the pending and current
	values are never changed.

	The purpose of this request is to allow clients to render content
	according to the output transform, thus permitting the compositor to
	use certain optimizations even if the display is rotated. Using
	hardware overlays and scanning out a client buffer for fullscreen
	surfaces are examples of such optimizations. Those optimizations are
	highly dependent on the compositor implementation, so the use of this
	request should be considered on a case-by-case basis.

	Note that if the transform value includes 90 or 270 degree rotation,
	the width of the buffer will become the surface height and the height
	of the buffer will become the surface width.

	If transform is not one of the values from the
	wl_output.transform enum the invalid_transform protocol error
	is raised.
       */
	set_buffer_transform = #force_inline proc "contextless" (self : ^Wl_Surface, transform : i32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 7, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, transform)
	},

/* 
	This request sets an optional scaling factor on how the compositor
	interprets the contents of the buffer attached to the window.

	Buffer scale is double-buffered state, see wl_surface.commit.

	A newly created surface has its buffer scale set to 1.

	wl_surface.set_buffer_scale changes the pending buffer scale.
	wl_surface.commit copies the pending buffer scale to the current one.
	Otherwise, the pending and current values are never changed.

	The purpose of this request is to allow clients to supply higher
	resolution buffer data for use on high resolution outputs. It is
	intended that you pick the same buffer scale as the scale of the
	output that the surface is displayed on. This means the compositor
	can avoid scaling when rendering the surface on that output.

	Note that if the scale is larger than 1, then you have to attach
	a buffer that is larger (by a factor of scale in each dimension)
	than the desired surface size.

	If scale is not greater than 0 the invalid_scale protocol error is
	raised.
       */
	set_buffer_scale = #force_inline proc "contextless" (self : ^Wl_Surface, scale : i32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 8, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, scale)
	},

/* 
	This request is used to describe the regions where the pending
	buffer is different from the current surface contents, and where
	the surface therefore needs to be repainted. The compositor
	ignores the parts of the damage that fall outside of the surface.

	Damage is double-buffered state, see wl_surface.commit.

	The damage rectangle is specified in buffer coordinates,
	where x and y specify the upper left corner of the damage rectangle.

	The initial value for pending damage is empty: no damage.
	wl_surface.damage_buffer adds pending damage: the new pending
	damage is the union of old pending damage and the given rectangle.

	wl_surface.commit assigns pending damage as the current damage,
	and clears pending damage. The server will clear the current
	damage as it repaints the surface.

	This request differs from wl_surface.damage in only one way - it
	takes damage in buffer coordinates instead of surface-local
	coordinates. While this generally is more intuitive than surface
	coordinates, it is especially desirable when using wp_viewport
	or when a drawing library (like EGL) is unaware of buffer scale
	and buffer transform.

	Note: Because buffer transformation changes and damage requests may
	be interleaved in the protocol stream, it is impossible to determine
	the actual mapping between surface and buffer damage until
	wl_surface.commit time. Therefore, compositors wishing to take both
	kinds of damage into account will have to accumulate damage from the
	two requests separately and only transform from one to the other
	after receiving the wl_surface.commit.
       */
	damage_buffer = #force_inline proc "contextless" (self : ^Wl_Surface, x : i32, y : i32, width : i32, height : i32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 9, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, x, y, width, height)
	},

/* 
	The x and y arguments specify the location of the new pending
	buffer's upper left corner, relative to the current buffer's upper
	left corner, in surface-local coordinates. In other words, the
	x and y, combined with the new surface size define in which
	directions the surface's size changes.

	The exact semantics of wl_surface.offset are role-specific. Refer to
	the documentation of specific roles for more information.

	Surface location offset is double-buffered state, see
	wl_surface.commit.

	This request is semantically equivalent to and the replaces the x and y
	arguments in the wl_surface.attach request in wl_surface versions prior
	to 5. See wl_surface.attach for details.
       */
	offset = #force_inline proc "contextless" (self : ^Wl_Surface, x : i32, y : i32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 10, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, x, y)
	},

	add_listener = #force_inline proc "contextless" ( self : ^Wl_Surface, 
			listener : ^wl_surface_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}

Wl_Seat :: struct {
	interface : ^Interface "wl_seat_interface",
	type : ^wl_seat,

	using _methods : ^Wl_Seat_Methods,
}

Wl_Seat_Methods :: struct {
	using _ : GetSetters(Wl_Seat),
	destroy : proc "contextless" ( self : ^Wl_Seat),

/* 
	The ID provided will be initialized to the wl_pointer interface
	for this seat.

	This request only takes effect if the seat has the pointer
	capability, or has had the pointer capability in the past.
	It is a protocol violation to issue this request on a seat that has
	never had the pointer capability. The missing_capability error will
	be sent in this case.
       */
	get_pointer : proc "contextless" (self : ^Wl_Seat) -> ^wl_pointer,

/* 
	The ID provided will be initialized to the wl_keyboard interface
	for this seat.

	This request only takes effect if the seat has the keyboard
	capability, or has had the keyboard capability in the past.
	It is a protocol violation to issue this request on a seat that has
	never had the keyboard capability. The missing_capability error will
	be sent in this case.
       */
	get_keyboard : proc "contextless" (self : ^Wl_Seat) -> ^wl_keyboard,

/* 
	The ID provided will be initialized to the wl_touch interface
	for this seat.

	This request only takes effect if the seat has the touch
	capability, or has had the touch capability in the past.
	It is a protocol violation to issue this request on a seat that has
	never had the touch capability. The missing_capability error will
	be sent in this case.
       */
	get_touch : proc "contextless" (self : ^Wl_Seat) -> ^wl_touch,

/* 
	Using this request a client can tell the server that it is not going to
	use the seat object anymore.
       */
	release : proc "contextless" (self : ^Wl_Seat),

	add_listener : proc "contextless" ( self : ^Wl_Seat, listener : ^wl_seat_listener, data : rawptr ) -> i32,
}

Populate_Wl_Seat_Methods := Wl_Seat_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Wl_Seat, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Wl_Seat) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Wl_Seat) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},
	destroy = proc "contextless" ( self : ^Wl_Seat) {
		Client.proxy.destroy(cast(^Proxy)self.type)
	},

/* 
	The ID provided will be initialized to the wl_pointer interface
	for this seat.

	This request only takes effect if the seat has the pointer
	capability, or has had the pointer capability in the past.
	It is a protocol violation to issue this request on a seat that has
	never had the pointer capability. The missing_capability error will
	be sent in this case.
       */
	get_pointer = #force_inline proc "contextless" (self : ^Wl_Seat) -> ^wl_pointer {
		Client.wayland.pointer.type = cast(^wl_pointer) 	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, &Client.wayland.pointer.interface^, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, nil)
		return Client.wayland.pointer.type
	},

/* 
	The ID provided will be initialized to the wl_keyboard interface
	for this seat.

	This request only takes effect if the seat has the keyboard
	capability, or has had the keyboard capability in the past.
	It is a protocol violation to issue this request on a seat that has
	never had the keyboard capability. The missing_capability error will
	be sent in this case.
       */
	get_keyboard = #force_inline proc "contextless" (self : ^Wl_Seat) -> ^wl_keyboard {
		Client.wayland.keyboard.type = cast(^wl_keyboard) 	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, &Client.wayland.keyboard.interface^, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, nil)
		return Client.wayland.keyboard.type
	},

/* 
	The ID provided will be initialized to the wl_touch interface
	for this seat.

	This request only takes effect if the seat has the touch
	capability, or has had the touch capability in the past.
	It is a protocol violation to issue this request on a seat that has
	never had the touch capability. The missing_capability error will
	be sent in this case.
       */
	get_touch = #force_inline proc "contextless" (self : ^Wl_Seat) -> ^wl_touch {
		Client.wayland.touch.type = cast(^wl_touch) 	Client.proxy.marshal_flags(cast(^Proxy)self.type, 2, &Client.wayland.touch.interface^, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, nil)
		return Client.wayland.touch.type
	},

/* 
	Using this request a client can tell the server that it is not going to
	use the seat object anymore.
       */
	release = #force_inline proc "contextless" (self : ^Wl_Seat) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 3, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), MARSHAL_FLAG_DESTROY)
	},

	add_listener = #force_inline proc "contextless" ( self : ^Wl_Seat, 
			listener : ^wl_seat_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}

Wl_Pointer :: struct {
	interface : ^Interface "wl_pointer_interface",
	type : ^wl_pointer,

	using _methods : ^Wl_Pointer_Methods,
}

Wl_Pointer_Methods :: struct {
	using _ : GetSetters(Wl_Pointer),
	destroy : proc "contextless" ( self : ^Wl_Pointer),

/* 
	Set the pointer surface, i.e., the surface that contains the
	pointer image (cursor). This request gives the surface the role
	of a cursor. If the surface already has another role, it raises
	a protocol error.

	The cursor actually changes only if the pointer
	focus for this device is one of the requesting client's surfaces
	or the surface parameter is the current pointer surface. If
	there was a previous surface set with this request it is
	replaced. If surface is NULL, the pointer image is hidden.

	The parameters hotspot_x and hotspot_y define the position of
	the pointer surface relative to the pointer location. Its
	top-left corner is always at (x, y) - (hotspot_x, hotspot_y),
	where (x, y) are the coordinates of the pointer location, in
	surface-local coordinates.

	On wl_surface.offset requests to the pointer surface, hotspot_x
	and hotspot_y are decremented by the x and y parameters
	passed to the request. The offset must be applied by
	wl_surface.commit as usual.

	The hotspot can also be updated by passing the currently set
	pointer surface to this request with new values for hotspot_x
	and hotspot_y.

	The input region is ignored for wl_surfaces with the role of
	a cursor. When the use as a cursor ends, the wl_surface is
	unmapped.

	The serial parameter must match the latest wl_pointer.enter
	serial number sent to the client. Otherwise the request will be
	ignored.
       */
	set_cursor : proc "contextless" (self : ^Wl_Pointer, serial : u32, surface : ^wl_surface, hotspot_x : i32, hotspot_y : i32),

/* 
	Using this request a client can tell the server that it is not going to
	use the pointer object anymore.

	This request destroys the pointer proxy object, so clients must not call
	wl_pointer_destroy() after using this request.
       */
	release : proc "contextless" (self : ^Wl_Pointer),

	add_listener : proc "contextless" ( self : ^Wl_Pointer, listener : ^wl_pointer_listener, data : rawptr ) -> i32,
}

Populate_Wl_Pointer_Methods := Wl_Pointer_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Wl_Pointer, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Wl_Pointer) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Wl_Pointer) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},
	destroy = proc "contextless" ( self : ^Wl_Pointer) {
		Client.proxy.destroy(cast(^Proxy)self.type)
	},

/* 
	Set the pointer surface, i.e., the surface that contains the
	pointer image (cursor). This request gives the surface the role
	of a cursor. If the surface already has another role, it raises
	a protocol error.

	The cursor actually changes only if the pointer
	focus for this device is one of the requesting client's surfaces
	or the surface parameter is the current pointer surface. If
	there was a previous surface set with this request it is
	replaced. If surface is NULL, the pointer image is hidden.

	The parameters hotspot_x and hotspot_y define the position of
	the pointer surface relative to the pointer location. Its
	top-left corner is always at (x, y) - (hotspot_x, hotspot_y),
	where (x, y) are the coordinates of the pointer location, in
	surface-local coordinates.

	On wl_surface.offset requests to the pointer surface, hotspot_x
	and hotspot_y are decremented by the x and y parameters
	passed to the request. The offset must be applied by
	wl_surface.commit as usual.

	The hotspot can also be updated by passing the currently set
	pointer surface to this request with new values for hotspot_x
	and hotspot_y.

	The input region is ignored for wl_surfaces with the role of
	a cursor. When the use as a cursor ends, the wl_surface is
	unmapped.

	The serial parameter must match the latest wl_pointer.enter
	serial number sent to the client. Otherwise the request will be
	ignored.
       */
	set_cursor = #force_inline proc "contextless" (self : ^Wl_Pointer, serial : u32, surface : ^wl_surface, hotspot_x : i32, hotspot_y : i32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, serial, surface, hotspot_x, hotspot_y)
	},

/* 
	Using this request a client can tell the server that it is not going to
	use the pointer object anymore.

	This request destroys the pointer proxy object, so clients must not call
	wl_pointer_destroy() after using this request.
       */
	release = #force_inline proc "contextless" (self : ^Wl_Pointer) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), MARSHAL_FLAG_DESTROY)
	},

	add_listener = #force_inline proc "contextless" ( self : ^Wl_Pointer, 
			listener : ^wl_pointer_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}

Wl_Keyboard :: struct {
	interface : ^Interface "wl_keyboard_interface",
	type : ^wl_keyboard,

	using _methods : ^Wl_Keyboard_Methods,
}

Wl_Keyboard_Methods :: struct {
	using _ : GetSetters(Wl_Keyboard),
	destroy : proc "contextless" ( self : ^Wl_Keyboard),
	release : proc "contextless" (self : ^Wl_Keyboard),

	add_listener : proc "contextless" ( self : ^Wl_Keyboard, listener : ^wl_keyboard_listener, data : rawptr ) -> i32,
}

Populate_Wl_Keyboard_Methods := Wl_Keyboard_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Wl_Keyboard, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Wl_Keyboard) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Wl_Keyboard) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},
	destroy = proc "contextless" ( self : ^Wl_Keyboard) {
		Client.proxy.destroy(cast(^Proxy)self.type)
	},
	release = #force_inline proc "contextless" (self : ^Wl_Keyboard) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), MARSHAL_FLAG_DESTROY)
	},

	add_listener = #force_inline proc "contextless" ( self : ^Wl_Keyboard, 
			listener : ^wl_keyboard_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}

Wl_Touch :: struct {
	interface : ^Interface "wl_touch_interface",
	type : ^wl_touch,

	using _methods : ^Wl_Touch_Methods,
}

Wl_Touch_Methods :: struct {
	using _ : GetSetters(Wl_Touch),
	destroy : proc "contextless" ( self : ^Wl_Touch),
	release : proc "contextless" (self : ^Wl_Touch),

	add_listener : proc "contextless" ( self : ^Wl_Touch, listener : ^wl_touch_listener, data : rawptr ) -> i32,
}

Populate_Wl_Touch_Methods := Wl_Touch_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Wl_Touch, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Wl_Touch) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Wl_Touch) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},
	destroy = proc "contextless" ( self : ^Wl_Touch) {
		Client.proxy.destroy(cast(^Proxy)self.type)
	},
	release = #force_inline proc "contextless" (self : ^Wl_Touch) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), MARSHAL_FLAG_DESTROY)
	},

	add_listener = #force_inline proc "contextless" ( self : ^Wl_Touch, 
			listener : ^wl_touch_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}

Wl_Output :: struct {
	interface : ^Interface "wl_output_interface",
	type : ^wl_output,

	using _methods : ^Wl_Output_Methods,
}

Wl_Output_Methods :: struct {
	using _ : GetSetters(Wl_Output),
	destroy : proc "contextless" ( self : ^Wl_Output),

/* 
	Using this request a client can tell the server that it is not going to
	use the output object anymore.
       */
	release : proc "contextless" (self : ^Wl_Output),

	add_listener : proc "contextless" ( self : ^Wl_Output, listener : ^wl_output_listener, data : rawptr ) -> i32,
}

Populate_Wl_Output_Methods := Wl_Output_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Wl_Output, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Wl_Output) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Wl_Output) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},
	destroy = proc "contextless" ( self : ^Wl_Output) {
		Client.proxy.destroy(cast(^Proxy)self.type)
	},

/* 
	Using this request a client can tell the server that it is not going to
	use the output object anymore.
       */
	release = #force_inline proc "contextless" (self : ^Wl_Output) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), MARSHAL_FLAG_DESTROY)
	},

	add_listener = #force_inline proc "contextless" ( self : ^Wl_Output, 
			listener : ^wl_output_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}

Wl_Region :: struct {
	interface : ^Interface "wl_region_interface",
	type : ^wl_region,

	using _methods : ^Wl_Region_Methods,
}

Wl_Region_Methods :: struct {
	using _ : GetSetters(Wl_Region),

/* 
	Destroy the region.  This will invalidate the object ID.
       */
	destroy : proc "contextless" (self : ^Wl_Region),

/* 
	Add the specified rectangle to the region.
       */
	add : proc "contextless" (self : ^Wl_Region, x : i32, y : i32, width : i32, height : i32),

/* 
	Subtract the specified rectangle from the region.
       */
	subtract : proc "contextless" (self : ^Wl_Region, x : i32, y : i32, width : i32, height : i32),
}

Populate_Wl_Region_Methods := Wl_Region_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Wl_Region, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Wl_Region) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Wl_Region) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
	Destroy the region.  This will invalidate the object ID.
       */
	destroy = #force_inline proc "contextless" (self : ^Wl_Region) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), MARSHAL_FLAG_DESTROY)
	},

/* 
	Add the specified rectangle to the region.
       */
	add = #force_inline proc "contextless" (self : ^Wl_Region, x : i32, y : i32, width : i32, height : i32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, x, y, width, height)
	},

/* 
	Subtract the specified rectangle from the region.
       */
	subtract = #force_inline proc "contextless" (self : ^Wl_Region, x : i32, y : i32, width : i32, height : i32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 2, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, x, y, width, height)
	},
}

Wl_Subcompositor :: struct {
	interface : ^Interface "wl_subcompositor_interface",
	type : ^wl_subcompositor,

	using _methods : ^Wl_Subcompositor_Methods,
}

Wl_Subcompositor_Methods :: struct {
	using _ : GetSetters(Wl_Subcompositor),

/* 
	Informs the server that the client will not be using this
	protocol object anymore. This does not affect any other
	objects, wl_subsurface objects included.
       */
	destroy : proc "contextless" (self : ^Wl_Subcompositor),

/* 
	Create a sub-surface interface for the given surface, and
	associate it with the given parent surface. This turns a
	plain wl_surface into a sub-surface.

	The to-be sub-surface must not already have another role, and it
	must not have an existing wl_subsurface object. Otherwise the
	bad_surface protocol error is raised.

	Adding sub-surfaces to a parent is a double-buffered operation on the
	parent (see wl_surface.commit). The effect of adding a sub-surface
	becomes visible on the next time the state of the parent surface is
	applied.

	The parent surface must not be one of the child surface's descendants,
	and the parent must be different from the child surface, otherwise the
	bad_parent protocol error is raised.

	This request modifies the behaviour of wl_surface.commit request on
	the sub-surface, see the documentation on wl_subsurface interface.
       */
	get_subsurface : proc "contextless" (self : ^Wl_Subcompositor, surface : ^wl_surface, parent : ^wl_surface) -> ^wl_subsurface,
}

Populate_Wl_Subcompositor_Methods := Wl_Subcompositor_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Wl_Subcompositor, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Wl_Subcompositor) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Wl_Subcompositor) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
	Informs the server that the client will not be using this
	protocol object anymore. This does not affect any other
	objects, wl_subsurface objects included.
       */
	destroy = #force_inline proc "contextless" (self : ^Wl_Subcompositor) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), MARSHAL_FLAG_DESTROY)
	},

/* 
	Create a sub-surface interface for the given surface, and
	associate it with the given parent surface. This turns a
	plain wl_surface into a sub-surface.

	The to-be sub-surface must not already have another role, and it
	must not have an existing wl_subsurface object. Otherwise the
	bad_surface protocol error is raised.

	Adding sub-surfaces to a parent is a double-buffered operation on the
	parent (see wl_surface.commit). The effect of adding a sub-surface
	becomes visible on the next time the state of the parent surface is
	applied.

	The parent surface must not be one of the child surface's descendants,
	and the parent must be different from the child surface, otherwise the
	bad_parent protocol error is raised.

	This request modifies the behaviour of wl_surface.commit request on
	the sub-surface, see the documentation on wl_subsurface interface.
       */
	get_subsurface = #force_inline proc "contextless" (self : ^Wl_Subcompositor, surface : ^wl_surface, parent : ^wl_surface) -> ^wl_subsurface {
		Client.wayland.subsurface.type = cast(^wl_subsurface) 	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, &Client.wayland.subsurface.interface^, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, nil, surface, parent)
		return Client.wayland.subsurface.type
	},
}

Wl_Subsurface :: struct {
	interface : ^Interface "wl_subsurface_interface",
	type : ^wl_subsurface,

	using _methods : ^Wl_Subsurface_Methods,
}

Wl_Subsurface_Methods :: struct {
	using _ : GetSetters(Wl_Subsurface),

/* 
	The sub-surface interface is removed from the wl_surface object
	that was turned into a sub-surface with a
	wl_subcompositor.get_subsurface request. The wl_surface's association
	to the parent is deleted. The wl_surface is unmapped immediately.
       */
	destroy : proc "contextless" (self : ^Wl_Subsurface),

/* 
	This schedules a sub-surface position change.
	The sub-surface will be moved so that its origin (top left
	corner pixel) will be at the location x, y of the parent surface
	coordinate system. The coordinates are not restricted to the parent
	surface area. Negative values are allowed.

	The scheduled coordinates will take effect whenever the state of the
	parent surface is applied.

	If more than one set_position request is invoked by the client before
	the commit of the parent surface, the position of a new request always
	replaces the scheduled position from any previous request.

	The initial position is 0, 0.
       */
	set_position : proc "contextless" (self : ^Wl_Subsurface, x : i32, y : i32),

/* 
	This sub-surface is taken from the stack, and put back just
	above the reference surface, changing the z-order of the sub-surfaces.
	The reference surface must be one of the sibling surfaces, or the
	parent surface. Using any other surface, including this sub-surface,
	will cause a protocol error.

	The z-order is double-buffered. Requests are handled in order and
	applied immediately to a pending state. The final pending state is
	copied to the active state the next time the state of the parent
	surface is applied.

	A new sub-surface is initially added as the top-most in the stack
	of its siblings and parent.
       */
	place_above : proc "contextless" (self : ^Wl_Subsurface, sibling : ^wl_surface),

/* 
	The sub-surface is placed just below the reference surface.
	See wl_subsurface.place_above.
       */
	place_below : proc "contextless" (self : ^Wl_Subsurface, sibling : ^wl_surface),

/* 
	Change the commit behaviour of the sub-surface to synchronized
	mode, also described as the parent dependent mode.

	In synchronized mode, wl_surface.commit on a sub-surface will
	accumulate the committed state in a cache, but the state will
	not be applied and hence will not change the compositor output.
	The cached state is applied to the sub-surface immediately after
	the parent surface's state is applied. This ensures atomic
	updates of the parent and all its synchronized sub-surfaces.
	Applying the cached state will invalidate the cache, so further
	parent surface commits do not (re-)apply old state.

	See wl_subsurface for the recursive effect of this mode.
       */
	set_sync : proc "contextless" (self : ^Wl_Subsurface),

/* 
	Change the commit behaviour of the sub-surface to desynchronized
	mode, also described as independent or freely running mode.

	In desynchronized mode, wl_surface.commit on a sub-surface will
	apply the pending state directly, without caching, as happens
	normally with a wl_surface. Calling wl_surface.commit on the
	parent surface has no effect on the sub-surface's wl_surface
	state. This mode allows a sub-surface to be updated on its own.

	If cached state exists when wl_surface.commit is called in
	desynchronized mode, the pending state is added to the cached
	state, and applied as a whole. This invalidates the cache.

	Note: even if a sub-surface is set to desynchronized, a parent
	sub-surface may override it to behave as synchronized. For details,
	see wl_subsurface.

	If a surface's parent surface behaves as desynchronized, then
	the cached state is applied on set_desync.
       */
	set_desync : proc "contextless" (self : ^Wl_Subsurface),
}

Populate_Wl_Subsurface_Methods := Wl_Subsurface_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Wl_Subsurface, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Wl_Subsurface) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Wl_Subsurface) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
	The sub-surface interface is removed from the wl_surface object
	that was turned into a sub-surface with a
	wl_subcompositor.get_subsurface request. The wl_surface's association
	to the parent is deleted. The wl_surface is unmapped immediately.
       */
	destroy = #force_inline proc "contextless" (self : ^Wl_Subsurface) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), MARSHAL_FLAG_DESTROY)
	},

/* 
	This schedules a sub-surface position change.
	The sub-surface will be moved so that its origin (top left
	corner pixel) will be at the location x, y of the parent surface
	coordinate system. The coordinates are not restricted to the parent
	surface area. Negative values are allowed.

	The scheduled coordinates will take effect whenever the state of the
	parent surface is applied.

	If more than one set_position request is invoked by the client before
	the commit of the parent surface, the position of a new request always
	replaces the scheduled position from any previous request.

	The initial position is 0, 0.
       */
	set_position = #force_inline proc "contextless" (self : ^Wl_Subsurface, x : i32, y : i32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, x, y)
	},

/* 
	This sub-surface is taken from the stack, and put back just
	above the reference surface, changing the z-order of the sub-surfaces.
	The reference surface must be one of the sibling surfaces, or the
	parent surface. Using any other surface, including this sub-surface,
	will cause a protocol error.

	The z-order is double-buffered. Requests are handled in order and
	applied immediately to a pending state. The final pending state is
	copied to the active state the next time the state of the parent
	surface is applied.

	A new sub-surface is initially added as the top-most in the stack
	of its siblings and parent.
       */
	place_above = #force_inline proc "contextless" (self : ^Wl_Subsurface, sibling : ^wl_surface) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 2, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, sibling)
	},

/* 
	The sub-surface is placed just below the reference surface.
	See wl_subsurface.place_above.
       */
	place_below = #force_inline proc "contextless" (self : ^Wl_Subsurface, sibling : ^wl_surface) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 3, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, sibling)
	},

/* 
	Change the commit behaviour of the sub-surface to synchronized
	mode, also described as the parent dependent mode.

	In synchronized mode, wl_surface.commit on a sub-surface will
	accumulate the committed state in a cache, but the state will
	not be applied and hence will not change the compositor output.
	The cached state is applied to the sub-surface immediately after
	the parent surface's state is applied. This ensures atomic
	updates of the parent and all its synchronized sub-surfaces.
	Applying the cached state will invalidate the cache, so further
	parent surface commits do not (re-)apply old state.

	See wl_subsurface for the recursive effect of this mode.
       */
	set_sync = #force_inline proc "contextless" (self : ^Wl_Subsurface) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 4, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0)
	},

/* 
	Change the commit behaviour of the sub-surface to desynchronized
	mode, also described as independent or freely running mode.

	In desynchronized mode, wl_surface.commit on a sub-surface will
	apply the pending state directly, without caching, as happens
	normally with a wl_surface. Calling wl_surface.commit on the
	parent surface has no effect on the sub-surface's wl_surface
	state. This mode allows a sub-surface to be updated on its own.

	If cached state exists when wl_surface.commit is called in
	desynchronized mode, the pending state is added to the cached
	state, and applied as a whole. This invalidates the cache.

	Note: even if a sub-surface is set to desynchronized, a parent
	sub-surface may override it to behave as synchronized. For details,
	see wl_subsurface.

	If a surface's parent surface behaves as desynchronized, then
	the cached state is applied on set_desync.
       */
	set_desync = #force_inline proc "contextless" (self : ^Wl_Subsurface) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 5, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0)
	},
}

Wl_Fixes :: struct {
	interface : ^Interface "wl_fixes_interface",
	type : ^wl_fixes,

	using _methods : ^Wl_Fixes_Methods,
}

Wl_Fixes_Methods :: struct {
	using _ : GetSetters(Wl_Fixes),
	destroy : proc "contextless" (self : ^Wl_Fixes),

/* 
	This request destroys a wl_registry object.

	The client should no longer use the wl_registry after making this
	request.

	The compositor will emit a wl_display.delete_id event with the object ID
	of the registry and will no longer emit any events on the registry. The
	client should re-use the object ID once it receives the
	wl_display.delete_id event.
       */
	destroy_registry : proc "contextless" (self : ^Wl_Fixes, registry : ^wl_registry),
}

Populate_Wl_Fixes_Methods := Wl_Fixes_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Wl_Fixes, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Wl_Fixes) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Wl_Fixes) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},
	destroy = #force_inline proc "contextless" (self : ^Wl_Fixes) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), MARSHAL_FLAG_DESTROY)
	},

/* 
	This request destroys a wl_registry object.

	The client should no longer use the wl_registry after making this
	request.

	The compositor will emit a wl_display.delete_id event with the object ID
	of the registry and will no longer emit any events on the registry. The
	client should re-use the object ID once it receives the
	wl_display.delete_id event.
       */
	destroy_registry = #force_inline proc "contextless" (self : ^Wl_Fixes, registry : ^wl_registry) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, nil, 
			Client.proxy.get_version(cast(^Proxy)self.interface), 0, registry)
	},
}
