#+build linux
package wayland_odin

// Found 9 interfaces
/* controller object for graphic tablet devices */
zwp_tablet_manager_v2 :: struct {}

/* controller object for graphic tablet devices of a seat */
zwp_tablet_seat_v2 :: struct {}

/* a physical tablet tool */
zwp_tablet_tool_v2 :: struct {}

/* graphics tablet device */
zwp_tablet_v2 :: struct {}

/* pad ring */
zwp_tablet_pad_ring_v2 :: struct {}

/* pad strip */
zwp_tablet_pad_strip_v2 :: struct {}

/* a set of buttons, rings and strips */
zwp_tablet_pad_group_v2 :: struct {}

/* a set of buttons, rings, strips and dials */
zwp_tablet_pad_v2 :: struct {}

/* pad dial */
zwp_tablet_pad_dial_v2 :: struct {}

zwp_tablet_manager_v2_set_user_data :: proc "contextless" ( zwp_tablet_manager_v2 : ^zwp_tablet_manager_v2, user_data : rawptr ) {
	Client.proxy.set_user_data(cast(^Proxy)zwp_tablet_manager_v2, user_data)
}
zwp_tablet_manager_v2_get_user_data :: proc "contextless" ( zwp_tablet_manager_v2 : ^zwp_tablet_manager_v2 ) -> rawptr {
	return Client.proxy.get_user_data( cast(^Proxy)zwp_tablet_manager_v2 )
}
zwp_tablet_manager_v2_get_version :: proc "contextless" (zwp_tablet_manager_v2 : ^zwp_tablet_manager_v2) -> u32 {
	return Client.proxy.get_version( cast(^Proxy)zwp_tablet_manager_v2 )
}

/* 
	Get the wp_tablet_seat object for the given seat. This object
	provides access to all graphics tablets in this seat.
       */
zwp_tablet_manager_v2_get_tablet_seat :: proc "contextless" (zwp_tablet_manager_v2 : ^zwp_tablet_manager_v2, seat : ^wl_seat) -> ^zwp_tablet_seat_v2 {
	return cast(^zwp_tablet_seat_v2) 	Client.proxy.marshal_flags(cast(^Proxy)zwp_tablet_manager_v2, 0, &Client.tablet_v2.tablet_seat_v2.interface, Client.proxy.get_version(cast(^Proxy)zwp_tablet_manager_v2), 0, nil, seat)

}

/* 
	Destroy the wp_tablet_manager object. Objects created from this
	object are unaffected and should be destroyed separately.
       */
zwp_tablet_manager_v2_destroy :: proc "contextless" (zwp_tablet_manager_v2 : ^zwp_tablet_manager_v2) {
	Client.proxy.marshal_flags(cast(^Proxy)zwp_tablet_manager_v2, 1, nil, Client.proxy.get_version(cast(^Proxy)zwp_tablet_manager_v2), MARSHAL_FLAG_DESTROY)

}
zwp_tablet_seat_v2_set_user_data :: proc "contextless" ( zwp_tablet_seat_v2 : ^zwp_tablet_seat_v2, user_data : rawptr ) {
	Client.proxy.set_user_data(cast(^Proxy)zwp_tablet_seat_v2, user_data)
}
zwp_tablet_seat_v2_get_user_data :: proc "contextless" ( zwp_tablet_seat_v2 : ^zwp_tablet_seat_v2 ) -> rawptr {
	return Client.proxy.get_user_data( cast(^Proxy)zwp_tablet_seat_v2 )
}
zwp_tablet_seat_v2_get_version :: proc "contextless" (zwp_tablet_seat_v2 : ^zwp_tablet_seat_v2) -> u32 {
	return Client.proxy.get_version( cast(^Proxy)zwp_tablet_seat_v2 )
}

/* 
	Destroy the wp_tablet_seat object. Objects created from this
	object are unaffected and should be destroyed separately.
       */
zwp_tablet_seat_v2_destroy :: proc "contextless" (zwp_tablet_seat_v2 : ^zwp_tablet_seat_v2) {
	Client.proxy.marshal_flags(cast(^Proxy)zwp_tablet_seat_v2, 0, nil, Client.proxy.get_version(cast(^Proxy)zwp_tablet_seat_v2), MARSHAL_FLAG_DESTROY)

}

zwp_tablet_seat_v2_listener :: struct {
	/*    [new device notification]
	This event is sent whenever a new tablet becomes available on this
	seat. This event only provides the object id of the tablet, any
	static information about the tablet (device name, vid/pid, etc.) is
	sent through the wp_tablet interface.
       */
	tablet_added : proc "c" (data : rawptr, zwp_tablet_seat_v2 : ^zwp_tablet_seat_v2, id : u32),

	/*    [a new tool has been used with a tablet]
	This event is sent whenever a tool that has not previously been used
	with a tablet comes into use. This event only provides the object id
	of the tool; any static information about the tool (capabilities,
	type, etc.) is sent through the wp_tablet_tool interface.
       */
	tool_added : proc "c" (data : rawptr, zwp_tablet_seat_v2 : ^zwp_tablet_seat_v2, id : u32),

	/*    [new pad notification]
	This event is sent whenever a new pad is known to the system. Typically,
	pads are physically attached to tablets and a pad_added event is
	sent immediately after the wp_tablet_seat.tablet_added.
	However, some standalone pad devices logically attach to tablets at
	runtime, and the client must wait for wp_tablet_pad.enter to know
	the tablet a pad is attached to.

	This event only provides the object id of the pad. All further
	features (buttons, strips, rings) are sent through the wp_tablet_pad
	interface.
       */
	pad_added : proc "c" (data : rawptr, zwp_tablet_seat_v2 : ^zwp_tablet_seat_v2, id : u32),

}
zwp_tablet_seat_v2_add_listener :: proc "contextless" (zwp_tablet_seat_v2: ^zwp_tablet_seat_v2,
		listener : ^zwp_tablet_seat_v2_listener, data : rawptr) -> i32 {
	return Client.proxy.add_listener(cast(^Proxy)zwp_tablet_seat_v2,
		cast(^[^]Implementation)listener, data)
}
zwp_tablet_tool_v2_set_user_data :: proc "contextless" ( zwp_tablet_tool_v2 : ^zwp_tablet_tool_v2, user_data : rawptr ) {
	Client.proxy.set_user_data(cast(^Proxy)zwp_tablet_tool_v2, user_data)
}
zwp_tablet_tool_v2_get_user_data :: proc "contextless" ( zwp_tablet_tool_v2 : ^zwp_tablet_tool_v2 ) -> rawptr {
	return Client.proxy.get_user_data( cast(^Proxy)zwp_tablet_tool_v2 )
}
zwp_tablet_tool_v2_get_version :: proc "contextless" (zwp_tablet_tool_v2 : ^zwp_tablet_tool_v2) -> u32 {
	return Client.proxy.get_version( cast(^Proxy)zwp_tablet_tool_v2 )
}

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
zwp_tablet_tool_v2_set_cursor :: proc "contextless" (zwp_tablet_tool_v2 : ^zwp_tablet_tool_v2, serial : u32, surface : ^wl_surface, hotspot_x : i32, hotspot_y : i32) {
	Client.proxy.marshal_flags(cast(^Proxy)zwp_tablet_tool_v2, 0, nil, Client.proxy.get_version(cast(^Proxy)zwp_tablet_tool_v2), 0, serial, surface, hotspot_x, hotspot_y)

}

/* 
	This destroys the client's resource for this tool object.
       */
zwp_tablet_tool_v2_destroy :: proc "contextless" (zwp_tablet_tool_v2 : ^zwp_tablet_tool_v2) {
	Client.proxy.marshal_flags(cast(^Proxy)zwp_tablet_tool_v2, 1, nil, Client.proxy.get_version(cast(^Proxy)zwp_tablet_tool_v2), MARSHAL_FLAG_DESTROY)

}

zwp_tablet_tool_v2_listener :: struct {
	/*    [tool type]
	The tool type is the high-level type of the tool and usually decides
	the interaction expected from this tool.

	This event is sent in the initial burst of events before the
	wp_tablet_tool.done event.
       */
	type : proc "c" (data : rawptr, zwp_tablet_tool_v2 : ^zwp_tablet_tool_v2, tool_type : u32),

	/*    [unique hardware serial number of the tool]
	If the physical tool can be identified by a unique 64-bit serial
	number, this event notifies the client of this serial number.

	If multiple tablets are available in the same seat and the tool is
	uniquely identifiable by the serial number, that tool may move
	between tablets.

	Otherwise, if the tool has no serial number and this event is
	missing, the tool is tied to the tablet it first comes into
	proximity with. Even if the physical tool is used on multiple
	tablets, separate wp_tablet_tool objects will be created, one per
	tablet.

	This event is sent in the initial burst of events before the
	wp_tablet_tool.done event.
       */
	hardware_serial : proc "c" (data : rawptr, zwp_tablet_tool_v2 : ^zwp_tablet_tool_v2, hardware_serial_hi : u32, hardware_serial_lo : u32),

	/*    [hardware id notification in Wacom's format]
	This event notifies the client of a hardware id available on this tool.

	The hardware id is a device-specific 64-bit id that provides extra
	information about the tool in use, beyond the wl_tool.type
	enumeration. The format of the id is specific to tablets made by
	Wacom Inc. For example, the hardware id of a Wacom Grip
	Pen (a stylus) is 0x802.

	This event is sent in the initial burst of events before the
	wp_tablet_tool.done event.
       */
	hardware_id_wacom : proc "c" (data : rawptr, zwp_tablet_tool_v2 : ^zwp_tablet_tool_v2, hardware_id_hi : u32, hardware_id_lo : u32),

	/*    [tool capability notification]
	This event notifies the client of any capabilities of this tool,
	beyond the main set of x/y axes and tip up/down detection.

	One event is sent for each extra capability available on this tool.

	This event is sent in the initial burst of events before the
	wp_tablet_tool.done event.
       */
	capability : proc "c" (data : rawptr, zwp_tablet_tool_v2 : ^zwp_tablet_tool_v2, capability : u32),

	/*    [tool description events sequence complete]
	This event signals the end of the initial burst of descriptive
	events. A client may consider the static description of the tool to
	be complete and finalize initialization of the tool.
       */
	done : proc "c" (data : rawptr, zwp_tablet_tool_v2 : ^zwp_tablet_tool_v2),

	/*    [tool removed]
	This event is sent when the tool is removed from the system and will
	send no further events. Should the physical tool come back into
	proximity later, a new wp_tablet_tool object will be created.

	It is compositor-dependent when a tool is removed. A compositor may
	remove a tool on proximity out, tablet removal or any other reason.
	A compositor may also keep a tool alive until shutdown.

	If the tool is currently in proximity, a proximity_out event will be
	sent before the removed event. See wp_tablet_tool.proximity_out for
	the handling of any buttons logically down.

	When this event is received, the client must wp_tablet_tool.destroy
	the object.
       */
	removed : proc "c" (data : rawptr, zwp_tablet_tool_v2 : ^zwp_tablet_tool_v2),

	/*    [proximity in event]
	Notification that this tool is focused on a certain surface.

	This event can be received when the tool has moved from one surface to
	another, or when the tool has come back into proximity above the
	surface.

	If any button is logically down when the tool comes into proximity,
	the respective button event is sent after the proximity_in event but
	within the same frame as the proximity_in event.
       */
	proximity_in : proc "c" (data : rawptr, zwp_tablet_tool_v2 : ^zwp_tablet_tool_v2, serial : u32, tablet : ^zwp_tablet_v2, surface : ^wl_surface),

	/*    [proximity out event]
	Notification that this tool has either left proximity, or is no
	longer focused on a certain surface.

	When the tablet tool leaves proximity of the tablet, button release
	events are sent for each button that was held down at the time of
	leaving proximity. These events are sent before the proximity_out
	event but within the same wp_tablet.frame.

	If the tool stays within proximity of the tablet, but the focus
	changes from one surface to another, a button release event may not
	be sent until the button is actually released or the tool leaves the
	proximity of the tablet.
       */
	proximity_out : proc "c" (data : rawptr, zwp_tablet_tool_v2 : ^zwp_tablet_tool_v2),

	/*    [tablet tool is making contact]
	Sent whenever the tablet tool comes in contact with the surface of the
	tablet.

	If the tool is already in contact with the tablet when entering the
	input region, the client owning said region will receive a
	wp_tablet.proximity_in event, followed by a wp_tablet.down
	event and a wp_tablet.frame event.

	Note that this event describes logical contact, not physical
	contact. On some devices, a compositor may not consider a tool in
	logical contact until a minimum physical pressure threshold is
	exceeded.
       */
	down : proc "c" (data : rawptr, zwp_tablet_tool_v2 : ^zwp_tablet_tool_v2, serial : u32),

	/*    [tablet tool is no longer making contact]
	Sent whenever the tablet tool stops making contact with the surface of
	the tablet, or when the tablet tool moves out of the input region
	and the compositor grab (if any) is dismissed.

	If the tablet tool moves out of the input region while in contact
	with the surface of the tablet and the compositor does not have an
	ongoing grab on the surface, the client owning said region will
	receive a wp_tablet.up event, followed by a wp_tablet.proximity_out
	event and a wp_tablet.frame event. If the compositor has an ongoing
	grab on this device, this event sequence is sent whenever the grab
	is dismissed in the future.

	Note that this event describes logical contact, not physical
	contact. On some devices, a compositor may not consider a tool out
	of logical contact until physical pressure falls below a specific
	threshold.
       */
	up : proc "c" (data : rawptr, zwp_tablet_tool_v2 : ^zwp_tablet_tool_v2),

	/*    [motion event]
	Sent whenever a tablet tool moves.
       */
	motion : proc "c" (data : rawptr, zwp_tablet_tool_v2 : ^zwp_tablet_tool_v2, x : FIXED_T, y : FIXED_T),

	/*    [pressure change event]
	Sent whenever the pressure axis on a tool changes. The value of this
	event is normalized to a value between 0 and 65535.

	Note that pressure may be nonzero even when a tool is not in logical
	contact. See the down and up events for more details.
       */
	pressure : proc "c" (data : rawptr, zwp_tablet_tool_v2 : ^zwp_tablet_tool_v2, pressure : u32),

	/*    [distance change event]
	Sent whenever the distance axis on a tool changes. The value of this
	event is normalized to a value between 0 and 65535.

	Note that distance may be nonzero even when a tool is not in logical
	contact. See the down and up events for more details.
       */
	distance : proc "c" (data : rawptr, zwp_tablet_tool_v2 : ^zwp_tablet_tool_v2, distance : u32),

	/*    [tilt change event]
	Sent whenever one or both of the tilt axes on a tool change. Each tilt
	value is in degrees, relative to the z-axis of the tablet.
	The angle is positive when the top of a tool tilts along the
	positive x or y axis.
       */
	tilt : proc "c" (data : rawptr, zwp_tablet_tool_v2 : ^zwp_tablet_tool_v2, tilt_x : FIXED_T, tilt_y : FIXED_T),

	/*    [z-rotation change event]
	Sent whenever the z-rotation axis on the tool changes. The
	rotation value is in degrees clockwise from the tool's
	logical neutral position.
       */
	rotation : proc "c" (data : rawptr, zwp_tablet_tool_v2 : ^zwp_tablet_tool_v2, degrees : FIXED_T),

	/*    [Slider position change event]
	Sent whenever the slider position on the tool changes. The
	value is normalized between -65535 and 65535, with 0 as the logical
	neutral position of the slider.

	The slider is available on e.g. the Wacom Airbrush tool.
       */
	slider : proc "c" (data : rawptr, zwp_tablet_tool_v2 : ^zwp_tablet_tool_v2, position : i32),

	/*    [Wheel delta event]
	Sent whenever the wheel on the tool emits an event. This event
	contains two values for the same axis change. The degrees value is
	in the same orientation as the wl_pointer.vertical_scroll axis. The
	clicks value is in discrete logical clicks of the mouse wheel. This
	value may be zero if the movement of the wheel was less
	than one logical click.

	Clients should choose either value and avoid mixing degrees and
	clicks. The compositor may accumulate values smaller than a logical
	click and emulate click events when a certain threshold is met.
	Thus, wl_tablet_tool.wheel events with non-zero clicks values may
	have different degrees values.
       */
	wheel : proc "c" (data : rawptr, zwp_tablet_tool_v2 : ^zwp_tablet_tool_v2, degrees : FIXED_T, clicks : i32),

	/*    [button event]
	Sent whenever a button on the tool is pressed or released.

	If a button is held down when the tool moves in or out of proximity,
	button events are generated by the compositor. See
	wp_tablet_tool.proximity_in and wp_tablet_tool.proximity_out for
	details.
       */
	button : proc "c" (data : rawptr, zwp_tablet_tool_v2 : ^zwp_tablet_tool_v2, serial : u32, button : u32, state : u32),

	/*    [frame event]
	Marks the end of a series of axis and/or button updates from the
	tablet. The Wayland protocol requires axis updates to be sent
	sequentially, however all events within a frame should be considered
	one hardware event.
       */
	frame : proc "c" (data : rawptr, zwp_tablet_tool_v2 : ^zwp_tablet_tool_v2, time : u32),

}
zwp_tablet_tool_v2_add_listener :: proc "contextless" (zwp_tablet_tool_v2: ^zwp_tablet_tool_v2,
		listener : ^zwp_tablet_tool_v2_listener, data : rawptr) -> i32 {
	return Client.proxy.add_listener(cast(^Proxy)zwp_tablet_tool_v2,
		cast(^[^]Implementation)listener, data)
}

/* 
	Describes the physical type of a tool. The physical type of a tool
	generally defines its base usage.

	The mouse tool represents a mouse-shaped tool that is not a relative
	device but bound to the tablet's surface, providing absolute
	coordinates.

	The lens tool is a mouse-shaped tool with an attached lens to
	provide precision focus.
      */
TABLET_V2_TABLET_TOOL_V2_TYPE :: enum i32 {
	/* Pen */
	PEN	= 0x140,
	/* Eraser */
	ERASER	= 0x141,
	/* Brush */
	BRUSH	= 0x142,
	/* Pencil */
	PENCIL	= 0x143,
	/* Airbrush */
	AIRBRUSH	= 0x144,
	/* Finger */
	FINGER	= 0x145,
	/* Mouse */
	MOUSE	= 0x146,
	/* Lens */
	LENS	= 0x147,
}

/* 
	Describes extra capabilities on a tablet.

	Any tool must provide x and y values, extra axes are
	device-specific.
      */
TABLET_V2_TABLET_TOOL_V2_CAPABILITY :: enum i32 {
	/* Tilt axes */
	TILT	= 1,
	/* Pressure axis */
	PRESSURE	= 2,
	/* Distance axis */
	DISTANCE	= 3,
	/* Z-rotation axis */
	ROTATION	= 4,
	/* Slider axis */
	SLIDER	= 5,
	/* Wheel axis */
	WHEEL	= 6,
}

/* 
	Describes the physical state of a button that produced the button event.
      */
TABLET_V2_TABLET_TOOL_V2_BUTTON_STATE :: enum i32 {
	/* button is not pressed */
	RELEASED	= 0,
	/* button is pressed */
	PRESSED	= 1,
}
TABLET_V2_TABLET_TOOL_V2_ERROR :: enum i32 {
	/* given wl_surface has another role */
	ROLE	= 0,
}
zwp_tablet_v2_set_user_data :: proc "contextless" ( zwp_tablet_v2 : ^zwp_tablet_v2, user_data : rawptr ) {
	Client.proxy.set_user_data(cast(^Proxy)zwp_tablet_v2, user_data)
}
zwp_tablet_v2_get_user_data :: proc "contextless" ( zwp_tablet_v2 : ^zwp_tablet_v2 ) -> rawptr {
	return Client.proxy.get_user_data( cast(^Proxy)zwp_tablet_v2 )
}
zwp_tablet_v2_get_version :: proc "contextless" (zwp_tablet_v2 : ^zwp_tablet_v2) -> u32 {
	return Client.proxy.get_version( cast(^Proxy)zwp_tablet_v2 )
}

/* 
	This destroys the client's resource for this tablet object.
       */
zwp_tablet_v2_destroy :: proc "contextless" (zwp_tablet_v2 : ^zwp_tablet_v2) {
	Client.proxy.marshal_flags(cast(^Proxy)zwp_tablet_v2, 0, nil, Client.proxy.get_version(cast(^Proxy)zwp_tablet_v2), MARSHAL_FLAG_DESTROY)

}

zwp_tablet_v2_listener :: struct {
	/*    [tablet device name]
        A descriptive name for the tablet device.

	If the device has no descriptive name, this event is not sent.

	This event is sent in the initial burst of events before the
        wp_tablet.done event.
       */
	name : proc "c" (data : rawptr, zwp_tablet_v2 : ^zwp_tablet_v2, name : cstring),

	/*    [tablet device vendor/product id]
	The vendor and product IDs for the tablet device.

	The interpretation of the id depends on the wp_tablet.bustype.
	Prior to version v2 of this protocol, the id was implied to be a USB
	vendor and product ID. If no wp_tablet.bustype is sent, the ID
	is to be interpreted as USB vendor and product ID.

	If the device has no vendor/product ID, this event is not sent.
	This can happen for virtual devices or non-USB devices, for instance.

	This event is sent in the initial burst of events before the
	wp_tablet.done event.
       */
	id : proc "c" (data : rawptr, zwp_tablet_v2 : ^zwp_tablet_v2, vid : u32, pid : u32),

	/*    [path to the device]
	A system-specific device path that indicates which device is behind
	this wp_tablet. This information may be used to gather additional
	information about the device, e.g. through libwacom.

	A device may have more than one device path. If so, multiple
	wp_tablet.path events are sent. A device may be emulated and not
	have a device path, and in that case this event will not be sent.

	The format of the path is unspecified, it may be a device node, a
	sysfs path, or some other identifier. It is up to the client to
	identify the string provided.

	This event is sent in the initial burst of events before the
	wp_tablet.done event.
       */
	path : proc "c" (data : rawptr, zwp_tablet_v2 : ^zwp_tablet_v2, path : cstring),

	/*    [tablet description events sequence complete]
	This event is sent immediately to signal the end of the initial
	burst of descriptive events. A client may consider the static
	description of the tablet to be complete and finalize initialization
	of the tablet.
       */
	done : proc "c" (data : rawptr, zwp_tablet_v2 : ^zwp_tablet_v2),

	/*    [tablet removed event]
	Sent when the tablet has been removed from the system. When a tablet
	is removed, some tools may be removed.

	When this event is received, the client must wp_tablet.destroy
	the object.
       */
	removed : proc "c" (data : rawptr, zwp_tablet_v2 : ^zwp_tablet_v2),

	/*    [tablet device bus type]
	The bustype argument is one of the BUS_ defines in the Linux kernel's
	linux/input.h

	If the device has no known bustype or the bustype cannot be
	queried, this event is not sent.

	This event is sent in the initial burst of events before the
	wp_tablet.done event.
       */
	/* since 2 */
	bustype : proc "c" (data : rawptr, zwp_tablet_v2 : ^zwp_tablet_v2, bustype : u32),

}
zwp_tablet_v2_add_listener :: proc "contextless" (zwp_tablet_v2: ^zwp_tablet_v2,
		listener : ^zwp_tablet_v2_listener, data : rawptr) -> i32 {
	return Client.proxy.add_listener(cast(^Proxy)zwp_tablet_v2,
		cast(^[^]Implementation)listener, data)
}

/* 
	Describes the bus types this tablet is connected to.
      */
TABLET_V2_TABLET_V2_BUSTYPE :: enum i32 {
	/* USB */
	USB	= 3,
	/* Bluetooth */
	BLUETOOTH	= 5,
	/* Virtual */
	VIRTUAL	= 6,
	/* Serial */
	SERIAL	= 17,
	/* I2C */
	I2C	= 24,
}
zwp_tablet_pad_ring_v2_set_user_data :: proc "contextless" ( zwp_tablet_pad_ring_v2 : ^zwp_tablet_pad_ring_v2, user_data : rawptr ) {
	Client.proxy.set_user_data(cast(^Proxy)zwp_tablet_pad_ring_v2, user_data)
}
zwp_tablet_pad_ring_v2_get_user_data :: proc "contextless" ( zwp_tablet_pad_ring_v2 : ^zwp_tablet_pad_ring_v2 ) -> rawptr {
	return Client.proxy.get_user_data( cast(^Proxy)zwp_tablet_pad_ring_v2 )
}
zwp_tablet_pad_ring_v2_get_version :: proc "contextless" (zwp_tablet_pad_ring_v2 : ^zwp_tablet_pad_ring_v2) -> u32 {
	return Client.proxy.get_version( cast(^Proxy)zwp_tablet_pad_ring_v2 )
}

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
zwp_tablet_pad_ring_v2_set_feedback :: proc "contextless" (zwp_tablet_pad_ring_v2 : ^zwp_tablet_pad_ring_v2, description : cstring, serial : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)zwp_tablet_pad_ring_v2, 0, nil, Client.proxy.get_version(cast(^Proxy)zwp_tablet_pad_ring_v2), 0, description, serial)

}

/* 
	This destroys the client's resource for this ring object.
       */
zwp_tablet_pad_ring_v2_destroy :: proc "contextless" (zwp_tablet_pad_ring_v2 : ^zwp_tablet_pad_ring_v2) {
	Client.proxy.marshal_flags(cast(^Proxy)zwp_tablet_pad_ring_v2, 1, nil, Client.proxy.get_version(cast(^Proxy)zwp_tablet_pad_ring_v2), MARSHAL_FLAG_DESTROY)

}

zwp_tablet_pad_ring_v2_listener :: struct {
	/*    [ring event source]
	Source information for ring events.

	This event does not occur on its own. It is sent before a
	wp_tablet_pad_ring.frame event and carries the source information
	for all events within that frame.

	The source specifies how this event was generated. If the source is
	wp_tablet_pad_ring.source.finger, a wp_tablet_pad_ring.stop event
	will be sent when the user lifts the finger off the device.

	This event is optional. If the source is unknown for an interaction,
	no event is sent.
       */
	source : proc "c" (data : rawptr, zwp_tablet_pad_ring_v2 : ^zwp_tablet_pad_ring_v2, source : u32),

	/*    [angle changed]
	Sent whenever the angle on a ring changes.

	The angle is provided in degrees clockwise from the logical
	north of the ring in the pad's current rotation.
       */
	angle : proc "c" (data : rawptr, zwp_tablet_pad_ring_v2 : ^zwp_tablet_pad_ring_v2, degrees : FIXED_T),

	/*    [interaction stopped]
	Stop notification for ring events.

	For some wp_tablet_pad_ring.source types, a wp_tablet_pad_ring.stop
	event is sent to notify a client that the interaction with the ring
	has terminated. This enables the client to implement kinetic scrolling.
	See the wp_tablet_pad_ring.source documentation for information on
	when this event may be generated.

	Any wp_tablet_pad_ring.angle events with the same source after this
	event should be considered as the start of a new interaction.
       */
	stop : proc "c" (data : rawptr, zwp_tablet_pad_ring_v2 : ^zwp_tablet_pad_ring_v2),

	/*    [end of a ring event sequence]
	Indicates the end of a set of ring events that logically belong
	together. A client is expected to accumulate the data in all events
	within the frame before proceeding.

	All wp_tablet_pad_ring events before a wp_tablet_pad_ring.frame event belong
	logically together. For example, on termination of a finger interaction
	on a ring the compositor will send a wp_tablet_pad_ring.source event,
	a wp_tablet_pad_ring.stop event and a wp_tablet_pad_ring.frame event.

	A wp_tablet_pad_ring.frame event is sent for every logical event
	group, even if the group only contains a single wp_tablet_pad_ring
	event. Specifically, a client may get a sequence: angle, frame,
	angle, frame, etc.
       */
	frame : proc "c" (data : rawptr, zwp_tablet_pad_ring_v2 : ^zwp_tablet_pad_ring_v2, time : u32),

}
zwp_tablet_pad_ring_v2_add_listener :: proc "contextless" (zwp_tablet_pad_ring_v2: ^zwp_tablet_pad_ring_v2,
		listener : ^zwp_tablet_pad_ring_v2_listener, data : rawptr) -> i32 {
	return Client.proxy.add_listener(cast(^Proxy)zwp_tablet_pad_ring_v2,
		cast(^[^]Implementation)listener, data)
}

/* 
	Describes the source types for ring events. This indicates to the
	client how a ring event was physically generated; a client may
	adjust the user interface accordingly. For example, events
	from a "finger" source may trigger kinetic scrolling.
      */
TABLET_V2_TABLET_PAD_RING_V2_SOURCE :: enum i32 {
	/* finger */
	FINGER	= 1,
}
zwp_tablet_pad_strip_v2_set_user_data :: proc "contextless" ( zwp_tablet_pad_strip_v2 : ^zwp_tablet_pad_strip_v2, user_data : rawptr ) {
	Client.proxy.set_user_data(cast(^Proxy)zwp_tablet_pad_strip_v2, user_data)
}
zwp_tablet_pad_strip_v2_get_user_data :: proc "contextless" ( zwp_tablet_pad_strip_v2 : ^zwp_tablet_pad_strip_v2 ) -> rawptr {
	return Client.proxy.get_user_data( cast(^Proxy)zwp_tablet_pad_strip_v2 )
}
zwp_tablet_pad_strip_v2_get_version :: proc "contextless" (zwp_tablet_pad_strip_v2 : ^zwp_tablet_pad_strip_v2) -> u32 {
	return Client.proxy.get_version( cast(^Proxy)zwp_tablet_pad_strip_v2 )
}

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
zwp_tablet_pad_strip_v2_set_feedback :: proc "contextless" (zwp_tablet_pad_strip_v2 : ^zwp_tablet_pad_strip_v2, description : cstring, serial : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)zwp_tablet_pad_strip_v2, 0, nil, Client.proxy.get_version(cast(^Proxy)zwp_tablet_pad_strip_v2), 0, description, serial)

}

/* 
	This destroys the client's resource for this strip object.
       */
zwp_tablet_pad_strip_v2_destroy :: proc "contextless" (zwp_tablet_pad_strip_v2 : ^zwp_tablet_pad_strip_v2) {
	Client.proxy.marshal_flags(cast(^Proxy)zwp_tablet_pad_strip_v2, 1, nil, Client.proxy.get_version(cast(^Proxy)zwp_tablet_pad_strip_v2), MARSHAL_FLAG_DESTROY)

}

zwp_tablet_pad_strip_v2_listener :: struct {
	/*    [strip event source]
	Source information for strip events.

	This event does not occur on its own. It is sent before a
	wp_tablet_pad_strip.frame event and carries the source information
	for all events within that frame.

	The source specifies how this event was generated. If the source is
	wp_tablet_pad_strip.source.finger, a wp_tablet_pad_strip.stop event
	will be sent when the user lifts their finger off the device.

	This event is optional. If the source is unknown for an interaction,
	no event is sent.
       */
	source : proc "c" (data : rawptr, zwp_tablet_pad_strip_v2 : ^zwp_tablet_pad_strip_v2, source : u32),

	/*    [position changed]
	Sent whenever the position on a strip changes.

	The position is normalized to a range of [0, 65535], the 0-value
	represents the top-most and/or left-most position of the strip in
	the pad's current rotation.
       */
	position : proc "c" (data : rawptr, zwp_tablet_pad_strip_v2 : ^zwp_tablet_pad_strip_v2, position : u32),

	/*    [interaction stopped]
	Stop notification for strip events.

	For some wp_tablet_pad_strip.source types, a wp_tablet_pad_strip.stop
	event is sent to notify a client that the interaction with the strip
	has terminated. This enables the client to implement kinetic
	scrolling. See the wp_tablet_pad_strip.source documentation for
	information on when this event may be generated.

	Any wp_tablet_pad_strip.position events with the same source after this
	event should be considered as the start of a new interaction.
       */
	stop : proc "c" (data : rawptr, zwp_tablet_pad_strip_v2 : ^zwp_tablet_pad_strip_v2),

	/*    [end of a strip event sequence]
	Indicates the end of a set of events that represent one logical
	hardware strip event. A client is expected to accumulate the data
	in all events within the frame before proceeding.

	All wp_tablet_pad_strip events before a wp_tablet_pad_strip.frame event belong
	logically together. For example, on termination of a finger interaction
	on a strip the compositor will send a wp_tablet_pad_strip.source event,
	a wp_tablet_pad_strip.stop event and a wp_tablet_pad_strip.frame
	event.

	A wp_tablet_pad_strip.frame event is sent for every logical event
	group, even if the group only contains a single wp_tablet_pad_strip
	event. Specifically, a client may get a sequence: position, frame,
	position, frame, etc.
       */
	frame : proc "c" (data : rawptr, zwp_tablet_pad_strip_v2 : ^zwp_tablet_pad_strip_v2, time : u32),

}
zwp_tablet_pad_strip_v2_add_listener :: proc "contextless" (zwp_tablet_pad_strip_v2: ^zwp_tablet_pad_strip_v2,
		listener : ^zwp_tablet_pad_strip_v2_listener, data : rawptr) -> i32 {
	return Client.proxy.add_listener(cast(^Proxy)zwp_tablet_pad_strip_v2,
		cast(^[^]Implementation)listener, data)
}

/* 
	Describes the source types for strip events. This indicates to the
	client how a strip event was physically generated; a client may
	adjust the user interface accordingly. For example, events
	from a "finger" source may trigger kinetic scrolling.
      */
TABLET_V2_TABLET_PAD_STRIP_V2_SOURCE :: enum i32 {
	/* finger */
	FINGER	= 1,
}
zwp_tablet_pad_group_v2_set_user_data :: proc "contextless" ( zwp_tablet_pad_group_v2 : ^zwp_tablet_pad_group_v2, user_data : rawptr ) {
	Client.proxy.set_user_data(cast(^Proxy)zwp_tablet_pad_group_v2, user_data)
}
zwp_tablet_pad_group_v2_get_user_data :: proc "contextless" ( zwp_tablet_pad_group_v2 : ^zwp_tablet_pad_group_v2 ) -> rawptr {
	return Client.proxy.get_user_data( cast(^Proxy)zwp_tablet_pad_group_v2 )
}
zwp_tablet_pad_group_v2_get_version :: proc "contextless" (zwp_tablet_pad_group_v2 : ^zwp_tablet_pad_group_v2) -> u32 {
	return Client.proxy.get_version( cast(^Proxy)zwp_tablet_pad_group_v2 )
}

/* 
	Destroy the wp_tablet_pad_group object. Objects created from this object
	are unaffected and should be destroyed separately.
       */
zwp_tablet_pad_group_v2_destroy :: proc "contextless" (zwp_tablet_pad_group_v2 : ^zwp_tablet_pad_group_v2) {
	Client.proxy.marshal_flags(cast(^Proxy)zwp_tablet_pad_group_v2, 0, nil, Client.proxy.get_version(cast(^Proxy)zwp_tablet_pad_group_v2), MARSHAL_FLAG_DESTROY)

}

zwp_tablet_pad_group_v2_listener :: struct {
	/*    [buttons announced]
	Sent on wp_tablet_pad_group initialization to announce the available
	buttons in the group. Button indices start at 0, a button may only be
	in one group at a time.

	This event is first sent in the initial burst of events before the
	wp_tablet_pad_group.done event.

	Some buttons are reserved by the compositor. These buttons may not be
	assigned to any wp_tablet_pad_group. Compositors may broadcast this
	event in the case of changes to the mapping of these reserved buttons.
	If the compositor happens to reserve all buttons in a group, this event
	will be sent with an empty array.
       */
	buttons : proc "c" (data : rawptr, zwp_tablet_pad_group_v2 : ^zwp_tablet_pad_group_v2, buttons : ^Array),

	/*    [ring announced]
	Sent on wp_tablet_pad_group initialization to announce available rings.
	One event is sent for each ring available on this pad group.

	This event is sent in the initial burst of events before the
	wp_tablet_pad_group.done event.
       */
	ring : proc "c" (data : rawptr, zwp_tablet_pad_group_v2 : ^zwp_tablet_pad_group_v2, ring : u32),

	/*    [strip announced]
	Sent on wp_tablet_pad initialization to announce available strips.
	One event is sent for each strip available on this pad group.

	This event is sent in the initial burst of events before the
	wp_tablet_pad_group.done event.
       */
	strip : proc "c" (data : rawptr, zwp_tablet_pad_group_v2 : ^zwp_tablet_pad_group_v2, strip : u32),

	/*    [mode-switch ability announced]
	Sent on wp_tablet_pad_group initialization to announce that the pad
	group may switch between modes. A client may use a mode to store a
	specific configuration for buttons, rings and strips and use the
	wl_tablet_pad_group.mode_switch event to toggle between these
	configurations. Mode indices start at 0.

	Switching modes is compositor-dependent. See the
	wp_tablet_pad_group.mode_switch event for more details.

	This event is sent in the initial burst of events before the
	wp_tablet_pad_group.done event. This event is only sent when more than
	more than one mode is available.
       */
	modes : proc "c" (data : rawptr, zwp_tablet_pad_group_v2 : ^zwp_tablet_pad_group_v2, modes : u32),

	/*    [tablet group description events sequence complete]
	This event is sent immediately to signal the end of the initial
	burst of descriptive events. A client may consider the static
	description of the tablet to be complete and finalize initialization
	of the tablet group.
       */
	done : proc "c" (data : rawptr, zwp_tablet_pad_group_v2 : ^zwp_tablet_pad_group_v2),

	/*    [mode switch event]
	Notification that the mode was switched.

	A mode applies to all buttons, rings, strips and dials in a group
	simultaneously, but a client is not required to assign different actions
	for each mode. For example, a client may have mode-specific button
	mappings but map the ring to vertical scrolling in all modes. Mode
	indices start at 0.

	Switching modes is compositor-dependent. The compositor may provide
	visual cues to the user about the mode, e.g. by toggling LEDs on
	the tablet device. Mode-switching may be software-controlled or
	controlled by one or more physical buttons. For example, on a Wacom
	Intuos Pro, the button inside the ring may be assigned to switch
	between modes.

	The compositor will also send this event after wp_tablet_pad.enter on
	each group in order to notify of the current mode. Groups that only
	feature one mode will use mode=0 when emitting this event.

	If a button action in the new mode differs from the action in the
	previous mode, the client should immediately issue a
	wp_tablet_pad.set_feedback request for each changed button.

	If a ring, strip or dial action in the new mode differs from the action
	in the previous mode, the client should immediately issue a
	wp_tablet_ring.set_feedback, wp_tablet_strip.set_feedback or
	wp_tablet_dial.set_feedback request for each changed ring, strip or dial.
       */
	mode_switch : proc "c" (data : rawptr, zwp_tablet_pad_group_v2 : ^zwp_tablet_pad_group_v2, time : u32, serial : u32, mode : u32),

	/*    [dial announced]
	Sent on wp_tablet_pad initialization to announce available dials.
	One event is sent for each dial available on this pad group.

	This event is sent in the initial burst of events before the
	wp_tablet_pad_group.done event.
       */
	/* since 2 */
	dial : proc "c" (data : rawptr, zwp_tablet_pad_group_v2 : ^zwp_tablet_pad_group_v2, dial : u32),

}
zwp_tablet_pad_group_v2_add_listener :: proc "contextless" (zwp_tablet_pad_group_v2: ^zwp_tablet_pad_group_v2,
		listener : ^zwp_tablet_pad_group_v2_listener, data : rawptr) -> i32 {
	return Client.proxy.add_listener(cast(^Proxy)zwp_tablet_pad_group_v2,
		cast(^[^]Implementation)listener, data)
}
zwp_tablet_pad_v2_set_user_data :: proc "contextless" ( zwp_tablet_pad_v2 : ^zwp_tablet_pad_v2, user_data : rawptr ) {
	Client.proxy.set_user_data(cast(^Proxy)zwp_tablet_pad_v2, user_data)
}
zwp_tablet_pad_v2_get_user_data :: proc "contextless" ( zwp_tablet_pad_v2 : ^zwp_tablet_pad_v2 ) -> rawptr {
	return Client.proxy.get_user_data( cast(^Proxy)zwp_tablet_pad_v2 )
}
zwp_tablet_pad_v2_get_version :: proc "contextless" (zwp_tablet_pad_v2 : ^zwp_tablet_pad_v2) -> u32 {
	return Client.proxy.get_version( cast(^Proxy)zwp_tablet_pad_v2 )
}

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
zwp_tablet_pad_v2_set_feedback :: proc "contextless" (zwp_tablet_pad_v2 : ^zwp_tablet_pad_v2, button : u32, description : cstring, serial : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)zwp_tablet_pad_v2, 0, nil, Client.proxy.get_version(cast(^Proxy)zwp_tablet_pad_v2), 0, button, description, serial)

}

/* 
	Destroy the wp_tablet_pad object. Objects created from this object
	are unaffected and should be destroyed separately.
       */
zwp_tablet_pad_v2_destroy :: proc "contextless" (zwp_tablet_pad_v2 : ^zwp_tablet_pad_v2) {
	Client.proxy.marshal_flags(cast(^Proxy)zwp_tablet_pad_v2, 1, nil, Client.proxy.get_version(cast(^Proxy)zwp_tablet_pad_v2), MARSHAL_FLAG_DESTROY)

}

zwp_tablet_pad_v2_listener :: struct {
	/*    [group announced]
	Sent on wp_tablet_pad initialization to announce available groups.
	One event is sent for each pad group available.

	This event is sent in the initial burst of events before the
	wp_tablet_pad.done event. At least one group will be announced.
       */
	group : proc "c" (data : rawptr, zwp_tablet_pad_v2 : ^zwp_tablet_pad_v2, pad_group : u32),

	/*    [path to the device]
	A system-specific device path that indicates which device is behind
	this wp_tablet_pad. This information may be used to gather additional
	information about the device, e.g. through libwacom.

	The format of the path is unspecified, it may be a device node, a
	sysfs path, or some other identifier. It is up to the client to
	identify the string provided.

	This event is sent in the initial burst of events before the
	wp_tablet_pad.done event.
       */
	path : proc "c" (data : rawptr, zwp_tablet_pad_v2 : ^zwp_tablet_pad_v2, path : cstring),

	/*    [buttons announced]
	Sent on wp_tablet_pad initialization to announce the available
	buttons.

	This event is sent in the initial burst of events before the
	wp_tablet_pad.done event. This event is only sent when at least one
	button is available.
       */
	buttons : proc "c" (data : rawptr, zwp_tablet_pad_v2 : ^zwp_tablet_pad_v2, buttons : u32),

	/*    [pad description event sequence complete]
	This event signals the end of the initial burst of descriptive
	events. A client may consider the static description of the pad to
	be complete and finalize initialization of the pad.
       */
	done : proc "c" (data : rawptr, zwp_tablet_pad_v2 : ^zwp_tablet_pad_v2),

	/*    [physical button state]
	Sent whenever the physical state of a button changes.
       */
	button : proc "c" (data : rawptr, zwp_tablet_pad_v2 : ^zwp_tablet_pad_v2, time : u32, button : u32, state : u32),

	/*    [enter event]
	Notification that this pad is focused on the specified surface.
       */
	enter : proc "c" (data : rawptr, zwp_tablet_pad_v2 : ^zwp_tablet_pad_v2, serial : u32, tablet : ^zwp_tablet_v2, surface : ^wl_surface),

	/*    [leave event]
	Notification that this pad is no longer focused on the specified
	surface.
       */
	leave : proc "c" (data : rawptr, zwp_tablet_pad_v2 : ^zwp_tablet_pad_v2, serial : u32, surface : ^wl_surface),

	/*    [pad removed event]
	Sent when the pad has been removed from the system. When a tablet
	is removed its pad(s) will be removed too.

	When this event is received, the client must destroy all rings, strips
	and groups that were offered by this pad, and issue wp_tablet_pad.destroy
	the pad itself.
       */
	removed : proc "c" (data : rawptr, zwp_tablet_pad_v2 : ^zwp_tablet_pad_v2),

}
zwp_tablet_pad_v2_add_listener :: proc "contextless" (zwp_tablet_pad_v2: ^zwp_tablet_pad_v2,
		listener : ^zwp_tablet_pad_v2_listener, data : rawptr) -> i32 {
	return Client.proxy.add_listener(cast(^Proxy)zwp_tablet_pad_v2,
		cast(^[^]Implementation)listener, data)
}

/* 
	Describes the physical state of a button that caused the button
	event.
      */
TABLET_V2_TABLET_PAD_V2_BUTTON_STATE :: enum i32 {
	/* the button is not pressed */
	RELEASED	= 0,
	/* the button is pressed */
	PRESSED	= 1,
}
zwp_tablet_pad_dial_v2_set_user_data :: proc "contextless" ( zwp_tablet_pad_dial_v2 : ^zwp_tablet_pad_dial_v2, user_data : rawptr ) {
	Client.proxy.set_user_data(cast(^Proxy)zwp_tablet_pad_dial_v2, user_data)
}
zwp_tablet_pad_dial_v2_get_user_data :: proc "contextless" ( zwp_tablet_pad_dial_v2 : ^zwp_tablet_pad_dial_v2 ) -> rawptr {
	return Client.proxy.get_user_data( cast(^Proxy)zwp_tablet_pad_dial_v2 )
}
zwp_tablet_pad_dial_v2_get_version :: proc "contextless" (zwp_tablet_pad_dial_v2 : ^zwp_tablet_pad_dial_v2) -> u32 {
	return Client.proxy.get_version( cast(^Proxy)zwp_tablet_pad_dial_v2 )
}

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
zwp_tablet_pad_dial_v2_set_feedback :: proc "contextless" (zwp_tablet_pad_dial_v2 : ^zwp_tablet_pad_dial_v2, description : cstring, serial : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)zwp_tablet_pad_dial_v2, 0, nil, Client.proxy.get_version(cast(^Proxy)zwp_tablet_pad_dial_v2), 0, description, serial)

}

/* 
	This destroys the client's resource for this dial object.
       */
zwp_tablet_pad_dial_v2_destroy :: proc "contextless" (zwp_tablet_pad_dial_v2 : ^zwp_tablet_pad_dial_v2) {
	Client.proxy.marshal_flags(cast(^Proxy)zwp_tablet_pad_dial_v2, 1, nil, Client.proxy.get_version(cast(^Proxy)zwp_tablet_pad_dial_v2), MARSHAL_FLAG_DESTROY)

}

zwp_tablet_pad_dial_v2_listener :: struct {
	/*    [delta movement]
	Sent whenever the position on a dial changes.

	This event carries the wheel delta as multiples or fractions
	of 120 with each multiple of 120 representing one logical wheel detent.
	For example, an axis_value120 of 30 is one quarter of
	a logical wheel step in the positive direction, a value120 of
	-240 are two logical wheel steps in the negative direction within the
	same hardware event. See the wl_pointer.axis_value120 for more details.

	The value120 must not be zero.
       */
	delta : proc "c" (data : rawptr, zwp_tablet_pad_dial_v2 : ^zwp_tablet_pad_dial_v2, value120 : i32),

	/*    [end of a dial event sequence]
	Indicates the end of a set of events that represent one logical
	hardware dial event. A client is expected to accumulate the data
	in all events within the frame before proceeding.

	All wp_tablet_pad_dial events before a wp_tablet_pad_dial.frame event belong
	logically together.

	A wp_tablet_pad_dial.frame event is sent for every logical event
	group, even if the group only contains a single wp_tablet_pad_dial
	event. Specifically, a client may get a sequence: delta, frame,
	delta, frame, etc.
       */
	frame : proc "c" (data : rawptr, zwp_tablet_pad_dial_v2 : ^zwp_tablet_pad_dial_v2, time : u32),

}
zwp_tablet_pad_dial_v2_add_listener :: proc "contextless" (zwp_tablet_pad_dial_v2: ^zwp_tablet_pad_dial_v2,
		listener : ^zwp_tablet_pad_dial_v2_listener, data : rawptr) -> i32 {
	return Client.proxy.add_listener(cast(^Proxy)zwp_tablet_pad_dial_v2,
		cast(^[^]Implementation)listener, data)
}
