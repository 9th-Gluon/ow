#+build linux
package wayland_odin

// Found 2 interfaces
/* interface to manage toplevel icons */
xdg_toplevel_icon_manager_v1 :: struct {}

/* a toplevel window icon */
xdg_toplevel_icon_v1 :: struct {}

xdg_toplevel_icon_manager_v1_set_user_data :: proc "contextless" ( xdg_toplevel_icon_manager_v1 : ^xdg_toplevel_icon_manager_v1, user_data : rawptr ) {
	Client.proxy.set_user_data(cast(^Proxy)xdg_toplevel_icon_manager_v1, user_data)
}
xdg_toplevel_icon_manager_v1_get_user_data :: proc "contextless" ( xdg_toplevel_icon_manager_v1 : ^xdg_toplevel_icon_manager_v1 ) -> rawptr {
	return Client.proxy.get_user_data( cast(^Proxy)xdg_toplevel_icon_manager_v1 )
}
xdg_toplevel_icon_manager_v1_get_version :: proc "contextless" (xdg_toplevel_icon_manager_v1 : ^xdg_toplevel_icon_manager_v1) -> u32 {
	return Client.proxy.get_version( cast(^Proxy)xdg_toplevel_icon_manager_v1 )
}

/* 
        Destroy the toplevel icon manager.
        This does not destroy objects created with the manager.
       */
xdg_toplevel_icon_manager_v1_destroy :: proc "contextless" (xdg_toplevel_icon_manager_v1 : ^xdg_toplevel_icon_manager_v1) {
	Client.proxy.marshal_flags(cast(^Proxy)xdg_toplevel_icon_manager_v1, 0, nil, Client.proxy.get_version(cast(^Proxy)xdg_toplevel_icon_manager_v1), MARSHAL_FLAG_DESTROY)

}

/* 
        Creates a new icon object. This icon can then be attached to a
        xdg_toplevel via the 'set_icon' request.
       */
xdg_toplevel_icon_manager_v1_create_icon :: proc "contextless" (xdg_toplevel_icon_manager_v1 : ^xdg_toplevel_icon_manager_v1) -> ^xdg_toplevel_icon_v1 {
	return cast(^xdg_toplevel_icon_v1) 	Client.proxy.marshal_flags(cast(^Proxy)xdg_toplevel_icon_manager_v1, 1, &Client.xdg_toplevel_icon_v1.toplevel_icon_v1.interface, Client.proxy.get_version(cast(^Proxy)xdg_toplevel_icon_manager_v1), 0, nil)

}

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
xdg_toplevel_icon_manager_v1_set_icon :: proc "contextless" (xdg_toplevel_icon_manager_v1 : ^xdg_toplevel_icon_manager_v1, toplevel : ^xdg_toplevel, icon : ^xdg_toplevel_icon_v1) {
	Client.proxy.marshal_flags(cast(^Proxy)xdg_toplevel_icon_manager_v1, 2, nil, Client.proxy.get_version(cast(^Proxy)xdg_toplevel_icon_manager_v1), 0, toplevel, icon)

}

xdg_toplevel_icon_manager_v1_listener :: struct {
	/*    [describes a supported & preferred icon size]
        This event indicates an icon size the compositor prefers to be
        available if the client has scalable icons and can render to any size.

        When the 'xdg_toplevel_icon_manager_v1' object is created, the
        compositor may send one or more 'icon_size' events to describe the list
        of preferred icon sizes. If the compositor has no size preference, it
        may not send any 'icon_size' event, and it is up to the client to
        decide a suitable icon size.

        A sequence of 'icon_size' events must be finished with a 'done' event.
        If the compositor has no size preferences, it must still send the
        'done' event, without any preceding 'icon_size' events.
       */
	icon_size : proc "c" (data : rawptr, xdg_toplevel_icon_manager_v1 : ^xdg_toplevel_icon_manager_v1, size : i32),

	/*    [all information has been sent]
        This event is sent after all 'icon_size' events have been sent.
       */
	done : proc "c" (data : rawptr, xdg_toplevel_icon_manager_v1 : ^xdg_toplevel_icon_manager_v1),

}
xdg_toplevel_icon_manager_v1_add_listener :: proc "contextless" (xdg_toplevel_icon_manager_v1: ^xdg_toplevel_icon_manager_v1,
		listener : ^xdg_toplevel_icon_manager_v1_listener, data : rawptr) -> i32 {
	return Client.proxy.add_listener(cast(^Proxy)xdg_toplevel_icon_manager_v1,
		cast(^[^]Implementation)listener, data)
}
xdg_toplevel_icon_v1_set_user_data :: proc "contextless" ( xdg_toplevel_icon_v1 : ^xdg_toplevel_icon_v1, user_data : rawptr ) {
	Client.proxy.set_user_data(cast(^Proxy)xdg_toplevel_icon_v1, user_data)
}
xdg_toplevel_icon_v1_get_user_data :: proc "contextless" ( xdg_toplevel_icon_v1 : ^xdg_toplevel_icon_v1 ) -> rawptr {
	return Client.proxy.get_user_data( cast(^Proxy)xdg_toplevel_icon_v1 )
}
xdg_toplevel_icon_v1_get_version :: proc "contextless" (xdg_toplevel_icon_v1 : ^xdg_toplevel_icon_v1) -> u32 {
	return Client.proxy.get_version( cast(^Proxy)xdg_toplevel_icon_v1 )
}

/* 
        Destroys the 'xdg_toplevel_icon_v1' object.
        The icon must still remain set on every toplevel it was assigned to,
        until the toplevel icon is reset explicitly.
       */
xdg_toplevel_icon_v1_destroy :: proc "contextless" (xdg_toplevel_icon_v1 : ^xdg_toplevel_icon_v1) {
	Client.proxy.marshal_flags(cast(^Proxy)xdg_toplevel_icon_v1, 0, nil, Client.proxy.get_version(cast(^Proxy)xdg_toplevel_icon_v1), MARSHAL_FLAG_DESTROY)

}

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
xdg_toplevel_icon_v1_set_name :: proc "contextless" (xdg_toplevel_icon_v1 : ^xdg_toplevel_icon_v1, icon_name : cstring) {
	Client.proxy.marshal_flags(cast(^Proxy)xdg_toplevel_icon_v1, 1, nil, Client.proxy.get_version(cast(^Proxy)xdg_toplevel_icon_v1), 0, icon_name)

}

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
xdg_toplevel_icon_v1_add_buffer :: proc "contextless" (xdg_toplevel_icon_v1 : ^xdg_toplevel_icon_v1, buffer : ^wl_buffer, scale : i32) {
	Client.proxy.marshal_flags(cast(^Proxy)xdg_toplevel_icon_v1, 2, nil, Client.proxy.get_version(cast(^Proxy)xdg_toplevel_icon_v1), 0, buffer, scale)

}
XDG_TOPLEVEL_ICON_V1_TOPLEVEL_ICON_V1_ERROR :: enum i32 {
	/* the provided buffer does not satisfy requirements */
	INVALID_BUFFER	= 1,
	/* the icon has already been assigned to a toplevel and must not be changed */
	IMMUTABLE	= 2,
	/* the provided buffer has been destroyed before the toplevel icon */
	NO_BUFFER	= 3,
}
