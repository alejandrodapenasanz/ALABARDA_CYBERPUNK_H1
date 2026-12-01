extends SceneTree

func _init() -> void:
    var ultimate := UltimateController.new()
    for id in UltimateController.ORDER:
        ultimate.set_equipped(id)
        print("equipped=", id, " default=", ultimate.display_name(), " explicit=", ultimate.display_name(id))
    ultimate.free()
    quit()
