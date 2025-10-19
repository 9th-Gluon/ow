#+build linux
package wayland_odin

cursor_shape_v1_protocol :: struct {
	cursor_shape_manager_v1 : Wp_Cursor_Shape_Manager_V1,
	cursor_shape_device_v1 : Wp_Cursor_Shape_Device_V1,

	/* [private] types */
	_types : [6]^Interface,
}

init_cursor_shape_v1 :: proc ( cursor_shape_v1 : ^cursor_shape_v1_protocol ) {
	Client.cursor_shape_v1 = cursor_shape_v1

	cursor_shape_v1._types[0] = nil
	cursor_shape_v1._types[1] = nil
	cursor_shape_v1._types[2] = &Client.cursor_shape_v1.cursor_shape_device_v1.interface
	cursor_shape_v1._types[3] = &Client.wayland.pointer.interface^
	cursor_shape_v1._types[4] = &Client.cursor_shape_v1.cursor_shape_device_v1.interface
	cursor_shape_v1._types[5] = &Client.tablet_v2.tablet_tool_v2.interface

	cursor_shape_v1.cursor_shape_manager_v1.request_messages[0] = { "destroy", "", &cursor_shape_v1._types[0] }
	cursor_shape_v1.cursor_shape_manager_v1.request_messages[1] = { "get_pointer", "no", &cursor_shape_v1._types[2] }
	cursor_shape_v1.cursor_shape_manager_v1.request_messages[2] = { "get_tablet_tool_v2", "no", &cursor_shape_v1._types[4] }


	cursor_shape_v1.cursor_shape_manager_v1.interface = {
		"wp_cursor_shape_manager_v1", 2,
		3, &cursor_shape_v1.cursor_shape_manager_v1.request_messages[0],
		0, nil
	}

	cursor_shape_v1.cursor_shape_device_v1.request_messages[0] = { "destroy", "", &cursor_shape_v1._types[0] }
	cursor_shape_v1.cursor_shape_device_v1.request_messages[1] = { "set_shape", "uu", &cursor_shape_v1._types[0] }


	cursor_shape_v1.cursor_shape_device_v1.interface = {
		"wp_cursor_shape_device_v1", 2,
		2, &cursor_shape_v1.cursor_shape_device_v1.request_messages[0],
		0, nil
	}
	cursor_shape_v1.cursor_shape_manager_v1._methods = &Populate_Wp_Cursor_Shape_Manager_V1_Methods
	cursor_shape_v1.cursor_shape_device_v1._methods = &Populate_Wp_Cursor_Shape_Device_V1_Methods
}

Wp_Cursor_Shape_Manager_V1 :: struct {
	interface : Interface,
	type : ^wp_cursor_shape_manager_v1,

	/* Private */
	request_messages : [3]Message,
	using _methods : ^Wp_Cursor_Shape_Manager_V1_Methods,
}

Wp_Cursor_Shape_Manager_V1_Methods :: struct {
	using _ : GetSetters(Wp_Cursor_Shape_Manager_V1),

/* 
        Destroy the cursor shape manager.
       */
	destroy : proc "contextless" (self : ^Wp_Cursor_Shape_Manager_V1),

/* 
        Obtain a wp_cursor_shape_device_v1 for a wl_pointer object.

        When the pointer capability is removed from the wl_seat, the
        wp_cursor_shape_device_v1 object becomes inert.
       */
	get_pointer : proc "contextless" (self : ^Wp_Cursor_Shape_Manager_V1, pointer : ^wl_pointer) -> ^wp_cursor_shape_device_v1,

/* 
        Obtain a wp_cursor_shape_device_v1 for a zwp_tablet_tool_v2 object.

        When the zwp_tablet_tool_v2 is removed, the wp_cursor_shape_device_v1
        object becomes inert.
       */
	get_tablet_tool_v2 : proc "contextless" (self : ^Wp_Cursor_Shape_Manager_V1, tablet_tool : ^zwp_tablet_tool_v2) -> ^wp_cursor_shape_device_v1,
}

Populate_Wp_Cursor_Shape_Manager_V1_Methods := Wp_Cursor_Shape_Manager_V1_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Wp_Cursor_Shape_Manager_V1, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Wp_Cursor_Shape_Manager_V1) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Wp_Cursor_Shape_Manager_V1) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
        Destroy the cursor shape manager.
       */
	destroy = #force_inline proc "contextless" (self : ^Wp_Cursor_Shape_Manager_V1) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), MARSHAL_FLAG_DESTROY)
	},

/* 
        Obtain a wp_cursor_shape_device_v1 for a wl_pointer object.

        When the pointer capability is removed from the wl_seat, the
        wp_cursor_shape_device_v1 object becomes inert.
       */
	get_pointer = #force_inline proc "contextless" (self : ^Wp_Cursor_Shape_Manager_V1, pointer : ^wl_pointer) -> ^wp_cursor_shape_device_v1 {
		Client.cursor_shape_v1.cursor_shape_device_v1.type = cast(^wp_cursor_shape_device_v1) 	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, &Client.cursor_shape_v1.cursor_shape_device_v1.interface, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, nil, pointer)
		return Client.cursor_shape_v1.cursor_shape_device_v1.type
	},

/* 
        Obtain a wp_cursor_shape_device_v1 for a zwp_tablet_tool_v2 object.

        When the zwp_tablet_tool_v2 is removed, the wp_cursor_shape_device_v1
        object becomes inert.
       */
	get_tablet_tool_v2 = #force_inline proc "contextless" (self : ^Wp_Cursor_Shape_Manager_V1, tablet_tool : ^zwp_tablet_tool_v2) -> ^wp_cursor_shape_device_v1 {
		Client.cursor_shape_v1.cursor_shape_device_v1.type = cast(^wp_cursor_shape_device_v1) 	Client.proxy.marshal_flags(cast(^Proxy)self.type, 2, &Client.cursor_shape_v1.cursor_shape_device_v1.interface, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, nil, tablet_tool)
		return Client.cursor_shape_v1.cursor_shape_device_v1.type
	},
}

Wp_Cursor_Shape_Device_V1 :: struct {
	interface : Interface,
	type : ^wp_cursor_shape_device_v1,

	/* Private */
	request_messages : [2]Message,
	using _methods : ^Wp_Cursor_Shape_Device_V1_Methods,
}

Wp_Cursor_Shape_Device_V1_Methods :: struct {
	using _ : GetSetters(Wp_Cursor_Shape_Device_V1),

/* 
        Destroy the cursor shape device.

        The device cursor shape remains unchanged.
       */
	destroy : proc "contextless" (self : ^Wp_Cursor_Shape_Device_V1),

/* 
        Sets the device cursor to the specified shape. The compositor will
        change the cursor image based on the specified shape.

        The cursor actually changes only if the input device focus is one of
        the requesting client's surfaces. If any, the previous cursor image
        (surface or shape) is replaced.

        The "shape" argument must be a valid enum entry, otherwise the
        invalid_shape protocol error is raised.

        This is similar to the wl_pointer.set_cursor and
        zwp_tablet_tool_v2.set_cursor requests, but this request accepts a
        shape instead of contents in the form of a surface. Clients can mix
        set_cursor and set_shape requests.

        The serial parameter must match the latest wl_pointer.enter or
        zwp_tablet_tool_v2.proximity_in serial number sent to the client.
        Otherwise the request will be ignored.
       */
	set_shape : proc "contextless" (self : ^Wp_Cursor_Shape_Device_V1, serial : u32, shape : u32),
}

Populate_Wp_Cursor_Shape_Device_V1_Methods := Wp_Cursor_Shape_Device_V1_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Wp_Cursor_Shape_Device_V1, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Wp_Cursor_Shape_Device_V1) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Wp_Cursor_Shape_Device_V1) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
        Destroy the cursor shape device.

        The device cursor shape remains unchanged.
       */
	destroy = #force_inline proc "contextless" (self : ^Wp_Cursor_Shape_Device_V1) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), MARSHAL_FLAG_DESTROY)
	},

/* 
        Sets the device cursor to the specified shape. The compositor will
        change the cursor image based on the specified shape.

        The cursor actually changes only if the input device focus is one of
        the requesting client's surfaces. If any, the previous cursor image
        (surface or shape) is replaced.

        The "shape" argument must be a valid enum entry, otherwise the
        invalid_shape protocol error is raised.

        This is similar to the wl_pointer.set_cursor and
        zwp_tablet_tool_v2.set_cursor requests, but this request accepts a
        shape instead of contents in the form of a surface. Clients can mix
        set_cursor and set_shape requests.

        The serial parameter must match the latest wl_pointer.enter or
        zwp_tablet_tool_v2.proximity_in serial number sent to the client.
        Otherwise the request will be ignored.
       */
	set_shape = #force_inline proc "contextless" (self : ^Wp_Cursor_Shape_Device_V1, serial : u32, shape : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, serial, shape)
	},
}
