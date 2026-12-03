class_name SaveStore
extends RefCounted
## H13 · Atomic save file with recovery (policy approved by the creator, P-005/D-042).
##
## Save: write `<path>.tmp` → re-read and validate it → move the current file to `<path>.bak`
## (replacing the previous backup) → move the tmp file to `<path>`. A crash at any step leaves either
## the old file, the backup or a complete validated tmp on disk.
## Load: the main file if valid; otherwise a valid tmp (interrupted save) or the backup; otherwise a new
## game. Damaged files are NEVER deleted: they are kept as `<path>.corrupt-N` and reported as notices.
## A file from a newer schema is never touched and blocks writes (the game runs in memory only).
## Default location user://saves/progress.json; `--save-slot=<name>` after `--` on the command line
## selects user://saves/<name>.json so manual tests never touch the creator's real progress.

const SAVE_DIR := "user://saves"
const DEFAULT_SLOT := "progress"

## Test seam to simulate a crash: "after_tmp" stops once the tmp file is written, "after_backup"
## once the old file has been moved to .bak. Empty = normal save.
var fail_at := ""
var path: String
var last_error := ""


func _init(save_path: String = "") -> void:
    path = save_path if save_path != "" else default_path()


## user://saves/<slot>.json, slot from `--save-slot=<name>` (letters, digits, _ and - only).
static func default_path() -> String:
    var slot := DEFAULT_SLOT
    for arg in OS.get_cmdline_user_args():
        if arg.begins_with("--save-slot="):
            var name := arg.trim_prefix("--save-slot=")
            if name.is_valid_filename() and not name.contains(".") and name != "":
                slot = name
    return "%s/%s.json" % [SAVE_DIR, slot]


func tmp_path() -> String:
    return path + ".tmp"


func bak_path() -> String:
    return path + ".bak"


## Returns {data: SaveData, source: "main"|"tmp"|"bak"|"new", notices: PackedStringArray,
## blocked: bool, needs_write: bool}. `needs_write` is true when a recovered state should be written
## back as the main file (the caller decides when; GameState does it at once).
func load_state() -> Dictionary:
    var notices := PackedStringArray()
    var damaged: Array[String] = []
    for candidate in [["main", path], ["tmp", tmp_path()], ["bak", bak_path()]]:
        var file_path: String = candidate[1]
        if not FileAccess.file_exists(file_path):
            continue
        var parsed := SaveData.parse_json(FileAccess.get_file_as_string(file_path))
        if parsed.ok:
            var data: SaveData = parsed.data
            for repair in data.repairs:
                notices.append("%s (%s)" % [repair, candidate[0]])
            for bad in damaged:
                notices.append("ARCHIVO DAÑADO CONSERVADO: %s" % _preserve(bad))
            if candidate[0] != "main":
                notices.append("GUARDADO RECUPERADO DESDE %s" % candidate[0].to_upper())
            return {"data": data, "source": candidate[0], "notices": notices, "blocked": false,
                    "needs_write": candidate[0] != "main" or not data.repairs.is_empty()}
        if parsed.get("future", false):
            notices.append("GUARDADO DE UNA VERSIÓN FUTURA (%s): no se modifica, partida solo en memoria" % candidate[0])
            return {"data": SaveData.new_game(), "source": "new", "notices": notices, "blocked": true,
                    "needs_write": false}
        if candidate[0] == "tmp" and FileAccess.file_exists(path):
            continue  # an unfinished tmp next to a damaged main is just a partial write: keep it, try .bak
        damaged.append(file_path)
        notices.append("%s NO VÁLIDO: %s" % [candidate[0].to_upper(), parsed.error])
    for bad in damaged:
        notices.append("ARCHIVO DAÑADO CONSERVADO: %s" % _preserve(bad))
    return {"data": SaveData.new_game(), "source": "new", "notices": notices, "blocked": false,
            "needs_write": false}


## Atomic save. Returns OK or an error (last_error explains it); on error the previous main file is intact
## or recoverable from tmp/bak.
func save(data: SaveData) -> Error:
    last_error = ""
    var dir_error := DirAccess.make_dir_recursive_absolute(path.get_base_dir())
    if dir_error != OK and not DirAccess.dir_exists_absolute(path.get_base_dir()):
        return _error(dir_error, "cannot create %s" % path.get_base_dir())
    var text := data.to_json()
    var file := FileAccess.open(tmp_path(), FileAccess.WRITE)
    if file == null:
        return _error(FileAccess.get_open_error(), "cannot write %s" % tmp_path())
    file.store_string(text)
    file.flush()
    file.close()
    if not SaveData.parse_json(FileAccess.get_file_as_string(tmp_path())).ok:
        return _error(ERR_FILE_CORRUPT, "tmp verification failed")
    if fail_at == "after_tmp":
        return _error(ERR_UNAVAILABLE, "simulated crash after tmp")
    if FileAccess.file_exists(path):
        if FileAccess.file_exists(bak_path()):
            var removed := DirAccess.remove_absolute(_global(bak_path()))
            if removed != OK:
                return _error(removed, "cannot replace %s" % bak_path())
        var moved := DirAccess.rename_absolute(_global(path), _global(bak_path()))
        if moved != OK:
            return _error(moved, "cannot move %s to backup" % path)
    if fail_at == "after_backup":
        return _error(ERR_UNAVAILABLE, "simulated crash after backup")
    var promoted := DirAccess.rename_absolute(_global(tmp_path()), _global(path))
    if promoted != OK:
        return _error(promoted, "cannot promote tmp to %s" % path)
    return OK


## Moves a damaged file aside as <file>.corrupt-N (first free N). Returns the new path.
func _preserve(file_path: String) -> String:
    var index := 1
    while FileAccess.file_exists("%s.corrupt-%d" % [file_path, index]):
        index += 1
    var target := "%s.corrupt-%d" % [file_path, index]
    if DirAccess.rename_absolute(_global(file_path), _global(target)) != OK:
        return "%s (no se pudo renombrar; sigue en su sitio)" % file_path
    return target


func _global(file_path: String) -> String:
    return ProjectSettings.globalize_path(file_path)


func _error(code: Error, message: String) -> Error:
    last_error = "%s (%s)" % [message, error_string(code)]
    return code
