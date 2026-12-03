class_name TrophyCatalog
extends Resource
## B5 · H18 · Data of the safehouse showcase (resources/progress/trophies.tres). Read-only for the game:
## unlocking happens elsewhere (future boss/contract rewards write SaveData.trophies / flags).

@export var trophies: Array = []


func validation_errors() -> Array[String]:
    var errors: Array[String] = []
    var seen := {}
    for entry in trophies:
        if not entry is TrophyItem:
            errors.append("every entry must be a TrophyItem")
            continue
        if entry.id == "" or seen.has(entry.id):
            errors.append("duplicated or empty id '%s'" % entry.id)
        seen[entry.id] = true
        if entry.display_name == "" or entry.locked_hint == "":
            errors.append("%s: needs a name and a locked hint" % entry.id)
        if (entry.unlock_flag == "") != (entry.unlock_name == ""):
            errors.append("%s: unlock_flag and unlock_name go together" % entry.id)
    return errors
