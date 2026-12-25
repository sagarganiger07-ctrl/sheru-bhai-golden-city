extends Node
## Photographs the camera spots used while loading. Run: godot -- pose
var m
func _ready()->void:
	while not m.ready_to_play: await get_tree().process_frame
	m.set_process(false); m.hud.root.visible=false
	for i in 8:
		m.cam.position=Vector3(0,6,90); m.cam.basis=Basis(Vector3.UP,i*TAU/8.); for k in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("user://pose%d.png"%i)
	get_tree().quit()
