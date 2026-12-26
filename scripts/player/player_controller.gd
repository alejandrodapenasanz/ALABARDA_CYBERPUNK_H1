class_name PlayerController
extends CharacterBody3D
## H05 · First-person player core: separated camera, input actions and movement (sprint, jump,
## collisions, double-tap dash) plus a dedicated interaction action on F (D-027).
## E is reserved for manual healing (H08) and never triggers interaction, even near objects.
## The historical H1 prototype is kept only in Git history (main 2cf0829); this is the live player.
## H06 · Health (0-100, auto regen), body hitbox and a fixture weapon driven by animation states.
## Death is single and final for this player instance: movement, dash, interaction and fire stop.
## H07 · WeaponSlots (1/2/3 free slots, no duplicates), R reload, right click per weapon (D-033):
## rifle scope while held, shotgun both barrels, katana deflect stance while held (bullets bounce
## toward the crosshair). A switch is refused if the new weapon would not fit next to a wall (D-030).
## H08 · EnergyComponent 0..150 (no passive energy, D-027): +15 per confirmed kill credited to us,
## elevator interface to 150 without touching HP. Hold E heals 25 HP/s for 25 energy/s (ManualHeal),
## also next to interactables; F interacts. Frame order (documented in HEALTH_ENERGY_CONTRACT):
## this node's _physics_process runs first (input, manual heal, regen pause flag), then the
## HealthComponent child advances auto regen honouring that flag; kill rewards arrive immediately
## from the damaging event (weapon hit frame or projectile step), never twice per victim life.
## H09 · UltimateController child: Q activates the equipped ultimate (D-033); death ends it.
## D-091 · While Dead Eye marks or fires its burst the player stands still: no movement, jump, dash,
## slots, reload, heal or interaction. While marking the mouse still looks, left click drops a mark and
## Q fires the marks at once; during the burst the camera belongs to the ultimate.
## H11 · Noise for stealth (StealthConfig, provisional): every weapon attack by its id (suppressed
## quiet, revolver/shotgun loud), footsteps (walking quiet, sprinting loud), dash and hard landings.
## Delivered with NoiseEvents to listeners (enemies), which apply hearing and wall attenuation.

signal dashed(direction_action: StringName)
signal interacted(target: Node)
signal interaction_focus_changed(target: Node)
signal move_state_changed(state: int)
signal died
signal weapon_equipped(slot: int, weapon: Weapon)
signal projectile_deflected(projectile: DamageProjectile)
signal weapon_switch_blocked(slot: int)
signal kill_confirmed(victim: HealthComponent, energy_gained: float)
signal noise_emitted(origin: Vector3, radius_m: float, kind: StringName)

enum MoveState { GROUNDED, AIRBORNE, DASHING, DISABLED }

const DEFAULT_CONFIG := preload("res://resources/player/movement_default.tres")
const INTERACTABLE_GROUP := &"interactable"
const WallGuard = preload("res://scripts/player/weapon_wall_guard.gd")
const DEFAULT_FOV := 75.0
## H22 · Options: field of view out of the scope (GameSettings.fov) and mouse sensitivity multiplier.
var base_fov := DEFAULT_FOV
var sensitivity_scale := 1.0
const STEALTH_DEFAULT := preload("res://resources/ai/stealth_default.tres")

@export var config: PlayerMovementConfig
@export var capture_mouse_on_ready := true
@export var stealth: StealthConfig
## B4 · Effects of persistent progress for this attempt (difficulty, installed firmware/upgrades).
## Set BEFORE adding the player to the tree; applied once in _ready on duplicated Resources.
## Typed as RefCounted on purpose: a ProgressEffects type hint closes a script cycle
## (ProgressEffects -> WeaponSlots -> ... -> PlayerController) that leaks every script at exit.
var effects: RefCounted
## B5 · H18 · Loadout and ultimate of this attempt (saved in the arsenal). Set BEFORE adding the player
## to the tree; defaults are the approved initial loadout and Dead Eye (tests and old flows unchanged).
var initial_loadout: Array[StringName] = WeaponSlots.INITIAL_LOADOUT
var initial_ultimate: StringName = &""

var move_state: int = MoveState.GROUNDED
var dash := DashController.new()
var double_tap := DoubleTapDetector.new()
var input_enabled := true
var focused_interactable: Node = null
var pitch := 0.0
var wall_guard: WallGuard
var secondary_held := false
## B5 · H17 · Object held in the hands (safehouse delivery package). While carrying, attacks, slots,
## reload and ultimate are blocked (can_act) and the weapon is hidden by the carried object; E still
## heals. F places it on a target that accepts it (workbench) or drops it in front of the player.
var carried: Node = null
var _step_left := 0.0
var _fall_speed := 0.0
## Injectable clock (seconds) so tests can control the double-tap window deterministically.
var clock: Callable

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var interact_ray: RayCast3D = $Head/Camera3D/InteractRay
@onready var health: HealthComponent = $HealthComponent
@onready var hitbox: Hitbox = $Hitbox
@onready var weapon_slots: WeaponSlots = $WeaponSlots
@onready var energy: EnergyComponent = $EnergyComponent
var manual_heal: ManualHeal
## D-106 · Left hand with the adrenaline syringe shown while healing.
var heal_syringe: HealSyringe
## D-106 · E held (player in control): the syringe comes up even when there is nothing to heal.
var heal_held := false
@onready var ultimate: UltimateController = $UltimateController

## Currently equipped weapon, or null when unarmed.
var weapon: Weapon:
    get:
        return weapon_slots.current() if weapon_slots != null else null


func _init() -> void:
    clock = func() -> float: return Time.get_ticks_msec() / 1000.0


func _ready() -> void:
    InputActions.ensure_registered()
    add_to_group(&"player")
    if config == null or not config.validation_errors().is_empty():
        if config != null:
            push_warning("PlayerController: invalid movement config, using default: %s" % ", ".join(config.validation_errors()))
        config = DEFAULT_CONFIG
    apply_config()
    if stealth == null or not stealth.validation_errors().is_empty():
        stealth = STEALTH_DEFAULT
    if effects != null:
        stealth = effects.stealth(stealth)
        weapon_slots.data_provider = effects.weapon_data
        weapon_slots.tactical_reload_s = effects.tactical_reload_s()
    health.died.connect(_on_died)
    manual_heal = ManualHeal.new(health, energy, energy.config)
    heal_syringe = HealSyringe.new()
    camera.add_child(heal_syringe)
    ultimate.setup(self, energy.config)
    camera.fov = base_fov
    hitbox.deflector = self
    var excluded: Array[RID] = [get_rid(), hitbox.get_rid()]
    weapon_slots.equipped_changed.connect(_on_weapon_equipped)
    weapon_slots.loadout_changed.connect(_connect_slot_weapons)
    weapon_slots.setup(camera, camera, self, excluded, initial_loadout, WeaponSlots.start_slot_for(initial_loadout))
    if initial_ultimate != &"":
        ultimate.set_equipped(initial_ultimate)
    _connect_slot_weapons()
    wall_guard = WallGuard.new(self, weapon, camera)
    if capture_mouse_on_ready:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## H22 · Applies the player options (FOV keeps the scope zoom if it is active).
func apply_settings(settings: GameSettings) -> void:
    var scoped := camera != null and is_scoped()
    base_fov = settings.fov
    sensitivity_scale = settings.mouse_sensitivity
    if camera != null and not scoped:
        camera.fov = base_fov
    if weapon_slots != null:
        for slot_weapon in weapon_slots.weapons:
            if slot_weapon != null:
                _frame_weapon_for_fov(slot_weapon)


func _frame_weapon_for_fov(slot_weapon: Weapon) -> void:
    var rig := slot_weapon.rigged_viewmodel as Weapon.RiggedViewmodel
    if rig == null or not rig.set_view_fov(base_fov):
        return
    if weapon == slot_weapon and wall_guard != null:
        wall_guard.set_weapon(slot_weapon)


func apply_config() -> void:
    dash.configure(config.dash_duration_s, config.dash_cooldown_s, config.dash_speed_mps)
    double_tap.window_s = config.double_tap_window_s
    interact_ray.target_position = Vector3(0, 0, -config.interact_distance_m)
    interact_ray.collision_mask = PhysicsLayers.WORLD | PhysicsLayers.PICKUP
    interact_ray.add_exception(self)


func _unhandled_input(event: InputEvent) -> void:
    if ultimate.locks_player():
        _dead_eye_input(event)
        return
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        look(event.relative)
        return
    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT \
            and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE and capture_mouse_on_ready:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
        get_viewport().set_input_as_handled()
        return
    var move_action := InputActions.movement_action_of(event)
    if move_action != &"" and event.is_pressed():
        handle_direction_press(move_action, event.is_echo(), clock.call())
        return
    if event.is_action_pressed(InputActions.INTERACT, false):
        try_interact()
        return
    var slot := InputActions.slot_of(event)
    if slot >= 0:
        select_slot(slot)
        return
    if event.is_action_pressed(InputActions.RELOAD, false):
        reload()
        return
    if event.is_action_pressed(InputActions.ULTIMATE, false):
        activate_ultimate()
        return
    if event.is_action_pressed(InputActions.SECONDARY, false):
        secondary_fire()


## D-091 · Input while Dead Eye holds the player: look, mark (left click) and Q to fire the marks.
func _dead_eye_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        look(event.relative)
    elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT \
            and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE and capture_mouse_on_ready:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
        get_viewport().set_input_as_handled()
    elif event.is_action_pressed(InputActions.FIRE, false):
        mark_dead_eye()
    elif event.is_action_pressed(InputActions.ULTIMATE, false):
        activate_ultimate()


## D-091 · Left click during Dead Eye marking.
func mark_dead_eye() -> bool:
    if not input_enabled or health.is_dead():
        return false
    return ultimate.add_mark()


func look(relative: Vector2) -> void:
    if ultimate.is_executing():
        return  # D-091: the burst drives the camera
    var sensitivity := config.mouse_sensitivity * sensitivity_scale * camera.fov / base_fov  # slower while scoped
    ultimate.manual_look(Vector2(-relative.x, -relative.y) * sensitivity)
    var target_pitch := clampf(pitch - relative.y * sensitivity, -1.45, 1.45)
    wall_guard.turn(-relative.x * sensitivity, target_pitch - pitch)
    pitch = camera.rotation.x


## Aimbot camera assist (H09): same wall guard as mouse look, so it cannot sweep through walls.
func assist_turn(yaw_delta: float, pitch_delta: float) -> void:
    var target_pitch := clampf(pitch + pitch_delta, -1.45, 1.45)
    wall_guard.turn(yaw_delta, target_pitch - pitch)
    pitch = camera.rotation.x


func activate_ultimate() -> bool:
    if ultimate.is_marking():  # D-091: Q again fires the marks now
        return input_enabled and not health.is_dead() and ultimate.finish_marking()
    if not can_act():
        return false
    return ultimate.activate()


## Feeds a direction key press to the double-tap detector. Returns true if a dash started.
func handle_direction_press(action: StringName, echo: bool, time_s: float) -> bool:
    var completed := double_tap.feed(action, true, echo, time_s)
    if completed == &"":
        return false
    return request_dash(completed)


func request_dash(action: StringName) -> bool:
    var local := InputActions.local_direction(action)
    var world := global_transform.basis * Vector3(local.x, 0.0, local.y)
    if dash.try_start(world, can_dash()):
        make_noise(stealth.dash_radius_m, NoiseEvents.DASH)
        dashed.emit(action)
        _set_state(MoveState.DASHING)
        return true
    return false


func can_dash() -> bool:
    if not input_enabled or move_state == MoveState.DISABLED:
        return false
    return is_on_floor() or config.allow_air_dash


func _physics_process(delta: float) -> void:
    wall_guard.sync_shape()
    dash.tick(delta)
    if not is_on_floor():
        velocity.y -= config.gravity * delta
    if move_state == MoveState.DISABLED:
        manual_heal.stop()
        heal_held = false
        _update_heal_hand(delta)
        velocity.x = move_toward(velocity.x, 0.0, config.acceleration * delta)
        velocity.z = move_toward(velocity.z, 0.0, config.acceleration * delta)
        wall_guard.move_and_slide()
        return
    var unlocked := input_enabled and not ultimate.locks_player()  # D-091: Dead Eye stands the player still
    if ultimate.locks_player():
        dash.cancel()
    if unlocked and is_on_floor() and Input.is_action_pressed(InputActions.JUMP):
        velocity.y = config.jump_velocity
    var input_dir := Vector2.ZERO
    if unlocked:
        input_dir = Input.get_vector(InputActions.MOVE_LEFT, InputActions.MOVE_RIGHT,
                InputActions.MOVE_FORWARD, InputActions.MOVE_BACK)
    var direction := (global_transform.basis * Vector3(input_dir.x, 0.0, input_dir.y))
    direction.y = 0.0
    direction = direction.normalized()
    var speed := config.sprint_speed_mps if unlocked and Input.is_action_pressed(InputActions.SPRINT) \
            else config.walk_speed_mps
    if dash.is_dashing():
        var dash_velocity := dash.velocity_for()
        velocity.x = dash_velocity.x
        velocity.z = dash_velocity.z
    else:
        velocity.x = move_toward(velocity.x, direction.x * speed, config.acceleration * delta)
        velocity.z = move_toward(velocity.z, direction.z * speed, config.acceleration * delta)
    var was_airborne := not is_on_floor()
    _fall_speed = maxf(_fall_speed, -velocity.y) if was_airborne else 0.0
    wall_guard.move_and_slide()
    _footstep_noise(delta, direction != Vector3.ZERO and speed > config.walk_speed_mps, was_airborne)
    if dash.is_dashing() and Vector2(velocity.x, velocity.z).length() < config.dash_speed_mps * 0.5:
        dash.cancel()  # blocked by a wall: end the dash instead of pushing into geometry (CT-04)
    _refresh_state()
    _refresh_focus()
    var aiming := input_enabled and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
    # D-091: the scope still works while marking; the burst keeps whatever zoom it started with.
    if not ultimate.is_executing():
        set_secondary_held(aiming and Input.is_action_pressed(InputActions.SECONDARY))
    if unlocked and aiming and Input.is_action_pressed(InputActions.FIRE):
        fire()
    heal_held = unlocked and Input.is_action_pressed(InputActions.HEAL)
    manual_heal.tick(delta, heal_held)
    _update_heal_hand(delta)


## D-106 · Syringe in the left hand while E is held; a reload in progress is interrupted (it needs that
## hand; interrupted reloads add nothing) and a two-handed weapon lets go with the left.
func _update_heal_hand(delta: float) -> void:
    var healing := is_using_syringe()
    if heal_syringe != null:
        heal_syringe.tick(delta, healing)
    if weapon != null:
        if healing and weapon.attack_machine.state == AttackStateMachine.State.RELOAD:
            weapon.interrupt()
        weapon.set_support_hand_free(healing)


## Emits a noise of `radius_m` at the player (H11). Returns how many listeners were notified.
func make_noise(radius_m: float, kind: StringName) -> int:
    if health.is_dead() or not is_inside_tree() or not is_finite(radius_m) or radius_m <= 0.0:
        return 0
    noise_emitted.emit(global_position, radius_m, kind)
    return NoiseEvents.broadcast(get_tree(), global_position, radius_m, kind, self)


func _footstep_noise(delta: float, sprinting: bool, was_airborne: bool) -> void:
    if not is_on_floor():
        return
    if was_airborne and _fall_speed >= stealth.land_min_speed_mps:
        make_noise(stealth.land_radius_m, NoiseEvents.LAND)
    _fall_speed = 0.0
    if Vector2(velocity.x, velocity.z).length() < 1.0:
        _step_left = 0.0
        return
    _step_left -= delta
    if _step_left > 0.0:
        return
    _step_left = stealth.sprint_step_interval_s if sprinting else stealth.walk_step_interval_s
    make_noise(stealth.sprint_step_radius_m if sprinting else stealth.walk_step_radius_m, NoiseEvents.STEP)


func _on_weapon_noise(result: Dictionary) -> void:
    make_noise(stealth.weapon_radius(result.get("weapon", &"")), NoiseEvents.WEAPON)


func _refresh_state() -> void:
    if move_state == MoveState.DISABLED:
        return
    if dash.is_dashing():
        _set_state(MoveState.DASHING)
    elif is_on_floor():
        _set_state(MoveState.GROUNDED)
    else:
        _set_state(MoveState.AIRBORNE)


func _set_state(state: int) -> void:
    if state == move_state:
        return
    move_state = state
    move_state_changed.emit(state)


## D-091 · Dead Eye marking/burst also blocks every normal action (attack, reload, slots, pick-ups).
func can_act() -> bool:
    return input_enabled and move_state != MoveState.DISABLED and not health.is_dead() and carried == null \
            and not ultimate.locks_player()


## Starts an attack with the equipped weapon if alive and READY. Cadence comes from its animations.
func fire() -> bool:
    if not can_act() or weapon == null or hands_busy():
        return false
    return weapon.trigger()


## D-106 · Reloading needs the left hand, which holds the heal syringe while healing.
func reload() -> bool:
    if not can_act() or weapon == null or is_using_syringe():
        return false
    return weapon.request_reload()


## D-106 · The left hand holds the heal syringe: a two-handed weapon can neither attack nor use its
## right-click action; one-handed weapons (pistols, revolver) keep firing.
func hands_busy() -> bool:
    return is_using_syringe() and weapon != null and not weapon.is_one_handed()


## Right click press: shotgun fires both barrels (one if only one shell). Hold actions use
## set_secondary_held (scope, katana stance).
func secondary_fire() -> bool:
    if not can_act() or weapon == null or hands_busy():
        return false
    return weapon.secondary_fire()


## Hold state of the right click: rifle scope FOV and katana deflect stance.
func set_secondary_held(held: bool) -> void:
    secondary_held = held and (can_act() or ultimate.is_marking()) and weapon != null and not hands_busy()  # D-091: scope while marking
    var scoped := false
    if secondary_held and weapon.data.secondary == WeaponData.Secondary.SCOPE:
        var state := weapon.attack_machine.state
        scoped = state != AttackStateMachine.State.RELOAD and state != AttackStateMachine.State.DRAW
    camera.fov = weapon.data.scope_fov if scoped else base_fov


func is_scoped() -> bool:
    return not is_equal_approx(camera.fov, base_fov)


func is_deflecting() -> bool:
    if not secondary_held or weapon == null or weapon.data.secondary != WeaponData.Secondary.DEFLECT:
        return false
    var state := weapon.attack_machine.state
    return state != AttackStateMachine.State.DRAW and state != AttackStateMachine.State.HOLSTER


## Called by our Hitbox when a deflectable projectile reaches us (D-033). Only while the katana
## stance is held and the bullet comes from the front cone; it then flies toward the crosshair.
func try_deflect(projectile: DamageProjectile, at: Vector3) -> bool:
    if not is_deflecting() or projectile == null or projectile.deflected:
        return false
    var forward := -camera.global_transform.basis.z
    var incoming := -projectile.direction
    if forward.angle_to(incoming) > deg_to_rad(weapon.data.deflect_cone_deg) * 0.5:
        return false
    var excluded: Array[RID] = [get_rid(), hitbox.get_rid()]
    projectile.redirect(aim_point() - at, self, excluded)
    projectile_deflected.emit(projectile)
    return true


## World point under the crosshair (first world/hitbox hit within max_distance, else the far point).
func aim_point(max_distance: float = 150.0) -> Vector3:
    var from := camera.global_position
    var to := from - camera.global_transform.basis.z * max_distance
    var excluded: Array[RID] = [get_rid(), hitbox.get_rid()]
    var query := PhysicsRayQueryParameters3D.create(from, to, Hitscan.MASK, excluded)
    query.collide_with_areas = true
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    return hit.position if not hit.is_empty() else to


## 1/2/3. Refuses to bring out a weapon that would overlap a wall at its current pose (D-030).
func select_slot(slot: int) -> bool:
    if not can_act() or slot < 0 or slot >= WeaponSlots.SLOT_COUNT:
        return false
    if slot != weapon_slots.equipped_slot and wall_guard.would_overlap(weapon_slots.weapons[slot]):
        weapon_switch_blocked.emit(slot)
        return false
    return weapon_slots.select(slot)


## Training helper: change the selected slot, including when its weapon is holstered.
func cycle_equipped_weapon() -> bool:
    var slot := weapon_slots.selected_slot
    var next_id := weapon_slots.next_free_id(slot)
    return pick_up_weapon(next_id)


## Ground weapons equip the selected slot without bypassing duplicates, busy states or walls.
func pick_up_weapon(id: StringName) -> bool:
    var slot := weapon_slots.selected_slot
    if not can_act() or weapon_slots.is_busy() or not weapon_slots.is_valid_assignment(slot, id):
        return false
    if weapon_slots.loadout[slot] == id:
        return true if weapon_slots.equipped_slot == slot else select_slot(slot)
    var probe := Weapon.new()
    probe.data = WeaponSlots.data_for(id)
    probe.transform = WeaponSlots.MOUNT
    probe.visible = false
    camera.add_child(probe)
    _frame_weapon_for_fov(probe)
    var blocked := wall_guard.would_overlap(probe)
    probe.free()
    if blocked:
        weapon_switch_blocked.emit(slot)
        return false
    if not weapon_slots.assign(slot, id):
        return false
    return true if weapon_slots.equipped_slot == slot else weapon_slots.select(slot)


func _on_weapon_equipped(slot: int, equipped: Weapon) -> void:
    if wall_guard != null:
        wall_guard.set_weapon(equipped)
    if camera != null:
        set_secondary_held(false)
    weapon_equipped.emit(slot, equipped)


func _connect_slot_weapons() -> void:
    for slot_weapon in weapon_slots.weapons:
        if slot_weapon == null:
            continue
        _frame_weapon_for_fov(slot_weapon)
        var callback := _on_attack_state_changed.bind(slot_weapon)
        if not slot_weapon.attack_machine.state_changed.is_connected(callback):
            slot_weapon.attack_machine.state_changed.connect(callback)
        if not slot_weapon.fired.is_connected(_on_weapon_noise):
            slot_weapon.fired.connect(_on_weapon_noise)


## Compatibility helper (hazards/tests): applies generic damage through the health component.
func take_damage(amount: float, type: StringName = DamageInfo.ENVIRONMENT, source: Node = null) -> float:
    return health.apply_damage(DamageInfo.create(amount, type, source))


func is_dead() -> bool:
    return health.is_dead()


## Called by a victim's HealthComponent when our hit killed it (H08). One reward per victim life.
func register_kill(victim: HealthComponent, _info: DamageInfo) -> float:
    if victim == null or victim == health or health.is_dead():
        return 0.0
    var gained := energy.reward_kill(victim)
    kill_confirmed.emit(victim, gained)
    return gained


## Elevator interface for H19 (not built yet): energy to 150, HP untouched.
func refill_from_elevator() -> float:
    return energy.refill_from_elevator()


## D-106 · The left hand holds the syringe (E held while alive), whether or not HP is being recovered.
func is_using_syringe() -> bool:
    return heal_held and not health.is_dead()


func is_healing() -> bool:
    return manual_heal != null and manual_heal.active


func _on_died() -> void:
    energy.blocked = true
    manual_heal.stop()
    ultimate.end()
    set_disabled(true)
    weapon_slots.interrupt_current()
    set_secondary_held(false)
    died.emit()


func _on_attack_state_changed(state: int, source: Weapon) -> void:
    if state == AttackStateMachine.State.READY and not health.is_dead() and source == weapon:
        source.reload_if_empty()


## Disables movement, dash and interaction (used on death by H06). Re-enabling restores GROUNDED.
func set_disabled(disabled: bool) -> void:
    if disabled:
        dash.cancel()
        double_tap.reset()
        _set_state(MoveState.DISABLED)
    elif move_state == MoveState.DISABLED and not health.is_dead():
        _set_state(MoveState.GROUNDED)


func find_interactable(collider: Object) -> Node:
    var node := collider as Node
    while node != null:
        if node.is_in_group(INTERACTABLE_GROUP) and node.has_method(&"interact"):
            return node
        node = node.get_parent()
    return null


func _refresh_focus() -> void:
    var target: Node = find_interactable(interact_ray.get_collider()) if interact_ray.is_colliding() else null
    if target != focused_interactable:
        focused_interactable = target
        interaction_focus_changed.emit(target)


## Interacts with the interactable in front of the camera. Walls block it (first hit wins).
func try_interact() -> bool:
    if not input_enabled or move_state == MoveState.DISABLED:
        return false
    interact_ray.force_raycast_update()
    var target: Node = find_interactable(interact_ray.get_collider()) if interact_ray.is_colliding() else null
    if carried != null and is_instance_valid(carried):
        # B5 · Hands full: F places the object where it is accepted, otherwise drops it.
        if target != null and target.has_method(&"accepts_carried") and target.accepts_carried(carried):
            target.interact(self)
        elif carried.has_method(&"drop"):
            carried.drop(self)
        interacted.emit(target)
        return true
    if target == null:
        return false
    target.interact(self)
    interacted.emit(target)
    return true
