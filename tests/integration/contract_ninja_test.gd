extends GdUnitTestSuite
## D-106 · The D-104 ninjas are mixed with the guards of the real contract: every floor with guards has
## at least one ninja and one ordinary guard, all on the floor's own security network. Also the new
## attrezzo: drug packs lying on surfaces of the contract rooms and the USB stick of the safehouse.

const World = preload("res://tests/support/test_world.gd")
const Fixture = preload("res://tests/support/save_fixture.gd")
const Main = preload("res://scripts/main.gd")

var save_dir := ""
var nodes: Array[Node] = []


func before_test() -> void:
    World.release_all()
    WorldClock.reset()
    Main.respawn_in_hideout = false
    Main.briefing_enabled = false
    Main.contract_session = {}
    save_dir = Fixture.new_dir("contract_ninja")


func after_test() -> void:
    World.release_all()
    Main.briefing_enabled = true
    Main.contract_session = {}
    for node in nodes:
        if is_instance_valid(node):
            node.free()
    nodes.clear()
    Fixture.cleanup(save_dir)


func _game(in_contract: bool) -> Node:
    Main.contract_session = {"active": true} if in_contract else {}
    var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
    var game := scene.instantiate()
    game.capture_mouse_on_start = false
    game.save_path = Fixture.path_in(save_dir)
    game.reload_hook = func(): pass
    add_child(game)
    nodes.append(game)
    for i in range(5):
        await get_tree().physics_frame
    return game


func test_ninjas_are_mixed_with_the_guards_on_every_floor() -> void:
    var game = await _game(true)
    var contract: YakuzaContract = game.contract
    var total := 0
    for floor in contract.floors:
        var ninjas := floor.enemies.filter(func(e): return e is NinjaEnemy)
        var guards := floor.enemies.filter(func(e): return not e is NinjaEnemy)
        assert_int(ninjas.size()).override_failure_message("floor %d has no ninja" % floor.index).is_greater(0)
        assert_int(guards.size()).override_failure_message("floor %d has no guard" % floor.index).is_greater(0)
        for ninja in ninjas:
            assert_str(ninja.archetype.display_name).is_equal("NINJA")
            assert_bool(floor.network.enemies.has(ninja)).is_true()
        total += ninjas.size()
    assert_int(total).is_equal(5)


func test_drug_packs_lie_on_surfaces_of_the_contract_rooms() -> void:
    var game = await _game(true)
    var floors: Array = game.contract.floors
    var counts := floors.map(func(f): return f.find_children("DrugPack*", "Node3D", false, false).size())
    assert_array(counts).is_equal([5, 2, 0, 4])
    for floor in floors:
        for pack: Node3D in floor.find_children("DrugPack*", "Node3D", false, false):
            # lying flat: thinner than wide, never below the surface it was put on
            assert_float(OfficeProps.footprint(pack).y).is_less(0.1)
            assert_float(pack.position.y).is_greater(0.6)


func test_usb_stick_on_the_bench_reader_and_on_every_firmware_mailer() -> void:
    var game = await _game(false)
    var stick := game.hideout.find_child("ReaderUsbStick", true, false) as Node3D
    assert_object(stick).is_not_null()
    assert_str(stick.get_meta("model", "")).is_equal(DeliveryPackage.USB_STICK)
    var package := DeliveryPackage.new()
    package.kind = SaveData.KIND_FIRMWARE
    package.display_name = "TEST"
    add_child(package)
    nodes.append(package)
    assert_object(package.find_child("UsbStick", false, false)).is_not_null()
