class_name SaveManager
extends RefCounted
## Schnittstelle für Spielstände. Neue Daten einfach ins Dictionary aufnehmen.
const DIR := "user://saves/"
static var slot := ""
static var current := {}

static func new_game() -> void:
	slot = "save_%d" % int(Time.get_unix_time_from_system())
	current = {}

static func save(data: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	data["time"] = Time.get_unix_time_from_system()
	data["date"] = Time.get_datetime_string_from_system(false, true)
	var f := FileAccess.open(DIR + slot + ".json", FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))

static func list() -> Array:
	var out := []
	DirAccess.make_dir_recursive_absolute(DIR)
	for file in DirAccess.get_files_at(DIR):
		var d = JSON.parse_string(FileAccess.get_file_as_string(DIR + file))
		if d is Dictionary and d.has("time"):
			d["slot"] = file.get_basename()
			out.append(d)
	out.sort_custom(func(a, b): return a.time > b.time)
	return out

static func select(d: Dictionary) -> void:
	slot = d.slot
	current = d
