class_name DeliveryBay
extends Node3D
## B5 · H17 · Physical deliveries of the safehouse: purchase → persistent queue → doorbell → package at
## the door → pick up / carry / drop (F) → workbench → assembly in steps (weapon 4, upgrade 3) or USB
## install (firmware) → usable. The state machine and its saving live in GameState (one transaction per
## transition); this node only shows it and runs the timed parts:
## - Arrival: while something is QUEUED and the door has room, one package arrives every
##   `delivery_delay_s` (doorbell sound + lamp + HUD notice).
## - Workbench: F starts the next step; it takes `step_s` (USB: `usb_install_s`) while the player stays
##   within `cancel_distance_m` with control. Leaving, opening a terminal or dying cancels only the step
##   in progress: completed steps are saved and resume later, also after closing the game.
## - Carrying is not saved: a carried/dropped package keeps its saved stage and reappears at the door
##   (or on the bench) after a restart. Never lost, never duplicated (GameState.reconcile_deliveries).
## Timings PROVISIONAL_VALUE / PENDING_PLAYTEST. Local coordinates are relative to the Hideout node.

signal notice(text: String, seconds: float)
signal bell_rang(key: String)
## Emitted after an upgrade was mounted or a firmware USB installed: effects apply from the next attempt.
signal effects_changed(key: String)
signal item_ready(key: String, kind: String, item_id: String)

const DOOR_SPOTS: Array[Vector3] = [Vector3(6.4, 0, -3.3), Vector3(5.4, 0, -3.3), Vector3(4.4, 0, -3.3)]
const BENCH_SPOT := Vector3(-7.05, 0.95, 0.9)
const BELL_POS := Vector3(7.3, 2.95, 0)
const CARRY_OFFSET := Vector3(0.0, -0.5, -0.9)
const WEAPON_STEPS: Array[String] = ["ABRIR LA CAJA", "ENSAMBLAR EL CUERPO", "MONTAR CAÑÓN / HOJA", "CALIBRAR Y PROBAR"]
const UPGRADE_STEPS: Array[String] = ["ABRIR LA CAJA", "DESMONTAR LA PIEZA DE SERIE", "MONTAR LA MEJORA"]
const HOME_VIDEO := preload("res://resources/art_samples/font/HomeVideo-Regular.ttf")

@export var delivery_delay_s := 4.0
@export var step_s := 1.2
@export var usb_install_s := 2.5
@export var cancel_distance_m := 3.0

var game_state: GameState
var player: PlayerController
## key → DeliveryPackage in the world (door, floor, hands or bench).
var packages: Dictionary = {}
var arrival_left := -1.0
## Work in progress on the bench: {key, kind, left, total, step} or {} when idle.
var work: Dictionary = {}
var bell_player: AudioStreamPlayer3D
var _bell_lamp: MeshInstance3D
var _bell_glow_left := 0.0
var _bench_screen: Label3D
var _last_progress_notice := -1


func _ready() -> void:
    _build_bell()
    _bench_screen = Label3D.new()
    _bench_screen.font = HOME_VIDEO
    _bench_screen.font_size = 28
    _bench_screen.pixel_size = 0.004
    _bench_screen.modulate = Color("9fffd8")
    _bench_screen.position = BENCH_SPOT + Vector3(-0.35, 0.75, 1.25)
    _bench_screen.rotation.y = PI * 0.5
    add_child(_bench_screen)
    sync()


## Rebuilds the visible packages from the saved queue (on load and after any transaction).
func sync() -> void:
    if game_state == null:
        return
    var alive := {}
    for entry in game_state.deliveries():
        if entry.stage == SaveData.QUEUED:
            continue
        alive[entry.key] = true
        var package: DeliveryPackage = packages.get(entry.key)
        if package == null or not is_instance_valid(package):
            package = _spawn(entry)
        if entry.stage == SaveData.BENCH and not _is_held(package):
            _put_on_bench(package)
        package.show_progress(int(entry.step), game_state.delivery_steps(entry.key))
    for key in packages.keys():
        if not alive.has(key):
            var stale: DeliveryPackage = packages[key]
            if is_instance_valid(stale):
                if _is_held(stale):
                    player.carried = null
                stale.queue_free()
            packages.erase(key)
    _refresh_bench_screen()


func _spawn(entry: Dictionary) -> DeliveryPackage:
    var package := DeliveryPackage.new()
    package.key = entry.key
    package.kind = entry.kind
    package.item_id = entry.item
    package.display_name = game_state.delivery_name(entry.key)
    package.bay = self
    package.name = "Package_%s" % entry.key.replace(":", "_")
    add_child(package)
    package.position = _free_door_spot()
    packages[entry.key] = package
    return package


func _free_door_spot() -> Vector3:
    for spot in DOOR_SPOTS:
        var taken := false
        for package in packages.values():
            if is_instance_valid(package) and package.get_parent() == self and package.position.distance_to(spot) < 0.4:
                taken = true
        if not taken:
            return spot
    return DOOR_SPOTS[0] + Vector3(0, 0, 0.8)


func _is_held(package: Node) -> bool:
    return player != null and player.carried == package


# --- Queue and doorbell ---------------------------------------------------------------------------

func _physics_process(delta: float) -> void:
    _tick_arrival(delta)
    _tick_work(delta)
    if _bell_glow_left > 0.0:
        _bell_glow_left -= delta
        _bell_lamp.visible = _bell_glow_left > 0.0 and fmod(_bell_glow_left, 0.4) > 0.2


func _tick_arrival(delta: float) -> void:
    if game_state == null:
        return
    var waiting := not game_state.data.deliveries_in(SaveData.QUEUED).is_empty() \
            and game_state.data.deliveries_in(SaveData.DELIVERED).size() < GameState.DOOR_CAPACITY
    if not waiting:
        arrival_left = -1.0
        return
    if arrival_left < 0.0:
        arrival_left = delivery_delay_s
    arrival_left -= delta
    if arrival_left > 0.0:
        return
    arrival_left = -1.0
    var result := game_state.arrive_next_delivery(game_state.next_transaction_id("arrive"))
    if not result.ok:
        return
    sync()
    ring_bell(result.key)


func ring_bell(key: String) -> void:
    _bell_glow_left = 1.6
    if bell_player != null:
        bell_player.play()
    bell_rang.emit(key)
    # H22 · sound caption (option SUBTÍTULOS DE SONIDO); the arrival notice is always shown
    var caption := "♪ DING-DONG · " if GameSettings.captions_enabled() else ""
    notice.emit("%sPAQUETE EN LA PUERTA DE LA GUARIDA: %s" % [caption, game_state.delivery_name(key)], 3.0)


func _build_bell() -> void:
    _bell_lamp = MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 0.09
    sphere.height = 0.18
    _bell_lamp.mesh = sphere
    var glow := StandardMaterial3D.new()
    glow.albedo_color = Color("ffc23d")
    glow.emission_enabled = true
    glow.emission = Color("ffc23d")
    glow.emission_energy_multiplier = 3.0
    _bell_lamp.material_override = glow
    _bell_lamp.position = BELL_POS
    _bell_lamp.visible = false
    add_child(_bell_lamp)
    bell_player = AudioStreamPlayer3D.new()
    bell_player.stream = doorbell_stream()
    bell_player.position = BELL_POS
    bell_player.unit_size = 6.0
    add_child(bell_player)


## Two-tone doorbell generated in code (no audio asset): 0.35 s at 659 Hz then 0.5 s at 523 Hz, decaying.
static func doorbell_stream() -> AudioStreamWAV:
    var rate := 22050
    var data := PackedByteArray()
    for spec in [[659.25, 0.35], [523.25, 0.5]]:
        var samples := int(rate * spec[1])
        for i in range(samples):
            var t := float(i) / rate
            var envelope := exp(-4.0 * t)
            var value := int(clampf(sin(TAU * spec[0] * t) * envelope * 0.45, -1.0, 1.0) * 32767.0)
            data.append(value & 0xFF)
            data.append((value >> 8) & 0xFF)
    var stream := AudioStreamWAV.new()
    stream.format = AudioStreamWAV.FORMAT_16_BITS
    stream.mix_rate = rate
    stream.stereo = false
    stream.data = data
    return stream


# --- Carry and drop -------------------------------------------------------------------------------

## F on a package: into the hands. A package on the bench can only be taken back while it is blocked
## (e.g. an upgrade whose weapon is not assembled yet) and never during a step.
func pick_up(package: DeliveryPackage, actor: Node) -> bool:
    var who := actor as PlayerController
    if who == null or who.carried != null or not who.can_act():
        return false
    var entry := game_state.delivery(package.key)
    if entry.is_empty():
        return false
    if entry.stage == SaveData.BENCH:
        if not work.is_empty() or game_state.bench_blocker(package.key) == "":
            notice.emit("EL PAQUETE ESTÁ EN MONTAJE: termínalo en la mesa", 1.5)
            return false
        var result := game_state.take_from_bench(package.key, game_state.next_transaction_id("bench_take"))
        if not result.ok:
            notice.emit("NO SE PUDO RETIRAR (%s)" % result.code, 2.0)
            return false
    _hold(package, who)
    return true


func _hold(package: DeliveryPackage, who: PlayerController) -> void:
    who.carried = package
    who.set_secondary_held(false)
    if who.weapon != null:
        who.weapon.visible = false
    package.set_held(true)
    package.reparent(who.camera, false)
    package.position = CARRY_OFFSET
    package.rotation = Vector3.ZERO
    _refresh_bench_screen()


func _release(package: DeliveryPackage, who: PlayerController) -> void:
    who.carried = null
    if who.weapon != null:
        who.weapon.visible = true
    package.set_held(false)
    package.reparent(self, false)
    package.rotation = Vector3.ZERO


## F with hands full and no target that accepts the package: put it down in front of the player (on
## the floor; nearer if a wall is in the way). Its saved stage does not change.
func drop(package: DeliveryPackage, actor: Node) -> bool:
    var who := actor as PlayerController
    if who == null or who.carried != package:
        return false
    var forward := -who.global_transform.basis.z
    forward.y = 0.0
    forward = forward.normalized() if forward.length() > 0.01 else Vector3.FORWARD
    var space := who.get_world_3d().direct_space_state
    var reach := 0.9
    var ahead := PhysicsRayQueryParameters3D.create(who.global_position, who.global_position + forward * (reach + 0.4),
            PhysicsLayers.WORLD, [who.get_rid()])
    var wall := space.intersect_ray(ahead)
    if not wall.is_empty():
        reach = maxf(0.0, who.global_position.distance_to(wall.position) - 0.5)
    var target := who.global_position + forward * reach
    var down := PhysicsRayQueryParameters3D.create(target + Vector3.UP * 0.5, target + Vector3.DOWN * 3.0,
            PhysicsLayers.WORLD, [who.get_rid()])
    var ground := space.intersect_ray(down)
    var floor_y: float = ground.position.y if not ground.is_empty() else who.global_position.y - 0.9
    _release(package, who)
    package.global_position = Vector3(target.x, floor_y, target.z)
    notice.emit("PAQUETE EN EL SUELO · llévalo a la MESA DE MONTAJE", 1.5)
    return true


# --- Workbench ------------------------------------------------------------------------------------

func bench_accepts(item: Node) -> bool:
    return item is DeliveryPackage and game_state.bench_delivery().is_empty()


## F on the workbench: with a package in the hands, place it; otherwise work on the package there.
func use_bench(actor: Node) -> bool:
    var who := actor as PlayerController
    if who == null:
        return false
    if who.carried is DeliveryPackage:
        return _place_on_bench(who.carried, who)
    var entry := game_state.bench_delivery()
    if entry.is_empty():
        notice.emit("MESA VACÍA · trae un paquete de la puerta (F para recogerlo)", 2.0)
        return false
    if not work.is_empty():
        return false
    var blocker := game_state.bench_blocker(entry.key)
    if blocker != "":
        # Blocked (weapon not assembled / firmware prerequisite missing): F takes it back to the hands.
        var package: DeliveryPackage = packages.get(entry.key)
        notice.emit("%s · %s" % [game_state.delivery_name(entry.key), _blocker_text(blocker, entry)], 3.0)
        return package != null and pick_up(package, who)
    return start_work(entry)


func _place_on_bench(package: DeliveryPackage, who: PlayerController) -> bool:
    var result := game_state.place_on_bench(package.key, game_state.next_transaction_id("bench_place"))
    if not result.ok:
        notice.emit("NO CABE EN LA MESA (%s)" % result.code, 1.5)
        return false
    _release(package, who)
    _put_on_bench(package)
    var entry := game_state.delivery(package.key)
    var blocker := game_state.bench_blocker(package.key)
    notice.emit("%s EN LA MESA · %s" % [package.display_name,
            _blocker_text(blocker, entry) if blocker != "" else "F para empezar"], 2.0)
    _refresh_bench_screen()
    return true


func _put_on_bench(package: DeliveryPackage) -> void:
    if package.get_parent() != self:
        package.reparent(self, false)
    package.position = BENCH_SPOT
    package.rotation = Vector3(0, PI * 0.5, 0)


func start_work(entry: Dictionary) -> bool:
    var total := usb_install_s if entry.kind == SaveData.KIND_FIRMWARE else step_s
    work = {"key": entry.key, "kind": entry.kind, "left": total, "total": total, "step": int(entry.step)}
    _last_progress_notice = -1
    notice.emit("%s · %s" % [game_state.delivery_name(entry.key), step_label(entry)], total + 0.5)
    _refresh_bench_screen()
    return true


func _tick_work(delta: float) -> void:
    if work.is_empty():
        return
    if player == null or not player.input_enabled or player.is_dead() \
            or player.global_position.distance_to(to_global(BENCH_SPOT)) > cancel_distance_m:
        cancel_work()
        return
    work.left -= delta
    var percent := int(100.0 * (1.0 - maxf(work.left, 0.0) / work.total))
    var fifth := floori(percent / 20.0)
    if work.kind == SaveData.KIND_FIRMWARE and fifth != _last_progress_notice:
        _last_progress_notice = fifth
        notice.emit(usb_progress_text(percent), 1.0)
    _refresh_bench_screen(percent)
    if work.left > 0.0:
        return
    var key: String = work.key
    var kind: String = work.kind
    work = {}
    var result: Dictionary
    if kind == SaveData.KIND_FIRMWARE:
        result = game_state.install_usb(key, game_state.next_transaction_id("usb"))
    else:
        result = game_state.assembly_step(key, game_state.next_transaction_id("step"))
    var item_id: String = key.split(":", true, 1)[1]
    var label := game_state.delivery_name(key) if not game_state.delivery(key).is_empty() else _item_label(kind, item_id)
    if not result.ok:
        notice.emit("%s · FALLO: %s · sin cambios" % [label, result.code], 3.0)
        sync()
        return
    if kind == SaveData.KIND_FIRMWARE or result.code == "COMPLETED":
        sync()
        item_ready.emit(key, kind, item_id)
        match kind:
            SaveData.KIND_WEAPON:
                notice.emit("%s MONTADA · disponible en el ARSENAL" % label, 3.0)
            SaveData.KIND_UPGRADE:
                notice.emit("%s INSTALADA · reiniciando intento para aplicarla" % label, 3.0)
                effects_changed.emit(key)
            SaveData.KIND_FIRMWARE:
                notice.emit("FIRMWARE %s INSTALADO · reiniciando intento para activarlo" % item_id, 3.0)
                effects_changed.emit(key)
        return
    sync()
    var entry := game_state.delivery(key)
    notice.emit("%s · PASO %d/%d COMPLETADO · F para el siguiente" % [label, int(entry.step),
            game_state.delivery_steps(key)], 2.0)


func cancel_work() -> void:
    if work.is_empty():
        return
    var key: String = work.key
    work = {}
    var entry := game_state.delivery(key)
    notice.emit("MONTAJE CANCELADO · pasos completados %d/%d (se conservan)" % [int(entry.get("step", 0)),
            game_state.delivery_steps(key)], 2.0)
    _refresh_bench_screen()


func is_working() -> bool:
    return not work.is_empty()


func step_label(entry: Dictionary) -> String:
    var step := int(entry.step)
    match entry.kind:
        SaveData.KIND_WEAPON:
            return "PASO %d/%d: %s" % [step + 1, WEAPON_STEPS.size(), WEAPON_STEPS[mini(step, WEAPON_STEPS.size() - 1)]]
        SaveData.KIND_UPGRADE:
            return "PASO %d/%d: %s" % [step + 1, UPGRADE_STEPS.size(), UPGRADE_STEPS[mini(step, UPGRADE_STEPS.size() - 1)]]
    return "INSTALAR USB %s" % entry.item


static func usb_progress_text(percent: int) -> String:
    var filled := clampi(floori(percent / 10.0), 0, 10)
    return "> mount /dev/usb0 · install firmware [%s%s] %d%%" % ["#".repeat(filled), "-".repeat(10 - filled), percent]


## Prompt of the workbench for the HUD.
func bench_prompt() -> String:
    if player != null and player.carried is DeliveryPackage:
        return "F  ·  DEJAR %s EN LA MESA" % player.carried.display_name if game_state.bench_delivery().is_empty() \
                else "MESA OCUPADA · F suelta el paquete aquí"
    var entry := game_state.bench_delivery()
    if entry.is_empty():
        return "MESA DE MONTAJE · vacía (trae un paquete de la puerta)"
    if not work.is_empty():
        return "MONTANDO… no te alejes (cancelar = alejarse)"
    var blocker := game_state.bench_blocker(entry.key)
    if blocker != "":
        return "F  ·  RETIRAR %s (%s)" % [game_state.delivery_name(entry.key), _blocker_text(blocker, entry)]
    return "F  ·  %s · %s" % [game_state.delivery_name(entry.key), step_label(entry)]


func _blocker_text(code: String, entry: Dictionary) -> String:
    match code:
        "WEAPON_NOT_ASSEMBLED":
            var item := game_state.catalog.item(entry.get("item", ""))
            var weapon := WeaponSlots.data_for(StringName(item.weapon_id)) if item != null else null
            return "monta antes el arma %s" % (weapon.display_name if weapon != null else "")
        "PREREQUISITE_NOT_INSTALLED":
            var node := game_state.firmware_tree.node(entry.get("item", ""))
            return "instala antes %s" % (", ".join(node.requires) if node != null else "sus requisitos")
    return code


func _item_label(kind: String, item_id: String) -> String:
    if kind == SaveData.KIND_FIRMWARE:
        return "USB %s" % item_id
    var item := game_state.catalog.item(item_id)
    return item.display_name if item != null else item_id


func _refresh_bench_screen(percent: int = -1) -> void:
    if _bench_screen == null or game_state == null:
        return
    var entry := game_state.bench_delivery()
    if entry.is_empty():
        _bench_screen.text = "MESA LISTA"
    elif not work.is_empty() and work.kind == SaveData.KIND_FIRMWARE:
        _bench_screen.text = usb_progress_text(maxi(percent, 0))
    elif not work.is_empty():
        _bench_screen.text = "%s\n%s  %d%%" % [game_state.delivery_name(entry.key), step_label(entry), maxi(percent, 0)]
    else:
        _bench_screen.text = "%s\n%s" % [game_state.delivery_name(entry.key), step_label(entry)]
