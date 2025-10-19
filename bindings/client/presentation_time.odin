#+build linux
package wayland_odin

presentation_time_protocol :: struct {
	presentation : Wp_Presentation,
	presentation_feedback : Wp_Presentation_Feedback,

	/* [private] types */
	_types : [10]^Interface,
}

init_presentation_time :: proc ( presentation_time : ^presentation_time_protocol ) {
	Client.presentation_time = presentation_time

	presentation_time._types[0] = nil
	presentation_time._types[1] = nil
	presentation_time._types[2] = nil
	presentation_time._types[3] = nil
	presentation_time._types[4] = nil
	presentation_time._types[5] = nil
	presentation_time._types[6] = nil
	presentation_time._types[7] = &Client.wayland.surface.interface^
	presentation_time._types[8] = &Client.presentation_time.presentation_feedback.interface
	presentation_time._types[9] = &Client.wayland.output.interface^

	presentation_time.presentation.request_messages[0] = { "destroy", "", &presentation_time._types[0] }
	presentation_time.presentation.request_messages[1] = { "feedback", "on", &presentation_time._types[7] }

	presentation_time.presentation.event_messages[0] = { "clock_id", "u", &presentation_time._types[0] }

	presentation_time.presentation.interface = {
		"wp_presentation", 2,
		2, &presentation_time.presentation.request_messages[0],
		1, &presentation_time.presentation.event_messages[0],
	}


	presentation_time.presentation_feedback.event_messages[0] = { "sync_output", "o", &presentation_time._types[9] }
	presentation_time.presentation_feedback.event_messages[1] = { "presented", "uuuuuuu", &presentation_time._types[0] }
	presentation_time.presentation_feedback.event_messages[2] = { "discarded", "", &presentation_time._types[0] }

	presentation_time.presentation_feedback.interface = {
		"wp_presentation_feedback", 2,
		0, nil,
		3, &presentation_time.presentation_feedback.event_messages[0],
	}
	presentation_time.presentation._methods = &Populate_Wp_Presentation_Methods
	presentation_time.presentation_feedback._methods = &Populate_Wp_Presentation_Feedback_Methods
}

Wp_Presentation :: struct {
	interface : Interface,
	type : ^wp_presentation,

	/* Private */
	request_messages : [2]Message,
	event_messages : [1]Message,
	using _methods : ^Wp_Presentation_Methods,
}

Wp_Presentation_Methods :: struct {
	using _ : GetSetters(Wp_Presentation),

/* 
        Informs the server that the client will no longer be using
        this protocol object. Existing objects created by this object
        are not affected.
       */
	destroy : proc "contextless" (self : ^Wp_Presentation),

/* 
        Request presentation feedback for the current content submission
        on the given surface. This creates a new presentation_feedback
        object, which will deliver the feedback information once. If
        multiple presentation_feedback objects are created for the same
        submission, they will all deliver the same information.

        For details on what information is returned, see the
        presentation_feedback interface.
       */
	feedback : proc "contextless" (self : ^Wp_Presentation, surface : ^wl_surface) -> ^wp_presentation_feedback,

	add_listener : proc "contextless" ( self : ^Wp_Presentation, listener : ^wp_presentation_listener, data : rawptr ) -> i32,
}

Populate_Wp_Presentation_Methods := Wp_Presentation_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Wp_Presentation, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Wp_Presentation) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Wp_Presentation) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
        Informs the server that the client will no longer be using
        this protocol object. Existing objects created by this object
        are not affected.
       */
	destroy = #force_inline proc "contextless" (self : ^Wp_Presentation) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), MARSHAL_FLAG_DESTROY)
	},

/* 
        Request presentation feedback for the current content submission
        on the given surface. This creates a new presentation_feedback
        object, which will deliver the feedback information once. If
        multiple presentation_feedback objects are created for the same
        submission, they will all deliver the same information.

        For details on what information is returned, see the
        presentation_feedback interface.
       */
	feedback = #force_inline proc "contextless" (self : ^Wp_Presentation, surface : ^wl_surface) -> ^wp_presentation_feedback {
		Client.presentation_time.presentation_feedback.type = cast(^wp_presentation_feedback) 	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, &Client.presentation_time.presentation_feedback.interface, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, surface, nil)
		return Client.presentation_time.presentation_feedback.type
	},

	add_listener = #force_inline proc "contextless" ( self : ^Wp_Presentation, 
			listener : ^wp_presentation_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}

Wp_Presentation_Feedback :: struct {
	interface : Interface,
	type : ^wp_presentation_feedback,

	/* Private */
	event_messages : [3]Message,
	using _methods : ^Wp_Presentation_Feedback_Methods,
}

Wp_Presentation_Feedback_Methods :: struct {
	using _ : GetSetters(Wp_Presentation_Feedback),
	destroy : proc "contextless" ( self : ^Wp_Presentation_Feedback),

	add_listener : proc "contextless" ( self : ^Wp_Presentation_Feedback, listener : ^wp_presentation_feedback_listener, data : rawptr ) -> i32,
}

Populate_Wp_Presentation_Feedback_Methods := Wp_Presentation_Feedback_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Wp_Presentation_Feedback, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Wp_Presentation_Feedback) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Wp_Presentation_Feedback) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},
	destroy = proc "contextless" ( self : ^Wp_Presentation_Feedback) {
		Client.proxy.destroy(cast(^Proxy)self.type)
	},

	add_listener = #force_inline proc "contextless" ( self : ^Wp_Presentation_Feedback, 
			listener : ^wp_presentation_feedback_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}
