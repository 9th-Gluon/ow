#+build linux
package wayland_odin

linux_dmabuf_v1_protocol :: struct {
	linux_dmabuf_v1 : Zwp_Linux_Dmabuf_V1,
	linux_buffer_params_v1 : Zwp_Linux_Buffer_Params_V1,
	linux_dmabuf_feedback_v1 : Zwp_Linux_Dmabuf_Feedback_V1,

	/* [private] types */
	_types : [13]^Interface,
}

init_linux_dmabuf_v1 :: proc ( linux_dmabuf_v1 : ^linux_dmabuf_v1_protocol ) {
	Client.linux_dmabuf_v1 = linux_dmabuf_v1

	linux_dmabuf_v1._types[0] = nil
	linux_dmabuf_v1._types[1] = nil
	linux_dmabuf_v1._types[2] = nil
	linux_dmabuf_v1._types[3] = &Client.linux_dmabuf_v1.linux_buffer_params_v1.interface
	linux_dmabuf_v1._types[4] = &Client.linux_dmabuf_v1.linux_dmabuf_feedback_v1.interface
	linux_dmabuf_v1._types[5] = &Client.linux_dmabuf_v1.linux_dmabuf_feedback_v1.interface
	linux_dmabuf_v1._types[6] = &Client.wayland.surface.interface^
	linux_dmabuf_v1._types[7] = &Client.wayland.buffer.interface^
	linux_dmabuf_v1._types[8] = nil
	linux_dmabuf_v1._types[9] = nil
	linux_dmabuf_v1._types[10] = nil
	linux_dmabuf_v1._types[11] = nil
	linux_dmabuf_v1._types[12] = &Client.wayland.buffer.interface^

	linux_dmabuf_v1.linux_dmabuf_v1.request_messages[0] = { "destroy", "", &linux_dmabuf_v1._types[0] }
	linux_dmabuf_v1.linux_dmabuf_v1.request_messages[1] = { "create_params", "n", &linux_dmabuf_v1._types[3] }
	linux_dmabuf_v1.linux_dmabuf_v1.request_messages[2] = { "get_default_feedback", "4n", &linux_dmabuf_v1._types[4] }
	linux_dmabuf_v1.linux_dmabuf_v1.request_messages[3] = { "get_surface_feedback", "4no", &linux_dmabuf_v1._types[5] }

	linux_dmabuf_v1.linux_dmabuf_v1.event_messages[0] = { "format", "u", &linux_dmabuf_v1._types[0] }
	linux_dmabuf_v1.linux_dmabuf_v1.event_messages[1] = { "modifier", "3uuu", &linux_dmabuf_v1._types[0] }

	linux_dmabuf_v1.linux_dmabuf_v1.interface = {
		"zwp_linux_dmabuf_v1", 5,
		4, &linux_dmabuf_v1.linux_dmabuf_v1.request_messages[0],
		2, &linux_dmabuf_v1.linux_dmabuf_v1.event_messages[0],
	}

	linux_dmabuf_v1.linux_buffer_params_v1.request_messages[0] = { "destroy", "", &linux_dmabuf_v1._types[0] }
	linux_dmabuf_v1.linux_buffer_params_v1.request_messages[1] = { "add", "huuuuu", &linux_dmabuf_v1._types[0] }
	linux_dmabuf_v1.linux_buffer_params_v1.request_messages[2] = { "create", "iiuu", &linux_dmabuf_v1._types[0] }
	linux_dmabuf_v1.linux_buffer_params_v1.request_messages[3] = { "create_immed", "2niiuu", &linux_dmabuf_v1._types[7] }

	linux_dmabuf_v1.linux_buffer_params_v1.event_messages[0] = { "created", "n", &linux_dmabuf_v1._types[12] }
	linux_dmabuf_v1.linux_buffer_params_v1.event_messages[1] = { "failed", "", &linux_dmabuf_v1._types[0] }

	linux_dmabuf_v1.linux_buffer_params_v1.interface = {
		"zwp_linux_buffer_params_v1", 5,
		4, &linux_dmabuf_v1.linux_buffer_params_v1.request_messages[0],
		2, &linux_dmabuf_v1.linux_buffer_params_v1.event_messages[0],
	}

	linux_dmabuf_v1.linux_dmabuf_feedback_v1.request_messages[0] = { "destroy", "", &linux_dmabuf_v1._types[0] }

	linux_dmabuf_v1.linux_dmabuf_feedback_v1.event_messages[0] = { "done", "", &linux_dmabuf_v1._types[0] }
	linux_dmabuf_v1.linux_dmabuf_feedback_v1.event_messages[1] = { "format_table", "hu", &linux_dmabuf_v1._types[0] }
	linux_dmabuf_v1.linux_dmabuf_feedback_v1.event_messages[2] = { "main_device", "a", &linux_dmabuf_v1._types[0] }
	linux_dmabuf_v1.linux_dmabuf_feedback_v1.event_messages[3] = { "tranche_done", "", &linux_dmabuf_v1._types[0] }
	linux_dmabuf_v1.linux_dmabuf_feedback_v1.event_messages[4] = { "tranche_target_device", "a", &linux_dmabuf_v1._types[0] }
	linux_dmabuf_v1.linux_dmabuf_feedback_v1.event_messages[5] = { "tranche_formats", "a", &linux_dmabuf_v1._types[0] }
	linux_dmabuf_v1.linux_dmabuf_feedback_v1.event_messages[6] = { "tranche_flags", "u", &linux_dmabuf_v1._types[0] }

	linux_dmabuf_v1.linux_dmabuf_feedback_v1.interface = {
		"zwp_linux_dmabuf_feedback_v1", 5,
		1, &linux_dmabuf_v1.linux_dmabuf_feedback_v1.request_messages[0],
		7, &linux_dmabuf_v1.linux_dmabuf_feedback_v1.event_messages[0],
	}
	linux_dmabuf_v1.linux_dmabuf_v1._methods = &Populate_Zwp_Linux_Dmabuf_V1_Methods
	linux_dmabuf_v1.linux_buffer_params_v1._methods = &Populate_Zwp_Linux_Buffer_Params_V1_Methods
	linux_dmabuf_v1.linux_dmabuf_feedback_v1._methods = &Populate_Zwp_Linux_Dmabuf_Feedback_V1_Methods
}

Zwp_Linux_Dmabuf_V1 :: struct {
	interface : Interface,
	type : ^zwp_linux_dmabuf_v1,

	/* Private */
	request_messages : [4]Message,
	event_messages : [2]Message,
	using _methods : ^Zwp_Linux_Dmabuf_V1_Methods,
}

Zwp_Linux_Dmabuf_V1_Methods :: struct {
	using _ : GetSetters(Zwp_Linux_Dmabuf_V1),

/* 
        Objects created through this interface, especially wl_buffers, will
        remain valid.
       */
	destroy : proc "contextless" (self : ^Zwp_Linux_Dmabuf_V1),

/* 
        This temporary object is used to collect multiple dmabuf handles into
        a single batch to create a wl_buffer. It can only be used once and
        should be destroyed after a 'created' or 'failed' event has been
        received.
       */
	create_params : proc "contextless" (self : ^Zwp_Linux_Dmabuf_V1) -> ^zwp_linux_buffer_params_v1,

/* 
        This request creates a new wp_linux_dmabuf_feedback object not bound
        to a particular surface. This object will deliver feedback about dmabuf
        parameters to use if the client doesn't support per-surface feedback
        (see get_surface_feedback).
       */
	get_default_feedback : proc "contextless" (self : ^Zwp_Linux_Dmabuf_V1) -> ^zwp_linux_dmabuf_feedback_v1,

/* 
        This request creates a new wp_linux_dmabuf_feedback object for the
        specified wl_surface. This object will deliver feedback about dmabuf
        parameters to use for buffers attached to this surface.

        If the surface is destroyed before the wp_linux_dmabuf_feedback object,
        the feedback object becomes inert.
       */
	get_surface_feedback : proc "contextless" (self : ^Zwp_Linux_Dmabuf_V1, surface : ^wl_surface) -> ^zwp_linux_dmabuf_feedback_v1,

	add_listener : proc "contextless" ( self : ^Zwp_Linux_Dmabuf_V1, listener : ^zwp_linux_dmabuf_v1_listener, data : rawptr ) -> i32,
}

Populate_Zwp_Linux_Dmabuf_V1_Methods := Zwp_Linux_Dmabuf_V1_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Zwp_Linux_Dmabuf_V1, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Zwp_Linux_Dmabuf_V1) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Zwp_Linux_Dmabuf_V1) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
        Objects created through this interface, especially wl_buffers, will
        remain valid.
       */
	destroy = #force_inline proc "contextless" (self : ^Zwp_Linux_Dmabuf_V1) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), MARSHAL_FLAG_DESTROY)
	},

/* 
        This temporary object is used to collect multiple dmabuf handles into
        a single batch to create a wl_buffer. It can only be used once and
        should be destroyed after a 'created' or 'failed' event has been
        received.
       */
	create_params = #force_inline proc "contextless" (self : ^Zwp_Linux_Dmabuf_V1) -> ^zwp_linux_buffer_params_v1 {
		Client.linux_dmabuf_v1.linux_buffer_params_v1.type = cast(^zwp_linux_buffer_params_v1) 	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, &Client.linux_dmabuf_v1.linux_buffer_params_v1.interface, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, nil)
		return Client.linux_dmabuf_v1.linux_buffer_params_v1.type
	},

/* 
        This request creates a new wp_linux_dmabuf_feedback object not bound
        to a particular surface. This object will deliver feedback about dmabuf
        parameters to use if the client doesn't support per-surface feedback
        (see get_surface_feedback).
       */
	get_default_feedback = #force_inline proc "contextless" (self : ^Zwp_Linux_Dmabuf_V1) -> ^zwp_linux_dmabuf_feedback_v1 {
		Client.linux_dmabuf_v1.linux_dmabuf_feedback_v1.type = cast(^zwp_linux_dmabuf_feedback_v1) 	Client.proxy.marshal_flags(cast(^Proxy)self.type, 2, &Client.linux_dmabuf_v1.linux_dmabuf_feedback_v1.interface, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, nil)
		return Client.linux_dmabuf_v1.linux_dmabuf_feedback_v1.type
	},

/* 
        This request creates a new wp_linux_dmabuf_feedback object for the
        specified wl_surface. This object will deliver feedback about dmabuf
        parameters to use for buffers attached to this surface.

        If the surface is destroyed before the wp_linux_dmabuf_feedback object,
        the feedback object becomes inert.
       */
	get_surface_feedback = #force_inline proc "contextless" (self : ^Zwp_Linux_Dmabuf_V1, surface : ^wl_surface) -> ^zwp_linux_dmabuf_feedback_v1 {
		Client.linux_dmabuf_v1.linux_dmabuf_feedback_v1.type = cast(^zwp_linux_dmabuf_feedback_v1) 	Client.proxy.marshal_flags(cast(^Proxy)self.type, 3, &Client.linux_dmabuf_v1.linux_dmabuf_feedback_v1.interface, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, nil, surface)
		return Client.linux_dmabuf_v1.linux_dmabuf_feedback_v1.type
	},

	add_listener = #force_inline proc "contextless" ( self : ^Zwp_Linux_Dmabuf_V1, 
			listener : ^zwp_linux_dmabuf_v1_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}

Zwp_Linux_Buffer_Params_V1 :: struct {
	interface : Interface,
	type : ^zwp_linux_buffer_params_v1,

	/* Private */
	request_messages : [4]Message,
	event_messages : [2]Message,
	using _methods : ^Zwp_Linux_Buffer_Params_V1_Methods,
}

Zwp_Linux_Buffer_Params_V1_Methods :: struct {
	using _ : GetSetters(Zwp_Linux_Buffer_Params_V1),

/* 
        Cleans up the temporary data sent to the server for dmabuf-based
        wl_buffer creation.
       */
	destroy : proc "contextless" (self : ^Zwp_Linux_Buffer_Params_V1),

/* 
        This request adds one dmabuf to the set in this
        zwp_linux_buffer_params_v1.

        The 64-bit unsigned value combined from modifier_hi and modifier_lo
        is the dmabuf layout modifier. DRM AddFB2 ioctl calls this the
        fb modifier, which is defined in drm_mode.h of Linux UAPI.
        This is an opaque token. Drivers use this token to express tiling,
        compression, etc. driver-specific modifications to the base format
        defined by the DRM fourcc code.

        Starting from version 4, the invalid_format protocol error is sent if
        the format + modifier pair was not advertised as supported.

        Starting from version 5, the invalid_format protocol error is sent if
        all planes don't use the same modifier.

        This request raises the PLANE_IDX error if plane_idx is too large.
        The error PLANE_SET is raised if attempting to set a plane that
        was already set.
       */
	add : proc "contextless" (self : ^Zwp_Linux_Buffer_Params_V1, fd : i32, plane_idx : u32, offset : u32, stride : u32, modifier_hi : u32, modifier_lo : u32),

/* 
        This asks for creation of a wl_buffer from the added dmabuf
        buffers. The wl_buffer is not created immediately but returned via
        the 'created' event if the dmabuf sharing succeeds. The sharing
        may fail at runtime for reasons a client cannot predict, in
        which case the 'failed' event is triggered.

        The 'format' argument is a DRM_FORMAT code, as defined by the
        libdrm's drm_fourcc.h. The Linux kernel's DRM sub-system is the
        authoritative source on how the format codes should work.

        The 'flags' is a bitfield of the flags defined in enum "flags".
        'y_invert' means the that the image needs to be y-flipped.

        Flag 'interlaced' means that the frame in the buffer is not
        progressive as usual, but interlaced. An interlaced buffer as
        supported here must always contain both top and bottom fields.
        The top field always begins on the first pixel row. The temporal
        ordering between the two fields is top field first, unless
        'bottom_first' is specified. It is undefined whether 'bottom_first'
        is ignored if 'interlaced' is not set.

        This protocol does not convey any information about field rate,
        duration, or timing, other than the relative ordering between the
        two fields in one buffer. A compositor may have to estimate the
        intended field rate from the incoming buffer rate. It is undefined
        whether the time of receiving wl_surface.commit with a new buffer
        attached, applying the wl_surface state, wl_surface.frame callback
        trigger, presentation, or any other point in the compositor cycle
        is used to measure the frame or field times. There is no support
        for detecting missed or late frames/fields/buffers either, and
        there is no support whatsoever for cooperating with interlaced
        compositor output.

        The composited image quality resulting from the use of interlaced
        buffers is explicitly undefined. A compositor may use elaborate
        hardware features or software to deinterlace and create progressive
        output frames from a sequence of interlaced input buffers, or it
        may produce substandard image quality. However, compositors that
        cannot guarantee reasonable image quality in all cases are recommended
        to just reject all interlaced buffers.

        Any argument errors, including non-positive width or height,
        mismatch between the number of planes and the format, bad
        format, bad offset or stride, may be indicated by fatal protocol
        errors: INCOMPLETE, INVALID_FORMAT, INVALID_DIMENSIONS,
        OUT_OF_BOUNDS.

        Dmabuf import errors in the server that are not obvious client
        bugs are returned via the 'failed' event as non-fatal. This
        allows attempting dmabuf sharing and falling back in the client
        if it fails.

        This request can be sent only once in the object's lifetime, after
        which the only legal request is destroy. This object should be
        destroyed after issuing a 'create' request. Attempting to use this
        object after issuing 'create' raises ALREADY_USED protocol error.

        It is not mandatory to issue 'create'. If a client wants to
        cancel the buffer creation, it can just destroy this object.
       */
	create : proc "contextless" (self : ^Zwp_Linux_Buffer_Params_V1, width : i32, height : i32, format : u32, flags : u32),

/* 
        This asks for immediate creation of a wl_buffer by importing the
        added dmabufs.

        In case of import success, no event is sent from the server, and the
        wl_buffer is ready to be used by the client.

        Upon import failure, either of the following may happen, as seen fit
        by the implementation:
        - the client is terminated with one of the following fatal protocol
          errors:
          - INCOMPLETE, INVALID_FORMAT, INVALID_DIMENSIONS, OUT_OF_BOUNDS,
            in case of argument errors such as mismatch between the number
            of planes and the format, bad format, non-positive width or
            height, or bad offset or stride.
          - INVALID_WL_BUFFER, in case the cause for failure is unknown or
            platform specific.
        - the server creates an invalid wl_buffer, marks it as failed and
          sends a 'failed' event to the client. The result of using this
          invalid wl_buffer as an argument in any request by the client is
          defined by the compositor implementation.

        This takes the same arguments as a 'create' request, and obeys the
        same restrictions.
       */
	create_immed : proc "contextless" (self : ^Zwp_Linux_Buffer_Params_V1, width : i32, height : i32, format : u32, flags : u32) -> ^wl_buffer,

	add_listener : proc "contextless" ( self : ^Zwp_Linux_Buffer_Params_V1, listener : ^zwp_linux_buffer_params_v1_listener, data : rawptr ) -> i32,
}

Populate_Zwp_Linux_Buffer_Params_V1_Methods := Zwp_Linux_Buffer_Params_V1_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Zwp_Linux_Buffer_Params_V1, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Zwp_Linux_Buffer_Params_V1) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Zwp_Linux_Buffer_Params_V1) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
        Cleans up the temporary data sent to the server for dmabuf-based
        wl_buffer creation.
       */
	destroy = #force_inline proc "contextless" (self : ^Zwp_Linux_Buffer_Params_V1) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), MARSHAL_FLAG_DESTROY)
	},

/* 
        This request adds one dmabuf to the set in this
        zwp_linux_buffer_params_v1.

        The 64-bit unsigned value combined from modifier_hi and modifier_lo
        is the dmabuf layout modifier. DRM AddFB2 ioctl calls this the
        fb modifier, which is defined in drm_mode.h of Linux UAPI.
        This is an opaque token. Drivers use this token to express tiling,
        compression, etc. driver-specific modifications to the base format
        defined by the DRM fourcc code.

        Starting from version 4, the invalid_format protocol error is sent if
        the format + modifier pair was not advertised as supported.

        Starting from version 5, the invalid_format protocol error is sent if
        all planes don't use the same modifier.

        This request raises the PLANE_IDX error if plane_idx is too large.
        The error PLANE_SET is raised if attempting to set a plane that
        was already set.
       */
	add = #force_inline proc "contextless" (self : ^Zwp_Linux_Buffer_Params_V1, fd : i32, plane_idx : u32, offset : u32, stride : u32, modifier_hi : u32, modifier_lo : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 1, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, fd, plane_idx, offset, stride, modifier_hi, modifier_lo)
	},

/* 
        This asks for creation of a wl_buffer from the added dmabuf
        buffers. The wl_buffer is not created immediately but returned via
        the 'created' event if the dmabuf sharing succeeds. The sharing
        may fail at runtime for reasons a client cannot predict, in
        which case the 'failed' event is triggered.

        The 'format' argument is a DRM_FORMAT code, as defined by the
        libdrm's drm_fourcc.h. The Linux kernel's DRM sub-system is the
        authoritative source on how the format codes should work.

        The 'flags' is a bitfield of the flags defined in enum "flags".
        'y_invert' means the that the image needs to be y-flipped.

        Flag 'interlaced' means that the frame in the buffer is not
        progressive as usual, but interlaced. An interlaced buffer as
        supported here must always contain both top and bottom fields.
        The top field always begins on the first pixel row. The temporal
        ordering between the two fields is top field first, unless
        'bottom_first' is specified. It is undefined whether 'bottom_first'
        is ignored if 'interlaced' is not set.

        This protocol does not convey any information about field rate,
        duration, or timing, other than the relative ordering between the
        two fields in one buffer. A compositor may have to estimate the
        intended field rate from the incoming buffer rate. It is undefined
        whether the time of receiving wl_surface.commit with a new buffer
        attached, applying the wl_surface state, wl_surface.frame callback
        trigger, presentation, or any other point in the compositor cycle
        is used to measure the frame or field times. There is no support
        for detecting missed or late frames/fields/buffers either, and
        there is no support whatsoever for cooperating with interlaced
        compositor output.

        The composited image quality resulting from the use of interlaced
        buffers is explicitly undefined. A compositor may use elaborate
        hardware features or software to deinterlace and create progressive
        output frames from a sequence of interlaced input buffers, or it
        may produce substandard image quality. However, compositors that
        cannot guarantee reasonable image quality in all cases are recommended
        to just reject all interlaced buffers.

        Any argument errors, including non-positive width or height,
        mismatch between the number of planes and the format, bad
        format, bad offset or stride, may be indicated by fatal protocol
        errors: INCOMPLETE, INVALID_FORMAT, INVALID_DIMENSIONS,
        OUT_OF_BOUNDS.

        Dmabuf import errors in the server that are not obvious client
        bugs are returned via the 'failed' event as non-fatal. This
        allows attempting dmabuf sharing and falling back in the client
        if it fails.

        This request can be sent only once in the object's lifetime, after
        which the only legal request is destroy. This object should be
        destroyed after issuing a 'create' request. Attempting to use this
        object after issuing 'create' raises ALREADY_USED protocol error.

        It is not mandatory to issue 'create'. If a client wants to
        cancel the buffer creation, it can just destroy this object.
       */
	create = #force_inline proc "contextless" (self : ^Zwp_Linux_Buffer_Params_V1, width : i32, height : i32, format : u32, flags : u32) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 2, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, width, height, format, flags)
	},

/* 
        This asks for immediate creation of a wl_buffer by importing the
        added dmabufs.

        In case of import success, no event is sent from the server, and the
        wl_buffer is ready to be used by the client.

        Upon import failure, either of the following may happen, as seen fit
        by the implementation:
        - the client is terminated with one of the following fatal protocol
          errors:
          - INCOMPLETE, INVALID_FORMAT, INVALID_DIMENSIONS, OUT_OF_BOUNDS,
            in case of argument errors such as mismatch between the number
            of planes and the format, bad format, non-positive width or
            height, or bad offset or stride.
          - INVALID_WL_BUFFER, in case the cause for failure is unknown or
            platform specific.
        - the server creates an invalid wl_buffer, marks it as failed and
          sends a 'failed' event to the client. The result of using this
          invalid wl_buffer as an argument in any request by the client is
          defined by the compositor implementation.

        This takes the same arguments as a 'create' request, and obeys the
        same restrictions.
       */
	create_immed = #force_inline proc "contextless" (self : ^Zwp_Linux_Buffer_Params_V1, width : i32, height : i32, format : u32, flags : u32) -> ^wl_buffer {
		Client.wayland.buffer.type = cast(^wl_buffer) 	Client.proxy.marshal_flags(cast(^Proxy)self.type, 3, &Client.wayland.buffer.interface^, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), 0, nil, width, height, format, flags)
		return Client.wayland.buffer.type
	},

	add_listener = #force_inline proc "contextless" ( self : ^Zwp_Linux_Buffer_Params_V1, 
			listener : ^zwp_linux_buffer_params_v1_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}

Zwp_Linux_Dmabuf_Feedback_V1 :: struct {
	interface : Interface,
	type : ^zwp_linux_dmabuf_feedback_v1,

	/* Private */
	request_messages : [1]Message,
	event_messages : [7]Message,
	using _methods : ^Zwp_Linux_Dmabuf_Feedback_V1_Methods,
}

Zwp_Linux_Dmabuf_Feedback_V1_Methods :: struct {
	using _ : GetSetters(Zwp_Linux_Dmabuf_Feedback_V1),

/* 
        Using this request a client can tell the server that it is not going to
        use the wp_linux_dmabuf_feedback object anymore.
       */
	destroy : proc "contextless" (self : ^Zwp_Linux_Dmabuf_Feedback_V1),

	add_listener : proc "contextless" ( self : ^Zwp_Linux_Dmabuf_Feedback_V1, listener : ^zwp_linux_dmabuf_feedback_v1_listener, data : rawptr ) -> i32,
}

Populate_Zwp_Linux_Dmabuf_Feedback_V1_Methods := Zwp_Linux_Dmabuf_Feedback_V1_Methods {

	set_user_data = #force_inline proc "contextless" ( self  : ^Zwp_Linux_Dmabuf_Feedback_V1, user_data : rawptr ) {
		Client.proxy.set_user_data( cast(^Proxy)self.type, user_data )
	},
	get_user_data = #force_inline proc "contextless" ( self : ^Zwp_Linux_Dmabuf_Feedback_V1) -> rawptr {
		return Client.proxy.get_user_data( cast(^Proxy)self.type )
	},
	get_version = #force_inline proc "contextless" (self : ^Zwp_Linux_Dmabuf_Feedback_V1) -> u32 {
		return Client.proxy.get_version( cast(^Proxy)self.type)
	},

/* 
        Using this request a client can tell the server that it is not going to
        use the wp_linux_dmabuf_feedback object anymore.
       */
	destroy = #force_inline proc "contextless" (self : ^Zwp_Linux_Dmabuf_Feedback_V1) {
	Client.proxy.marshal_flags(cast(^Proxy)self.type, 0, nil, 
			Client.proxy.get_version(cast(^Proxy)&self.interface), MARSHAL_FLAG_DESTROY)
	},

	add_listener = #force_inline proc "contextless" ( self : ^Zwp_Linux_Dmabuf_Feedback_V1, 
			listener : ^zwp_linux_dmabuf_feedback_v1_listener, data : rawptr ) -> i32 {
		return Client.proxy.add_listener( cast(^Proxy)self.type , 
			cast(^[^]Implementation)listener, data )
	}
}
