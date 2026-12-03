extends RefCounted
## B4 test support (not a suite): isolated save folders under user://test_saves/, never the real
## user://saves/progress.json. Each test gets a fresh folder and removes only what it created.

const ROOT := "user://test_saves"


static func new_dir(label: String) -> String:
    var dir := "%s/%s_%d_%d" % [ROOT, label, Time.get_ticks_usec(), randi() % 100000]
    DirAccess.make_dir_recursive_absolute(dir)
    return dir


static func path_in(dir: String) -> String:
    return dir + "/progress.json"


static func write_text(file_path: String, text: String) -> void:
    var file := FileAccess.open(file_path, FileAccess.WRITE)
    file.store_string(text)
    file.close()


static func files(dir: String) -> PackedStringArray:
    var names := DirAccess.get_files_at(dir)
    names.sort()
    return names


## Removes a test folder created by new_dir (refuses anything outside ROOT).
static func cleanup(dir: String) -> void:
    if not dir.begins_with(ROOT + "/"):
        return
    for name in DirAccess.get_files_at(dir):
        DirAccess.remove_absolute(ProjectSettings.globalize_path(dir + "/" + name))
    DirAccess.remove_absolute(ProjectSettings.globalize_path(dir))
