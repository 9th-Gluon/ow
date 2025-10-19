#+build linux
package wayland_odin

tablet_v2_protocol :: struct {
	tablet_manager_v2 : Zwp_Tablet_Manager_V2,
	tablet_seat_v2 : Zwp_Tablet_Seat_V2,
	tablet_tool_v2 : Zwp_Tablet_Tool_V2,
	tablet_v2 : Zwp_Tablet_V2,
	tablet_pad_ring_v2 : Zwp_Tablet_Pad_Ring_V2,
	tablet_pad_strip_v2 : Zwp_Tablet_Pad_Strip_V2,
	tablet_pad_group_v2 : Zwp_Tablet_Pad_Group_V2,
	tablet_pad_v2 : Zwp_Tablet_Pad_V2,
	tablet_pad_dial_v2 : Zwp_Tablet_Pad_Dial_V2,

	/* [private] types */
	_types : [12]^Interface,
}

init_tablet_v2 :: proc ( tablet_v2 : ^tablet_v2_protocol ) {
	Client.tablet_v2 = tablet_v2

	tablet_v2._types[0] = nil
	tablet_v2._types[1] = nil
	tablet_v2._types[2] = nil
	tablet_v2._types[3] = &Client.tablet_v2.tablet_seat_v2.interface
	tablet_v2._types[4] = &Client.wayland.seat.interface^
	tablet_v2._types[5] = &Client.tablet_v2.tablet_v2.interface
	tablet_v2._types[6] = &Client.tablet_v2.tablet_tool_v2.interface
	tablet_v2._types[7] = &Client.tablet_v2.tablet_pad_v2.interface
	tablet_v2._types[8] = &Client.tablet_v2.tablet_pad_ring_v2.interface
	tablet_v2._types[9] = &Client.tablet_v2.tablet_pad_strip_v2.interface
	tablet_v2._types[10] = &Client.tablet_v2.tablet_pad_dial_v2.interface
	tablet_v2._types[11] = &Client.tablet_v2.tablet_pad_group_v2.interface

	tablet_v2.tablet_manager_v2.request_messages[0] = { "get_tablet_seat", "no", &tablet_v2._types[3] }
	tablet_v2.tablet_manager_v2.request_messages[1] = { "destroy", "", &tablet_v2._types[0] }


	tablet_v2.tablet_manager_v2.interface = {
		"zwp_tablet_manager_v2", 2,
		2, &tablet_v2.tablet_manager_v2.request_messages[0],
		0, nil
	}

	tablet_v2.tablet_seat_v2.request_messages[0] = { "destroy", "", &tablet_v2._types[0] }

	tablet_v2.tablet_seat_v2.event_messages[0] = { "tablet_added", "n", &tablet_v2._types[5] }
	tablet_v2.tablet_seat_v2.event_messages[1] = { "tool_added", "n", &tablet_v2._types[6] }
	tablet_v2.tablet_seat_v2.event_messages[2] = { "pad_added", "n", &tablet_v2._types[7] }

	tablet_v2.tablet_seat_v2.interface = {
		"zwp_tablet_seat_v2", 2,
		1, &tablet_v2.tablet_seat_v2.request_messages[0],
		3, &tablet_v2.tablet_seat_v2.event_messages[0],
	}

	tablet_v2.tablet_tool_v2.request_messages[0] = { "set_cursor", "u?oii", &tablet_v2._types[0] }
	tablet_v2.tablet_tool_v2.request_messages[1] = { "destroy", "", &tablet_v2._types[0] }

	tablet_v2.tablet_tool_v2.event_messages[0] = { "type", "u", &tablet_v2._types[0] }
	tablet_v2.tablet_tool_v2.event_messages[1] = { "hardware_serial", "uu", &tablet_v2._types[0] }
	tablet_v2.tablet_tool_v2.event_messages[2] = { "hardware_id_wacom", "uu", &tablet_v2._types[0] }
	tablet_v2.tablet_tool_v2.event_messages[3] = { "capability", "u", &tablet_v2._types[0] }
	tablet_v2.tablet_tool_v2.event_messages[4] = { "done", "", &tablet_v2._types[0] }
	tablet_v2.tablet_tool_v2.event_messages[5] = { "removed", "", &tablet_v2._types[0] }
	tablet_v2.tablet_tool_v2.event_messages[6] = { "proximity_in", "uoo", &tablet_v2._types[0] }
	tablet_v2.tablet_tool_v2.event_messages[7] = { "proximity_out", "", &tablet_v2._types[0] }
	tablet_v2.tablet_tool_v2.event_messages[8] = { "down", "u", &tablet_v2._types[0] }
	tablet_v2.tablet_tool_v2.event_messages[9] = { "up", "", &tablet_v2._types[0] }
	tablet_v2.tablet_tool_v2.event_messages[10] = { "motion", "ff", &tablet_v2._types[0] }
	tablet_v2.tablet_tool_v2.event_messages[11] = { "pressure", "u", &tablet_v2._types[0] }
	tablet_v2.tablet_tool_v2.event_messages[12] = { "distance", "u", &tablet_v2._types[0] }
	tablet_v2.tablet_tool_v2.event_messages[13] = { "tilt", "ff", &tablet_v2._types[0] }
	tablet_v2.tablet_tool_v2.event_messages[14] = { "rotation", "f", &tablet_v2._types[0] }
	tablet_v2.tablet_tool_v2.event_messages[15] = { "slider", "i", &tablet_v2._types[0] }
	tablet_v2.tablet_tool_v2.event_messages[16] = { "wheel", "fi", &tablet_v2._types[0] }
	tablet_v2.tablet_tool_v2.event_messages[17] = { "button", "uuu", &tablet_v2._types[0] }
	tablet_v2.tablet_tool_v2.event_messages[18] = { "frame", "u", &tablet_v2._types[0] }

	tablet_v2.tablet_tool_v2.interface = {
		"zwp_tablet_tool_v2", 2,
		2, &tablet_v2.tablet_tool_v2.request_messages[0],
		19, &tablet_v2.tablet_tool_v2.event_messages[0],
	}

	tablet_v2.tablet_v2.request_messages[0] = { "destroy", "", &tablet_v2._types[0] }

	tablet_v2.tablet_v2.event_messages[0] = { "name", "s", &tablet_v2._types[0] }
	tablet_v2.tablet_v2.event_messages[1] = { "id", "uu", &tablet_v2._types[0] }
	tablet_v2.tablet_v2.event_messages[2] = { "path", "s", &tablet_v2._types[0] }
	tablet_v2.tablet_v2.event_messages[3] = { "done", "", &tablet_v2._types[0] }
	tablet_v2.tablet_v2.event_messages[4] = { "removed", "", &tablet_v2._types[0] }
	tablet_v2.tablet_v2.event_messages[5] = { "bustype", "2u", &tablet_v2._types[0] }

	tablet_v2.tablet_v2.interface = {
		"zwp_tablet_v2", 2,
		1, &tablet_v2.tablet_v2.request_messages[0],
		6, &tablet_v2.tablet_v2.event_messages[0],
	}

	tablet_v2.tablet_pad_ring_v2.request_messages[0] = { "set_feedback", "su", &tablet_v2._types[0] }
	tablet_v2.tablet_pad_ring_v2.request_messages[1] = { "destroy", "", &tablet_v2._types[0] }

	tablet_v2.tablet_pad_ring_v2.event_messages[0] = { "source", "u", &tablet_v2._types[0] }
	tablet_v2.tablet_pad_ring_v2.event_messages[1] = { "angle", "f", &tablet_v2._types[0] }
	tablet_v2.tablet_pad_ring_v2.event_messages[2] = { "stop", "", &tablet_v2._types[0] }
	tablet_v2.tablet_pad_ring_v2.event_messages[3] = { "frame", "u", &tablet_v2._types[0] }

	tablet_v2.tablet_pad_ring_v2.interface = {
		"zwp_tablet_pad_ring_v2", 2,
		2, &tablet_v2.tablet_pad_ring_v2.request_messages[0],
		4, &tablet_v2.tablet_pad_ring_v2.event_messages[0],
	}

	tablet_v2.tablet_pad_strip_v2.request_messages[0] = { "set_feedback", "su", &tablet_v2._types[0] }
	tablet_v2.tablet_pad_strip_v2.request_messages[1] = { "destroy", "", &tablet_v2._types[0] }

	tablet_v2.tablet_pad_strip_v2.event_messages[0] = { "source", "u", &tablet_v2._types[0] }
	tablet_v2.tablet_pad_strip_v2.event_messages[1] = { "position", "u", &tablet_v2._types[0] }
	tablet_v2.tablet_pad_strip_v2.event_messages[2] = { "stop", "", &tablet_v2._types[0] }
	tablet_v2.tablet_pad_strip_v2.event_messages[3] = { "frame", "u", &tablet_v2._types[0] }

	tablet_v2.tablet_pad_strip_v2.interface = {
		"zwp_tablet_pad_strip_v2", 2,
		2, &tablet_v2.tablet_pad_strip_v2.request_messages[0],
		4, &tablet_v2.tablet_pad_strip_v2.event_messages[0],
	}

	tablet_v2.tablet_pad_group_v2.request_messages[0] = { "destroy", "", &tablet_v2._types[0] }

	tablet_v2.tablet_pad_group_v2.event_messages[0] = { "buttons", "a", &tablet_v2._types[0] }
	tablet_v2.tablet_pad_group_v2.event_messages[1] = { "ring", "n", &tablet_v2._types[8] }
	tablet_v2.tablet_pad_group_v2.event_messages[2] = { "strip", "n", &tablet_v2._types[9] }
	tablet_v2.tablet_pad_group_v2.event_messages[3] = { "modes", "u", &tablet_v2._types[0] }
	tablet_v2.tablet_pad_group_v2.event_messages[4] = { "done", "", &tablet_v2._types[0] }
	tablet_v2.tablet_pad_group_v2.event_messages[5] = { "mode_switch", "uuu", &tablet_v2._types[0] }
	tablet_v2.tablet_pad_group_v2.event_messages[6] = { "dial", "2n", &tablet_v2._types[10] }

	tablet_v2.tablet_pad_group_v2.interface = {
		"zwp_tablet_pad_group_v2", 2,
		1, &tablet_v2.tablet_pad_group_v2.request_messages[0],
		7, &tablet_v2.tablet_pad_group_v2.event_messages[0],
	}

	tablet_v2.tablet_pad_v2.request_messages[0] = { "set_feedback", "usu", &tablet_v2._types[0] }
	tablet_v2.tablet_pad_v2.request_messages[1] = { "destroy", "", &tablet_v2._types[0] }

	tablet_v2.tablet_pad_v2.event_messages[0] = { "group", "n", &tablet_v2._types[11] }
	tablet_v2.tablet_pad_v2.event_messages[1] = { "path", "s", &tablet_v2._types[0] }
	tablet_v2.tablet_pad_v2.event_messages[2] = { "buttons", "u", &tablet_v2._types[0] }
	tablet_v2.tablet_pad_v2.event_messages[3] = { "done", "", &tablet_v2._types[0] }
	tablet_v2.tablet_pad_v2.event_messages[4] = { "button", "uuu", &tablet_v2._types[0] }
	tablet_v2.tablet_pad_v2.event_messages[5] = { "enter", "uoo", &tablet_v2._types[0] }
	tablet_v2.tablet_pad_v2.event_messages[6] = { "leave", "uo", &tablet_v2._types[0] }
	tablet_v2.tablet_pad_v2.event_messages[7] = { "removed", "", &tablet_v2._types[0] }

	tablet_v2.tablet_pad_v2.interface = {
		"zwp_tablet_pad_v2", 2,
		2, &tablet_v2.tablet_pad_v2.request_messages[0],
		8, &tablet_v2.tablet_pad_v2.event_messages[0],
	}

	tablet_v2.tablet_pad_dial_v2.request_messages[0] = { "set_feedback", "su", &tablet_v2._types[0] }
	tablet_v2.tablet_pad_dial_v2.request_messages[1] = { "destroy", "", &tablet_v2._types[0] }

	tablet_v2.tablet_pad_dial_v2.event_messages[0] = { "delta", "i", &tablet_v2._types[0] }
	tablet_v2.tablet_pad_dial_v2.event_messages[1] = { "frame", "u", &tablet_v2._types[0] }

	tablet_v2.tablet_pad_dial_v2.interface = {
		"zwp_tablet_pad_dial_v2", 2,
		2, &tablet_v2.tablet_pad_dial_v2.request_messages[0],
		2, &tablet_v2.tablet_pad_dial_v2.event_messages[0],
	}
	tablet_v2.tablet_manager_v2._methods = &Populate_Zwp_Tablet_Manager_V2_Methods
	tablet_v2.tablet_seat_v2._methods = &Populate_Zwp_Tablet_Seat_V2_Methods
	tablet_v2.tablet_tool_v2._methods = &Populate_Zwp_Tablet_Tool_V2_Methods
	tablet_v2.tablet_v2._methods = &Populate_Zwp_Tablet_V2_Methods
	tablet_v2.tablet_pad_ring_v2._methods = &Populate_Zwp_Tablet_Pad_Ring_V2_Methods
	tablet_v2.tablet_pad_strip_v2._methods = &Populate_Zwp_Tablet_Pad_Strip_V2_Methods
	tablet_v2.tablet_pad_group_v2._methods = &Populate_Zwp_Tablet_Pad_Group_V2_Methods
	tablet_v2.tablet_pad_v2._methods = &Populate_Zwp_Tablet_Pad_V2_Methods
	tablet_v2.tablet_pad_dial_v2._methods = &Populate_Zwp_Tablet_Pad_Dial_V2_Methods
}

Zwp_Tablet_Manager_V2 :: struct {
	interface : Interface,
	type : ^zwp_tablet_manager_v2,

	/* Private */
	request_messages : [2]Message,
	using _methods : ^Zwp_Tablet_Manager_V2_Methods,
}

Zwp_Tablet_Manager_V2_Methods :: struct {
	using _ : GetSetters(Zwp_Tablet_Manager_V2),

/* 
	Get the wp_tablet_seat object for the given seat. This object
	provides access to all graphics tablets in this seat.
       */
	get_tablet_seat : proc "contextless" (self : ^Zwp_Tablet_Manager_V2, seat : ^wl_seat) -> ^zwp_tablet_seat_v2,

/* 
	Destroy the wp_tablet_manager object. Objects created from this
	object are unaffected and should be destroyed separately.
       */
	destroy : proc "contextless" (self : ^Zwp_Tablet_Manager_V2),
}

Populate_Zwp_Tablet_Manager_V2_Methods := Zwp_Tablet_Manager_V2_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Zwp_Tablet_Manager_V2, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Zwp_Tablet_Manager_V2) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Zwp_Tablet_Manager_V2) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
	Get the wp_tablet_seat object for the given seat. This object
	provides access to all graphics tablets in this seat.
       */
	get_tablet_seat = #force_inline proc "contextless" (self : ^Zwp_Tablet_Manager_V2, seat : ^wl_seat) -> ^zwp_tablet_seat_v2 {
		Client.tablet_v2.tablet_seat_v2.type = cast(^zwp_tablet_seat_v2) 	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, &Client.tablet_v2.tablet_seat_v2.interface, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, nil, seat)
		return Client.tablet_v2.tablet_seat_v2.type
	},

/* 
	Destroy the wp_tablet_manager object. Objects created from this
	object are unaffected and should be destroyed separately.
       */
	destroy = #force_inline proc "contextless" (self : ^Zwp_Tablet_Manager_V2) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), MARSHAL_FLAG_DESTROY)
	},
}

Zwp_Tablet_Seat_V2 :: struct {
	interface : Interface,
	type : ^zwp_tablet_seat_v2,

	/* Private */
	request_messages : [1]Message,
	event_messages : [3]Message,
	using _methods : ^Zwp_Tablet_Seat_V2_Methods,
}

Zwp_Tablet_Seat_V2_Methods :: struct {
	using _ : GetSetters(Zwp_Tablet_Seat_V2),

/* 
	Destroy the wp_tablet_seat object. Objects created from this
	object are unaffected and should be destroyed separately.
       */
	destroy : proc "contextless" (self : ^Zwp_Tablet_Seat_V2),

	add_listener : proc "contextless" ( self : ^Zwp_Tablet_Seat_V2, listener : ^zwp_tablet_seat_v2_listener, data : rawptr ) -> i32,
}

Populate_Zwp_Tablet_Seat_V2_Methods := Zwp_Tablet_Seat_V2_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Zwp_Tablet_Seat_V2, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Zwp_Tablet_Seat_V2) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Zwp_Tablet_Seat_V2) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
	Destroy the wp_tablet_seat object. Objects created from this
	object are unaffected and should be destroyed separately.
       */
	destroy = #force_inline proc "contextless" (self : ^Zwp_Tablet_Seat_V2) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), MARSHAL_FLAG_DESTROY)
	},

	add_listener = #force_inline proc "contextless" ( self : ^Zwp_Tablet_Seat_V2, 
			listener : ^zwp_tablet_seat_v2_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}

Zwp_Tablet_Tool_V2 :: struct {
	interface : Interface,
	type : ^zwp_tablet_tool_v2,

	/* Private */
	request_messages : [2]Message,
	event_messages : [19]Message,
	using _methods : ^Zwp_Tablet_Tool_V2_Methods,
}

Zwp_Tablet_Tool_V2_Methods :: struct {
	using _ : GetSetters(Zwp_Tablet_Tool_V2),

/* 
	Sets the surface of the cursor used for this tool on the given
	tablet. This request only takes effect if the tool is in proximity
	of one of the requesting client's surfaces or the surface parameter
	is the current pointer surface. If there was a previous surface set
	with this request it is replaced. If surface is NULL, the cursor
	image is hidden.

	The parameters hotspot_x and hotspot_y define the position of the
	pointer surface relative to the pointer location. Its top-left corner
	is always at (x, y) - (hotspot_x, hotspot_y), where (x, y) are the
	coordinates of the pointer location, in surface-local coordinates.

	On surface.attach requests to the pointer surface, hotspot_x and
	hotspot_y are decremented by the x and y parameters passed to the
	request. Attach must be confirmed by wl_surface.commit as usual.

	The hotspot can also be updated by passing the currently set pointer
	surface to this request with new values for hotspot_x and hotspot_y.

	The current and pending input regions of the wl_surface are cleared,
	and wl_surface.set_input_region is ignored until the wl_surface is no
	longer used as the cursor. When the use as a cursor ends, the current
	and pending input regions become undefined, and the wl_surface is
	unmapped.

	This request gives the surface the role of a wp_tablet_tool cursor. A
	surface may only ever be used as the cursor surface for one
	wp_tablet_tool. If the surface already has another role or has
	previously been used as cursor surface for a different tool, a
	protocol error is raised.
       */
	set_cursor : proc "contextless" (self : ^Zwp_Tablet_Tool_V2, serial : u32, surface : ^wl_surface, hotspot_x : i32, hotspot_y : i32),

/* 
	This destroys the client's resource for this tool object.
       */
	destroy : proc "contextless" (self : ^Zwp_Tablet_Tool_V2),

	add_listener : proc "contextless" ( self : ^Zwp_Tablet_Tool_V2, listener : ^zwp_tablet_tool_v2_listener, data : rawptr ) -> i32,
}

Populate_Zwp_Tablet_Tool_V2_Methods := Zwp_Tablet_Tool_V2_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Zwp_Tablet_Tool_V2, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Zwp_Tablet_Tool_V2) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Zwp_Tablet_Tool_V2) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
	Sets the surface of the cursor used for this tool on the given
	tablet. This request only takes effect if the tool is in proximity
	of one of the requesting client's surfaces or the surface parameter
	is the current pointer surface. If there was a previous surface set
	with this request it is replaced. If surface is NULL, the cursor
	image is hidden.

	The parameters hotspot_x and hotspot_y define the position of the
	pointer surface relative to the pointer location. Its top-left corner
	is always at (x, y) - (hotspot_x, hotspot_y), where (x, y) are the
	coordinates of the pointer location, in surface-local coordinates.

	On surface.attach requests to the pointer surface, hotspot_x and
	hotspot_y are decremented by the x and y parameters passed to the
	request. Attach must be confirmed by wl_surface.commit as usual.

	The hotspot can also be updated by passing the currently set pointer
	surface to this request with new values for hotspot_x and hotspot_y.

	The current and pending input regions of the wl_surface are cleared,
	and wl_surface.set_input_region is ignored until the wl_surface is no
	longer used as the cursor. When the use as a cursor ends, the current
	and pending input regions become undefined, and the wl_surface is
	unmapped.

	This request gives the surface the role of a wp_tablet_tool cursor. A
	surface may only ever be used as the cursor surface for one
	wp_tablet_tool. If the surface already has another role or has
	previously been used as cursor surface for a different tool, a
	protocol error is raised.
       */
	set_cursor = #force_inline proc "contextless" (self : ^Zwp_Tablet_Tool_V2, serial : u32, surface : ^wl_surface, hotspot_x : i32, hotspot_y : i32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, serial, surface, hotspot_x, hotspot_y)
	},

/* 
	This destroys the client's resource for this tool object.
       */
	destroy = #force_inline proc "contextless" (self : ^Zwp_Tablet_Tool_V2) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), MARSHAL_FLAG_DESTROY)
	},

	add_listener = #force_inline proc "contextless" ( self : ^Zwp_Tablet_Tool_V2, 
			listener : ^zwp_tablet_tool_v2_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}

Zwp_Tablet_V2 :: struct {
	interface : Interface,
	type : ^zwp_tablet_v2,

	/* Private */
	request_messages : [1]Message,
	event_messages : [6]Message,
	using _methods : ^Zwp_Tablet_V2_Methods,
}

Zwp_Tablet_V2_Methods :: struct {
	using _ : GetSetters(Zwp_Tablet_V2),

/* 
	This destroys the client's resource for this tablet object.
       */
	destroy : proc "contextless" (self : ^Zwp_Tablet_V2),

	add_listener : proc "contextless" ( self : ^Zwp_Tablet_V2, listener : ^zwp_tablet_v2_listener, data : rawptr ) -> i32,
}

Populate_Zwp_Tablet_V2_Methods := Zwp_Tablet_V2_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Zwp_Tablet_V2, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Zwp_Tablet_V2) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Zwp_Tablet_V2) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
	This destroys the client's resource for this tablet object.
       */
	destroy = #force_inline proc "contextless" (self : ^Zwp_Tablet_V2) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), MARSHAL_FLAG_DESTROY)
	},

	add_listener = #force_inline proc "contextless" ( self : ^Zwp_Tablet_V2, 
			listener : ^zwp_tablet_v2_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}

Zwp_Tablet_Pad_Ring_V2 :: struct {
	interface : Interface,
	type : ^zwp_tablet_pad_ring_v2,

	/* Private */
	request_messages : [2]Message,
	event_messages : [4]Message,
	using _methods : ^Zwp_Tablet_Pad_Ring_V2_Methods,
}

Zwp_Tablet_Pad_Ring_V2_Methods :: struct {
	using _ : GetSetters(Zwp_Tablet_Pad_Ring_V2),

/* 
	Request that the compositor use the provided feedback string
	associated with this ring. This request should be issued immediately
	after a wp_tablet_pad_group.mode_switch event from the corresponding
	group is received, or whenever the ring is mapped to a different
	action. See wp_tablet_pad_group.mode_switch for more details.

	Clients are encouraged to provide context-aware descriptions for
	the actions associated with the ring; compositors may use this
	information to offer visual feedback about the button layout
	(eg. on-screen displays).

	The provided string 'description' is a UTF-8 encoded string to be
	associated with this ring, and is considered user-visible; general
	internationalization rules apply.

	The serial argument will be that of the last
	wp_tablet_pad_group.mode_switch event received for the group of this
	ring. Requests providing other serials than the most recent one will be
	ignored.
       */
	set_feedback : proc "contextless" (self : ^Zwp_Tablet_Pad_Ring_V2, description : cstring, serial : u32),

/* 
	This destroys the client's resource for this ring object.
       */
	destroy : proc "contextless" (self : ^Zwp_Tablet_Pad_Ring_V2),

	add_listener : proc "contextless" ( self : ^Zwp_Tablet_Pad_Ring_V2, listener : ^zwp_tablet_pad_ring_v2_listener, data : rawptr ) -> i32,
}

Populate_Zwp_Tablet_Pad_Ring_V2_Methods := Zwp_Tablet_Pad_Ring_V2_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Zwp_Tablet_Pad_Ring_V2, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Zwp_Tablet_Pad_Ring_V2) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Zwp_Tablet_Pad_Ring_V2) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
	Request that the compositor use the provided feedback string
	associated with this ring. This request should be issued immediately
	after a wp_tablet_pad_group.mode_switch event from the corresponding
	group is received, or whenever the ring is mapped to a different
	action. See wp_tablet_pad_group.mode_switch for more details.

	Clients are encouraged to provide context-aware descriptions for
	the actions associated with the ring; compositors may use this
	information to offer visual feedback about the button layout
	(eg. on-screen displays).

	The provided string 'description' is a UTF-8 encoded string to be
	associated with this ring, and is considered user-visible; general
	internationalization rules apply.

	The serial argument will be that of the last
	wp_tablet_pad_group.mode_switch event received for the group of this
	ring. Requests providing other serials than the most recent one will be
	ignored.
       */
	set_feedback = #force_inline proc "contextless" (self : ^Zwp_Tablet_Pad_Ring_V2, description : cstring, serial : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, description, serial)
	},

/* 
	This destroys the client's resource for this ring object.
       */
	destroy = #force_inline proc "contextless" (self : ^Zwp_Tablet_Pad_Ring_V2) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), MARSHAL_FLAG_DESTROY)
	},

	add_listener = #force_inline proc "contextless" ( self : ^Zwp_Tablet_Pad_Ring_V2, 
			listener : ^zwp_tablet_pad_ring_v2_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}

Zwp_Tablet_Pad_Strip_V2 :: struct {
	interface : Interface,
	type : ^zwp_tablet_pad_strip_v2,

	/* Private */
	request_messages : [2]Message,
	event_messages : [4]Message,
	using _methods : ^Zwp_Tablet_Pad_Strip_V2_Methods,
}

Zwp_Tablet_Pad_Strip_V2_Methods :: struct {
	using _ : GetSetters(Zwp_Tablet_Pad_Strip_V2),

/* 
	Requests the compositor to use the provided feedback string
	associated with this strip. This request should be issued immediately
	after a wp_tablet_pad_group.mode_switch event from the corresponding
	group is received, or whenever the strip is mapped to a different
	action. See wp_tablet_pad_group.mode_switch for more details.

	Clients are encouraged to provide context-aware descriptions for
	the actions associated with the strip, and compositors may use this
	information to offer visual feedback about the button layout
	(eg. on-screen displays).

	The provided string 'description' is a UTF-8 encoded string to be
	associated with this ring, and is considered user-visible; general
	internationalization rules apply.

	The serial argument will be that of the last
	wp_tablet_pad_group.mode_switch event received for the group of this
	strip. Requests providing other serials than the most recent one will be
	ignored.
       */
	set_feedback : proc "contextless" (self : ^Zwp_Tablet_Pad_Strip_V2, description : cstring, serial : u32),

/* 
	This destroys the client's resource for this strip object.
       */
	destroy : proc "contextless" (self : ^Zwp_Tablet_Pad_Strip_V2),

	add_listener : proc "contextless" ( self : ^Zwp_Tablet_Pad_Strip_V2, listener : ^zwp_tablet_pad_strip_v2_listener, data : rawptr ) -> i32,
}

Populate_Zwp_Tablet_Pad_Strip_V2_Methods := Zwp_Tablet_Pad_Strip_V2_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Zwp_Tablet_Pad_Strip_V2, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Zwp_Tablet_Pad_Strip_V2) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Zwp_Tablet_Pad_Strip_V2) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
	Requests the compositor to use the provided feedback string
	associated with this strip. This request should be issued immediately
	after a wp_tablet_pad_group.mode_switch event from the corresponding
	group is received, or whenever the strip is mapped to a different
	action. See wp_tablet_pad_group.mode_switch for more details.

	Clients are encouraged to provide context-aware descriptions for
	the actions associated with the strip, and compositors may use this
	information to offer visual feedback about the button layout
	(eg. on-screen displays).

	The provided string 'description' is a UTF-8 encoded string to be
	associated with this ring, and is considered user-visible; general
	internationalization rules apply.

	The serial argument will be that of the last
	wp_tablet_pad_group.mode_switch event received for the group of this
	strip. Requests providing other serials than the most recent one will be
	ignored.
       */
	set_feedback = #force_inline proc "contextless" (self : ^Zwp_Tablet_Pad_Strip_V2, description : cstring, serial : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, description, serial)
	},

/* 
	This destroys the client's resource for this strip object.
       */
	destroy = #force_inline proc "contextless" (self : ^Zwp_Tablet_Pad_Strip_V2) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), MARSHAL_FLAG_DESTROY)
	},

	add_listener = #force_inline proc "contextless" ( self : ^Zwp_Tablet_Pad_Strip_V2, 
			listener : ^zwp_tablet_pad_strip_v2_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}

Zwp_Tablet_Pad_Group_V2 :: struct {
	interface : Interface,
	type : ^zwp_tablet_pad_group_v2,

	/* Private */
	request_messages : [1]Message,
	event_messages : [7]Message,
	using _methods : ^Zwp_Tablet_Pad_Group_V2_Methods,
}

Zwp_Tablet_Pad_Group_V2_Methods :: struct {
	using _ : GetSetters(Zwp_Tablet_Pad_Group_V2),

/* 
	Destroy the wp_tablet_pad_group object. Objects created from this object
	are unaffected and should be destroyed separately.
       */
	destroy : proc "contextless" (self : ^Zwp_Tablet_Pad_Group_V2),

	add_listener : proc "contextless" ( self : ^Zwp_Tablet_Pad_Group_V2, listener : ^zwp_tablet_pad_group_v2_listener, data : rawptr ) -> i32,
}

Populate_Zwp_Tablet_Pad_Group_V2_Methods := Zwp_Tablet_Pad_Group_V2_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Zwp_Tablet_Pad_Group_V2, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Zwp_Tablet_Pad_Group_V2) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Zwp_Tablet_Pad_Group_V2) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
	Destroy the wp_tablet_pad_group object. Objects created from this object
	are unaffected and should be destroyed separately.
       */
	destroy = #force_inline proc "contextless" (self : ^Zwp_Tablet_Pad_Group_V2) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), MARSHAL_FLAG_DESTROY)
	},

	add_listener = #force_inline proc "contextless" ( self : ^Zwp_Tablet_Pad_Group_V2, 
			listener : ^zwp_tablet_pad_group_v2_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}

Zwp_Tablet_Pad_V2 :: struct {
	interface : Interface,
	type : ^zwp_tablet_pad_v2,

	/* Private */
	request_messages : [2]Message,
	event_messages : [8]Message,
	using _methods : ^Zwp_Tablet_Pad_V2_Methods,
}

Zwp_Tablet_Pad_V2_Methods :: struct {
	using _ : GetSetters(Zwp_Tablet_Pad_V2),

/* 
	Requests the compositor to use the provided feedback string
	associated with this button. This request should be issued immediately
	after a wp_tablet_pad_group.mode_switch event from the corresponding
	group is received, or whenever a button is mapped to a different
	action. See wp_tablet_pad_group.mode_switch for more details.

	Clients are encouraged to provide context-aware descriptions for
	the actions associated with each button, and compositors may use
	this information to offer visual feedback on the button layout
	(e.g. on-screen displays).

	Button indices start at 0. Setting the feedback string on a button
	that is reserved by the compositor (i.e. not belonging to any
	wp_tablet_pad_group) does not generate an error but the compositor
	is free to ignore the request.

	The provided string 'description' is a UTF-8 encoded string to be
	associated with this ring, and is considered user-visible; general
	internationalization rules apply.

	The serial argument will be that of the last
	wp_tablet_pad_group.mode_switch event received for the group of this
	button. Requests providing other serials than the most recent one will
	be ignored.
       */
	set_feedback : proc "contextless" (self : ^Zwp_Tablet_Pad_V2, button : u32, description : cstring, serial : u32),

/* 
	Destroy the wp_tablet_pad object. Objects created from this object
	are unaffected and should be destroyed separately.
       */
	destroy : proc "contextless" (self : ^Zwp_Tablet_Pad_V2),

	add_listener : proc "contextless" ( self : ^Zwp_Tablet_Pad_V2, listener : ^zwp_tablet_pad_v2_listener, data : rawptr ) -> i32,
}

Populate_Zwp_Tablet_Pad_V2_Methods := Zwp_Tablet_Pad_V2_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Zwp_Tablet_Pad_V2, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Zwp_Tablet_Pad_V2) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Zwp_Tablet_Pad_V2) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
	Requests the compositor to use the provided feedback string
	associated with this button. This request should be issued immediately
	after a wp_tablet_pad_group.mode_switch event from the corresponding
	group is received, or whenever a button is mapped to a different
	action. See wp_tablet_pad_group.mode_switch for more details.

	Clients are encouraged to provide context-aware descriptions for
	the actions associated with each button, and compositors may use
	this information to offer visual feedback on the button layout
	(e.g. on-screen displays).

	Button indices start at 0. Setting the feedback string on a button
	that is reserved by the compositor (i.e. not belonging to any
	wp_tablet_pad_group) does not generate an error but the compositor
	is free to ignore the request.

	The provided string 'description' is a UTF-8 encoded string to be
	associated with this ring, and is considered user-visible; general
	internationalization rules apply.

	The serial argument will be that of the last
	wp_tablet_pad_group.mode_switch event received for the group of this
	button. Requests providing other serials than the most recent one will
	be ignored.
       */
	set_feedback = #force_inline proc "contextless" (self : ^Zwp_Tablet_Pad_V2, button : u32, description : cstring, serial : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, button, description, serial)
	},

/* 
	Destroy the wp_tablet_pad object. Objects created from this object
	are unaffected and should be destroyed separately.
       */
	destroy = #force_inline proc "contextless" (self : ^Zwp_Tablet_Pad_V2) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), MARSHAL_FLAG_DESTROY)
	},

	add_listener = #force_inline proc "contextless" ( self : ^Zwp_Tablet_Pad_V2, 
			listener : ^zwp_tablet_pad_v2_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}

Zwp_Tablet_Pad_Dial_V2 :: struct {
	interface : Interface,
	type : ^zwp_tablet_pad_dial_v2,

	/* Private */
	request_messages : [2]Message,
	event_messages : [2]Message,
	using _methods : ^Zwp_Tablet_Pad_Dial_V2_Methods,
}

Zwp_Tablet_Pad_Dial_V2_Methods :: struct {
	using _ : GetSetters(Zwp_Tablet_Pad_Dial_V2),

/* 
	Requests the compositor to use the provided feedback string
	associated with this dial. This request should be issued immediately
	after a wp_tablet_pad_group.mode_switch event from the corresponding
	group is received, or whenever the dial is mapped to a different
	action. See wp_tablet_pad_group.mode_switch for more details.

	Clients are encouraged to provide context-aware descriptions for
	the actions associated with the dial, and compositors may use this
	information to offer visual feedback about the button layout
	(eg. on-screen displays).

	The provided string 'description' is a UTF-8 encoded string to be
	associated with this ring, and is considered user-visible; general
	internationalization rules apply.

	The serial argument will be that of the last
	wp_tablet_pad_group.mode_switch event received for the group of this
	dial. Requests providing other serials than the most recent one will be
	ignored.
       */
	set_feedback : proc "contextless" (self : ^Zwp_Tablet_Pad_Dial_V2, description : cstring, serial : u32),

/* 
	This destroys the client's resource for this dial object.
       */
	destroy : proc "contextless" (self : ^Zwp_Tablet_Pad_Dial_V2),

	add_listener : proc "contextless" ( self : ^Zwp_Tablet_Pad_Dial_V2, listener : ^zwp_tablet_pad_dial_v2_listener, data : rawptr ) -> i32,
}

Populate_Zwp_Tablet_Pad_Dial_V2_Methods := Zwp_Tablet_Pad_Dial_V2_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Zwp_Tablet_Pad_Dial_V2, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Zwp_Tablet_Pad_Dial_V2) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Zwp_Tablet_Pad_Dial_V2) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
	Requests the compositor to use the provided feedback string
	associated with this dial. This request should be issued immediately
	after a wp_tablet_pad_group.mode_switch event from the corresponding
	group is received, or whenever the dial is mapped to a different
	action. See wp_tablet_pad_group.mode_switch for more details.

	Clients are encouraged to provide context-aware descriptions for
	the actions associated with the dial, and compositors may use this
	information to offer visual feedback about the button layout
	(eg. on-screen displays).

	The provided string 'description' is a UTF-8 encoded string to be
	associated with this ring, and is considered user-visible; general
	internationalization rules apply.

	The serial argument will be that of the last
	wp_tablet_pad_group.mode_switch event received for the group of this
	dial. Requests providing other serials than the most recent one will be
	ignored.
       */
	set_feedback = #force_inline proc "contextless" (self : ^Zwp_Tablet_Pad_Dial_V2, description : cstring, serial : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, description, serial)
	},

/* 
	This destroys the client's resource for this dial object.
       */
	destroy = #force_inline proc "contextless" (self : ^Zwp_Tablet_Pad_Dial_V2) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), MARSHAL_FLAG_DESTROY)
	},

	add_listener = #force_inline proc "contextless" ( self : ^Zwp_Tablet_Pad_Dial_V2, 
			listener : ^zwp_tablet_pad_dial_v2_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}
