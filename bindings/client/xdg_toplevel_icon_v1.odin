#+build linux
package wayland_odin

xdg_toplevel_icon_v1_protocol :: struct {
	toplevel_icon_manager_v1 : Xdg_Toplevel_Icon_Manager_V1,
	toplevel_icon_v1 : Xdg_Toplevel_Icon_V1,

	/* [private] types */
	_types : [7]^Interface,
}

init_xdg_toplevel_icon_v1 :: proc ( xdg_toplevel_icon_v1 : ^xdg_toplevel_icon_v1_protocol ) {
	Client.xdg_toplevel_icon_v1 = xdg_toplevel_icon_v1

	xdg_toplevel_icon_v1._types[0] = nil
	xdg_toplevel_icon_v1._types[1] = nil
	xdg_toplevel_icon_v1._types[2] = &Client.xdg_toplevel_icon_v1.toplevel_icon_v1.interface
	xdg_toplevel_icon_v1._types[3] = &Client.xdg_shell.toplevel.interface
	xdg_toplevel_icon_v1._types[4] = &Client.xdg_toplevel_icon_v1.toplevel_icon_v1.interface
	xdg_toplevel_icon_v1._types[5] = &Client.wayland.buffer.interface^
	xdg_toplevel_icon_v1._types[6] = nil

	xdg_toplevel_icon_v1.toplevel_icon_manager_v1.request_messages[0] = { "destroy", "", &xdg_toplevel_icon_v1._types[0] }
	xdg_toplevel_icon_v1.toplevel_icon_manager_v1.request_messages[1] = { "create_icon", "n", &xdg_toplevel_icon_v1._types[2] }
	xdg_toplevel_icon_v1.toplevel_icon_manager_v1.request_messages[2] = { "set_icon", "o?o", &xdg_toplevel_icon_v1._types[3] }

	xdg_toplevel_icon_v1.toplevel_icon_manager_v1.event_messages[0] = { "icon_size", "i", &xdg_toplevel_icon_v1._types[0] }
	xdg_toplevel_icon_v1.toplevel_icon_manager_v1.event_messages[1] = { "done", "", &xdg_toplevel_icon_v1._types[0] }

	xdg_toplevel_icon_v1.toplevel_icon_manager_v1.interface = {
		"xdg_toplevel_icon_manager_v1", 1,
		3, &xdg_toplevel_icon_v1.toplevel_icon_manager_v1.request_messages[0],
		2, &xdg_toplevel_icon_v1.toplevel_icon_manager_v1.event_messages[0],
	}

	xdg_toplevel_icon_v1.toplevel_icon_v1.request_messages[0] = { "destroy", "", &xdg_toplevel_icon_v1._types[0] }
	xdg_toplevel_icon_v1.toplevel_icon_v1.request_messages[1] = { "set_name", "s", &xdg_toplevel_icon_v1._types[0] }
	xdg_toplevel_icon_v1.toplevel_icon_v1.request_messages[2] = { "add_buffer", "oi", &xdg_toplevel_icon_v1._types[5] }


	xdg_toplevel_icon_v1.toplevel_icon_v1.interface = {
		"xdg_toplevel_icon_v1", 1,
		3, &xdg_toplevel_icon_v1.toplevel_icon_v1.request_messages[0],
		0, nil
	}
	xdg_toplevel_icon_v1.toplevel_icon_manager_v1._methods = &Populate_Xdg_Toplevel_Icon_Manager_V1_Methods
	xdg_toplevel_icon_v1.toplevel_icon_v1._methods = &Populate_Xdg_Toplevel_Icon_V1_Methods
}

Xdg_Toplevel_Icon_Manager_V1 :: struct {
	interface : Interface,
	type : ^xdg_toplevel_icon_manager_v1,

	/* Private */
	request_messages : [3]Message,
	event_messages : [2]Message,
	using _methods : ^Xdg_Toplevel_Icon_Manager_V1_Methods,
}

Xdg_Toplevel_Icon_Manager_V1_Methods :: struct {
	using _ : GetSetters(Xdg_Toplevel_Icon_Manager_V1),

/* 
        Destroy the toplevel icon manager.
        This does not destroy objects created with the manager.
       */
	destroy : proc "contextless" (self : ^Xdg_Toplevel_Icon_Manager_V1),

/* 
        Creates a new icon object. This icon can then be attached to a
        xdg_toplevel via the 'set_icon' request.
       */
	create_icon : proc "contextless" (self : ^Xdg_Toplevel_Icon_Manager_V1) -> ^xdg_toplevel_icon_v1,

/* 
        This request assigns the icon 'icon' to 'toplevel', or clears the
        toplevel icon if 'icon' was null.
        This state is double-buffered and is applied on the next
        wl_surface.commit of the toplevel.

        After making this call, the xdg_toplevel_icon_v1 provided as 'icon'
        can be destroyed by the client without 'toplevel' losing its icon.
        The xdg_toplevel_icon_v1 is immutable from this point, and any
        future attempts to change it must raise the
        'xdg_toplevel_icon_v1.immutable' protocol error.

        The compositor must set the toplevel icon from either the pixel data
        the icon provides, or by loading a stock icon using the icon name.
        See the description of 'xdg_toplevel_icon_v1' for details.

        If 'icon' is set to null, the icon of the respective toplevel is reset
        to its default icon (usually the icon of the application, derived from
        its desktop-entry file, or a placeholder icon).
        If this request is passed an icon with no pixel buffers or icon name
        assigned, the icon must be reset just like if 'icon' was null.
       */
	set_icon : proc "contextless" (self : ^Xdg_Toplevel_Icon_Manager_V1, toplevel : ^xdg_toplevel, icon : ^xdg_toplevel_icon_v1),

	add_listener : proc "contextless" ( self : ^Xdg_Toplevel_Icon_Manager_V1, listener : ^xdg_toplevel_icon_manager_v1_listener, data : rawptr ) -> i32,
}

Populate_Xdg_Toplevel_Icon_Manager_V1_Methods := Xdg_Toplevel_Icon_Manager_V1_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Xdg_Toplevel_Icon_Manager_V1, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Xdg_Toplevel_Icon_Manager_V1) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Xdg_Toplevel_Icon_Manager_V1) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
        Destroy the toplevel icon manager.
        This does not destroy objects created with the manager.
       */
	destroy = #force_inline proc "contextless" (self : ^Xdg_Toplevel_Icon_Manager_V1) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), MARSHAL_FLAG_DESTROY)
	},

/* 
        Creates a new icon object. This icon can then be attached to a
        xdg_toplevel via the 'set_icon' request.
       */
	create_icon = #force_inline proc "contextless" (self : ^Xdg_Toplevel_Icon_Manager_V1) -> ^xdg_toplevel_icon_v1 {
		Client.xdg_toplevel_icon_v1.toplevel_icon_v1.type = cast(^xdg_toplevel_icon_v1) 	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, &Client.xdg_toplevel_icon_v1.toplevel_icon_v1.interface, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, nil)
		return Client.xdg_toplevel_icon_v1.toplevel_icon_v1.type
	},

/* 
        This request assigns the icon 'icon' to 'toplevel', or clears the
        toplevel icon if 'icon' was null.
        This state is double-buffered and is applied on the next
        wl_surface.commit of the toplevel.

        After making this call, the xdg_toplevel_icon_v1 provided as 'icon'
        can be destroyed by the client without 'toplevel' losing its icon.
        The xdg_toplevel_icon_v1 is immutable from this point, and any
        future attempts to change it must raise the
        'xdg_toplevel_icon_v1.immutable' protocol error.

        The compositor must set the toplevel icon from either the pixel data
        the icon provides, or by loading a stock icon using the icon name.
        See the description of 'xdg_toplevel_icon_v1' for details.

        If 'icon' is set to null, the icon of the respective toplevel is reset
        to its default icon (usually the icon of the application, derived from
        its desktop-entry file, or a placeholder icon).
        If this request is passed an icon with no pixel buffers or icon name
        assigned, the icon must be reset just like if 'icon' was null.
       */
	set_icon = #force_inline proc "contextless" (self : ^Xdg_Toplevel_Icon_Manager_V1, toplevel : ^xdg_toplevel, icon : ^xdg_toplevel_icon_v1) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 2, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, toplevel, icon)
	},

	add_listener = #force_inline proc "contextless" ( self : ^Xdg_Toplevel_Icon_Manager_V1, 
			listener : ^xdg_toplevel_icon_manager_v1_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}

Xdg_Toplevel_Icon_V1 :: struct {
	interface : Interface,
	type : ^xdg_toplevel_icon_v1,

	/* Private */
	request_messages : [3]Message,
	using _methods : ^Xdg_Toplevel_Icon_V1_Methods,
}

Xdg_Toplevel_Icon_V1_Methods :: struct {
	using _ : GetSetters(Xdg_Toplevel_Icon_V1),

/* 
        Destroys the 'xdg_toplevel_icon_v1' object.
        The icon must still remain set on every toplevel it was assigned to,
        until the toplevel icon is reset explicitly.
       */
	destroy : proc "contextless" (self : ^Xdg_Toplevel_Icon_V1),

/* 
        This request assigns an icon name to this icon.
        Any previously set name is overridden.

        The compositor must resolve 'icon_name' according to the lookup rules
        described in the XDG icon theme specification[1] using the
        environment's current icon theme.

        If the compositor does not support icon names or cannot resolve
        'icon_name' according to the XDG icon theme specification it must
        fall back to using pixel buffer data instead.

        If this request is made after the icon has been assigned to a toplevel
        via 'set_icon', a 'immutable' error must be raised.

        [1]: https://specifications.freedesktop.org/icon-theme-spec/icon-theme-spec-latest.html
       */
	set_name : proc "contextless" (self : ^Xdg_Toplevel_Icon_V1, icon_name : cstring),

/* 
        This request adds pixel data supplied as wl_buffer to the icon.

        The client should add pixel data for all icon sizes and scales that
        it can provide, or which are explicitly requested by the compositor
        via 'icon_size' events on xdg_toplevel_icon_manager_v1.

        The wl_buffer supplying pixel data as 'buffer' must be backed by wl_shm
        and must be a square (width and height being equal).
        If any of these buffer requirements are not fulfilled, a 'invalid_buffer'
        error must be raised.

        If this icon instance already has a buffer of the same size and scale
        from a previous 'add_buffer' request, data from the last request
        overrides the preexisting pixel data.

        The wl_buffer must be kept alive for as long as the xdg_toplevel_icon
        it is associated with is not destroyed, otherwise a 'no_buffer' error
        is raised. The buffer contents must not be modified after it was
        assigned to the icon. As a result, the region of the wl_shm_pool's
        backing storage used for the wl_buffer must not be modified after this
        request is sent. The wl_buffer.release event is unused.

        If this request is made after the icon has been assigned to a toplevel
        via 'set_icon', a 'immutable' error must be raised.
       */
	add_buffer : proc "contextless" (self : ^Xdg_Toplevel_Icon_V1, buffer : ^wl_buffer, scale : i32),
}

Populate_Xdg_Toplevel_Icon_V1_Methods := Xdg_Toplevel_Icon_V1_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Xdg_Toplevel_Icon_V1, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Xdg_Toplevel_Icon_V1) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Xdg_Toplevel_Icon_V1) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
        Destroys the 'xdg_toplevel_icon_v1' object.
        The icon must still remain set on every toplevel it was assigned to,
        until the toplevel icon is reset explicitly.
       */
	destroy = #force_inline proc "contextless" (self : ^Xdg_Toplevel_Icon_V1) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), MARSHAL_FLAG_DESTROY)
	},

/* 
        This request assigns an icon name to this icon.
        Any previously set name is overridden.

        The compositor must resolve 'icon_name' according to the lookup rules
        described in the XDG icon theme specification[1] using the
        environment's current icon theme.

        If the compositor does not support icon names or cannot resolve
        'icon_name' according to the XDG icon theme specification it must
        fall back to using pixel buffer data instead.

        If this request is made after the icon has been assigned to a toplevel
        via 'set_icon', a 'immutable' error must be raised.

        [1]: https://specifications.freedesktop.org/icon-theme-spec/icon-theme-spec-latest.html
       */
	set_name = #force_inline proc "contextless" (self : ^Xdg_Toplevel_Icon_V1, icon_name : cstring) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, icon_name)
	},

/* 
        This request adds pixel data supplied as wl_buffer to the icon.

        The client should add pixel data for all icon sizes and scales that
        it can provide, or which are explicitly requested by the compositor
        via 'icon_size' events on xdg_toplevel_icon_manager_v1.

        The wl_buffer supplying pixel data as 'buffer' must be backed by wl_shm
        and must be a square (width and height being equal).
        If any of these buffer requirements are not fulfilled, a 'invalid_buffer'
        error must be raised.

        If this icon instance already has a buffer of the same size and scale
        from a previous 'add_buffer' request, data from the last request
        overrides the preexisting pixel data.

        The wl_buffer must be kept alive for as long as the xdg_toplevel_icon
        it is associated with is not destroyed, otherwise a 'no_buffer' error
        is raised. The buffer contents must not be modified after it was
        assigned to the icon. As a result, the region of the wl_shm_pool's
        backing storage used for the wl_buffer must not be modified after this
        request is sent. The wl_buffer.release event is unused.

        If this request is made after the icon has been assigned to a toplevel
        via 'set_icon', a 'immutable' error must be raised.
       */
	add_buffer = #force_inline proc "contextless" (self : ^Xdg_Toplevel_Icon_V1, buffer : ^wl_buffer, scale : i32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 2, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, buffer, scale)
	},
}
