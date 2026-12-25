extends Node
## Plays through the real loading and the real Play button, as on a phone. Run: godot -- flow=early or flow=normal
var m; var how:="normal"; var bad:=0
func see(n:String)->void:
	var p:Vector3=m.pl.global_position; var d:float=m.cam.global_position.distance_to(p); var front:bool=not m.cam.is_position_behind(p+Vector3.UP); var ok:=d<9. and front
	print("PASS " if ok else "FAIL ",n," camera ",snappedf(d,.1)," m from Sheru, in front ",front," warming ",m.warming); bad+=int(not ok)
func _ready()->void:
	if how!="normal":
		while not m.warming or m.cam.global_position.y>200.: await get_tree().process_frame # the speed check has begun
	else:
		while not m.ready_to_play: await get_tree().process_frame
	if how=="forced": m.start() # even if something starts it too soon, the camera must stay with him
	else: m.hud.start_p.get_meta("play").pressed.emit()
	print("PLAY at ",Time.get_ticks_msec(),"ms")
	if how=="early": print("PASS " if not m.started else "FAIL ","too early: the game waits"); bad+=int(m.started)
	while not m.started: await get_tree().process_frame
	print("STARTED at ",Time.get_ticks_msec(),"ms")
	await get_tree().process_frame; await get_tree().process_frame; see("right after Play")
	m.hud.stick=Vector2(0,1); for i in 90: await get_tree().physics_frame
	m.hud.stick=Vector2.ZERO; see("after walking"); m.select_gun(1); for i in 30: await get_tree().physics_frame
	see("with a gun"); for i in 40: await get_tree().process_frame
	see("later"); print("cover gone ",m.cover==null); print("RESULT bad=",bad); get_tree().quit(bad)
