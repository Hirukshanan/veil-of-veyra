extends RefCounted

static func free_scene_and_drain_audio(tree: SceneTree, scene: Node) -> void:
	var scene_id := scene.get_instance_id()
	scene.queue_free()
	await tree.process_frame
	# AudioServer releases stopped playback on its mixer thread. Fixed-FPS
	# scene timers can expire before that thread has mixed the stopped streams.
	var deadline := Time.get_ticks_msec() + 250
	while Time.get_ticks_msec() < deadline:
		OS.delay_msec(10)
		await tree.process_frame
	assert(not is_instance_id_valid(scene_id), "Test scene did not free during teardown")
