#+build linux
package wayland_odin

viewporter_protocol :: struct {
	viewporter : Wp_Viewporter,
	viewport : Wp_Viewport,

	/* [private] types */
	_types : [6]^Interface,
}

init_viewporter :: proc ( viewporter : ^viewporter_protocol ) {
	Client.viewporter = viewporter

	viewporter._types[0] = nil
	viewporter._types[1] = nil
	viewporter._types[2] = nil
	viewporter._types[3] = nil
	viewporter._types[4] = &Client.viewporter.viewport.interface
	viewporter._types[5] = &Client.wayland.surface.interface^

	viewporter.viewporter.request_messages[0] = { "destroy", "", &viewporter._types[0] }
	viewporter.viewporter.request_messages[1] = { "get_viewport", "no", &viewporter._types[4] }


	viewporter.viewporter.interface = {
		"wp_viewporter", 1,
		2, &viewporter.viewporter.request_messages[0],
		0, nil
	}

	viewporter.viewport.request_messages[0] = { "destroy", "", &viewporter._types[0] }
	viewporter.viewport.request_messages[1] = { "set_source", "ffff", &viewporter._types[0] }
	viewporter.viewport.request_messages[2] = { "set_destination", "ii", &viewporter._types[0] }


	viewporter.viewport.interface = {
		"wp_viewport", 1,
		3, &viewporter.viewport.request_messages[0],
		0, nil
	}
	viewporter.viewporter._methods = &Populate_Wp_Viewporter_Methods
	viewporter.viewport._methods = &Populate_Wp_Viewport_Methods
}

Wp_Viewporter :: struct {
	interface : Interface,
	type : ^wp_viewporter,

	/* Private */
	request_messages : [2]Message,
	using _methods : ^Wp_Viewporter_Methods,
}

Wp_Viewporter_Methods :: struct {
	using _ : GetSetters(Wp_Viewporter),

/* 
	Informs the server that the client will not be using this
	protocol object anymore. This does not affect any other objects,
	wp_viewport objects included.
       */
	destroy : proc "contextless" (self : ^Wp_Viewporter),

/* 
	Instantiate an interface extension for the given wl_surface to
	crop and scale its content. If the given wl_surface already has
	a wp_viewport object associated, the viewport_exists
	protocol error is raised.
       */
	get_viewport : proc "contextless" (self : ^Wp_Viewporter, surface : ^wl_surface) -> ^wp_viewport,
}

Populate_Wp_Viewporter_Methods := Wp_Viewporter_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Wp_Viewporter, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Wp_Viewporter) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Wp_Viewporter) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
	Informs the server that the client will not be using this
	protocol object anymore. This does not affect any other objects,
	wp_viewport objects included.
       */
	destroy = #force_inline proc "contextless" (self : ^Wp_Viewporter) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), MARSHAL_FLAG_DESTROY)
	},

/* 
	Instantiate an interface extension for the given wl_surface to
	crop and scale its content. If the given wl_surface already has
	a wp_viewport object associated, the viewport_exists
	protocol error is raised.
       */
	get_viewport = #force_inline proc "contextless" (self : ^Wp_Viewporter, surface : ^wl_surface) -> ^wp_viewport {
		Client.viewporter.viewport.type = cast(^wp_viewport) 	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, &Client.viewporter.viewport.interface, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, nil, surface)
		return Client.viewporter.viewport.type
	},
}

Wp_Viewport :: struct {
	interface : Interface,
	type : ^wp_viewport,

	/* Private */
	request_messages : [3]Message,
	using _methods : ^Wp_Viewport_Methods,
}

Wp_Viewport_Methods :: struct {
	using _ : GetSetters(Wp_Viewport),

/* 
	The associated wl_surface's crop and scale state is removed.
	The change is applied on the next wl_surface.commit.
       */
	destroy : proc "contextless" (self : ^Wp_Viewport),

/* 
	Set the source rectangle of the associated wl_surface. See
	wp_viewport for the description, and relation to the wl_buffer
	size.

	If all of x, y, width and height are -1.0, the source rectangle is
	unset instead. Any other set of values where width or height are zero
	or negative, or x or y are negative, raise the bad_value protocol
	error.

	The crop and scale state is double-buffered, see wl_surface.commit.
       */
	set_source : proc "contextless" (self : ^Wp_Viewport, x : FIXED_T, y : FIXED_T, width : FIXED_T, height : FIXED_T),

/* 
	Set the destination size of the associated wl_surface. See
	wp_viewport for the description, and relation to the wl_buffer
	size.

	If width is -1 and height is -1, the destination size is unset
	instead. Any other pair of values for width and height that
	contains zero or negative values raises the bad_value protocol
	error.

	The crop and scale state is double-buffered, see wl_surface.commit.
       */
	set_destination : proc "contextless" (self : ^Wp_Viewport, width : i32, height : i32),
}

Populate_Wp_Viewport_Methods := Wp_Viewport_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Wp_Viewport, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Wp_Viewport) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Wp_Viewport) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
	The associated wl_surface's crop and scale state is removed.
	The change is applied on the next wl_surface.commit.
       */
	destroy = #force_inline proc "contextless" (self : ^Wp_Viewport) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), MARSHAL_FLAG_DESTROY)
	},

/* 
	Set the source rectangle of the associated wl_surface. See
	wp_viewport for the description, and relation to the wl_buffer
	size.

	If all of x, y, width and height are -1.0, the source rectangle is
	unset instead. Any other set of values where width or height are zero
	or negative, or x or y are negative, raise the bad_value protocol
	error.

	The crop and scale state is double-buffered, see wl_surface.commit.
       */
	set_source = #force_inline proc "contextless" (self : ^Wp_Viewport, x : FIXED_T, y : FIXED_T, width : FIXED_T, height : FIXED_T) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, x, y, width, height)
	},

/* 
	Set the destination size of the associated wl_surface. See
	wp_viewport for the description, and relation to the wl_buffer
	size.

	If width is -1 and height is -1, the destination size is unset
	instead. Any other pair of values for width and height that
	contains zero or negative values raises the bad_value protocol
	error.

	The crop and scale state is double-buffered, see wl_surface.commit.
       */
	set_destination = #force_inline proc "contextless" (self : ^Wp_Viewport, width : i32, height : i32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 2, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, width, height)
	},
}
