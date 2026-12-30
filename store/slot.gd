extends RefCounted
## Keep an intact previous generation when replacing a user save.
var path: String
func _init(filename: String):
	path = filename

func write(state: Dictionary) -> bool:
	var f := FileAccess.open(path + ".new", FileAccess.WRITE)
	if f == null: return false
	f.store_string(JSON.stringify(state))
	f.flush()
	var ok := f.get_error() == OK
	f.close()
	if not ok: return false
	var dir := DirAccess.open(path.get_base_dir())
	if dir == null: return false
	var name := path.get_file()
	if dir.file_exists(name):
		if dir.file_exists(name + ".bak") and dir.remove(name + ".bak") != OK: return false
		if dir.rename(name, name + ".bak") != OK: return false
	if dir.rename(name + ".new", name) == OK: return true
	if dir.file_exists(name + ".bak"): dir.rename(name + ".bak",name)
	return false

func read() -> Dictionary:
	var src := path if FileAccess.file_exists(path) else path + ".bak"
	if not FileAccess.file_exists(src): return {}
	var f := FileAccess.open(src,FileAccess.READ)
	if not f or f.get_length() > 32768: return {}
	var parsed = JSON.parse_string(f.get_as_text())
	return parsed if parsed is Dictionary else {}
