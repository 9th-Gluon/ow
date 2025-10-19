#+build linux
package wayland_odin

xdg_shell_protocol :: struct {
	wm_base : Xdg_Wm_Base,
	positioner : Xdg_Positioner,
	surface : Xdg_Surface,
	toplevel : Xdg_Toplevel,
	popup : Xdg_Popup,

	/* [private] types */
	_types : [26]^Interface,
}

init_xdg_shell :: proc ( xdg_shell : ^xdg_shell_protocol ) {
	Client.xdg_shell = xdg_shell

	xdg_shell._types[0] = nil
	xdg_shell._types[1] = nil
	xdg_shell._types[2] = nil
	xdg_shell._types[3] = nil
	xdg_shell._types[4] = &Client.xdg_shell.positioner.interface
	xdg_shell._types[5] = &Client.xdg_shell.surface.interface
	xdg_shell._types[6] = &Client.wayland.surface.interface^
	xdg_shell._types[7] = &Client.xdg_shell.toplevel.interface
	xdg_shell._types[8] = &Client.xdg_shell.popup.interface
	xdg_shell._types[9] = &Client.xdg_shell.surface.interface
	xdg_shell._types[10] = &Client.xdg_shell.positioner.interface
	xdg_shell._types[11] = &Client.xdg_shell.toplevel.interface
	xdg_shell._types[12] = &Client.wayland.seat.interface^
	xdg_shell._types[13] = nil
	xdg_shell._types[14] = nil
	xdg_shell._types[15] = nil
	xdg_shell._types[16] = &Client.wayland.seat.interface^
	xdg_shell._types[17] = nil
	xdg_shell._types[18] = &Client.wayland.seat.interface^
	xdg_shell._types[19] = nil
	xdg_shell._types[20] = nil
	xdg_shell._types[21] = &Client.wayland.output.interface^
	xdg_shell._types[22] = &Client.wayland.seat.interface^
	xdg_shell._types[23] = nil
	xdg_shell._types[24] = &Client.xdg_shell.positioner.interface
	xdg_shell._types[25] = nil

	xdg_shell.wm_base.request_messages[0] = { "destroy", "", &xdg_shell._types[0] }
	xdg_shell.wm_base.request_messages[1] = { "create_positioner", "n", &xdg_shell._types[4] }
	xdg_shell.wm_base.request_messages[2] = { "get_xdg_surface", "no", &xdg_shell._types[5] }
	xdg_shell.wm_base.request_messages[3] = { "pong", "u", &xdg_shell._types[0] }

	xdg_shell.wm_base.event_messages[0] = { "ping", "u", &xdg_shell._types[0] }

	xdg_shell.wm_base.interface = {
		"xdg_wm_base", 7,
		4, &xdg_shell.wm_base.request_messages[0],
		1, &xdg_shell.wm_base.event_messages[0],
	}

	xdg_shell.positioner.request_messages[0] = { "destroy", "", &xdg_shell._types[0] }
	xdg_shell.positioner.request_messages[1] = { "set_size", "ii", &xdg_shell._types[0] }
	xdg_shell.positioner.request_messages[2] = { "set_anchor_rect", "iiii", &xdg_shell._types[0] }
	xdg_shell.positioner.request_messages[3] = { "set_anchor", "u", &xdg_shell._types[0] }
	xdg_shell.positioner.request_messages[4] = { "set_gravity", "u", &xdg_shell._types[0] }
	xdg_shell.positioner.request_messages[5] = { "set_constraint_adjustment", "u", &xdg_shell._types[0] }
	xdg_shell.positioner.request_messages[6] = { "set_offset", "ii", &xdg_shell._types[0] }
	xdg_shell.positioner.request_messages[7] = { "set_reactive", "", &xdg_shell._types[0] }
	xdg_shell.positioner.request_messages[8] = { "set_parent_size", "3ii", &xdg_shell._types[0] }
	xdg_shell.positioner.request_messages[9] = { "set_parent_configure", "3u", &xdg_shell._types[0] }


	xdg_shell.positioner.interface = {
		"xdg_positioner", 7,
		10, &xdg_shell.positioner.request_messages[0],
		0, nil
	}

	xdg_shell.surface.request_messages[0] = { "destroy", "", &xdg_shell._types[0] }
	xdg_shell.surface.request_messages[1] = { "get_toplevel", "n", &xdg_shell._types[7] }
	xdg_shell.surface.request_messages[2] = { "get_popup", "n?oo", &xdg_shell._types[8] }
	xdg_shell.surface.request_messages[3] = { "set_window_geometry", "iiii", &xdg_shell._types[0] }
	xdg_shell.surface.request_messages[4] = { "ack_configure", "u", &xdg_shell._types[0] }

	xdg_shell.surface.event_messages[0] = { "configure", "u", &xdg_shell._types[0] }

	xdg_shell.surface.interface = {
		"xdg_surface", 7,
		5, &xdg_shell.surface.request_messages[0],
		1, &xdg_shell.surface.event_messages[0],
	}

	xdg_shell.toplevel.request_messages[0] = { "destroy", "", &xdg_shell._types[0] }
	xdg_shell.toplevel.request_messages[1] = { "set_parent", "?o", &xdg_shell._types[11] }
	xdg_shell.toplevel.request_messages[2] = { "set_title", "s", &xdg_shell._types[0] }
	xdg_shell.toplevel.request_messages[3] = { "set_app_id", "s", &xdg_shell._types[0] }
	xdg_shell.toplevel.request_messages[4] = { "show_window_menu", "ouii", &xdg_shell._types[12] }
	xdg_shell.toplevel.request_messages[5] = { "move", "ou", &xdg_shell._types[16] }
	xdg_shell.toplevel.request_messages[6] = { "resize", "ouu", &xdg_shell._types[18] }
	xdg_shell.toplevel.request_messages[7] = { "set_max_size", "ii", &xdg_shell._types[0] }
	xdg_shell.toplevel.request_messages[8] = { "set_min_size", "ii", &xdg_shell._types[0] }
	xdg_shell.toplevel.request_messages[9] = { "set_maximized", "", &xdg_shell._types[0] }
	xdg_shell.toplevel.request_messages[10] = { "unset_maximized", "", &xdg_shell._types[0] }
	xdg_shell.toplevel.request_messages[11] = { "set_fullscreen", "?o", &xdg_shell._types[21] }
	xdg_shell.toplevel.request_messages[12] = { "unset_fullscreen", "", &xdg_shell._types[0] }
	xdg_shell.toplevel.request_messages[13] = { "set_minimized", "", &xdg_shell._types[0] }

	xdg_shell.toplevel.event_messages[0] = { "configure", "iia", &xdg_shell._types[0] }
	xdg_shell.toplevel.event_messages[1] = { "close", "", &xdg_shell._types[0] }
	xdg_shell.toplevel.event_messages[2] = { "configure_bounds", "4ii", &xdg_shell._types[0] }
	xdg_shell.toplevel.event_messages[3] = { "wm_capabilities", "5a", &xdg_shell._types[0] }

	xdg_shell.toplevel.interface = {
		"xdg_toplevel", 7,
		14, &xdg_shell.toplevel.request_messages[0],
		4, &xdg_shell.toplevel.event_messages[0],
	}

	xdg_shell.popup.request_messages[0] = { "destroy", "", &xdg_shell._types[0] }
	xdg_shell.popup.request_messages[1] = { "grab", "ou", &xdg_shell._types[22] }
	xdg_shell.popup.request_messages[2] = { "reposition", "3ou", &xdg_shell._types[24] }

	xdg_shell.popup.event_messages[0] = { "configure", "iiii", &xdg_shell._types[0] }
	xdg_shell.popup.event_messages[1] = { "popup_done", "", &xdg_shell._types[0] }
	xdg_shell.popup.event_messages[2] = { "repositioned", "3u", &xdg_shell._types[0] }

	xdg_shell.popup.interface = {
		"xdg_popup", 7,
		3, &xdg_shell.popup.request_messages[0],
		3, &xdg_shell.popup.event_messages[0],
	}
	xdg_shell.wm_base._methods = &Populate_Xdg_Wm_Base_Methods
	xdg_shell.positioner._methods = &Populate_Xdg_Positioner_Methods
	xdg_shell.surface._methods = &Populate_Xdg_Surface_Methods
	xdg_shell.toplevel._methods = &Populate_Xdg_Toplevel_Methods
	xdg_shell.popup._methods = &Populate_Xdg_Popup_Methods
}

Xdg_Wm_Base :: struct {
	interface : Interface,
	type : ^xdg_wm_base,

	/* Private */
	request_messages : [4]Message,
	event_messages : [1]Message,
	using _methods : ^Xdg_Wm_Base_Methods,
}

Xdg_Wm_Base_Methods :: struct {
	using _ : GetSetters(Xdg_Wm_Base),

/* 
	Destroy this xdg_wm_base object.

	Destroying a bound xdg_wm_base object while there are surfaces
	still alive created by this xdg_wm_base object instance is illegal
	and will result in a defunct_surfaces error.
       */
	destroy : proc "contextless" (self : ^Xdg_Wm_Base),

/* 
	Create a positioner object. A positioner object is used to position
	surfaces relative to some parent surface. See the interface description
	and xdg_surface.get_popup for details.
       */
	create_positioner : proc "contextless" (self : ^Xdg_Wm_Base) -> ^xdg_positioner,

/* 
	This creates an xdg_surface for the given surface. While xdg_surface
	itself is not a role, the corresponding surface may only be assigned
	a role extending xdg_surface, such as xdg_toplevel or xdg_popup. It is
	illegal to create an xdg_surface for a wl_surface which already has an
	assigned role and this will result in a role error.

	This creates an xdg_surface for the given surface. An xdg_surface is
	used as basis to define a role to a given surface, such as xdg_toplevel
	or xdg_popup. It also manages functionality shared between xdg_surface
	based surface roles.

	See the documentation of xdg_surface for more details about what an
	xdg_surface is and how it is used.
       */
	get_xdg_surface : proc "contextless" (self : ^Xdg_Wm_Base, surface : ^wl_surface) -> ^xdg_surface,

/* 
	A client must respond to a ping event with a pong request or
	the client may be deemed unresponsive. See xdg_wm_base.ping
	and xdg_wm_base.error.unresponsive.
       */
	pong : proc "contextless" (self : ^Xdg_Wm_Base, serial : u32),

	add_listener : proc "contextless" ( self : ^Xdg_Wm_Base, listener : ^xdg_wm_base_listener, data : rawptr ) -> i32,
}

Populate_Xdg_Wm_Base_Methods := Xdg_Wm_Base_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Xdg_Wm_Base, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Xdg_Wm_Base) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Xdg_Wm_Base) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
	Destroy this xdg_wm_base object.

	Destroying a bound xdg_wm_base object while there are surfaces
	still alive created by this xdg_wm_base object instance is illegal
	and will result in a defunct_surfaces error.
       */
	destroy = #force_inline proc "contextless" (self : ^Xdg_Wm_Base) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), MARSHAL_FLAG_DESTROY)
	},

/* 
	Create a positioner object. A positioner object is used to position
	surfaces relative to some parent surface. See the interface description
	and xdg_surface.get_popup for details.
       */
	create_positioner = #force_inline proc "contextless" (self : ^Xdg_Wm_Base) -> ^xdg_positioner {
		Client.xdg_shell.positioner.type = cast(^xdg_positioner) 	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, &Client.xdg_shell.positioner.interface, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, nil)
		return Client.xdg_shell.positioner.type
	},

/* 
	This creates an xdg_surface for the given surface. While xdg_surface
	itself is not a role, the corresponding surface may only be assigned
	a role extending xdg_surface, such as xdg_toplevel or xdg_popup. It is
	illegal to create an xdg_surface for a wl_surface which already has an
	assigned role and this will result in a role error.

	This creates an xdg_surface for the given surface. An xdg_surface is
	used as basis to define a role to a given surface, such as xdg_toplevel
	or xdg_popup. It also manages functionality shared between xdg_surface
	based surface roles.

	See the documentation of xdg_surface for more details about what an
	xdg_surface is and how it is used.
       */
	get_xdg_surface = #force_inline proc "contextless" (self : ^Xdg_Wm_Base, surface : ^wl_surface) -> ^xdg_surface {
		Client.xdg_shell.surface.type = cast(^xdg_surface) 	Client.proxy.marshal_flags(cast(^Proxy)self.type, 2, &Client.xdg_shell.surface.interface, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, nil, surface)
		return Client.xdg_shell.surface.type
	},

/* 
	A client must respond to a ping event with a pong request or
	the client may be deemed unresponsive. See xdg_wm_base.ping
	and xdg_wm_base.error.unresponsive.
       */
	pong = #force_inline proc "contextless" (self : ^Xdg_Wm_Base, serial : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 3, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, serial)
	},

	add_listener = #force_inline proc "contextless" ( self : ^Xdg_Wm_Base, 
			listener : ^xdg_wm_base_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}

Xdg_Positioner :: struct {
	interface : Interface,
	type : ^xdg_positioner,

	/* Private */
	request_messages : [10]Message,
	using _methods : ^Xdg_Positioner_Methods,
}

Xdg_Positioner_Methods :: struct {
	using _ : GetSetters(Xdg_Positioner),

/* 
	Notify the compositor that the xdg_positioner will no longer be used.
       */
	destroy : proc "contextless" (self : ^Xdg_Positioner),

/* 
	Set the size of the surface that is to be positioned with the positioner
	object. The size is in surface-local coordinates and corresponds to the
	window geometry. See xdg_surface.set_window_geometry.

	If a zero or negative size is set the invalid_input error is raised.
       */
	set_size : proc "contextless" (self : ^Xdg_Positioner, width : i32, height : i32),

/* 
	Specify the anchor rectangle within the parent surface that the child
	surface will be placed relative to. The rectangle is relative to the
	window geometry as defined by xdg_surface.set_window_geometry of the
	parent surface.

	When the xdg_positioner object is used to position a child surface, the
	anchor rectangle may not extend outside the window geometry of the
	positioned child's parent surface.

	If a negative size is set the invalid_input error is raised.
       */
	set_anchor_rect : proc "contextless" (self : ^Xdg_Positioner, x : i32, y : i32, width : i32, height : i32),

/* 
	Defines the anchor point for the anchor rectangle. The specified anchor
	is used derive an anchor point that the child surface will be
	positioned relative to. If a corner anchor is set (e.g. 'top_left' or
	'bottom_right'), the anchor point will be at the specified corner;
	otherwise, the derived anchor point will be centered on the specified
	edge, or in the center of the anchor rectangle if no edge is specified.
       */
	set_anchor : proc "contextless" (self : ^Xdg_Positioner, anchor : u32),

/* 
	Defines in what direction a surface should be positioned, relative to
	the anchor point of the parent surface. If a corner gravity is
	specified (e.g. 'bottom_right' or 'top_left'), then the child surface
	will be placed towards the specified gravity; otherwise, the child
	surface will be centered over the anchor point on any axis that had no
	gravity specified. If the gravity is not in the ‘gravity’ enum, an
	invalid_input error is raised.
       */
	set_gravity : proc "contextless" (self : ^Xdg_Positioner, gravity : u32),

/* 
	Specify how the window should be positioned if the originally intended
	position caused the surface to be constrained, meaning at least
	partially outside positioning boundaries set by the compositor. The
	adjustment is set by constructing a bitmask describing the adjustment to
	be made when the surface is constrained on that axis.

	If no bit for one axis is set, the compositor will assume that the child
	surface should not change its position on that axis when constrained.

	If more than one bit for one axis is set, the order of how adjustments
	are applied is specified in the corresponding adjustment descriptions.

	The default adjustment is none.
       */
	set_constraint_adjustment : proc "contextless" (self : ^Xdg_Positioner, constraint_adjustment : u32),

/* 
	Specify the surface position offset relative to the position of the
	anchor on the anchor rectangle and the anchor on the surface. For
	example if the anchor of the anchor rectangle is at (x, y), the surface
	has the gravity bottom|right, and the offset is (ox, oy), the calculated
	surface position will be (x + ox, y + oy). The offset position of the
	surface is the one used for constraint testing. See
	set_constraint_adjustment.

	An example use case is placing a popup menu on top of a user interface
	element, while aligning the user interface element of the parent surface
	with some user interface element placed somewhere in the popup surface.
       */
	set_offset : proc "contextless" (self : ^Xdg_Positioner, x : i32, y : i32),

/* 
	When set reactive, the surface is reconstrained if the conditions used
	for constraining changed, e.g. the parent window moved.

	If the conditions changed and the popup was reconstrained, an
	xdg_popup.configure event is sent with updated geometry, followed by an
	xdg_surface.configure event.
       */
	set_reactive : proc "contextless" (self : ^Xdg_Positioner),

/* 
	Set the parent window geometry the compositor should use when
	positioning the popup. The compositor may use this information to
	determine the future state the popup should be constrained using. If
	this doesn't match the dimension of the parent the popup is eventually
	positioned against, the behavior is undefined.

	The arguments are given in the surface-local coordinate space.
       */
	set_parent_size : proc "contextless" (self : ^Xdg_Positioner, parent_width : i32, parent_height : i32),

/* 
	Set the serial of an xdg_surface.configure event this positioner will be
	used in response to. The compositor may use this information together
	with set_parent_size to determine what future state the popup should be
	constrained using.
       */
	set_parent_configure : proc "contextless" (self : ^Xdg_Positioner, serial : u32),
}

Populate_Xdg_Positioner_Methods := Xdg_Positioner_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Xdg_Positioner, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Xdg_Positioner) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Xdg_Positioner) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
	Notify the compositor that the xdg_positioner will no longer be used.
       */
	destroy = #force_inline proc "contextless" (self : ^Xdg_Positioner) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), MARSHAL_FLAG_DESTROY)
	},

/* 
	Set the size of the surface that is to be positioned with the positioner
	object. The size is in surface-local coordinates and corresponds to the
	window geometry. See xdg_surface.set_window_geometry.

	If a zero or negative size is set the invalid_input error is raised.
       */
	set_size = #force_inline proc "contextless" (self : ^Xdg_Positioner, width : i32, height : i32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, width, height)
	},

/* 
	Specify the anchor rectangle within the parent surface that the child
	surface will be placed relative to. The rectangle is relative to the
	window geometry as defined by xdg_surface.set_window_geometry of the
	parent surface.

	When the xdg_positioner object is used to position a child surface, the
	anchor rectangle may not extend outside the window geometry of the
	positioned child's parent surface.

	If a negative size is set the invalid_input error is raised.
       */
	set_anchor_rect = #force_inline proc "contextless" (self : ^Xdg_Positioner, x : i32, y : i32, width : i32, height : i32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 2, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, x, y, width, height)
	},

/* 
	Defines the anchor point for the anchor rectangle. The specified anchor
	is used derive an anchor point that the child surface will be
	positioned relative to. If a corner anchor is set (e.g. 'top_left' or
	'bottom_right'), the anchor point will be at the specified corner;
	otherwise, the derived anchor point will be centered on the specified
	edge, or in the center of the anchor rectangle if no edge is specified.
       */
	set_anchor = #force_inline proc "contextless" (self : ^Xdg_Positioner, anchor : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 3, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, anchor)
	},

/* 
	Defines in what direction a surface should be positioned, relative to
	the anchor point of the parent surface. If a corner gravity is
	specified (e.g. 'bottom_right' or 'top_left'), then the child surface
	will be placed towards the specified gravity; otherwise, the child
	surface will be centered over the anchor point on any axis that had no
	gravity specified. If the gravity is not in the ‘gravity’ enum, an
	invalid_input error is raised.
       */
	set_gravity = #force_inline proc "contextless" (self : ^Xdg_Positioner, gravity : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 4, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, gravity)
	},

/* 
	Specify how the window should be positioned if the originally intended
	position caused the surface to be constrained, meaning at least
	partially outside positioning boundaries set by the compositor. The
	adjustment is set by constructing a bitmask describing the adjustment to
	be made when the surface is constrained on that axis.

	If no bit for one axis is set, the compositor will assume that the child
	surface should not change its position on that axis when constrained.

	If more than one bit for one axis is set, the order of how adjustments
	are applied is specified in the corresponding adjustment descriptions.

	The default adjustment is none.
       */
	set_constraint_adjustment = #force_inline proc "contextless" (self : ^Xdg_Positioner, constraint_adjustment : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 5, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, constraint_adjustment)
	},

/* 
	Specify the surface position offset relative to the position of the
	anchor on the anchor rectangle and the anchor on the surface. For
	example if the anchor of the anchor rectangle is at (x, y), the surface
	has the gravity bottom|right, and the offset is (ox, oy), the calculated
	surface position will be (x + ox, y + oy). The offset position of the
	surface is the one used for constraint testing. See
	set_constraint_adjustment.

	An example use case is placing a popup menu on top of a user interface
	element, while aligning the user interface element of the parent surface
	with some user interface element placed somewhere in the popup surface.
       */
	set_offset = #force_inline proc "contextless" (self : ^Xdg_Positioner, x : i32, y : i32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 6, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, x, y)
	},

/* 
	When set reactive, the surface is reconstrained if the conditions used
	for constraining changed, e.g. the parent window moved.

	If the conditions changed and the popup was reconstrained, an
	xdg_popup.configure event is sent with updated geometry, followed by an
	xdg_surface.configure event.
       */
	set_reactive = #force_inline proc "contextless" (self : ^Xdg_Positioner) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 7, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0)
	},

/* 
	Set the parent window geometry the compositor should use when
	positioning the popup. The compositor may use this information to
	determine the future state the popup should be constrained using. If
	this doesn't match the dimension of the parent the popup is eventually
	positioned against, the behavior is undefined.

	The arguments are given in the surface-local coordinate space.
       */
	set_parent_size = #force_inline proc "contextless" (self : ^Xdg_Positioner, parent_width : i32, parent_height : i32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 8, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, parent_width, parent_height)
	},

/* 
	Set the serial of an xdg_surface.configure event this positioner will be
	used in response to. The compositor may use this information together
	with set_parent_size to determine what future state the popup should be
	constrained using.
       */
	set_parent_configure = #force_inline proc "contextless" (self : ^Xdg_Positioner, serial : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 9, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, serial)
	},
}

Xdg_Surface :: struct {
	interface : Interface,
	type : ^xdg_surface,

	/* Private */
	request_messages : [5]Message,
	event_messages : [1]Message,
	using _methods : ^Xdg_Surface_Methods,
}

Xdg_Surface_Methods :: struct {
	using _ : GetSetters(Xdg_Surface),

/* 
	Destroy the xdg_surface object. An xdg_surface must only be destroyed
	after its role object has been destroyed, otherwise
	a defunct_role_object error is raised.
       */
	destroy : proc "contextless" (self : ^Xdg_Surface),

/* 
	This creates an xdg_toplevel object for the given xdg_surface and gives
	the associated wl_surface the xdg_toplevel role.

	See the documentation of xdg_toplevel for more details about what an
	xdg_toplevel is and how it is used.
       */
	get_toplevel : proc "contextless" (self : ^Xdg_Surface) -> ^xdg_toplevel,

/* 
	This creates an xdg_popup object for the given xdg_surface and gives
	the associated wl_surface the xdg_popup role.

	If null is passed as a parent, a parent surface must be specified using
	some other protocol, before committing the initial state.

	See the documentation of xdg_popup for more details about what an
	xdg_popup is and how it is used.
       */
	get_popup : proc "contextless" (self : ^Xdg_Surface, parent : ^xdg_surface, positioner : ^xdg_positioner) -> ^xdg_popup,

/* 
	The window geometry of a surface is its "visible bounds" from the
	user's perspective. Client-side decorations often have invisible
	portions like drop-shadows which should be ignored for the
	purposes of aligning, placing and constraining windows.

	The window geometry is double-buffered state, see wl_surface.commit.

	When maintaining a position, the compositor should treat the (x, y)
	coordinate of the window geometry as the top left corner of the window.
	A client changing the (x, y) window geometry coordinate should in
	general not alter the position of the window.

	Once the window geometry of the surface is set, it is not possible to
	unset it, and it will remain the same until set_window_geometry is
	called again, even if a new subsurface or buffer is attached.

	If never set, the value is the full bounds of the surface,
	including any subsurfaces. This updates dynamically on every
	commit. This unset is meant for extremely simple clients.

	The arguments are given in the surface-local coordinate space of
	the wl_surface associated with this xdg_surface, and may extend outside
	of the wl_surface itself to mark parts of the subsurface tree as part of
	the window geometry.

	When applied, the effective window geometry will be the set window
	geometry clamped to the bounding rectangle of the combined
	geometry of the surface of the xdg_surface and the associated
	subsurfaces.

	The effective geometry will not be recalculated unless a new call to
	set_window_geometry is done and the new pending surface state is
	subsequently applied.

	The width and height of the effective window geometry must be
	greater than zero. Setting an invalid size will raise an
	invalid_size error.
       */
	set_window_geometry : proc "contextless" (self : ^Xdg_Surface, x : i32, y : i32, width : i32, height : i32),

/* 
	When a configure event is received, if a client commits the
	surface in response to the configure event, then the client
	must make an ack_configure request sometime before the commit
	request, passing along the serial of the configure event.

	For instance, for toplevel surfaces the compositor might use this
	information to move a surface to the top left only when the client has
	drawn itself for the maximized or fullscreen state.

	If the client receives multiple configure events before it
	can respond to one, it only has to ack the last configure event.
	Acking a configure event that was never sent raises an invalid_serial
	error.

	A client is not required to commit immediately after sending
	an ack_configure request - it may even ack_configure several times
	before its next surface commit.

	A client may send multiple ack_configure requests before committing, but
	only the last request sent before a commit indicates which configure
	event the client really is responding to.

	Sending an ack_configure request consumes the serial number sent with
	the request, as well as serial numbers sent by all configure events
	sent on this xdg_surface prior to the configure event referenced by
	the committed serial.

	It is an error to issue multiple ack_configure requests referencing a
	serial from the same configure event, or to issue an ack_configure
	request referencing a serial from a configure event issued before the
	event identified by the last ack_configure request for the same
	xdg_surface. Doing so will raise an invalid_serial error.
       */
	ack_configure : proc "contextless" (self : ^Xdg_Surface, serial : u32),

	add_listener : proc "contextless" ( self : ^Xdg_Surface, listener : ^xdg_surface_listener, data : rawptr ) -> i32,
}

Populate_Xdg_Surface_Methods := Xdg_Surface_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Xdg_Surface, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Xdg_Surface) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Xdg_Surface) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
	Destroy the xdg_surface object. An xdg_surface must only be destroyed
	after its role object has been destroyed, otherwise
	a defunct_role_object error is raised.
       */
	destroy = #force_inline proc "contextless" (self : ^Xdg_Surface) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), MARSHAL_FLAG_DESTROY)
	},

/* 
	This creates an xdg_toplevel object for the given xdg_surface and gives
	the associated wl_surface the xdg_toplevel role.

	See the documentation of xdg_toplevel for more details about what an
	xdg_toplevel is and how it is used.
       */
	get_toplevel = #force_inline proc "contextless" (self : ^Xdg_Surface) -> ^xdg_toplevel {
		Client.xdg_shell.toplevel.type = cast(^xdg_toplevel) 	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, &Client.xdg_shell.toplevel.interface, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, nil)
		return Client.xdg_shell.toplevel.type
	},

/* 
	This creates an xdg_popup object for the given xdg_surface and gives
	the associated wl_surface the xdg_popup role.

	If null is passed as a parent, a parent surface must be specified using
	some other protocol, before committing the initial state.

	See the documentation of xdg_popup for more details about what an
	xdg_popup is and how it is used.
       */
	get_popup = #force_inline proc "contextless" (self : ^Xdg_Surface, parent : ^xdg_surface, positioner : ^xdg_positioner) -> ^xdg_popup {
		Client.xdg_shell.popup.type = cast(^xdg_popup) 	Client.proxy.marshal_flags(cast(^Proxy)self.type, 2, &Client.xdg_shell.popup.interface, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, nil, parent, positioner)
		return Client.xdg_shell.popup.type
	},

/* 
	The window geometry of a surface is its "visible bounds" from the
	user's perspective. Client-side decorations often have invisible
	portions like drop-shadows which should be ignored for the
	purposes of aligning, placing and constraining windows.

	The window geometry is double-buffered state, see wl_surface.commit.

	When maintaining a position, the compositor should treat the (x, y)
	coordinate of the window geometry as the top left corner of the window.
	A client changing the (x, y) window geometry coordinate should in
	general not alter the position of the window.

	Once the window geometry of the surface is set, it is not possible to
	unset it, and it will remain the same until set_window_geometry is
	called again, even if a new subsurface or buffer is attached.

	If never set, the value is the full bounds of the surface,
	including any subsurfaces. This updates dynamically on every
	commit. This unset is meant for extremely simple clients.

	The arguments are given in the surface-local coordinate space of
	the wl_surface associated with this xdg_surface, and may extend outside
	of the wl_surface itself to mark parts of the subsurface tree as part of
	the window geometry.

	When applied, the effective window geometry will be the set window
	geometry clamped to the bounding rectangle of the combined
	geometry of the surface of the xdg_surface and the associated
	subsurfaces.

	The effective geometry will not be recalculated unless a new call to
	set_window_geometry is done and the new pending surface state is
	subsequently applied.

	The width and height of the effective window geometry must be
	greater than zero. Setting an invalid size will raise an
	invalid_size error.
       */
	set_window_geometry = #force_inline proc "contextless" (self : ^Xdg_Surface, x : i32, y : i32, width : i32, height : i32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 3, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, x, y, width, height)
	},

/* 
	When a configure event is received, if a client commits the
	surface in response to the configure event, then the client
	must make an ack_configure request sometime before the commit
	request, passing along the serial of the configure event.

	For instance, for toplevel surfaces the compositor might use this
	information to move a surface to the top left only when the client has
	drawn itself for the maximized or fullscreen state.

	If the client receives multiple configure events before it
	can respond to one, it only has to ack the last configure event.
	Acking a configure event that was never sent raises an invalid_serial
	error.

	A client is not required to commit immediately after sending
	an ack_configure request - it may even ack_configure several times
	before its next surface commit.

	A client may send multiple ack_configure requests before committing, but
	only the last request sent before a commit indicates which configure
	event the client really is responding to.

	Sending an ack_configure request consumes the serial number sent with
	the request, as well as serial numbers sent by all configure events
	sent on this xdg_surface prior to the configure event referenced by
	the committed serial.

	It is an error to issue multiple ack_configure requests referencing a
	serial from the same configure event, or to issue an ack_configure
	request referencing a serial from a configure event issued before the
	event identified by the last ack_configure request for the same
	xdg_surface. Doing so will raise an invalid_serial error.
       */
	ack_configure = #force_inline proc "contextless" (self : ^Xdg_Surface, serial : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 4, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, serial)
	},

	add_listener = #force_inline proc "contextless" ( self : ^Xdg_Surface, 
			listener : ^xdg_surface_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}

Xdg_Toplevel :: struct {
	interface : Interface,
	type : ^xdg_toplevel,

	/* Private */
	request_messages : [14]Message,
	event_messages : [4]Message,
	using _methods : ^Xdg_Toplevel_Methods,
}

Xdg_Toplevel_Methods :: struct {
	using _ : GetSetters(Xdg_Toplevel),

/* 
	This request destroys the role surface and unmaps the surface;
	see "Unmapping" behavior in interface section for details.
       */
	destroy : proc "contextless" (self : ^Xdg_Toplevel),

/* 
	Set the "parent" of this surface. This surface should be stacked
	above the parent surface and all other ancestor surfaces.

	Parent surfaces should be set on dialogs, toolboxes, or other
	"auxiliary" surfaces, so that the parent is raised when the dialog
	is raised.

	Setting a null parent for a child surface unsets its parent. Setting
	a null parent for a surface which currently has no parent is a no-op.

	Only mapped surfaces can have child surfaces. Setting a parent which
	is not mapped is equivalent to setting a null parent. If a surface
	becomes unmapped, its children's parent is set to the parent of
	the now-unmapped surface. If the now-unmapped surface has no parent,
	its children's parent is unset. If the now-unmapped surface becomes
	mapped again, its parent-child relationship is not restored.

	The parent toplevel must not be one of the child toplevel's
	descendants, and the parent must be different from the child toplevel,
	otherwise the invalid_parent protocol error is raised.
       */
	set_parent : proc "contextless" (self : ^Xdg_Toplevel, parent : ^xdg_toplevel),

/* 
	Set a short title for the surface.

	This string may be used to identify the surface in a task bar,
	window list, or other user interface elements provided by the
	compositor.

	The string must be encoded in UTF-8.
       */
	set_title : proc "contextless" (self : ^Xdg_Toplevel, title : cstring),

/* 
	Set an application identifier for the surface.

	The app ID identifies the general class of applications to which
	the surface belongs. The compositor can use this to group multiple
	surfaces together, or to determine how to launch a new application.

	For D-Bus activatable applications, the app ID is used as the D-Bus
	service name.

	The compositor shell will try to group application surfaces together
	by their app ID. As a best practice, it is suggested to select app
	ID's that match the basename of the application's .desktop file.
	For example, "org.freedesktop.FooViewer" where the .desktop file is
	"org.freedesktop.FooViewer.desktop".

	Like other properties, a set_app_id request can be sent after the
	xdg_toplevel has been mapped to update the property.

	See the desktop-entry specification [0] for more details on
	application identifiers and how they relate to well-known D-Bus
	names and .desktop files.

	[0] https://standards.freedesktop.org/desktop-entry-spec/
       */
	set_app_id : proc "contextless" (self : ^Xdg_Toplevel, app_id : cstring),

/* 
	Clients implementing client-side decorations might want to show
	a context menu when right-clicking on the decorations, giving the
	user a menu that they can use to maximize or minimize the window.

	This request asks the compositor to pop up such a window menu at
	the given position, relative to the local surface coordinates of
	the parent surface. There are no guarantees as to what menu items
	the window menu contains, or even if a window menu will be drawn
	at all.

	This request must be used in response to some sort of user action
	like a button press, key press, or touch down event.
       */
	show_window_menu : proc "contextless" (self : ^Xdg_Toplevel, seat : ^wl_seat, serial : u32, x : i32, y : i32),

/* 
	Start an interactive, user-driven move of the surface.

	This request must be used in response to some sort of user action
	like a button press, key press, or touch down event. The passed
	serial is used to determine the type of interactive move (touch,
	pointer, etc).

	The server may ignore move requests depending on the state of
	the surface (e.g. fullscreen or maximized), or if the passed serial
	is no longer valid.

	If triggered, the surface will lose the focus of the device
	(wl_pointer, wl_touch, etc) used for the move. It is up to the
	compositor to visually indicate that the move is taking place, such as
	updating a pointer cursor, during the move. There is no guarantee
	that the device focus will return when the move is completed.
       */
	move : proc "contextless" (self : ^Xdg_Toplevel, seat : ^wl_seat, serial : u32),

/* 
	Start a user-driven, interactive resize of the surface.

	This request must be used in response to some sort of user action
	like a button press, key press, or touch down event. The passed
	serial is used to determine the type of interactive resize (touch,
	pointer, etc).

	The server may ignore resize requests depending on the state of
	the surface (e.g. fullscreen or maximized).

	If triggered, the client will receive configure events with the
	"resize" state enum value and the expected sizes. See the "resize"
	enum value for more details about what is required. The client
	must also acknowledge configure events using "ack_configure". After
	the resize is completed, the client will receive another "configure"
	event without the resize state.

	If triggered, the surface also will lose the focus of the device
	(wl_pointer, wl_touch, etc) used for the resize. It is up to the
	compositor to visually indicate that the resize is taking place,
	such as updating a pointer cursor, during the resize. There is no
	guarantee that the device focus will return when the resize is
	completed.

	The edges parameter specifies how the surface should be resized, and
	is one of the values of the resize_edge enum. Values not matching
	a variant of the enum will cause the invalid_resize_edge protocol error.
	The compositor may use this information to update the surface position
	for example when dragging the top left corner. The compositor may also
	use this information to adapt its behavior, e.g. choose an appropriate
	cursor image.
       */
	resize : proc "contextless" (self : ^Xdg_Toplevel, seat : ^wl_seat, serial : u32, edges : u32),

/* 
	Set a maximum size for the window.

	The client can specify a maximum size so that the compositor does
	not try to configure the window beyond this size.

	The width and height arguments are in window geometry coordinates.
	See xdg_surface.set_window_geometry.

	Values set in this way are double-buffered, see wl_surface.commit.

	The compositor can use this information to allow or disallow
	different states like maximize or fullscreen and draw accurate
	animations.

	Similarly, a tiling window manager may use this information to
	place and resize client windows in a more effective way.

	The client should not rely on the compositor to obey the maximum
	size. The compositor may decide to ignore the values set by the
	client and request a larger size.

	If never set, or a value of zero in the request, means that the
	client has no expected maximum size in the given dimension.
	As a result, a client wishing to reset the maximum size
	to an unspecified state can use zero for width and height in the
	request.

	Requesting a maximum size to be smaller than the minimum size of
	a surface is illegal and will result in an invalid_size error.

	The width and height must be greater than or equal to zero. Using
	strictly negative values for width or height will result in a
	invalid_size error.
       */
	set_max_size : proc "contextless" (self : ^Xdg_Toplevel, width : i32, height : i32),

/* 
	Set a minimum size for the window.

	The client can specify a minimum size so that the compositor does
	not try to configure the window below this size.

	The width and height arguments are in window geometry coordinates.
	See xdg_surface.set_window_geometry.

	Values set in this way are double-buffered, see wl_surface.commit.

	The compositor can use this information to allow or disallow
	different states like maximize or fullscreen and draw accurate
	animations.

	Similarly, a tiling window manager may use this information to
	place and resize client windows in a more effective way.

	The client should not rely on the compositor to obey the minimum
	size. The compositor may decide to ignore the values set by the
	client and request a smaller size.

	If never set, or a value of zero in the request, means that the
	client has no expected minimum size in the given dimension.
	As a result, a client wishing to reset the minimum size
	to an unspecified state can use zero for width and height in the
	request.

	Requesting a minimum size to be larger than the maximum size of
	a surface is illegal and will result in an invalid_size error.

	The width and height must be greater than or equal to zero. Using
	strictly negative values for width and height will result in a
	invalid_size error.
       */
	set_min_size : proc "contextless" (self : ^Xdg_Toplevel, width : i32, height : i32),

/* 
	Maximize the surface.

	After requesting that the surface should be maximized, the compositor
	will respond by emitting a configure event. Whether this configure
	actually sets the window maximized is subject to compositor policies.
	The client must then update its content, drawing in the configured
	state. The client must also acknowledge the configure when committing
	the new content (see ack_configure).

	It is up to the compositor to decide how and where to maximize the
	surface, for example which output and what region of the screen should
	be used.

	If the surface was already maximized, the compositor will still emit
	a configure event with the "maximized" state.

	If the surface is in a fullscreen state, this request has no direct
	effect. It may alter the state the surface is returned to when
	unmaximized unless overridden by the compositor.
       */
	set_maximized : proc "contextless" (self : ^Xdg_Toplevel),

/* 
	Unmaximize the surface.

	After requesting that the surface should be unmaximized, the compositor
	will respond by emitting a configure event. Whether this actually
	un-maximizes the window is subject to compositor policies.
	If available and applicable, the compositor will include the window
	geometry dimensions the window had prior to being maximized in the
	configure event. The client must then update its content, drawing it in
	the configured state. The client must also acknowledge the configure
	when committing the new content (see ack_configure).

	It is up to the compositor to position the surface after it was
	unmaximized; usually the position the surface had before maximizing, if
	applicable.

	If the surface was already not maximized, the compositor will still
	emit a configure event without the "maximized" state.

	If the surface is in a fullscreen state, this request has no direct
	effect. It may alter the state the surface is returned to when
	unmaximized unless overridden by the compositor.
       */
	unset_maximized : proc "contextless" (self : ^Xdg_Toplevel),

/* 
	Make the surface fullscreen.

	After requesting that the surface should be fullscreened, the
	compositor will respond by emitting a configure event. Whether the
	client is actually put into a fullscreen state is subject to compositor
	policies. The client must also acknowledge the configure when
	committing the new content (see ack_configure).

	The output passed by the request indicates the client's preference as
	to which display it should be set fullscreen on. If this value is NULL,
	it's up to the compositor to choose which display will be used to map
	this surface.

	If the surface doesn't cover the whole output, the compositor will
	position the surface in the center of the output and compensate with
	with border fill covering the rest of the output. The content of the
	border fill is undefined, but should be assumed to be in some way that
	attempts to blend into the surrounding area (e.g. solid black).

	If the fullscreened surface is not opaque, the compositor must make
	sure that other screen content not part of the same surface tree (made
	up of subsurfaces, popups or similarly coupled surfaces) are not
	visible below the fullscreened surface.
       */
	set_fullscreen : proc "contextless" (self : ^Xdg_Toplevel, output : ^wl_output),

/* 
	Make the surface no longer fullscreen.

	After requesting that the surface should be unfullscreened, the
	compositor will respond by emitting a configure event.
	Whether this actually removes the fullscreen state of the client is
	subject to compositor policies.

	Making a surface unfullscreen sets states for the surface based on the following:
	* the state(s) it may have had before becoming fullscreen
	* any state(s) decided by the compositor
	* any state(s) requested by the client while the surface was fullscreen

	The compositor may include the previous window geometry dimensions in
	the configure event, if applicable.

	The client must also acknowledge the configure when committing the new
	content (see ack_configure).
       */
	unset_fullscreen : proc "contextless" (self : ^Xdg_Toplevel),

/* 
	Request that the compositor minimize your surface. There is no
	way to know if the surface is currently minimized, nor is there
	any way to unset minimization on this surface.

	If you are looking to throttle redrawing when minimized, please
	instead use the wl_surface.frame event for this, as this will
	also work with live previews on windows in Alt-Tab, Expose or
	similar compositor features.
       */
	set_minimized : proc "contextless" (self : ^Xdg_Toplevel),

	add_listener : proc "contextless" ( self : ^Xdg_Toplevel, listener : ^xdg_toplevel_listener, data : rawptr ) -> i32,
}

Populate_Xdg_Toplevel_Methods := Xdg_Toplevel_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Xdg_Toplevel, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Xdg_Toplevel) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Xdg_Toplevel) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
	This request destroys the role surface and unmaps the surface;
	see "Unmapping" behavior in interface section for details.
       */
	destroy = #force_inline proc "contextless" (self : ^Xdg_Toplevel) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), MARSHAL_FLAG_DESTROY)
	},

/* 
	Set the "parent" of this surface. This surface should be stacked
	above the parent surface and all other ancestor surfaces.

	Parent surfaces should be set on dialogs, toolboxes, or other
	"auxiliary" surfaces, so that the parent is raised when the dialog
	is raised.

	Setting a null parent for a child surface unsets its parent. Setting
	a null parent for a surface which currently has no parent is a no-op.

	Only mapped surfaces can have child surfaces. Setting a parent which
	is not mapped is equivalent to setting a null parent. If a surface
	becomes unmapped, its children's parent is set to the parent of
	the now-unmapped surface. If the now-unmapped surface has no parent,
	its children's parent is unset. If the now-unmapped surface becomes
	mapped again, its parent-child relationship is not restored.

	The parent toplevel must not be one of the child toplevel's
	descendants, and the parent must be different from the child toplevel,
	otherwise the invalid_parent protocol error is raised.
       */
	set_parent = #force_inline proc "contextless" (self : ^Xdg_Toplevel, parent : ^xdg_toplevel) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, parent)
	},

/* 
	Set a short title for the surface.

	This string may be used to identify the surface in a task bar,
	window list, or other user interface elements provided by the
	compositor.

	The string must be encoded in UTF-8.
       */
	set_title = #force_inline proc "contextless" (self : ^Xdg_Toplevel, title : cstring) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 2, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, title)
	},

/* 
	Set an application identifier for the surface.

	The app ID identifies the general class of applications to which
	the surface belongs. The compositor can use this to group multiple
	surfaces together, or to determine how to launch a new application.

	For D-Bus activatable applications, the app ID is used as the D-Bus
	service name.

	The compositor shell will try to group application surfaces together
	by their app ID. As a best practice, it is suggested to select app
	ID's that match the basename of the application's .desktop file.
	For example, "org.freedesktop.FooViewer" where the .desktop file is
	"org.freedesktop.FooViewer.desktop".

	Like other properties, a set_app_id request can be sent after the
	xdg_toplevel has been mapped to update the property.

	See the desktop-entry specification [0] for more details on
	application identifiers and how they relate to well-known D-Bus
	names and .desktop files.

	[0] https://standards.freedesktop.org/desktop-entry-spec/
       */
	set_app_id = #force_inline proc "contextless" (self : ^Xdg_Toplevel, app_id : cstring) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 3, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, app_id)
	},

/* 
	Clients implementing client-side decorations might want to show
	a context menu when right-clicking on the decorations, giving the
	user a menu that they can use to maximize or minimize the window.

	This request asks the compositor to pop up such a window menu at
	the given position, relative to the local surface coordinates of
	the parent surface. There are no guarantees as to what menu items
	the window menu contains, or even if a window menu will be drawn
	at all.

	This request must be used in response to some sort of user action
	like a button press, key press, or touch down event.
       */
	show_window_menu = #force_inline proc "contextless" (self : ^Xdg_Toplevel, seat : ^wl_seat, serial : u32, x : i32, y : i32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 4, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, seat, serial, x, y)
	},

/* 
	Start an interactive, user-driven move of the surface.

	This request must be used in response to some sort of user action
	like a button press, key press, or touch down event. The passed
	serial is used to determine the type of interactive move (touch,
	pointer, etc).

	The server may ignore move requests depending on the state of
	the surface (e.g. fullscreen or maximized), or if the passed serial
	is no longer valid.

	If triggered, the surface will lose the focus of the device
	(wl_pointer, wl_touch, etc) used for the move. It is up to the
	compositor to visually indicate that the move is taking place, such as
	updating a pointer cursor, during the move. There is no guarantee
	that the device focus will return when the move is completed.
       */
	move = #force_inline proc "contextless" (self : ^Xdg_Toplevel, seat : ^wl_seat, serial : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 5, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, seat, serial)
	},

/* 
	Start a user-driven, interactive resize of the surface.

	This request must be used in response to some sort of user action
	like a button press, key press, or touch down event. The passed
	serial is used to determine the type of interactive resize (touch,
	pointer, etc).

	The server may ignore resize requests depending on the state of
	the surface (e.g. fullscreen or maximized).

	If triggered, the client will receive configure events with the
	"resize" state enum value and the expected sizes. See the "resize"
	enum value for more details about what is required. The client
	must also acknowledge configure events using "ack_configure". After
	the resize is completed, the client will receive another "configure"
	event without the resize state.

	If triggered, the surface also will lose the focus of the device
	(wl_pointer, wl_touch, etc) used for the resize. It is up to the
	compositor to visually indicate that the resize is taking place,
	such as updating a pointer cursor, during the resize. There is no
	guarantee that the device focus will return when the resize is
	completed.

	The edges parameter specifies how the surface should be resized, and
	is one of the values of the resize_edge enum. Values not matching
	a variant of the enum will cause the invalid_resize_edge protocol error.
	The compositor may use this information to update the surface position
	for example when dragging the top left corner. The compositor may also
	use this information to adapt its behavior, e.g. choose an appropriate
	cursor image.
       */
	resize = #force_inline proc "contextless" (self : ^Xdg_Toplevel, seat : ^wl_seat, serial : u32, edges : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 6, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, seat, serial, edges)
	},

/* 
	Set a maximum size for the window.

	The client can specify a maximum size so that the compositor does
	not try to configure the window beyond this size.

	The width and height arguments are in window geometry coordinates.
	See xdg_surface.set_window_geometry.

	Values set in this way are double-buffered, see wl_surface.commit.

	The compositor can use this information to allow or disallow
	different states like maximize or fullscreen and draw accurate
	animations.

	Similarly, a tiling window manager may use this information to
	place and resize client windows in a more effective way.

	The client should not rely on the compositor to obey the maximum
	size. The compositor may decide to ignore the values set by the
	client and request a larger size.

	If never set, or a value of zero in the request, means that the
	client has no expected maximum size in the given dimension.
	As a result, a client wishing to reset the maximum size
	to an unspecified state can use zero for width and height in the
	request.

	Requesting a maximum size to be smaller than the minimum size of
	a surface is illegal and will result in an invalid_size error.

	The width and height must be greater than or equal to zero. Using
	strictly negative values for width or height will result in a
	invalid_size error.
       */
	set_max_size = #force_inline proc "contextless" (self : ^Xdg_Toplevel, width : i32, height : i32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 7, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, width, height)
	},

/* 
	Set a minimum size for the window.

	The client can specify a minimum size so that the compositor does
	not try to configure the window below this size.

	The width and height arguments are in window geometry coordinates.
	See xdg_surface.set_window_geometry.

	Values set in this way are double-buffered, see wl_surface.commit.

	The compositor can use this information to allow or disallow
	different states like maximize or fullscreen and draw accurate
	animations.

	Similarly, a tiling window manager may use this information to
	place and resize client windows in a more effective way.

	The client should not rely on the compositor to obey the minimum
	size. The compositor may decide to ignore the values set by the
	client and request a smaller size.

	If never set, or a value of zero in the request, means that the
	client has no expected minimum size in the given dimension.
	As a result, a client wishing to reset the minimum size
	to an unspecified state can use zero for width and height in the
	request.

	Requesting a minimum size to be larger than the maximum size of
	a surface is illegal and will result in an invalid_size error.

	The width and height must be greater than or equal to zero. Using
	strictly negative values for width and height will result in a
	invalid_size error.
       */
	set_min_size = #force_inline proc "contextless" (self : ^Xdg_Toplevel, width : i32, height : i32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 8, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, width, height)
	},

/* 
	Maximize the surface.

	After requesting that the surface should be maximized, the compositor
	will respond by emitting a configure event. Whether this configure
	actually sets the window maximized is subject to compositor policies.
	The client must then update its content, drawing in the configured
	state. The client must also acknowledge the configure when committing
	the new content (see ack_configure).

	It is up to the compositor to decide how and where to maximize the
	surface, for example which output and what region of the screen should
	be used.

	If the surface was already maximized, the compositor will still emit
	a configure event with the "maximized" state.

	If the surface is in a fullscreen state, this request has no direct
	effect. It may alter the state the surface is returned to when
	unmaximized unless overridden by the compositor.
       */
	set_maximized = #force_inline proc "contextless" (self : ^Xdg_Toplevel) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 9, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0)
	},

/* 
	Unmaximize the surface.

	After requesting that the surface should be unmaximized, the compositor
	will respond by emitting a configure event. Whether this actually
	un-maximizes the window is subject to compositor policies.
	If available and applicable, the compositor will include the window
	geometry dimensions the window had prior to being maximized in the
	configure event. The client must then update its content, drawing it in
	the configured state. The client must also acknowledge the configure
	when committing the new content (see ack_configure).

	It is up to the compositor to position the surface after it was
	unmaximized; usually the position the surface had before maximizing, if
	applicable.

	If the surface was already not maximized, the compositor will still
	emit a configure event without the "maximized" state.

	If the surface is in a fullscreen state, this request has no direct
	effect. It may alter the state the surface is returned to when
	unmaximized unless overridden by the compositor.
       */
	unset_maximized = #force_inline proc "contextless" (self : ^Xdg_Toplevel) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 10, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0)
	},

/* 
	Make the surface fullscreen.

	After requesting that the surface should be fullscreened, the
	compositor will respond by emitting a configure event. Whether the
	client is actually put into a fullscreen state is subject to compositor
	policies. The client must also acknowledge the configure when
	committing the new content (see ack_configure).

	The output passed by the request indicates the client's preference as
	to which display it should be set fullscreen on. If this value is NULL,
	it's up to the compositor to choose which display will be used to map
	this surface.

	If the surface doesn't cover the whole output, the compositor will
	position the surface in the center of the output and compensate with
	with border fill covering the rest of the output. The content of the
	border fill is undefined, but should be assumed to be in some way that
	attempts to blend into the surrounding area (e.g. solid black).

	If the fullscreened surface is not opaque, the compositor must make
	sure that other screen content not part of the same surface tree (made
	up of subsurfaces, popups or similarly coupled surfaces) are not
	visible below the fullscreened surface.
       */
	set_fullscreen = #force_inline proc "contextless" (self : ^Xdg_Toplevel, output : ^wl_output) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 11, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, output)
	},

/* 
	Make the surface no longer fullscreen.

	After requesting that the surface should be unfullscreened, the
	compositor will respond by emitting a configure event.
	Whether this actually removes the fullscreen state of the client is
	subject to compositor policies.

	Making a surface unfullscreen sets states for the surface based on the following:
	* the state(s) it may have had before becoming fullscreen
	* any state(s) decided by the compositor
	* any state(s) requested by the client while the surface was fullscreen

	The compositor may include the previous window geometry dimensions in
	the configure event, if applicable.

	The client must also acknowledge the configure when committing the new
	content (see ack_configure).
       */
	unset_fullscreen = #force_inline proc "contextless" (self : ^Xdg_Toplevel) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 12, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0)
	},

/* 
	Request that the compositor minimize your surface. There is no
	way to know if the surface is currently minimized, nor is there
	any way to unset minimization on this surface.

	If you are looking to throttle redrawing when minimized, please
	instead use the wl_surface.frame event for this, as this will
	also work with live previews on windows in Alt-Tab, Expose or
	similar compositor features.
       */
	set_minimized = #force_inline proc "contextless" (self : ^Xdg_Toplevel) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 13, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0)
	},

	add_listener = #force_inline proc "contextless" ( self : ^Xdg_Toplevel, 
			listener : ^xdg_toplevel_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}

Xdg_Popup :: struct {
	interface : Interface,
	type : ^xdg_popup,

	/* Private */
	request_messages : [3]Message,
	event_messages : [3]Message,
	using _methods : ^Xdg_Popup_Methods,
}

Xdg_Popup_Methods :: struct {
	using _ : GetSetters(Xdg_Popup),

/* 
	This destroys the popup. Explicitly destroying the xdg_popup
	object will also dismiss the popup, and unmap the surface.

	If this xdg_popup is not the "topmost" popup, the
	xdg_wm_base.not_the_topmost_popup protocol error will be sent.
       */
	destroy : proc "contextless" (self : ^Xdg_Popup),

/* 
	This request makes the created popup take an explicit grab. An explicit
	grab will be dismissed when the user dismisses the popup, or when the
	client destroys the xdg_popup. This can be done by the user clicking
	outside the surface, using the keyboard, or even locking the screen
	through closing the lid or a timeout.

	If the compositor denies the grab, the popup will be immediately
	dismissed.

	This request must be used in response to some sort of user action like a
	button press, key press, or touch down event. The serial number of the
	event should be passed as 'serial'.

	The parent of a grabbing popup must either be an xdg_toplevel surface or
	another xdg_popup with an explicit grab. If the parent is another
	xdg_popup it means that the popups are nested, with this popup now being
	the topmost popup.

	Nested popups must be destroyed in the reverse order they were created
	in, e.g. the only popup you are allowed to destroy at all times is the
	topmost one.

	When compositors choose to dismiss a popup, they may dismiss every
	nested grabbing popup as well. When a compositor dismisses popups, it
	will follow the same dismissing order as required from the client.

	If the topmost grabbing popup is destroyed, the grab will be returned to
	the parent of the popup, if that parent previously had an explicit grab.

	If the parent is a grabbing popup which has already been dismissed, this
	popup will be immediately dismissed. If the parent is a popup that did
	not take an explicit grab, an error will be raised.

	During a popup grab, the client owning the grab will receive pointer
	and touch events for all their surfaces as normal (similar to an
	"owner-events" grab in X11 parlance), while the top most grabbing popup
	will always have keyboard focus.
       */
	grab : proc "contextless" (self : ^Xdg_Popup, seat : ^wl_seat, serial : u32),

/* 
	Reposition an already-mapped popup. The popup will be placed given the
	details in the passed xdg_positioner object, and a
	xdg_popup.repositioned followed by xdg_popup.configure and
	xdg_surface.configure will be emitted in response. Any parameters set
	by the previous positioner will be discarded.

	The passed token will be sent in the corresponding
	xdg_popup.repositioned event. The new popup position will not take
	effect until the corresponding configure event is acknowledged by the
	client. See xdg_popup.repositioned for details. The token itself is
	opaque, and has no other special meaning.

	If multiple reposition requests are sent, the compositor may skip all
	but the last one.

	If the popup is repositioned in response to a configure event for its
	parent, the client should send an xdg_positioner.set_parent_configure
	and possibly an xdg_positioner.set_parent_size request to allow the
	compositor to properly constrain the popup.

	If the popup is repositioned together with a parent that is being
	resized, but not in response to a configure event, the client should
	send an xdg_positioner.set_parent_size request.
       */
	reposition : proc "contextless" (self : ^Xdg_Popup, positioner : ^xdg_positioner, token : u32),

	add_listener : proc "contextless" ( self : ^Xdg_Popup, listener : ^xdg_popup_listener, data : rawptr ) -> i32,
}

Populate_Xdg_Popup_Methods := Xdg_Popup_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Xdg_Popup, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Xdg_Popup) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Xdg_Popup) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
	This destroys the popup. Explicitly destroying the xdg_popup
	object will also dismiss the popup, and unmap the surface.

	If this xdg_popup is not the "topmost" popup, the
	xdg_wm_base.not_the_topmost_popup protocol error will be sent.
       */
	destroy = #force_inline proc "contextless" (self : ^Xdg_Popup) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), MARSHAL_FLAG_DESTROY)
	},

/* 
	This request makes the created popup take an explicit grab. An explicit
	grab will be dismissed when the user dismisses the popup, or when the
	client destroys the xdg_popup. This can be done by the user clicking
	outside the surface, using the keyboard, or even locking the screen
	through closing the lid or a timeout.

	If the compositor denies the grab, the popup will be immediately
	dismissed.

	This request must be used in response to some sort of user action like a
	button press, key press, or touch down event. The serial number of the
	event should be passed as 'serial'.

	The parent of a grabbing popup must either be an xdg_toplevel surface or
	another xdg_popup with an explicit grab. If the parent is another
	xdg_popup it means that the popups are nested, with this popup now being
	the topmost popup.

	Nested popups must be destroyed in the reverse order they were created
	in, e.g. the only popup you are allowed to destroy at all times is the
	topmost one.

	When compositors choose to dismiss a popup, they may dismiss every
	nested grabbing popup as well. When a compositor dismisses popups, it
	will follow the same dismissing order as required from the client.

	If the topmost grabbing popup is destroyed, the grab will be returned to
	the parent of the popup, if that parent previously had an explicit grab.

	If the parent is a grabbing popup which has already been dismissed, this
	popup will be immediately dismissed. If the parent is a popup that did
	not take an explicit grab, an error will be raised.

	During a popup grab, the client owning the grab will receive pointer
	and touch events for all their surfaces as normal (similar to an
	"owner-events" grab in X11 parlance), while the top most grabbing popup
	will always have keyboard focus.
       */
	grab = #force_inline proc "contextless" (self : ^Xdg_Popup, seat : ^wl_seat, serial : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, seat, serial)
	},

/* 
	Reposition an already-mapped popup. The popup will be placed given the
	details in the passed xdg_positioner object, and a
	xdg_popup.repositioned followed by xdg_popup.configure and
	xdg_surface.configure will be emitted in response. Any parameters set
	by the previous positioner will be discarded.

	The passed token will be sent in the corresponding
	xdg_popup.repositioned event. The new popup position will not take
	effect until the corresponding configure event is acknowledged by the
	client. See xdg_popup.repositioned for details. The token itself is
	opaque, and has no other special meaning.

	If multiple reposition requests are sent, the compositor may skip all
	but the last one.

	If the popup is repositioned in response to a configure event for its
	parent, the client should send an xdg_positioner.set_parent_configure
	and possibly an xdg_positioner.set_parent_size request to allow the
	compositor to properly constrain the popup.

	If the popup is repositioned together with a parent that is being
	resized, but not in response to a configure event, the client should
	send an xdg_positioner.set_parent_size request.
       */
	reposition = #force_inline proc "contextless" (self : ^Xdg_Popup, positioner : ^xdg_positioner, token : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 2, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, positioner, token)
	},

	add_listener = #force_inline proc "contextless" ( self : ^Xdg_Popup, 
			listener : ^xdg_popup_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}
