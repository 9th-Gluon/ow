#+build linux
package wayland_odin

// Found 2 interfaces
/* cursor shape manager */
wp_cursor_shape_manager_v1 :: struct {}

/* cursor shape for a device */
wp_cursor_shape_device_v1 :: struct {}

wp_cursor_shape_manager_v1_set_user_data :: proc "contextless" ( wp_cursor_shape_manager_v1 : ^wp_cursor_shape_manager_v1, user_data : rawptr ) {
	Client.proxy.set_user_data(cast(^Proxy)wp_cursor_shape_manager_v1, user_data)
}
wp_cursor_shape_manager_v1_get_user_data :: proc "contextless" ( wp_cursor_shape_manager_v1 : ^wp_cursor_shape_manager_v1 ) -> rawptr {
	return Client.proxy.get_user_data( cast(^Proxy)wp_cursor_shape_manager_v1 )
}
wp_cursor_shape_manager_v1_get_version :: proc "contextless" (wp_cursor_shape_manager_v1 : ^wp_cursor_shape_manager_v1) -> u32 {
	return Client.proxy.get_version( cast(^Proxy)wp_cursor_shape_manager_v1 )
}

/* 
        Destroy the cursor shape manager.
       */
wp_cursor_shape_manager_v1_destroy :: proc "contextless" (wp_cursor_shape_manager_v1 : ^wp_cursor_shape_manager_v1) {
	Client.proxy.marshal_flags(cast(^Proxy)wp_cursor_shape_manager_v1, 0, nil, Client.proxy.get_version(cast(^Proxy)wp_cursor_shape_manager_v1), MARSHAL_FLAG_DESTROY)

}

/* 
        Obtain a wp_cursor_shape_device_v1 for a wl_pointer object.

        When the pointer capability is removed from the wl_seat, the
        wp_cursor_shape_device_v1 object becomes inert.
       */
wp_cursor_shape_manager_v1_get_pointer :: proc "contextless" (wp_cursor_shape_manager_v1 : ^wp_cursor_shape_manager_v1, pointer : ^wl_pointer) -> ^wp_cursor_shape_device_v1 {
	return cast(^wp_cursor_shape_device_v1) 	Client.proxy.marshal_flags(cast(^Proxy)wp_cursor_shape_manager_v1, 1, &Client.cursor_shape_v1.cursor_shape_device_v1.interface, Client.proxy.get_version(cast(^Proxy)wp_cursor_shape_manager_v1), 0, nil, pointer)

}

/* 
        Obtain a wp_cursor_shape_device_v1 for a zwp_tablet_tool_v2 object.

        When the zwp_tablet_tool_v2 is removed, the wp_cursor_shape_device_v1
        object becomes inert.
       */
wp_cursor_shape_manager_v1_get_tablet_tool_v2 :: proc "contextless" (wp_cursor_shape_manager_v1 : ^wp_cursor_shape_manager_v1, tablet_tool : ^zwp_tablet_tool_v2) -> ^wp_cursor_shape_device_v1 {
	return cast(^wp_cursor_shape_device_v1) 	Client.proxy.marshal_flags(cast(^Proxy)wp_cursor_shape_manager_v1, 2, &Client.cursor_shape_v1.cursor_shape_device_v1.interface, Client.proxy.get_version(cast(^Proxy)wp_cursor_shape_manager_v1), 0, nil, tablet_tool)

}
wp_cursor_shape_device_v1_set_user_data :: proc "contextless" ( wp_cursor_shape_device_v1 : ^wp_cursor_shape_device_v1, user_data : rawptr ) {
	Client.proxy.set_user_data(cast(^Proxy)wp_cursor_shape_device_v1, user_data)
}
wp_cursor_shape_device_v1_get_user_data :: proc "contextless" ( wp_cursor_shape_device_v1 : ^wp_cursor_shape_device_v1 ) -> rawptr {
	return Client.proxy.get_user_data( cast(^Proxy)wp_cursor_shape_device_v1 )
}
wp_cursor_shape_device_v1_get_version :: proc "contextless" (wp_cursor_shape_device_v1 : ^wp_cursor_shape_device_v1) -> u32 {
	return Client.proxy.get_version( cast(^Proxy)wp_cursor_shape_device_v1 )
}

/* 
        Destroy the cursor shape device.

        The device cursor shape remains unchanged.
       */
wp_cursor_shape_device_v1_destroy :: proc "contextless" (wp_cursor_shape_device_v1 : ^wp_cursor_shape_device_v1) {
	Client.proxy.marshal_flags(cast(^Proxy)wp_cursor_shape_device_v1, 0, nil, Client.proxy.get_version(cast(^Proxy)wp_cursor_shape_device_v1), MARSHAL_FLAG_DESTROY)

}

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
wp_cursor_shape_device_v1_set_shape :: proc "contextless" (wp_cursor_shape_device_v1 : ^wp_cursor_shape_device_v1, serial : u32, shape : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)wp_cursor_shape_device_v1, 1, nil, Client.proxy.get_version(cast(^Proxy)wp_cursor_shape_device_v1), 0, serial, shape)

}

/* 
        This enum describes cursor shapes.

        The names are taken from the CSS W3C specification:
        https://w3c.github.io/csswg-drafts/css-ui/#cursor
        with a few additions.

        Note that there are some groups of cursor shapes that are related:
        The first group is drag-and-drop cursors which are used to indicate
        the selected action during dnd operations. The second group is resize
        cursors which are used to indicate resizing and moving possibilities
        on window borders. It is recommended that the shapes in these groups
        should use visually compatible images and metaphors.
      */
CURSOR_SHAPE_V1_CURSOR_SHAPE_DEVICE_V1_SHAPE :: enum i32 {
	/* default cursor */
	DEFAULT	= 1,
	/* a context menu is available for the object under the cursor */
	CONTEXT_MENU	= 2,
	/* help is available for the object under the cursor */
	HELP	= 3,
	/* pointer that indicates a link or another interactive element */
	POINTER	= 4,
	/* progress indicator */
	PROGRESS	= 5,
	/* program is busy, user should wait */
	WAIT	= 6,
	/* a cell or set of cells may be selected */
	CELL	= 7,
	/* simple crosshair */
	CROSSHAIR	= 8,
	/* text may be selected */
	TEXT	= 9,
	/* vertical text may be selected */
	VERTICAL_TEXT	= 10,
	/* drag-and-drop: alias of/shortcut to something is to be created */
	ALIAS	= 11,
	/* drag-and-drop: something is to be copied */
	COPY	= 12,
	/* drag-and-drop: something is to be moved */
	MOVE	= 13,
	/* drag-and-drop: the dragged item cannot be dropped at the current cursor location */
	NO_DROP	= 14,
	/* drag-and-drop: the requested action will not be carried out */
	NOT_ALLOWED	= 15,
	/* drag-and-drop: something can be grabbed */
	GRAB	= 16,
	/* drag-and-drop: something is being grabbed */
	GRABBING	= 17,
	/* resizing: the east border is to be moved */
	E_RESIZE	= 18,
	/* resizing: the north border is to be moved */
	N_RESIZE	= 19,
	/* resizing: the north-east corner is to be moved */
	NE_RESIZE	= 20,
	/* resizing: the north-west corner is to be moved */
	NW_RESIZE	= 21,
	/* resizing: the south border is to be moved */
	S_RESIZE	= 22,
	/* resizing: the south-east corner is to be moved */
	SE_RESIZE	= 23,
	/* resizing: the south-west corner is to be moved */
	SW_RESIZE	= 24,
	/* resizing: the west border is to be moved */
	W_RESIZE	= 25,
	/* resizing: the east and west borders are to be moved */
	EW_RESIZE	= 26,
	/* resizing: the north and south borders are to be moved */
	NS_RESIZE	= 27,
	/* resizing: the north-east and south-west corners are to be moved */
	NESW_RESIZE	= 28,
	/* resizing: the north-west and south-east corners are to be moved */
	NWSE_RESIZE	= 29,
	/* resizing: that the item/column can be resized horizontally */
	COL_RESIZE	= 30,
	/* resizing: that the item/row can be resized vertically */
	ROW_RESIZE	= 31,
	/* something can be scrolled in any direction */
	ALL_SCROLL	= 32,
	/* something can be zoomed in */
	ZOOM_IN	= 33,
	/* something can be zoomed out */
	ZOOM_OUT	= 34,
	/* drag-and-drop: the user will select which action will be carried out (non-css value) */
	DND_ASK	= 35,
	/* resizing: something can be moved or resized in any direction (non-css value) */
	ALL_RESIZE	= 36,
}
CURSOR_SHAPE_V1_CURSOR_SHAPE_DEVICE_V1_ERROR :: enum i32 {
	/* the specified shape value is invalid */
	INVALID_SHAPE	= 1,
}
