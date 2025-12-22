// NOTE: this is just a quick and drity setup to test if things are working.
// NOTE: Do not follow any of the below practices. Shader files are the bottom of this file.
#+private
#+build linux
#+vet using-stmt
#+vet using-param
package examples

import font "freetype2"

import "core:fmt"
import "core:log"
import "core:dynlib"
import "core:os"
import "core:mem"
import "base:runtime"
import "core:sys/linux"

import vk "vendor:vulkan"
import "../bindings/client"

MAX_FRAMES_IN_FLIGHT :: 2 // 3
VULKAN_LIBRARY_NAME :: "libvulkan.so"

Indices := [6]u16 {0, 1, 2, 2, 3, 0}

PUSH_CONSTANTS :: struct {
	screen_width, screen_height : u32,
	ellapsed_time	: f32
}

Quad :: struct {
	ID : QUAD_ID,
	x, y : i32,
	width, height : u32,
	uv_x, uv_y, uv_width, uv_height : f32
}

QUAD_ID :: enum u32 { BACKGROUND, FONT }

@(private="file")
my_application :: struct {
	wl			: client.wayland_protocol,
	xdg		   : client.xdg_shell_protocol,

	running,
	fullscreen,
	maximized,
	is_minimized,
	wait_for_configure,
	needs_update		: bool,

	width,
	height,
	prev_width,
	prev_height,
	frames,
	initial_frame_time,
	benchmark_time		: u32,

	ellapsed_time		: f32,
	start_time, tv : linux.Time_Val,
	renderer			: RENDERER_CONTEXT,
}

RENDERER_CONTEXT :: struct {
	quads_data				: []Quad,
	quads_mapped_data		: rawptr,
	storage_buffer			: vk.Buffer,
	storage_buffer_memory	: vk.DeviceMemory,
	index_buffer			: vk.Buffer,
	index_buffer_memory		: vk.DeviceMemory,
	sampler					: vk.Sampler,
	atlas_image				: vk.Image,
	atlas_image_memory		: vk.DeviceMemory,
	atlas_image_view		: vk.ImageView,
	atlas_sampler			: vk.Sampler,

	fn						: MY_APPLICATION_VK_FUNCTIONS,

	instance				: vk.Instance,
	gpu						: vk.PhysicalDevice,
	gpu_properties			: vk.PhysicalDeviceProperties,
	gpu_memory_properties	: vk.PhysicalDeviceMemoryProperties,
	surface					: vk.SurfaceKHR,

	wl_display				: ^client.wl_display,
	wl_surface				: ^client.wl_surface,

	device					: vk.Device,
	swapchain				: vk.SwapchainKHR,
	capabilities			: vk.SurfaceCapabilitiesKHR,

	surface_format			: vk.Format,
	images_count			: u32,
	present_mode			: vk.PresentModeKHR,
	color_space				: vk.ColorSpaceKHR,
	images					: []vk.Image,
	image_views				: []vk.ImageView,
	frame_buffers			: []vk.Framebuffer,

	render_pass				: vk.RenderPass,
	graphics_pipeline		: vk.Pipeline,
	descriptor_set_layout	: vk.DescriptorSetLayout,
	descriptor_pool			: vk.DescriptorPool,
	pool_sizes				: [2]vk.DescriptorPoolSize,
	descriptor_sets			: [MAX_FRAMES_IN_FLIGHT]vk.DescriptorSet,
	pipeline_layout			: vk.PipelineLayout,

	command_pool			: vk.CommandPool,
	command_buffers			: [MAX_FRAMES_IN_FLIGHT]vk.CommandBuffer,
	in_flight_fence			: [MAX_FRAMES_IN_FLIGHT]vk.Fence,
	image_available			: [MAX_FRAMES_IN_FLIGHT]vk.Semaphore,
	render_finished			: [MAX_FRAMES_IN_FLIGHT]vk.Semaphore,
	queue_indices			: [QUEUE_FAMILIES]int,
	queues					: [QUEUE_FAMILIES]vk.Queue,
	image_index				: u32,
	current_frame			: i32,
	font					: font.CONTEXT,
}

QUEUE_FAMILIES :: enum {
	GRAPHICS,
	PRESENT,
}

FPS_TIME_INTERVAL :: 1

main :: proc () {
	when ODIN_DEBUG do context.logger = log.create_console_logger(log.Level.Debug,{})

	// its fine not calling free on "app" since it'll be used as long as the
	// application's running and leaving the obliteration to the OS
	app := new(my_application)

	// init wayland
	client.init()
	client.init_wayland(&app.wl)
	client.init_xdg_shell(&app.xdg)

	app.width, app.prev_width = 720, 720
	app.height, app.prev_height = 480, 480
	app.running = true

	app.wl.display->connect(nil)
	defer {
		app.wl.display->flush()
		app.wl.display->disconnect()
	}

	app.wl.display->get_registry()
	assert(app.wl.registry.type != nil, "registry is nil")

	app_registry_listener := new(client.wl_registry_listener)
	app_registry_listener.global = app_registry_global
	app_registry_listener.global_remove = app_registry_global_remove
	app.wl.registry->add_listener(app_registry_listener, app)

	log.info("added registry listener")
	app.wl.display->dispatch()

	app.wl.registry->destroy()

	app.wl.compositor->create_surface()

	log.info("created wayland surface")
	app.xdg.wm_base->get_xdg_surface(app.wl.surface.type)
	assert(app.xdg.surface.type != nil, "found null xdg_surface")
	app.xdg.surface->add_listener(&app_xdg_surface_listener, app)

	app.xdg.surface->get_toplevel()
	assert(app.xdg.toplevel.type != nil, "found null toplevel")

	app_toplevel_listener := new(client.xdg_toplevel_listener)
	app_toplevel_listener.configure = app_xdg_toplevel_configure
	app_toplevel_listener.close = app_xdg_close
	app.xdg.toplevel->add_listener(app_toplevel_listener, app)
	app.xdg.toplevel->set_title("sup?")
	defer {
		app.wl.seat->destroy()
		app.xdg.wm_base->destroy()
		app.wl.compositor->destroy()
	}

	app.wait_for_configure = true

	app.wl.surface->commit()

	init_vulkan(app)

	linux.gettimeofday(&app.start_time)
	outer: for app.running {
		fds := []linux.Poll_Fd {{linux.Fd(app.wl.display->get_fd()),
								 {.IN} , {} }}

		app.wl.display->flush()

		for app.wl.display->prepare_read() != 0 {
			if e:= app.wl.display->dispatch_pending();
			e == -1 do break outer
		}

		app.wl.display->read_events()
		app.wl.display->dispatch_pending()

		update_window(app)

		// posix.sleep(10)
	}

	destroy_vulkan(&app.renderer)

	dynlib.unload_library(app.renderer.fn._library)

	fmt.println("EXITTING")
}

update_window :: proc (app : ^my_application) {
	fn := &app.renderer.fn
	r := &app.renderer

	fn.WaitForFences(r.device, 1,
					 &r.in_flight_fence[r.current_frame],
					 true, max(u64))

	fn.ResetFences(r.device, 1, &r.in_flight_fence[r.current_frame])

	linux.gettimeofday(&app.tv)

	time : u32 = u32(app.tv.seconds * 1000 + app.tv.microseconds / 1000)
	if app.frames == 0 {
		app.initial_frame_time = time
		app.benchmark_time = time
	}

	// fmt.println("frames : ", app.frames)
	if time - app.benchmark_time > (FPS_TIME_INTERVAL * 1000) {
		// FPS counter only shows up after 'time_interval' seconds.
		// it is intentional.
		st := fmt.tprintf("FPS : %d", app.frames)//, app.benchmark_time)
		font_draw(20, 40, st, app)
		app.benchmark_time = time
		app.frames = 0
	}

	res : vk.Result
	for {
		res = fn.AcquireNextImageKHR(r.device, r.swapchain, max(u64),
									 r.image_available[r.current_frame], {},
									 &r.image_index)
		log.info("acquire next image status : ", res)
		if res == .ERROR_OUT_OF_DATE_KHR {
			log.warn("resizing")
			recreate_swapchain(app)
		} else if res == .SUBOPTIMAL_KHR do break
		else if res == .ERROR_SURFACE_LOST_KHR {
			fn.DestroySurfaceKHR(r.instance, r.surface, nil)
			create_surface(&app.renderer,
						   cast(^vk.wl_display)app.wl.display.type,
						   cast(^vk.wl_surface)app.wl.surface.type)
			recreate_swapchain(app)
		}
		else if res == .SUCCESS do break
		else {
			log.error("Failed to acqurie swapchain image", res)
			return
		}
	}


	app.ellapsed_time = f32(time - u32(app.start_time.seconds * 1000 + app.start_time.microseconds / 1000)) / 1000.0
	update(app)
	free_all(context.temp_allocator)
	app.frames += 1
}

init_vulkan :: proc (app : ^my_application) {

	// load all needed vulkan procs
	load_vulkan_functions(&app.renderer.fn)

	create_instance(&app.renderer)
	pick_gpu(&app.renderer)
	if !app.renderer.fn.
		GetPhysicalDeviceWaylandPresentationSupportKHR(app.renderer.gpu, 0,
													   cast(^vk.wl_display)app.wl.display.type)
	{
		log.fatal("Vulkan is not supported on given Wayland surface")
	} else do log.info("Vulkan is supported for the given Wayland surface")

	create_surface(&app.renderer,
				   cast(^vk.wl_display)app.wl.display.type,
				   cast(^vk.wl_surface)app.wl.surface.type)

	app.renderer.surface_format = choose_surface_format(&app.renderer)
	if app.renderer.surface_format == .UNDEFINED do log.error("Found nil surface format")
	else do log.info("Choosing",app.renderer.surface_format,"surface format")

	create_device(&app.renderer)

	// fetch them queues
	for &q, i in app.renderer.queues {
		app.renderer.fn.GetDeviceQueue(app.renderer.device,
									   u32(app.renderer.queue_indices[i]), 0, &q)
	}

	// init_swapchain_properties(&app.renderer)
	create_swapchain(app)

	app.renderer.image_views = make([]vk.ImageView, app.renderer.images_count)
	create_image_views(&app.renderer)

	create_renderpass(&app.renderer)

	app.renderer.frame_buffers = make([]vk.Framebuffer, app.renderer.images_count)
	create_frame_buffers(&app.renderer, app.width, app.height)

	create_command_pool(&app.renderer)
	create_syncs(&app.renderer)

	font.init(&app.renderer.font, 256, 256)
	log.info("done loading font!")
	create_graphics_pipeline(&app.renderer, app.width, app.height)

	create_index_buffer(&app.renderer)

	create_atlas_image(&app.renderer)
	create_atlas_image_view(&app.renderer)
	create_atlas_sampler(&app.renderer)

	app.renderer.quads_data = make([]Quad, 30)
	app.renderer.quads_data[0] = {.BACKGROUND, 0,0, app.width, app.height, 0.0, 0.0, 1.0, 1.0}

	create_storage_buffer(&app.renderer)

	{
		bs : vk.DeviceSize = vk.DeviceSize(size_of(Quad) * len(app.renderer.quads_data))
		app.renderer.fn.MapMemory(app.renderer.device,
								  app.renderer.storage_buffer_memory, 0, bs,
								  nil, &app.renderer.quads_mapped_data)
	}

	setup_descriptors(&app.renderer)
	write_descriptor_sets(&app.renderer)

	create_command_buffer(&app.renderer)
}

update :: proc(app : ^my_application) {
	fn, r := &app.renderer.fn, &app.renderer

	res : vk.Result

	fn.ResetCommandBuffer(r.command_buffers[r.current_frame],{})
	record_command_buffers(app)

	wait_semaphore := [1]vk.Semaphore{r.image_available[r.current_frame]}
	signal_semaphore := [1]vk.Semaphore{r.render_finished[r.current_frame]}

	wait_stage := [1]vk.PipelineStageFlags{{.COLOR_ATTACHMENT_OUTPUT}}

	submit_info: vk.SubmitInfo = {
		sType				 = .SUBMIT_INFO,
		pNext				 = nil,
		waitSemaphoreCount	 = 1,
		pWaitSemaphores		 = &wait_semaphore[0],
		pWaitDstStageMask	 = &wait_stage[0],
		commandBufferCount	 = 1,
		pCommandBuffers		 = &r.command_buffers[r.current_frame],
		signalSemaphoreCount = 1,
		pSignalSemaphores	 = &signal_semaphore[0],
	}
	log.info("submitting queue")
	if res = fn.QueueSubmit(r.queues[.GRAPHICS],1,&submit_info,
							r.in_flight_fence[r.current_frame]);
	res != .SUCCESS do log.error("Failed to submit command buffer")
	else if res == .SUCCESS do log.info("graphics queue submitted")

	swapchains := []vk.SwapchainKHR{r.swapchain}

	present_info: vk.PresentInfoKHR = {
		sType			   = .PRESENT_INFO_KHR,
		pNext			   = nil,
		waitSemaphoreCount = 1,
		pWaitSemaphores	   = &signal_semaphore[0],
		swapchainCount	   = 1,
		pSwapchains		   = &swapchains[0],
		pImageIndices	   = &r.image_index,
		pResults		   = nil,
	}

	res = fn.QueuePresentKHR(r.queues[.PRESENT], &present_info)
	if res != .SUCCESS {
		log.error("Failed to present")
		return
	} else do log.info("present queue submitted")

	r.current_frame = (r.current_frame + 1) % MAX_FRAMES_IN_FLIGHT

	if res == .ERROR_OUT_OF_DATE_KHR {
		recreate_swapchain(app)
	} else if res == .SUBOPTIMAL_KHR {
		surface_capabalities : vk.SurfaceCapabilitiesKHR
		if err := fn.GetPhysicalDeviceSurfaceCapabilitiesKHR(r.gpu, r.surface,
															 &surface_capabalities);
		err == .SUCCESS {
			if surface_capabalities.currentExtent.width != app.width ||
				surface_capabalities.currentExtent.height != app.height {
					recreate_swapchain(app)
				}
		} else do log.error("Failed to get surface capabilities")
	} else if res == .ERROR_SURFACE_LOST_KHR {
		fn.DestroySurfaceKHR(r.instance, r.surface, nil)
		create_surface(&app.renderer,
					   cast(^vk.wl_display)app.wl.display.type,
					   cast(^vk.wl_surface)app.wl.surface.type)
		recreate_swapchain(app)
	}

	// fn.QueueWaitIdle(queues[.PRESENT])
	// fn.DeviceWaitIdle(device)
}

recreate_swapchain :: proc(app : ^my_application) {
	r := &app.renderer

	log.info("resize starting")

	// if res:= fn.DeviceWaitIdle(device);\
	// res != .SUCCESS do log.error("error while waiting for device : ", res)
	// else do log.info("Waiting for device")

	destroy_frame_buffer_and_images(&app.renderer)

	create_swapchain(app)
	create_image_views(&app.renderer)
	create_frame_buffers(&app.renderer, app.width, app.height)
	log.info("recreated frames")
	//resize = false
}

destroy_frame_buffer_and_images :: proc (renderer : ^RENDERER_CONTEXT) {

	renderer.fn.DeviceWaitIdle(renderer.device)

	for frame_buffer, i in &renderer.frame_buffers {
		log.info("Destroying frame buffer", i, "of", renderer.images_count)
		renderer.fn.DestroyFramebuffer(renderer.device, frame_buffer, nil)
	}

	for image_view, i in &renderer.image_views {
		log.info("Destroying frame buffer", i, "of", renderer.images_count)
		renderer.fn.DestroyImageView(renderer.device, image_view, nil)
	}
}

destroy_vulkan :: proc (renderer : ^RENDERER_CONTEXT) {

	destroy_frame_buffer_and_images(renderer)

	for fence in renderer.in_flight_fence {
		renderer.fn.DestroyFence(renderer.device, fence, nil)
	}
	for ia in renderer.image_available {
		renderer.fn.DestroySemaphore(renderer.device, ia, nil)
	}
	for rf in renderer.render_finished {
		renderer.fn.DestroySemaphore(renderer.device, rf, nil)
	}

	if renderer.command_pool != 0 {
		if renderer.command_buffers[0] != nil {
			renderer.fn.FreeCommandBuffers(renderer.device,
										   renderer.command_pool,
										   MAX_FRAMES_IN_FLIGHT,
										   &renderer.command_buffers[0])
		}
		renderer.fn.DestroyCommandPool(renderer.device, renderer.command_pool, nil)
	}

	renderer.fn.DestroyRenderPass(renderer.device, renderer.render_pass, nil)

	renderer.fn.DestroyPipelineLayout(renderer.device, renderer.pipeline_layout, nil)
	renderer.fn.DestroyPipeline(renderer.device, renderer.graphics_pipeline, nil)

	if renderer.swapchain != 0 {
		renderer.fn.DestroySwapchainKHR(renderer.device, renderer.swapchain, nil)
	}
	if renderer.surface != 0 {
		renderer.fn.DestroySurfaceKHR(renderer.instance, renderer.surface, nil)
	}

	renderer.fn.DestroyDevice(renderer.device, nil)
	renderer.fn.DestroyInstance(renderer.instance, nil)
}

record_command_buffers :: proc(app : ^my_application){
	fn, r := &app.renderer.fn, &app.renderer
	cb_begin: vk.CommandBufferBeginInfo = {
		sType			 = .COMMAND_BUFFER_BEGIN_INFO,
		pNext			 = nil,
		flags			 = nil,
		pInheritanceInfo = nil,
	}

	clear_color: vk.ClearValue
	clear_color.color.float32 = [4]f32{0.0, 0.2, 0.2, .2}

	render_pass_begin: vk.RenderPassBeginInfo = {
		sType = .RENDER_PASS_BEGIN_INFO,
		pNext = nil,
		renderPass = r.render_pass,
		framebuffer = r.frame_buffers[r.image_index],
		renderArea = {{0, 0}, {app.width, app.height}},
		clearValueCount = 1,
		pClearValues = &clear_color,
	}

	if res := fn.BeginCommandBuffer(r.command_buffers[r.current_frame],
									&cb_begin);
	res != .SUCCESS do log.error("Failed to begin command buffer recording")

	fn.CmdBeginRenderPass(r.command_buffers[r.current_frame],
						  &render_pass_begin,
						  .INLINE)

	// fn.CmdClearColorImage(command_buffers[current_frame],)
	r.quads_data[0].width = app.width
	r.quads_data[0].height = app.height

	mem.copy(r.quads_mapped_data,&r.quads_data[0], size_of(Quad) * len(r.quads_data))

	fn.CmdBindPipeline(r.command_buffers[r.current_frame], .GRAPHICS,
					   r.graphics_pipeline)

	pc := PUSH_CONSTANTS{ app.width, app.height, app.ellapsed_time }

	fn.CmdPushConstants(r.command_buffers[r.current_frame], r.pipeline_layout,
						{.VERTEX},0, size_of(PUSH_CONSTANTS), &pc)

	fn.CmdBindDescriptorSets(r.command_buffers[r.current_frame], .GRAPHICS,
							 r.pipeline_layout, 0, 1, &r.descriptor_sets[r.current_frame],
							 0, nil)
	viewport: vk.Viewport = { 0.0, 0.0, f32(app.width), f32(app.height), 0.0, 1.0 }

	scissor: vk.Rect2D = {{0, 0}, {app.width, app.height} }

	fn.CmdSetViewport(r.command_buffers[r.current_frame], 0, 1, &viewport)

	fn.CmdSetScissor(r.command_buffers[r.current_frame],0,1, &scissor)

	fn.CmdBindIndexBuffer(r.command_buffers[r.current_frame], r.index_buffer,
						  0, .UINT16)

	fn.CmdDrawIndexed(r.command_buffers[r.current_frame], 6,
					  u32(len(r.quads_data)),0,0,0)

	fn.CmdEndRenderPass(r.command_buffers[r.current_frame])
	if res := fn.EndCommandBuffer(r.command_buffers[r.current_frame]);
	res != .SUCCESS do log.error("Failed to end command buffer", res)
}

write_descriptor_sets :: proc (renderer : ^RENDERER_CONTEXT) {
	for i in 0..<MAX_FRAMES_IN_FLIGHT {
		storage_buffer_info := vk.DescriptorBufferInfo {
			buffer = renderer.storage_buffer,
			offset = 0,
			range  = vk.DeviceSize(vk.WHOLE_SIZE),
		}

		image_info := vk.DescriptorImageInfo {
			sampler		= renderer.atlas_sampler,
			imageView	= renderer.atlas_image_view,
			imageLayout = .SHADER_READ_ONLY_OPTIMAL,
		}

		descriptor_writes : [2]vk.WriteDescriptorSet = {
			{
				sType			 = .WRITE_DESCRIPTOR_SET,
				pNext			 = nil,
				dstSet			 = renderer.descriptor_sets[i],
				dstBinding		 = 0,
				dstArrayElement	 = 0,
				descriptorCount	 = 1,
				descriptorType	 = .STORAGE_BUFFER,
				pImageInfo		 = nil,
				pBufferInfo		 = &storage_buffer_info,
				pTexelBufferView = nil,
			},
			{
				sType			 = .WRITE_DESCRIPTOR_SET,
				pNext			 = nil,
				dstSet			 = renderer.descriptor_sets[i],
				dstBinding		 = 1,
				dstArrayElement	 = 0,
				descriptorCount	 = 1,
				descriptorType	 = .COMBINED_IMAGE_SAMPLER,
				pImageInfo		 = &image_info,
				pBufferInfo		 = nil,
				pTexelBufferView = nil,
			},
		}

		renderer.fn.UpdateDescriptorSets(renderer.device, u32(len(descriptor_writes)),
										 &descriptor_writes[0], 0, nil)
	}
}

setup_descriptors :: proc (renderer : ^RENDERER_CONTEXT) {
	renderer.pool_sizes = {
		{ .STORAGE_BUFFER, MAX_FRAMES_IN_FLIGHT},
		{ .COMBINED_IMAGE_SAMPLER, MAX_FRAMES_IN_FLIGHT},
	}

	create_info := vk.DescriptorPoolCreateInfo {
		sType		  = .DESCRIPTOR_POOL_CREATE_INFO,
		pNext		  = nil,
		flags		  = nil,
		maxSets		  = MAX_FRAMES_IN_FLIGHT,
		poolSizeCount = u32(len(renderer.pool_sizes)),
		pPoolSizes	  = &renderer.pool_sizes[0],
	}

	if res:= renderer.fn.CreateDescriptorPool(renderer.device,
											  &create_info, nil,
											  &renderer.descriptor_pool);
	res !=.SUCCESS do log.error("Failed to create descriptor pool")
	else do log.info("Successfully created descriptor pool")

	layouts : [MAX_FRAMES_IN_FLIGHT]vk.DescriptorSetLayout
	for &l in layouts do l = renderer.descriptor_set_layout

	alloc_info := vk.DescriptorSetAllocateInfo {
		sType			   = .DESCRIPTOR_SET_ALLOCATE_INFO,
		pNext			   = nil,
		descriptorPool	   = renderer.descriptor_pool,
		descriptorSetCount = u32(len(layouts)),
		pSetLayouts		   = &layouts[0],
	}

	if res:= renderer.fn.AllocateDescriptorSets(renderer.device, &alloc_info,
												&renderer.descriptor_sets[0]);
	res != .SUCCESS do log.error("Failed to allocate descriptor sets!")
	else do log.info("Allocated descriptor sets")
}

create_command_buffer :: proc (renderer : ^RENDERER_CONTEXT) {
	alloc_info : vk.CommandBufferAllocateInfo = {
		sType = .COMMAND_BUFFER_ALLOCATE_INFO,
		pNext = nil,
		commandPool = renderer.command_pool,
		level = .PRIMARY,
		commandBufferCount = MAX_FRAMES_IN_FLIGHT,
	}

	if err := renderer.fn.AllocateCommandBuffers(renderer.device, &alloc_info,
												 &renderer.command_buffers[0]);
	err != .SUCCESS do log.error("Failed to allocate command buffers")
	else do log.info("Allocated command buffers")
}

create_atlas_sampler :: proc (renderer : ^RENDERER_CONTEXT) {
	sampler_info := vk.SamplerCreateInfo {
		sType					= .SAMPLER_CREATE_INFO,
		pNext					= nil,
		flags					= nil,
		magFilter				= .LINEAR,
		minFilter				= .LINEAR,
		mipmapMode				= .LINEAR,
		addressModeU			= .REPEAT,
		addressModeV			= .REPEAT,
		addressModeW			= .REPEAT,
		mipLodBias				= 0.0,
		anisotropyEnable		= true,
		maxAnisotropy			= renderer.gpu_properties.limits.maxSamplerAnisotropy,
		compareEnable			= false,
		compareOp				= .ALWAYS,
		minLod					= 0.0,
		maxLod					= 0.0,
		borderColor				= .INT_OPAQUE_BLACK,
		unnormalizedCoordinates = false,
	}

	if res := renderer.fn.CreateSampler(renderer.device, &sampler_info, nil,
										&renderer.atlas_sampler);
	res != .SUCCESS do log.error("Failed to create atlas texture sampler!")
}

create_atlas_image_view :: proc (renderer : ^RENDERER_CONTEXT) {
	renderer.atlas_image_view = create_image_view(renderer.atlas_image,
												  .R8G8B8A8_SRGB , renderer)
}

create_atlas_image :: proc (renderer : ^RENDERER_CONTEXT) {

	buffer_size := vk.DeviceSize(renderer.font.atlas.size)
	staging_buffer : vk.Buffer
	staging_buffer_memory : vk.DeviceMemory
	create_buffer(buffer_size, {.TRANSFER_SRC}, {.HOST_VISIBLE , .HOST_COHERENT},
				  &staging_buffer, &staging_buffer_memory, renderer)

	data : rawptr
	renderer.fn.MapMemory(renderer.device, staging_buffer_memory,
						  0, buffer_size, {}, &data)
	mem.copy(data, &renderer.font.atlas.data[0] , int(buffer_size))
	renderer.fn.UnmapMemory(renderer.device, staging_buffer_memory)

	create_image(renderer.font.atlas.width, renderer.font.atlas.height, .R8G8B8A8_SRGB,
				 .OPTIMAL, {.TRANSFER_DST, .SAMPLED}, {.DEVICE_LOCAL},
				 &renderer.atlas_image, &renderer.atlas_image_memory, renderer)

	transition_image_layout(renderer.atlas_image, .R8G8B8A8_SRGB, .UNDEFINED,
							.TRANSFER_DST_OPTIMAL, renderer)
	copy_buffer_to_image(staging_buffer, renderer.atlas_image, renderer.font.atlas.width,
						 renderer.font.atlas.height, renderer)

	transition_image_layout(renderer.atlas_image, .R8G8B8A8_SRGB, .TRANSFER_DST_OPTIMAL,
							.SHADER_READ_ONLY_OPTIMAL, renderer)

	renderer.fn.DestroyBuffer(renderer.device, staging_buffer, nil)
	renderer.fn.FreeMemory(renderer.device, staging_buffer_memory, nil)
}

create_image :: proc(width, height : u32, format : vk.Format, tiling : vk.ImageTiling,
					 usage : vk.ImageUsageFlags, properties : vk.MemoryPropertyFlags,
					 image : ^vk.Image, image_memory : ^vk.DeviceMemory,
					 renderer : ^RENDERER_CONTEXT){

	image_info := vk.ImageCreateInfo {
		sType				  = .IMAGE_CREATE_INFO,
		pNext				  = nil,
		flags				  = nil,
		imageType			  = .D2,
		format				  = .R8G8B8A8_SRGB,
		extent				  = {width, height, 1},
		mipLevels			  = 1,
		arrayLayers			  = 1,
		samples				  = {._1},
		tiling				  = .OPTIMAL,
		usage				  = {.TRANSFER_DST, .SAMPLED} ,
		sharingMode			  = .EXCLUSIVE,
		queueFamilyIndexCount = 0,
		pQueueFamilyIndices	  = nil,
		initialLayout		  = .UNDEFINED,
	}

	if res:= renderer.fn.CreateImage(renderer.device, &image_info, nil, image);
	res != .SUCCESS do log.error("Failed to create image for font atlas!!")

	mem_requirements : vk.MemoryRequirements
	renderer.fn.GetImageMemoryRequirements(renderer.device, image^, &mem_requirements)

	alloc_info := vk.MemoryAllocateInfo {
		sType			= .MEMORY_ALLOCATE_INFO,
		pNext			= nil,
		allocationSize	= mem_requirements.size,
		memoryTypeIndex = find_memory_type(mem_requirements.memoryTypeBits,
										   {.DEVICE_LOCAL}, renderer),
	}

	if res:= renderer.fn.AllocateMemory(renderer.device, &alloc_info, nil, image_memory);
	res !=.SUCCESS do log.error("Failed to allocate memory for font atlas image!")

	renderer.fn.BindImageMemory(renderer.device, image^, image_memory^, 0)
}

create_index_buffer :: proc (renderer : ^RENDERER_CONTEXT) {
	buffer_size : vk.DeviceSize = size_of(Indices[0]) * len(Indices)

	// create staging buffer
	staging_buffer : vk.Buffer
	staging_buffer_memory : vk.DeviceMemory
	create_buffer(buffer_size, {.TRANSFER_SRC}, {.HOST_VISIBLE , .HOST_COHERENT},
				  &staging_buffer, &staging_buffer_memory, renderer)

	data : rawptr
	renderer.fn.MapMemory(renderer.device, staging_buffer_memory, 0, buffer_size, {}, &data)
	mem.copy(data, &Indices[0], int(buffer_size))
	renderer.fn.UnmapMemory(renderer.device, staging_buffer_memory)

	// index buffer creation
	create_buffer(buffer_size, { .TRANSFER_DST, .INDEX_BUFFER }, {.DEVICE_LOCAL},
				  &renderer.index_buffer, &renderer.index_buffer_memory, renderer)

	copy_buffer(staging_buffer, renderer.index_buffer,
				buffer_size, renderer)

	renderer.fn.DestroyBuffer(renderer.device, staging_buffer, nil)
	renderer.fn.FreeMemory(renderer.device, staging_buffer_memory, nil)
}

create_storage_buffer :: proc(renderer : ^RENDERER_CONTEXT) {

	buffer_size := vk.DeviceSize(size_of(Quad) * len(renderer.quads_data))

	// create staging buffer
	staging_buffer : vk.Buffer
	staging_buffer_memory : vk.DeviceMemory
	create_buffer(buffer_size, {.TRANSFER_SRC},
				  {.HOST_VISIBLE , .HOST_COHERENT},
				  &staging_buffer, &staging_buffer_memory, renderer)

	data : rawptr
	renderer.fn.MapMemory(renderer.device, staging_buffer_memory, 0, buffer_size, {}, &data)
	mem.copy(data, &renderer.quads_data[0], int(buffer_size))
	renderer.fn.UnmapMemory(renderer.device, staging_buffer_memory)

	// storage buffer creation
	create_buffer(buffer_size, { .TRANSFER_DST, .STORAGE_BUFFER }, {.DEVICE_LOCAL},
				  &renderer.storage_buffer, &renderer.storage_buffer_memory, renderer)

	copy_buffer(staging_buffer, renderer.storage_buffer, buffer_size, renderer)

	renderer.fn.DestroyBuffer(renderer.device, staging_buffer, nil)
	renderer.fn.FreeMemory(renderer.device, staging_buffer_memory, nil)
}

transition_image_layout :: proc (image : vk.Image, format : vk.Format,
								 old_layout : vk.ImageLayout,
								 new_layout : vk.ImageLayout,
								 renderer : ^RENDERER_CONTEXT){

	cb := begin_single_time_commands(renderer)

	barrier := vk.ImageMemoryBarrier {
		sType				= .IMAGE_MEMORY_BARRIER,
		pNext				= nil,
		srcAccessMask		= {},
		dstAccessMask		= {},
		oldLayout			= old_layout,
		newLayout			= new_layout,
		srcQueueFamilyIndex = vk.QUEUE_FAMILY_IGNORED,
		dstQueueFamilyIndex = vk.QUEUE_FAMILY_IGNORED,
		image				= image,
		subresourceRange	= {{.COLOR}, 0, 1, 0, 1},
	}

	source_stage, destination_stage : vk.PipelineStageFlags

	if old_layout == .UNDEFINED && new_layout == .TRANSFER_DST_OPTIMAL {
		barrier.srcAccessMask = {}
		barrier.dstAccessMask = {.TRANSFER_WRITE}

		source_stage = { .TOP_OF_PIPE }
		destination_stage = {.TRANSFER}
	} else if old_layout == .TRANSFER_DST_OPTIMAL &&
		new_layout == .SHADER_READ_ONLY_OPTIMAL {
			barrier.srcAccessMask = {.TRANSFER_WRITE}
			barrier.dstAccessMask = {.SHADER_READ}

			source_stage = {.TRANSFER}
			destination_stage = {.FRAGMENT_SHADER}
		} else do log.error("Unsupported layout transition!")

	renderer.fn.CmdPipelineBarrier(cb, source_stage,
								   destination_stage,
								   {}, 0, nil, 0, nil, 1, &barrier)

	end_single_time_commands(&cb, renderer)
}

copy_buffer_to_image :: proc(buffer : vk.Buffer, image : vk.Image,
							 width, height : u32, renderer : ^RENDERER_CONTEXT)
{
	cb := begin_single_time_commands(renderer)

	region := vk.BufferImageCopy{
		bufferOffset	  = 0,
		bufferRowLength	  = 0,
		bufferImageHeight = 0,
		imageSubresource  = {{.COLOR}, 0, 0, 1},
		imageOffset		  = {0, 0, 0},
		imageExtent		  = {width, height, 1},
	}

	renderer.fn.CmdCopyBufferToImage(cb, buffer, image,
									 .TRANSFER_DST_OPTIMAL, 1, &region)

	end_single_time_commands(&cb, renderer)
}

copy_buffer :: proc (src_buffer : vk.Buffer, dst_buffer : vk.Buffer,
					 size : vk.DeviceSize, renderer : ^RENDERER_CONTEXT) {

	cb := begin_single_time_commands(renderer)

	copy_region := vk.BufferCopy {
		srcOffset = 0,
		dstOffset = 0,
		size	  = size,
	}

	renderer.fn.CmdCopyBuffer(cb, src_buffer, dst_buffer, 1, &copy_region)

	end_single_time_commands(&cb, renderer)
}

begin_single_time_commands :: proc(renderer : ^RENDERER_CONTEXT) -> vk.CommandBuffer {
	alloc_info := vk.CommandBufferAllocateInfo {
		sType			   = .COMMAND_BUFFER_ALLOCATE_INFO,
		pNext			   = nil,
		commandPool		   = renderer.command_pool,
		level			   = .PRIMARY,
		commandBufferCount = 1,
	}

	cb : vk.CommandBuffer
	renderer.fn.AllocateCommandBuffers(renderer.device, &alloc_info, &cb)

	begin_info := vk.CommandBufferBeginInfo {
		sType			 = .COMMAND_BUFFER_BEGIN_INFO,
		pNext			 = nil,
		flags			 = {.ONE_TIME_SUBMIT},
		pInheritanceInfo = nil,
	}

	renderer.fn.BeginCommandBuffer(cb, &begin_info)

	return cb
}

end_single_time_commands :: proc (cb : ^vk.CommandBuffer, renderer : ^RENDERER_CONTEXT) {

	renderer.fn.EndCommandBuffer(cb^)

	submit_info := vk.SubmitInfo {
		sType			   = .SUBMIT_INFO,
		commandBufferCount = 1,
		pCommandBuffers	   = cb,
	}

	renderer.fn.QueueSubmit(renderer.queues[.GRAPHICS], 1, &submit_info, {})
	renderer.fn.QueueWaitIdle(renderer.queues[.GRAPHICS])

	renderer.fn.FreeCommandBuffers(renderer.device, renderer.command_pool, 1, cb)
}

create_buffer :: proc (size : vk.DeviceSize, usage : vk.BufferUsageFlags,
					   properties : vk.MemoryPropertyFlags, buffer : ^vk.Buffer,
					   buffer_memory  : ^vk.DeviceMemory,
					   renderer : ^RENDERER_CONTEXT) {
	// create staging buffer
	buffer_info := vk.BufferCreateInfo {
		sType				  = .BUFFER_CREATE_INFO,
		pNext				  = nil,
		flags				  = nil,
		size				  = size,
		usage				  = usage,
		sharingMode			  = .EXCLUSIVE,
		queueFamilyIndexCount = 0,
		pQueueFamilyIndices	  = nil,
	}

	if res:= renderer.fn.CreateBuffer(renderer.device, &buffer_info, nil, buffer);
	res != .SUCCESS{
		log.error("Failed to create buffer of size", size)
	}

	// always query for memory requirements
	mem_requirements : vk.MemoryRequirements
	renderer.fn.GetBufferMemoryRequirements(renderer.device, buffer^, &mem_requirements)

	// TODO: verify this
	mem_type := find_memory_type(mem_requirements.memoryTypeBits,
								 {.HOST_VISIBLE, .HOST_COHERENT},
								 renderer)
	if mem_type == max(u32) do log.error("Failed to find suitable memory type!!")
	else do log.info("memory type is", mem_type)

	alloc_info : vk.MemoryAllocateInfo = {
		sType			= .MEMORY_ALLOCATE_INFO,
		pNext			= nil,
		allocationSize	= mem_requirements.size,
		memoryTypeIndex = mem_type,
	}

	if res:= renderer.fn.AllocateMemory(renderer.device, &alloc_info, nil, buffer_memory);
	res != .SUCCESS do log.error("Failed to alloate buffer memory")

	renderer.fn.BindBufferMemory(renderer.device, buffer^, buffer_memory^, 0)
}

find_memory_type :: proc (type_filter : u32, properties : vk.MemoryPropertyFlags, renderer : ^RENDERER_CONTEXT) -> u32 {
	type_bits := type_filter
	for type, index in renderer.gpu_memory_properties.memoryTypes {
		if (type_bits & 1) == 1 && (type.propertyFlags & properties) == properties {
			return u32(index)
		}
		type_bits >>= 1
	}
	return max(u32)
}

create_shader_module :: proc (code : []byte, renderer : ^RENDERER_CONTEXT) -> vk.ShaderModule
{
	shader_module_info: vk.ShaderModuleCreateInfo = {
		sType	 = .SHADER_MODULE_CREATE_INFO,
		pNext	 = nil,
		flags	 = nil,
		codeSize = len(code),
		pCode	 = cast(^u32)raw_data(code),
	}

	shader_module: vk.ShaderModule
	if res := renderer.fn.CreateShaderModule(renderer.device, &shader_module_info,
											 nil, &shader_module);
	res != .SUCCESS do log.error("Failed to shader module for file")
	else do log.info("Created shader module for file")

	return shader_module
}

create_graphics_pipeline :: proc (renderer : ^RENDERER_CONTEXT, width, height : u32) {
	vertex_shader_code := #load("vulkan_vertex_shader.vert", []byte)
	fragment_shader_code := #load("vulkan_pixel_shader.frag", []byte)

	// load vertex and fragment shaders
	vertex_shader_module := create_shader_module(vertex_shader_code, renderer)
	fragment_shader_module := create_shader_module(fragment_shader_code, renderer)

	vertex_shader_stage: vk.PipelineShaderStageCreateInfo = {
		sType = .PIPELINE_SHADER_STAGE_CREATE_INFO,
		pNext = nil,
		flags = nil,
		stage = {.VERTEX},
		pName = "main",
		module = vertex_shader_module,
	}

	fragment_shader_stage: vk.PipelineShaderStageCreateInfo = {
		sType = .PIPELINE_SHADER_STAGE_CREATE_INFO,
		pNext = nil,
		flags = nil,
		stage = {.FRAGMENT},
		pName = "main",
		module = fragment_shader_module,
	}

	shader_stages := [2]vk.PipelineShaderStageCreateInfo {
		vertex_shader_stage,
		fragment_shader_stage,
	}

	vertex_input_state: vk.PipelineVertexInputStateCreateInfo = {
		sType = .PIPELINE_VERTEX_INPUT_STATE_CREATE_INFO,
	}

	dynamic_states := [?]vk.DynamicState{.VIEWPORT, .SCISSOR}
	dynamic_state: vk.PipelineDynamicStateCreateInfo = {
		sType			  = .PIPELINE_DYNAMIC_STATE_CREATE_INFO,
		pNext			  = nil,
		flags			  = nil,
		dynamicStateCount = len(dynamic_states),
		pDynamicStates	  = &dynamic_states[0],
	}

	input_assembly_state: vk.PipelineInputAssemblyStateCreateInfo = {
		sType				   = .PIPELINE_INPUT_ASSEMBLY_STATE_CREATE_INFO,
		pNext				   = nil,
		flags				   = nil,
		topology			   = .TRIANGLE_LIST,
		primitiveRestartEnable = false,
	}

	viewport: vk.Viewport = {
		x		 = 0.0,
		y		 = 0.0,
		width	 = f32(width),
		height	 = f32(height),
		minDepth = 0.0,
		maxDepth = 1.0,
	}

	scissor: vk.Rect2D = {
		offset = {0, 0},
		extent = {width, height},
	}

	viewport_state: vk.PipelineViewportStateCreateInfo = {
		sType		  = .PIPELINE_VIEWPORT_STATE_CREATE_INFO,
		pNext		  = nil,
		flags		  = nil,
		viewportCount = 1,
		pViewports	  = &viewport,
		scissorCount  = 1,
		pScissors	  = &scissor,
	}

	rasterization_state: vk.PipelineRasterizationStateCreateInfo = {
		sType = .PIPELINE_RASTERIZATION_STATE_CREATE_INFO,
		pNext = nil,
		flags = nil,
		depthClampEnable = false,
		rasterizerDiscardEnable = false,
		polygonMode = .FILL,
		cullMode = {.FRONT},
		frontFace = .COUNTER_CLOCKWISE,
		depthBiasEnable = false,
		depthBiasConstantFactor = 0.0,
		depthBiasClamp = 0.0,
		depthBiasSlopeFactor = 0.0,
		lineWidth = 1.0,
	}

	multisample_state: vk.PipelineMultisampleStateCreateInfo = {
		sType = .PIPELINE_MULTISAMPLE_STATE_CREATE_INFO,
		pNext = nil,
		flags = nil,
		rasterizationSamples = {._1},
		sampleShadingEnable = false,
		minSampleShading = 1.0,
		pSampleMask = nil,
		alphaToCoverageEnable = false,
		alphaToOneEnable = false,
	}

	color_blend_attachment: vk.PipelineColorBlendAttachmentState = {
		blendEnable = true,
		srcColorBlendFactor = .SRC_ALPHA,
		dstColorBlendFactor = .ONE_MINUS_SRC_ALPHA,
		colorBlendOp = .ADD,
		srcAlphaBlendFactor = .ONE,
		dstAlphaBlendFactor = .ZERO,
		alphaBlendOp = .ADD,
		colorWriteMask = {.R, .G, .B, .A},
	}

	color_blend_state: vk.PipelineColorBlendStateCreateInfo = {
		sType = .PIPELINE_COLOR_BLEND_STATE_CREATE_INFO,
		pNext = nil,
		flags = nil,
		logicOpEnable = false,
		logicOp = .COPY,
		attachmentCount = 1,
		pAttachments = &color_blend_attachment,
		blendConstants = {0.0, 0.0, 0.0, 0.0},
	}

	push_constant_range := vk.PushConstantRange {
		stageFlags = {.VERTEX},
		offset	   = 0,
		size	   = size_of(PUSH_CONSTANTS),
	}

	descriptor_bindings := [2]vk.DescriptorSetLayoutBinding{
		{
			binding			   = 0,
			descriptorType	   = .STORAGE_BUFFER,
			descriptorCount	   = 1,
			stageFlags		   = {.VERTEX},
			pImmutableSamplers = nil,
		},
		{
			binding			   = 1,
			descriptorType	   = .COMBINED_IMAGE_SAMPLER,
			descriptorCount	   = 1,
			stageFlags		   = {.FRAGMENT},
			pImmutableSamplers = nil,
		},
	}

	descirptor_set_layout_info := vk.DescriptorSetLayoutCreateInfo {
		sType		 = .DESCRIPTOR_SET_LAYOUT_CREATE_INFO,
		pNext		 = nil,
		flags		 = nil,
		bindingCount = u32(len(descriptor_bindings)),
		pBindings	 = &descriptor_bindings[0],
	}

	if res:= renderer.fn.CreateDescriptorSetLayout(renderer.device, &descirptor_set_layout_info,
												   nil, &renderer.descriptor_set_layout);
	res != .SUCCESS do log.error("Failed to create descriptor set layout!!")

	pipeline_layout_create_info: vk.PipelineLayoutCreateInfo = {
		sType				   = .PIPELINE_LAYOUT_CREATE_INFO,
		pNext				   = nil,
		flags				   = nil,
		setLayoutCount		   = 1,
		pSetLayouts			   = &renderer.descriptor_set_layout,
		pushConstantRangeCount = 1,
		pPushConstantRanges	   = &push_constant_range,
	}

	if res := renderer.fn.CreatePipelineLayout(renderer.device, &pipeline_layout_create_info,
											   nil, &renderer.pipeline_layout);
	res !=.SUCCESS do log.warn("Failed to creating pipeline layout")
	else do log.info("Created pipeline layout!")

	graphics_pipeline_info: vk.GraphicsPipelineCreateInfo = {
		sType = .GRAPHICS_PIPELINE_CREATE_INFO,
		pNext = nil,
		flags = nil,

		stageCount = len(shader_stages),
		pStages = &shader_stages[0],
		pVertexInputState = &vertex_input_state,
		pInputAssemblyState = &input_assembly_state,
		pTessellationState = nil,
		pViewportState = &viewport_state,
		pRasterizationState = &rasterization_state,
		pMultisampleState = &multisample_state,
		pDepthStencilState = nil,
		pColorBlendState = &color_blend_state,
		pDynamicState = &dynamic_state,
		layout = renderer.pipeline_layout,
		renderPass = renderer.render_pass,
		subpass = 0,
		basePipelineHandle = {},
		basePipelineIndex = 0,
	}

	if res := renderer.fn.CreateGraphicsPipelines(renderer.device, 0, 1,
												  &graphics_pipeline_info,
												  nil, &renderer.graphics_pipeline);
	res != .SUCCESS do log.warn("Failed to CREATE graphics pipeline")
	else do log.info("Created graphics pipeline")
}


create_image_views :: proc (renderer : ^RENDERER_CONTEXT) {
	for image, i in &renderer.images {
		renderer.image_views[i] = create_image_view(image, renderer.surface_format,
													renderer)
	}
}

create_image_view :: proc (image : vk.Image, format : vk.Format,
						   renderer : ^RENDERER_CONTEXT) -> vk.ImageView
{
	view_info := vk.ImageViewCreateInfo {
		sType			= .IMAGE_VIEW_CREATE_INFO,
		pNext			= nil,
		flags			= nil,
		image			= image,
		viewType			= .D2,
		format			= format,
		components		= {},
		subresourceRange = {{.COLOR}, 0, 1, 0, 1},
	}

	image_view : vk.ImageView
	if res:= renderer.fn.CreateImageView(renderer.device, &view_info, nil, &image_view);
	res != .SUCCESS do log.error("Failed to create image view")

	return image_view
}

create_frame_buffers :: proc (renderer : ^RENDERER_CONTEXT, width,height : u32)
{
	for image_view, index in renderer.image_views {
		attachments := [?]vk.ImageView{image_view}
		create_info : vk.FramebufferCreateInfo = {
			sType = .FRAMEBUFFER_CREATE_INFO,
			pNext = nil,
			flags = nil,
			renderPass = renderer.render_pass,
			attachmentCount = 1,
			pAttachments	= &attachments[0],
			width			= width,
			height			= height,
			layers			= 1,
		}

		if res := renderer.fn.CreateFramebuffer(renderer.device,&create_info,nil,
												&renderer.frame_buffers[index]);
		res != .SUCCESS do log.warn("Failed to create frame buffer", index)
		else do log.info("Created Frame buffer", index)
	}
}

create_renderpass :: proc(renderer : ^RENDERER_CONTEXT) {

	color_attachment: vk.AttachmentDescription = {
		flags = nil,
		format = renderer.surface_format,
		samples = {._1},
		loadOp = .CLEAR,
		storeOp = .STORE,
		stencilLoadOp = .DONT_CARE,
		stencilStoreOp = .DONT_CARE,
		initialLayout = .UNDEFINED,
		finalLayout = .PRESENT_SRC_KHR,
	}

	attachment_ref: vk.AttachmentReference = {
		attachment = 0,
		layout	   = .COLOR_ATTACHMENT_OPTIMAL,
	}

	resolved_attachment : vk.AttachmentReference = {
		0, .COLOR_ATTACHMENT_OPTIMAL,
	}

	subpass: vk.SubpassDescription = {
		flags					= nil,
		pipelineBindPoint		= .GRAPHICS,
		inputAttachmentCount	= 0,
		pInputAttachments		= nil,
		colorAttachmentCount	= 1,
		pColorAttachments		= &attachment_ref,
		pResolveAttachments		= nil,
		pDepthStencilAttachment = nil,
		preserveAttachmentCount = 0,
		pPreserveAttachments	= nil,
	}

	dependency: vk.SubpassDependency = {
		srcSubpass = vk.SUBPASS_EXTERNAL,
		dstSubpass = 0,
		srcStageMask = {.COLOR_ATTACHMENT_OUTPUT},
		dstStageMask = {.COLOR_ATTACHMENT_OUTPUT},
		srcAccessMask = {},
		dstAccessMask = {.COLOR_ATTACHMENT_WRITE},
		dependencyFlags = nil,
	}

	render_pass_create_info: vk.RenderPassCreateInfo = {
		sType			= .RENDER_PASS_CREATE_INFO,
		pNext			= nil,
		flags			= nil,
		attachmentCount = 1,
		pAttachments	= &color_attachment,
		subpassCount	= 1,
		pSubpasses		= &subpass,
		dependencyCount = 1,
		pDependencies	= &dependency,
	}

	if res := renderer.fn.CreateRenderPass(renderer.device, &render_pass_create_info, nil,
										   &renderer.render_pass);
	res != .SUCCESS do log.error("Failed to create render pass")
	else do log.info("Created render pass")
}

init_swapchain_properties :: proc(r : ^RENDERER_CONTEXT) {

	surface_caps : vk.SurfaceCapabilitiesKHR
	r.fn.GetPhysicalDeviceSurfaceCapabilitiesKHR(r.gpu, r.surface, &surface_caps)
	assert(surface_caps.supportedCompositeAlpha & {.OPAQUE} != nil,
		   "Supported surface caps not found")

	supported : b32
	r.fn.GetPhysicalDeviceSurfaceSupportKHR(r.gpu, 0, r.surface, &supported)
	assert(bool(supported), "Supported GPU surface not found")

	count : u32
	r.fn.GetPhysicalDeviceSurfacePresentModesKHR(r.gpu, r.surface, &count, nil)
	present_modes := make([]vk.PresentModeKHR, count, context.temp_allocator)
	r.fn.GetPhysicalDeviceSurfacePresentModesKHR(r.gpu, r.surface, &count, &present_modes[0])

	preferred_present_mode : vk.PresentModeKHR = .IMMEDIATE
	for present_mode in present_modes {
		if present_mode == .MAILBOX {
			preferred_present_mode = .MAILBOX
			break;
		}
	}

	min_image_count:u32 = 2
	if min_image_count < surface_caps.minImageCount {
		if surface_caps.minImageCount > 5 {
			log.error("Min image for swapchain creation is too large :",
					  surface_caps.minImageCount)
		}
		min_image_count = surface_caps.minImageCount
	}

	if surface_caps.maxImageCount > 0 &&
		min_image_count > surface_caps.maxImageCount {
			min_image_count = surface_caps.maxImageCount
		}

	r.images_count = min_image_count
}

create_swapchain :: proc(app : ^my_application) {

	old_swapchain := app.renderer.swapchain
	fn, r := &app.renderer.fn, &app.renderer

	surface_capabilities : vk.SurfaceCapabilitiesKHR
	fn.GetPhysicalDeviceSurfaceCapabilitiesKHR(r.gpu, r.surface,
											   &surface_capabilities)

	// TODO: validate present mode
	r.present_mode = .FIFO

	r.images_count = 3
	if r.images_count < surface_capabilities.minImageCount {
		r.images_count = surface_capabilities.minImageCount
	}
	extent : vk.Extent2D
	if surface_capabilities.currentExtent.width == 0xFFFFFFFF {
		extent.width = app.width
		extent.height = app.height

		if extent.width < surface_capabilities.minImageExtent.width {
			extent.width = surface_capabilities.minImageExtent.width
		} else if extent.width > surface_capabilities.maxImageExtent.width {
			extent.width = surface_capabilities.maxImageExtent.width
		}

		if extent.height < surface_capabilities.minImageExtent.height {
			extent.height = surface_capabilities.minImageExtent.height
		} else if extent.height > surface_capabilities.maxImageExtent.height {
			extent.height = surface_capabilities.maxImageExtent.height
		}
	} else {
		extent = surface_capabilities.currentExtent;
		app.width = surface_capabilities.currentExtent.width;
		app.height = surface_capabilities.currentExtent.height;
	}

	if surface_capabilities.maxImageExtent.width == 0 ||
		surface_capabilities.maxImageExtent.height == 0 {
			app.is_minimized = true;
			return;
		} else {
			app.is_minimized = false;
		}

	create_info : vk.SwapchainCreateInfoKHR = {
		sType					= .SWAPCHAIN_CREATE_INFO_KHR,
		pNext					= nil,
		flags					= nil,
		surface					= r.surface,
		minImageCount			= r.images_count,
		imageFormat				= .B8G8R8A8_SRGB,
		imageColorSpace			= .SRGB_NONLINEAR,
		imageExtent				= extent,
		imageArrayLayers		= 1,
		imageUsage				= {.COLOR_ATTACHMENT},
		imageSharingMode		= .EXCLUSIVE,
		queueFamilyIndexCount	= 1,
		pQueueFamilyIndices		= nil,
		preTransform			= {.IDENTITY},
		compositeAlpha			= {.OPAQUE},
		presentMode				= .IMMEDIATE, // .FIFO
		clipped					= false,
		oldSwapchain			= old_swapchain,
	}

	if res := fn.CreateSwapchainKHR(r.device, &create_info, nil, &r.swapchain);
	res != .SUCCESS do log.error("Failed to create swapchain")
	else do log.info("Created swapchain")

	if old_swapchain != {} do fn.DestroySwapchainKHR(r.device, old_swapchain, nil)

	fn.GetSwapchainImagesKHR(r.device, r.swapchain,
							 &r.images_count,nil )

	r.images = make([]vk.Image, r.images_count, context.allocator)

	fn.GetSwapchainImagesKHR(r.device,r.swapchain,
							 &r.images_count, &r.images[0])
}

create_command_pool :: proc(renderer : ^RENDERER_CONTEXT) {

	create_info : vk.CommandPoolCreateInfo = {
		sType			 = .COMMAND_POOL_CREATE_INFO,
		pNext			 = nil,
		flags			 = {.RESET_COMMAND_BUFFER},
		queueFamilyIndex = u32(renderer.queue_indices[.GRAPHICS])
	}

	if res := renderer.fn.CreateCommandPool(renderer.device, &create_info,
											nil, &renderer.command_pool);
	res != .SUCCESS do log.error("Failed to create command pool", res)
	else do log.info("created command pool")
}

create_syncs :: proc(renderer : ^RENDERER_CONTEXT) {
	fence_info : vk.FenceCreateInfo = {
		sType = .FENCE_CREATE_INFO,
		flags = {.SIGNALED}
	}

	semaphore_info:= vk.SemaphoreCreateInfo { sType = .SEMAPHORE_CREATE_INFO }

	for i in 0 ..<MAX_FRAMES_IN_FLIGHT {
		if err:=renderer.fn.CreateFence(renderer.device,&fence_info,nil,
										&renderer.in_flight_fence[i]);
		err != .SUCCESS do log.error("Failed to create fence", i)
		else do log.info("Created fence",i)

		if err:=renderer.fn.CreateSemaphore(renderer.device, &semaphore_info,
											nil,&renderer.image_available[i]);
		err != .SUCCESS do log.error("Failed to create image available semaphore", i)
		else do log.info("Created image available semaphore",i)

		if err:=renderer.fn.CreateSemaphore(renderer.device, &semaphore_info,
											nil,&renderer.render_finished[i]);
		err != .SUCCESS do log.error("Failed to create render finished semaphore", i)
		else do log.info("Created render finished semaphore",i)
	}
}

choose_surface_format :: proc(renderer : ^RENDERER_CONTEXT) -> vk.Format {
	num_formats : u32
	renderer.fn.GetPhysicalDeviceSurfaceFormatsKHR(renderer.gpu,
												   renderer.surface, &num_formats, nil)
	assert(num_formats > 0, "No surface formats available")

	formats := make([]vk.SurfaceFormatKHR, num_formats, context.temp_allocator)
	renderer.fn.GetPhysicalDeviceSurfaceFormatsKHR(renderer.gpu,
												   renderer.surface,
												   &num_formats, raw_data(formats))

	when ODIN_DEBUG {
		log.info("Found", num_formats, "surface formats")
		for f in formats do log.info(f.format)
	}

	for f in formats {
		#partial switch f.format {
			// any of these formats is fine
			case .R8G8B8A8_SRGB, .B8G8R8A8_SRGB,
				.R8G8B8A8_UNORM, .B8G8R8A8_UNORM:
			return f.format
		}
	}
	return nil
}

create_device :: proc(renderer : ^RENDERER_CONTEXT) {
	find_queue_families(renderer)
	unique_indices : map[int]b8
	defer delete(unique_indices)

	for i in renderer.queue_indices do unique_indices[i] = true

	queue_priority : f32 = 1.0

	queue_create_info := vk.DeviceQueueCreateInfo{
		sType			 = .DEVICE_QUEUE_CREATE_INFO,
		pNext			 = nil,
		flags			 = nil,
		queueFamilyIndex = 0,//u32(i),
		queueCount		 = 1,
		pQueuePriorities = &queue_priority,
	}

	device_features: vk.PhysicalDeviceFeatures
	renderer.fn.GetPhysicalDeviceFeatures(renderer.gpu, &device_features)
	device_features.samplerAnisotropy = true

	device_extensions := [1]cstring{"VK_KHR_swapchain"}

	create_info: vk.DeviceCreateInfo = {
		sType					= .DEVICE_CREATE_INFO,
		pNext					= nil,
		flags					= nil,
		queueCreateInfoCount	= 1,
		pQueueCreateInfos		= &queue_create_info,
		enabledLayerCount		= 0,
		ppEnabledLayerNames		= nil,
		enabledExtensionCount	= 1,
		ppEnabledExtensionNames = &device_extensions[0],
		pEnabledFeatures		= &device_features,
	}

	if res := renderer.fn.CreateDevice(renderer.gpu, &create_info, nil,&renderer.device);
	res != .SUCCESS {
		log.error("Failed to create logical device")
		return
	} else do log.info("Created a logical device")
}

find_queue_families :: proc(renderer : ^RENDERER_CONTEXT){
	queue_count : u32
	for &i in &renderer.queue_indices do i = -1

	renderer.fn.GetPhysicalDeviceQueueFamilyProperties(renderer.gpu, &queue_count, nil)
	available_queues := make([]vk.QueueFamilyProperties,
							 queue_count, context.temp_allocator)

	renderer.fn.GetPhysicalDeviceQueueFamilyProperties(renderer.gpu, &queue_count,
													   raw_data(available_queues))

	for v, i in available_queues {
		if .GRAPHICS in v.queueFlags && renderer.queue_indices[.GRAPHICS] == -1 {
			renderer.queue_indices[.GRAPHICS] = i
		}

		present_support: b32
		renderer.fn.GetPhysicalDeviceSurfaceSupportKHR (renderer.gpu, u32(i),
														renderer.surface, &present_support)
		if present_support && renderer.queue_indices[.PRESENT] == -1 {
			renderer.queue_indices[.PRESENT] = i
		}
		for family in renderer.queue_indices do if family == -1 do continue
		break
	}

	for i, j in renderer.queue_indices do log.info(j, "value is : ", i)
}

create_surface :: proc (renderer : ^RENDERER_CONTEXT, display : ^vk.wl_display, surface : ^vk.wl_surface) {
	surface_info : vk.WaylandSurfaceCreateInfoKHR = {
		sType	=	.WAYLAND_SURFACE_CREATE_INFO_KHR,
		pNext	=	nil,
		flags	=	nil,
		display =	display,
		surface =	surface,
	}

	if res:=renderer.fn.
		CreateWaylandSurfaceKHR(renderer.instance,&surface_info, nil,&renderer.surface);
	res != .SUCCESS do log.error("Failed to create wayland surface")
	else do log.info("Successfully created a wayland surface")
}

pick_gpu :: proc (renderer : ^RENDERER_CONTEXT){
	gpu_count : u32

	renderer.fn.EnumeratePhysicalDevices(renderer.instance, &gpu_count, nil)

	if gpu_count == 0 do log.error("Failed to find a valid GPU!!")
	else if gpu_count < 2 do log.info("Found 1 GPU!")
	else do log.info("Found", gpu_count, "GPUs!!")

	gpus := make([]vk.PhysicalDevice, gpu_count, context.temp_allocator)
	renderer.fn.EnumeratePhysicalDevices(renderer.instance, &gpu_count, raw_data(gpus))

	gpus_properties := make([]vk.PhysicalDeviceProperties, gpu_count, context.temp_allocator)

	for _gpu, index in gpus do renderer.fn.GetPhysicalDeviceProperties(_gpu, &gpus_properties[index])

	if gpu_count > 0 {
		renderer.gpu = gpus[0]
		renderer.gpu_properties = gpus_properties[0]
		renderer.fn.GetPhysicalDeviceMemoryProperties(renderer.gpu, &renderer.gpu_memory_properties)
		log.info("picked", cstring(&renderer.gpu_properties.deviceName[0]), "GPU!")
	}
}

create_instance :: proc (renderer : ^RENDERER_CONTEXT){
	extensions_count, layers_count : u32

	required_extensions := [2]cstring{"VK_KHR_surface", "VK_KHR_wayland_surface"}

	app_info : vk.ApplicationInfo = {
		sType			   = .APPLICATION_INFO,
		pApplicationName   = "In the Jungle, the mighty Jungle",
		applicationVersion = vk.MAKE_VERSION(1, 1, 0),
		pEngineName		   = "The Lion sleep tonight!",
		engineVersion	   = vk.MAKE_VERSION(1, 1, 0),
		apiVersion		   = vk.API_VERSION_1_0,
	}

	create_info: vk.InstanceCreateInfo
	create_info.sType = .INSTANCE_CREATE_INFO
	create_info.pApplicationInfo = &app_info

	log.info("enumerating insatnce extension properties")
	renderer.fn.EnumerateInstanceExtensionProperties(nil, &extensions_count, nil)
	when ODIN_DEBUG {
		if extensions_count > 0 {
			log.info("Found", extensions_count, "extensions!")
		} else {
			log.warn("Failed to fetch available instance extension properties!")
		}
	}
	log.info("enumerating insatnce extension properties")
	if !(extensions_count > 0) {return}

	// defer is not called here because the entire temp_allocator
	// is freed at once after initialization is done
	available_extensions := make([]vk.ExtensionProperties, extensions_count, context.temp_allocator)

	renderer.fn.EnumerateInstanceExtensionProperties(nil, &extensions_count,
													 raw_data(available_extensions))

	when ODIN_DEBUG {
		log.info("Available", extensions_count, "extensions are:")
		for &ext,i in available_extensions {
			log.infof("\t[%02d] - %s ",i+1, cstring(&ext.extensionName[0]))
		}
	}

	validation: for required in required_extensions {
		for &extension in available_extensions {
			if required == cstring(&extension.extensionName[0]){
				log.info("Required extension", required, "is supported.")
				continue validation
			}
		}
		log.error("Extension", required, "is not found!!")
		log.error("All required extensions are not present!")
		return
	}

	create_info.enabledExtensionCount = len(required_extensions)
	create_info.ppEnabledExtensionNames = &required_extensions[0]

	// enable validation layer for debug build
	when ODIN_DEBUG {
		layers_present := true
		required_layer := [2]cstring{"VK_LAYER_KHRONOS_validation",
									 "VK_LAYER_LUNARG_api_dump"}

		fn.EnumerateInstanceLayerProperties(&layers_count, nil)
		if layers_count > 0 {
			log.info("Found", layers_count, "layers!")
		} else {
			log.warn("Failed to fetch available instance layers!")
			return
		}

		available_layers := make([]vk.LayerProperties, layers_count, context.temp_allocator)

		fn.EnumerateInstanceLayerProperties(&layers_count, raw_data(available_layers))

		for &layer, i in available_layers {
			log.infof("\t[%02d] - %s ", i + 1, cstring(&layer.layerName[0]))
		}

		layer_validation_loop: for req_layer in required_layer {
			for &layer in available_layers {
				if req_layer == cstring(&layer.layerName[0]) {
					log.infof("Required layer \"%s\" is present.", req_layer)
					continue layer_validation_loop
				}
			}
			layers_present = false
			log.error("Layer \"", req_layer, "\"is not found!!")
			log.error("Required layers are not present!`")
		}

		if layers_present {
			create_info.enabledLayerCount = len(required_layer)
			create_info.ppEnabledLayerNames = &required_layer[0]
		}else {
			log.error("disabling validation")
			create_info.enabledLayerCount = 0
			create_info.ppEnabledLayerNames = nil
		}
	}

	if renderer.fn.CreateInstance(&create_info, nil, &renderer.instance) != .SUCCESS {
		log.error("Failed to create instance")
		return
	} else do log.info("Instance created")
}

app_handle_keymap :: proc "c" (data : rawptr, wl_keyboard : ^client.wl_keyboard, format : u32, fd : i32, size : u32) {}

app_handle_enter :: proc "c" (data : rawptr, wl_keyboard : ^client.wl_keyboard, serial : u32, surfacesurface : ^client.wl_surface, keys : ^client.Array) {}

app_handle_leave :: proc "c" (data : rawptr, wl_keyboard : ^client.wl_keyboard, serial : u32, surfacesurface : ^client.wl_surface) {}

app_handle_key :: proc "c" (data : rawptr, wl_keyboard : ^client.wl_keyboard, serial : u32, time : u32, key : u32, state : u32) {
	// app := cast(^my_application)data
	// if state == u32(client.WAYLAND_KEYBOARD_KEY_STATE.PRESSED) do return
	// if state == u32(client.WAYLAND_KEYBOARD_KEY_STATE.PRESSED) {
	//	if key == 1 /* KEY_ESC */ {
	//		context = runtime.default_context()
	//		fmt.println("escape pressed")
	//		update_window(cast(^MY_APPLICATION)data)
	//		// app.running = false
	//	}
	// }
}

app_handle_modifiers :: proc "c" (data : rawptr, wl_keyboard : ^client.wl_keyboard, serial : u32, mods_depressed : u32, mods_latched : u32, mods_locked : u32, group : u32){
	// context = runtime.default_context()
	// fmt.println(serial, mods_depressed, mods_latched, mods_locked, group)
}

app_repeat_info :: proc "c" (data : rawptr, wl_keyboard : ^client.wl_keyboard, rate : i32, delay : i32){}

app_keyboard_listener := client.wl_keyboard_listener {
	app_handle_keymap, app_handle_enter, app_handle_leave,
	app_handle_key, app_handle_modifiers, app_repeat_info
}

app_xdg_toplevel_configure :: proc "c" (data : rawptr, xdg_toplevel : ^client.xdg_toplevel, width : i32, height : i32, states : ^client.Array){
	app := cast(^my_application)data

	if width > 0 {
		app.width = u32(width)
	}

	if height > 0 {
		app.height = u32(height)
	}
}

app_xdg_close :: proc "c" (data : rawptr, xdg_toplevel : ^client.xdg_toplevel){
	app := cast(^my_application)data
	app.running = false
}

app_xdg_surface_configure :: proc "c" (data : rawptr, xdg_surface : ^client.xdg_surface, serial : u32){
	app := cast(^my_application)data

	app.xdg.surface->ack_configure(serial)

	if app.wait_for_configure {
		context = runtime.default_context()
		// fmt.println("Resizing")
		recreate_swapchain(app)
		update_window(app)
	}

	app.wait_for_configure = true
}

app_xdg_surface_listener : client.xdg_surface_listener =  { app_xdg_surface_configure }

app_registry_listener : client.wl_registry_listener =
	{ app_registry_global, app_registry_global_remove }

app_registry_global :: proc "c" (data : rawptr, _registry : ^client.wl_registry, name : u32, interface_name : cstring, version : u32) {
	app := cast(^my_application)data

	if interface_name == app.wl.compositor.interface.name {
		min_version := version < 4 ? version : 4
		app.wl.compositor.type = cast(^client.wl_compositor)app.wl.registry->bind(name, app.wl.compositor.interface, min_version)
	}
	else if interface_name == app.xdg.wm_base.interface.name {
		app.xdg.wm_base.type = cast(^client.xdg_wm_base)app.wl.registry->bind(name, &app.xdg.wm_base.interface, 1)
		app.xdg.wm_base->add_listener(&app_xdg_wm_base_listener, app)
	}
	else if interface_name == app.wl.seat.interface.name {
		app.wl.seat.type = cast(^client.wl_seat)app.wl.registry->bind(name, app.wl.seat.interface, 1)
		app.wl.seat->add_listener(&app_seat_listener , app)
	}
}

app_seat_handle_capabilities :: proc "c" (data : rawptr, wl_seat : ^client.wl_seat, capabilities : u32){
	app := cast(^my_application)data

	if capabilities & u32(client.WAYLAND_SEAT_CAPABILITY.KEYBOARD) > 0 &&
		app.wl.keyboard.type == nil {
			app.wl.seat->get_keyboard()
			app.wl.keyboard->add_listener(&app_keyboard_listener, data)
		}
	else if !(capabilities & u32(client.WAYLAND_SEAT_CAPABILITY.KEYBOARD) > 0 &&
			  app.wl.keyboard.type != nil) {
		app.wl.keyboard->destroy()
		app.wl.keyboard.type = nil
	}
}

app_seat_name :: proc "c" (data : rawptr, wl_seat : ^client.wl_seat, name : cstring){}

app_seat_listener := client.wl_seat_listener {
	app_seat_handle_capabilities, app_seat_name
}

app_registry_global_remove :: proc "c" (data : rawptr, wl_registry : ^client.wl_registry,
										name : u32) {}

app_xdg_wm_base_listener : client.xdg_wm_base_listener = { app_ping }

app_ping :: proc "c" (data : rawptr, xdg_wm_base : ^client.xdg_wm_base, serial : u32){
	client.xdg_wm_base_pong(xdg_wm_base, serial)
}

font_draw :: proc (x,y : i32, text : string, app : ^my_application) {
	offset := 1
	// x_offset, y_offset : i32 = i32(x), i32(y)
	x_offset := x
	y_offset := y
	for t,index in text {
		if t > 127 {
			fmt.println("Only ASCII charactes are supported!!")
			os.exit(143)
		}

		char_info := &app.renderer.font.char_info[t]
		app.renderer.quads_data[offset].ID = .FONT
		app.renderer.quads_data[offset].x = x_offset - char_info.bearing_x
		app.renderer.quads_data[offset].y = y - char_info.bearing_y
		app.renderer.quads_data[offset].width	  = char_info.width
		app.renderer.quads_data[offset].height	  = char_info.height
		app.renderer.quads_data[offset].uv_x	  = char_info.u
		app.renderer.quads_data[offset].uv_y	  = char_info.v
		app.renderer.quads_data[offset].uv_width  = char_info.uv_width
		app.renderer.quads_data[offset].uv_height = char_info.uv_height

		x_offset += i32(char_info.advance >> 6)

		offset += 1
		if offset + 1 > len(app.renderer.quads_data) do break
	}
}


load_vulkan_functions :: proc (t : ^$T) {
	count, ok := dynlib.initialize_symbols(t, VULKAN_LIBRARY_NAME , "vk" , "_library")
	when ODIN_DEBUG {
		if(count < 0 || ok == false) {
			log.errorf("Failed to load \"%s\" proc", VULKAN_LIBRARY_NAME)
		} else do log.infof("Loaded \"%d\" symbols", count)
	}
}

MY_APPLICATION_VK_FUNCTIONS :: struct {
	_library : dynlib.Library,

	// global level functions
	EnumerateInstanceExtensionProperties : vk.ProcEnumerateInstanceExtensionProperties,
	EnumerateInstanceLayerProperties : vk.ProcEnumerateInstanceLayerProperties,
	CreateInstance : vk.ProcCreateInstance,

	// instance level functions
	EnumeratePhysicalDevices : vk.ProcEnumeratePhysicalDevices,
	EnumerateDeviceExtensionProperties : vk.ProcEnumerateDeviceExtensionProperties,
	GetPhysicalDeviceFeatures : vk.ProcGetPhysicalDeviceFeatures,
	GetPhysicalDeviceProperties	 : vk.ProcGetPhysicalDeviceProperties,
	GetPhysicalDeviceQueueFamilyProperties : vk.ProcGetPhysicalDeviceQueueFamilyProperties,
	GetPhysicalDeviceMemoryProperties : vk.ProcGetPhysicalDeviceMemoryProperties,
	GetPhysicalDeviceFormatProperties : vk.ProcGetPhysicalDeviceFormatProperties,
	CreateDevice : vk.ProcCreateDevice,
	DestroyInstance : vk.ProcDestroyInstance,
	GetDeviceProcAddr : vk.ProcGetDeviceProcAddr,

	// instance extension functions
	GetPhysicalDeviceSurfacePresentModesKHR : vk.ProcGetPhysicalDeviceSurfacePresentModesKHR,
	GetPhysicalDeviceSurfaceSupportKHR : vk.ProcGetPhysicalDeviceSurfaceSupportKHR,
	GetPhysicalDeviceSurfaceCapabilitiesKHR : vk.ProcGetPhysicalDeviceSurfaceCapabilitiesKHR,
	GetPhysicalDeviceSurfaceFormatsKHR : vk.ProcGetPhysicalDeviceSurfaceFormatsKHR,
	DestroySurfaceKHR : vk.ProcDestroySurfaceKHR,
	GetPhysicalDeviceWaylandPresentationSupportKHR : vk.ProcGetPhysicalDeviceWaylandPresentationSupportKHR,
	CreateWaylandSurfaceKHR : vk.ProcCreateWaylandSurfaceKHR,

	// device level functions
	GetDeviceQueue				: vk.ProcGetDeviceQueue,
	DeviceWaitIdle				: vk.ProcDeviceWaitIdle,
	DestroyDevice				: vk.ProcDestroyDevice,
	CreateBuffer				: vk.ProcCreateBuffer,
	GetBufferMemoryRequirements : vk.ProcGetBufferMemoryRequirements,
	AllocateMemory				: vk.ProcAllocateMemory,
	BindBufferMemory			: vk.ProcBindBufferMemory,
	CmdPipelineBarrier			: vk.ProcCmdPipelineBarrier,
	CreateImage					: vk.ProcCreateImage,
	GetImageMemoryRequirements	: vk.ProcGetImageMemoryRequirements,
	BindImageMemory				: vk.ProcBindImageMemory,
	CreateImageView				: vk.ProcCreateImageView,
	MapMemory					: vk.ProcMapMemory,
	FlushMappedMemoryRanges		: vk.ProcFlushMappedMemoryRanges,
	UnmapMemory					: vk.ProcUnmapMemory,
	CmdCopyBuffer				: vk.ProcCmdCopyBuffer,
	CmdCopyBufferToImage		: vk.ProcCmdCopyBufferToImage,
	CmdCopyImageToBuffer		: vk.ProcCmdCopyImageToBuffer,
	BeginCommandBuffer			: vk.ProcBeginCommandBuffer,
	EndCommandBuffer			: vk.ProcEndCommandBuffer,
	QueueSubmit					: vk.ProcQueueSubmit,
	DestroyImageView			: vk.ProcDestroyImageView,
	DestroyImage				: vk.ProcDestroyImage,
	DestroyBuffer				: vk.ProcDestroyBuffer,
	FreeMemory					: vk.ProcFreeMemory,
	CreateCommandPool			: vk.ProcCreateCommandPool,
	AllocateCommandBuffers		: vk.ProcAllocateCommandBuffers,
	CreateSemaphore				: vk.ProcCreateSemaphore,
	CreateFence					: vk.ProcCreateFence,
	WaitForFences				: vk.ProcWaitForFences,
	ResetFences					: vk.ProcResetFences,
	DestroyFence				: vk.ProcDestroyFence,
	DestroySemaphore			: vk.ProcDestroySemaphore,
	ResetCommandBuffer			: vk.ProcResetCommandBuffer,
	FreeCommandBuffers			: vk.ProcFreeCommandBuffers,
	ResetCommandPool			: vk.ProcResetCommandPool,
	DestroyCommandPool			: vk.ProcDestroyCommandPool,
	CreateBufferView			: vk.ProcCreateBufferView,
	DestroyBufferView			: vk.ProcDestroyBufferView,
	QueueWaitIdle				: vk.ProcQueueWaitIdle,
	CreateSampler				: vk.ProcCreateSampler,
	CreateDescriptorSetLayout	: vk.ProcCreateDescriptorSetLayout,
	CreateDescriptorPool		: vk.ProcCreateDescriptorPool,
	AllocateDescriptorSets		: vk.ProcAllocateDescriptorSets,
	UpdateDescriptorSets		: vk.ProcUpdateDescriptorSets,
	CmdBindDescriptorSets		: vk.ProcCmdBindDescriptorSets,
	FreeDescriptorSets			: vk.ProcFreeDescriptorSets,
	ResetDescriptorPool			: vk.ProcResetDescriptorPool,
	DestroyDescriptorPool		: vk.ProcDestroyDescriptorPool,
	DestroyDescriptorSetLayout	: vk.ProcDestroyDescriptorSetLayout,
	DestroySampler				: vk.ProcDestroySampler,
	CreateRenderPass			: vk.ProcCreateRenderPass,
	CreateFramebuffer			: vk.ProcCreateFramebuffer,
	DestroyFramebuffer			: vk.ProcDestroyFramebuffer,
	DestroyRenderPass			: vk.ProcDestroyRenderPass,
	CmdBeginRenderPass			: vk.ProcCmdBeginRenderPass,
	CmdEndRenderPass			: vk.ProcCmdEndRenderPass,
	CreateGraphicsPipelines		: vk.ProcCreateGraphicsPipelines,
	DestroyPipeline				: vk.ProcDestroyPipeline,
	DestroyEvent				: vk.ProcDestroyEvent,
	DestroyQueryPool			: vk.ProcDestroyQueryPool,
	CreateShaderModule			: vk.ProcCreateShaderModule,
	DestroyShaderModule			: vk.ProcDestroyShaderModule,
	CreatePipelineLayout		: vk.ProcCreatePipelineLayout,
	DestroyPipelineLayout		: vk.ProcDestroyPipelineLayout,
	CmdBindPipeline				: vk.ProcCmdBindPipeline,
	CmdSetViewport				: vk.ProcCmdSetViewport,
	CmdSetScissor				: vk.ProcCmdSetScissor,
	CmdBindVertexBuffers		: vk.ProcCmdBindVertexBuffers,
	CmdDraw						: vk.ProcCmdDraw,
	CmdDrawIndexed				: vk.ProcCmdDrawIndexed,
	CmdDispatch					: vk.ProcCmdDispatch,
	CmdCopyImage				: vk.ProcCmdCopyImage,
	CmdPushConstants			: vk.ProcCmdPushConstants,
	CmdClearColorImage			: vk.ProcCmdClearColorImage,
	CmdBindIndexBuffer			: vk.ProcCmdBindIndexBuffer,
	CmdExecuteCommands			: vk.ProcCmdExecuteCommands,
	CmdClearAttachments			: vk.ProcCmdClearAttachments,

	// device extension functions
	CreateSwapchainKHR			: vk.ProcCreateSwapchainKHR,
	GetSwapchainImagesKHR		: vk.ProcGetSwapchainImagesKHR,
	AcquireNextImageKHR			: vk.ProcAcquireNextImageKHR,
	QueuePresentKHR				: vk.ProcQueuePresentKHR,
	DestroySwapchainKHR			: vk.ProcDestroySwapchainKHR,
}

vertex_shader_code : cstring = `
#version 450

layout(location = 0) out vec2 fragColor;
layout(location = 1) out uint quad_id;
layout(location = 2) out float time;

layout(push_constant) uniform constants{
  uint screen_width;
  uint screen_height;
  float ellapsed_time;
} pc;

struct Quad{
  uint id;
  int x, y;
  uint width, height;
  float uv_x, uv_y, uv_width, uv_height;
};

layout (set =0, binding = 0)  buffer Q{
  Quad quads[];
};

Quad quad = quads[gl_InstanceIndex];

vec3 vertices[4] = vec3[](
		vec3(quad.x, quad.y, 0.0),
		vec3(quad.x + quad.width, quad.y, 0.0),
		vec3(quad.x + quad.width, quad.y + quad.height, 0.0),
		vec3(quad.x, quad.y + quad.height, 0.0)
);

vec2 uv[4] = vec2[](
		vec2(quad.uv_x, quad.uv_y  ),
		vec2(quad.uv_x + quad.uv_width , quad.uv_y),
		vec2(quad.uv_x + quad.uv_width, quad.uv_y + quad.uv_height ),
		vec2(quad.uv_x, quad.uv_y + quad.uv_height )
);

void main() {
	vec2 normalizePos = 2.0 * abs(vec2(vertices[gl_VertexIndex].x / pc.screen_width, vertices[gl_VertexIndex].y / pc.screen_height)) - 1.0;

	gl_Position = vec4(normalizePos, 0.0, 1.0);
	fragColor = uv[gl_VertexIndex];
	quad_id = quad.id;
	time = pc.ellapsed_time;
}
`

fragment_shader_code : cstring = `
#version 450

layout(location = 0) in vec2 fragColor;
layout(location = 1) in flat uint quad_id;
layout(location = 2) in float iTime;

layout(binding = 1) uniform sampler2D texSampler;

layout(location = 0) out vec4 outColor;

void main() {
	if (quad_id == 0) {
		vec3 col = 0.5 + 0.5 * cos( iTime + fragColor.xyx + vec3(0,2,4));
		outColor = vec4(col, 1.0);
	} else {
		outColor = texture(texSampler, fragColor);
	}
}
`
