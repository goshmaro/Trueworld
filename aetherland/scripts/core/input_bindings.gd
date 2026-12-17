class_name InputBindings
extends RefCounted
## Neue Aktionen einfach in LIST ergänzen: [id, Name, Standard]
## Standard: positive Zahl = Taste, negative Zahl = Maustaste
static var LIST := {
	"Bewegung": [["move_forward", "Vorwärts", KEY_W], ["move_back", "Rückwärts", KEY_S], ["move_left", "Links", KEY_A],
		["move_right", "Rechts", KEY_D], ["jump", "Springen", KEY_SPACE], ["run", "Rennen", KEY_SHIFT], ["crouch", "Schleichen", KEY_CTRL]],
	"Interaktion": [["interact", "Interagieren", KEY_E], ["inventory", "Inventar", KEY_I], ["map", "Karte", KEY_M], ["quests", "Questübersicht", KEY_J]],
	"Kampf": [["attack", "Primärer Angriff", -MOUSE_BUTTON_LEFT], ["attack_alt", "Sekundärer Angriff", -MOUSE_BUTTON_RIGHT], ["dodge", "Ausweichen", KEY_Q],
		["skill_1", "Fähigkeit 1", KEY_1], ["skill_2", "Fähigkeit 2", KEY_2], ["skill_3", "Fähigkeit 3", KEY_3], ["skill_4", "Fähigkeit 4", KEY_4]],
	"Sonstige": [["pause", "Pausemenü", KEY_ESCAPE], ["flashlight", "Taschenlampe", KEY_F]],
}
static var codes := {}

static func all() -> Array:
	var out := []
	for group in LIST.values():
		out.append_array(group)
	return out

static func load_from(c: ConfigFile) -> void:
	for a in all():
		set_code(a[0], c.get_value("keys", a[0], a[2]))

static func set_code(id: String, code: int) -> void:
	codes[id] = code
	if not InputMap.has_action(id):
		InputMap.add_action(id)
	InputMap.action_erase_events(id)
	var e: InputEvent
	if code < 0:
		e = InputEventMouseButton.new()
		e.button_index = -code
	else:
		e = InputEventKey.new()
		e.physical_keycode = code
	InputMap.action_add_event(id, e)

## Ist die Taste schon belegt, werden beide Aktionen getauscht.
static func rebind(id: String, code: int) -> void:
	for other in codes:
		if other != id and codes[other] == code:
			set_code(other, codes[id])
	set_code(id, code)

static func text(id: String) -> String:
	var code: int = codes[id]
	if code < 0:
		return {1: "Linke Maustaste", 2: "Rechte Maustaste", 3: "Mittlere Maustaste"}.get(-code, "Maustaste %d" % -code)
	return OS.get_keycode_string(code)
