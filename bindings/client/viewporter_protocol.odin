#+build linux
package wayland_odin

// Found 2 interfaces
/* surface cropping and scaling */
wp_viewporter :: struct {}

/* crop and scale interface to a wl_surface */
wp_viewport :: struct {}

wp_viewporter_set_user_data :: proc "contextless" ( wp_viewporter : ^wp_viewporter, user_data : rawptr ) {
	Client.proxy.set_user_data(cast(^Proxy)wp_viewporter, user_data)
}
wp_viewporter_get_user_data :: proc "contextless" ( wp_viewporter : ^wp_viewporter ) -> rawptr {
	return Client.proxy.get_user_data( cast(^Proxy)wp_viewporter )
}
wp_viewporter_get_version :: proc "contextless" (wp_viewporter : ^wp_viewporter) -> u32 {
	return Client.proxy.get_version( cast(^Proxy)wp_viewporter )
}

/* 
	Informs the server that the client will not be using this
	protocol object anymore. This does not affect any other objects,
	wp_viewport objects included.
       */
wp_viewporter_destroy :: proc "contextless" (wp_viewporter : ^wp_viewporter) {
	Client.proxy.marshal_flags(cast(^Proxy)wp_viewporter, 0, nil, Client.proxy.get_version(cast(^Proxy)wp_viewporter), MARSHAL_FLAG_DESTROY)

}

/* 
	Instantiate an interface extension for the given wl_surface to
	crop and scale its content. If the given wl_surface already has
	a wp_viewport object associated, the viewport_exists
	protocol error is raised.
       */
wp_viewporter_get_viewport :: proc "contextless" (wp_viewporter : ^wp_viewporter, surface : ^wl_surface) -> ^wp_viewport {
	return cast(^wp_viewport) 	Client.proxy.marshal_flags(cast(^Proxy)wp_viewporter, 1, &Client.viewporter.viewport.interface, Client.proxy.get_version(cast(^Proxy)wp_viewporter), 0, nil, surface)

}
VIEWPORTER_VIEWPORTER_ERROR :: enum i32 {
	/* the surface already has a viewport object associated */
	VIEWPORT_EXISTS	= 0,
}
wp_viewport_set_user_data :: proc "contextless" ( wp_viewport : ^wp_viewport, user_data : rawptr ) {
	Client.proxy.set_user_data(cast(^Proxy)wp_viewport, user_data)
}
wp_viewport_get_user_data :: proc "contextless" ( wp_viewport : ^wp_viewport ) -> rawptr {
	return Client.proxy.get_user_data( cast(^Proxy)wp_viewport )
}
wp_viewport_get_version :: proc "contextless" (wp_viewport : ^wp_viewport) -> u32 {
	return Client.proxy.get_version( cast(^Proxy)wp_viewport )
}

/* 
	The associated wl_surface's crop and scale state is removed.
	The change is applied on the next wl_surface.commit.
       */
wp_viewport_destroy :: proc "contextless" (wp_viewport : ^wp_viewport) {
	Client.proxy.marshal_flags(cast(^Proxy)wp_viewport, 0, nil, Client.proxy.get_version(cast(^Proxy)wp_viewport), MARSHAL_FLAG_DESTROY)

}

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
wp_viewport_set_source :: proc "contextless" (wp_viewport : ^wp_viewport, x : FIXED_T, y : FIXED_T, width : FIXED_T, height : FIXED_T) {
	Client.proxy.marshal_flags(cast(^Proxy)wp_viewport, 1, nil, Client.proxy.get_version(cast(^Proxy)wp_viewport), 0, x, y, width, height)

}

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
wp_viewport_set_destination :: proc "contextless" (wp_viewport : ^wp_viewport, width : i32, height : i32) {
	Client.proxy.marshal_flags(cast(^Proxy)wp_viewport, 2, nil, Client.proxy.get_version(cast(^Proxy)wp_viewport), 0, width, height)

}
VIEWPORTER_VIEWPORT_ERROR :: enum i32 {
	/* negative or zero values in width or height */
	BAD_VALUE	= 0,
	/* destination size is not integer */
	BAD_SIZE	= 1,
	/* source rectangle extends outside of the content area */
	OUT_OF_BUFFER	= 2,
	/* the wl_surface was destroyed */
	NO_SURFACE	= 3,
}
