extends Node3D
## Spielszene. Esc speichert und kehrt ins Hauptmenü zurück.
var cam := FlyCamera.new()
var sky := SkySystem.new()

func _ready() -> void:
	GameSettings.load_file()
	GameSettings.apply(get_tree())
	if SaveManager.slot == "":
		SaveManager.new_game()
	var gen := TerrainGen.new(1337)
	var d := SaveManager.current
	cam.position = Vector3(0, maxf(gen.height(0, 0), 0.0) + 40.0, 0)
	if d.has("pos"):
		cam.position = Vector3(d.pos[0], d.pos[1], d.pos[2])
		cam.yaw = d.yaw
		cam.pitch = d.pitch
		sky.hour = d.hour
	add_child(cam)
	add_child(sky)
	var world := WorldStreamer.new()
	world.gen = gen
	world.target = cam
	add_child(world)

func save_game() -> void:
	var p := cam.position
	SaveManager.current = {"pos": [p.x, p.y, p.z], "yaw": cam.yaw, "pitch": cam.pitch, "hour": sky.hour}
	SaveManager.save(SaveManager.current)

func _unhandled_key_input(e: InputEvent) -> void:
	if e.is_action_pressed("pause"):
		save_game()
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()
