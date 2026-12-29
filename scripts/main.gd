extends Node3D
## Current game entry point. The training arena hosts the shared player/combat systems;
## later milestones extend these same systems and scene instead of adding a parallel game.
## B3 · A door in the north wall (x 6..10) leads to the greybox InfiltrationSector (enemies H10,
## stealth H11, security H12); one NavigationRegion3D is baked from every level block.
## B4 · Persistent progress: every attempt (scene load) opens GameState from disk and freezes a RunState
## (difficulty + installed firmware/upgrades as ProgressEffects) applied once to player and sector.
## Death/retry reloads the scene: attempt state restarts, purchases/firmware/credits are kept.
## B5 · H16 · A door in the west wall (z -10..-6) leads to the Hideout (safehouse): PC terminal, arsenal
## wall, showcase and workbench. The B4 arena terminal/USB consoles moved there (they stood inside the
## turret's range). F5 still starts in the arena; a restart asked from inside the safehouse (firmware
## installed) respawns the player at the safehouse entrance.
## D-053 · PsxLook gives the whole game the PlayStation look requested by the creator (F10 toggles).
## B6 · H19 · The safehouse computer (CONTRATOS) starts the Yakuza contract: `contract_session` survives the
## scene reload, so the next attempt builds the YakuzaContract of the session level and spawns the player on
## its first floor. D-107 · five levels: dying restarts the current level; finishing a level saves the progress
## and the next attempt is the next level; abandoning (or finishing the contract) returns to the safehouse,
## and a contract left halfway continues from its saved level next time.

const PLAYER_SCENE := preload("res://scenes/player/player.tscn")
const SWITCH_SCRIPT := preload("res://scripts/interaction/interactable_switch.gd")
const CONSOLE_SCRIPT := preload("res://scripts/interaction/action_console.gd")
const Hazards := preload("res://scripts/world/environment_hazards.gd")
const RESTART_AFTER_DEATH_S := 3.0
## B6 · Seconds the victory breakdown stays on screen before returning to the safehouse (F skips).
const RETURN_AFTER_WIN_S := 8.0
## D-107 · Seconds between finishing a level (exit used, progress saved) and the next level's attempt.
const LEVEL_ADVANCE_S := 4.0
## D-107 · The client's call before each level (D-078: English). Level 1 keeps the D-100 intro.
const LEVEL_BRIEFINGS := {
    2: ["One finger. Kage's phone was still ringing when you left.",
        "The casino on Kabuki Street launders every yen the clan makes. Goro Saito runs the tables.",
        "Walk in as a customer. Keep your weapon away and nobody looks twice.",
        "His count room is under the floor. Take his ring finger."],
    3: ["Saito paid the Red Lotus for 'archive services'. Madame Ren keeps the clan's secrets on tape.",
        "Police, judges, doctors. Half the city dances to her music.",
        "The club is loud and full of customers. The music covers you; her cameras do not.",
        "She knows you are coming. Make her regret knowing."],
    4: ["Ren's tapes name the director of Central Hospital. A whole wing closed 'for works'.",
        "That is where Ishida builds Kuroda's army. Steel under the skin.",
        "Their netrunners can lock your tricks. Kill them first.",
        "Ishida is the index finger. The one that points."],
    5: ["The hand is open. Ishida's chip carries the tower codes.",
        "Kuroda waits at the top, behind everything he has left.",
        "Take the thumb, and this hand closes for good."],
}

## B5 · Set right before a restart issued from the safehouse; read (and cleared) by the next attempt.
static var respawn_in_hideout := false
## B6 · Active contract session ({} = none, {"active": true} = the next attempts are the Yakuza contract).
## Only for this run of the program: closing the game mid-contract simply loses that attempt (no reward).
static var contract_session: Dictionary = {}
## D-087 · The contract intro (fixed-camera briefing) plays at the start of every contract attempt.
## Static so it survives the scene reload of a retry; suites that do not test the intro turn it off.
static var briefing_enabled := true

@export var capture_mouse_on_start := true
## B4 · Save file of this game ("" = user://saves/progress.json or --save-slot). Tests set an isolated path.
@export var save_path := ""

var game_state: GameState
var run_state: RunState
var difficulty_console: ActionConsole
## D-108 · Red button of the grey room that starts the Yakuza contract (same rule as the safehouse board).
var contract_console: ActionConsole
var terminal: ShopTerminal
var arsenal: ArsenalPanel
var hideout: Hideout
var hud_progress: Label

var player: PlayerController
var console: InteractableSwitch
var ultimate_console: ActionConsole
var hud_ultimate: Label
var hud_stealth: Label
var hud_alarm: Label
var aimbot_hud: AimbotHud
var dead_eye_hud: DeadEyeHud
## D-089 · Boss health bar (top centre), bound to the contract boss when there is one.
var boss_bar: BossHealthBar
var hud_slots: Label
var hud_state: Label
var hud_prompt: Label
var hud_feedback: Label
var crosshair: GameCrosshair
var feedback_left := 0.0
var health_bar: ProgressBar
var health_label: Label
var energy_bar: ProgressBar
var energy_label: Label
var restart_left := -1.0
var sector: InfiltrationSector
var ninja_range: NinjaTestRange
var navigation: NavigationRegion3D
## B6 · Contract of this attempt (null outside a contract session).
var contract: YakuzaContract
var briefing: ContractBriefing
## D-087 · Directional lights of the world switched off during the intro (they cross any ceiling).
var _suns_off: Array[DirectionalLight3D] = []
var hud_contract: Label
## B6 · Countdown back to the safehouse after a victory (-1 = none).
var contract_return_left := -1.0
## B6 · Result of the victory transaction (shown on the HUD and checked by tests).
var contract_result: Dictionary = {}
var result_panel: ContractResultPanel
## Test hook replacing the scene reload of a new attempt (see _reload_scene).
var reload_hook: Callable
## B7 · H22 · Options (GameSettings next to the save), pause menu, on-screen help and PSX look.
var settings: GameSettings
var pause_menu: PauseMenu
var hud_root: Control
## D-076 · Cyborg ASCII damage feedback on the HUD.
var damage_fx: CyborgDamageFx
var _hud_before_pc := {}
var help_label: Label
var psx_look: PsxLook
## Tests replace the real quit (get_tree().quit) to observe it.
var quit_hook: Callable


func _ready() -> void:
    game_state = GameState.open(save_path)
    # H22 · options live next to the save: an isolated test save never reads the player's real options
    settings = GameSettings.load_from(GameSettings.path_for_save(game_state.store.path))
    GameSettings.current = settings
    PsxLook.enabled = settings.psx_enabled
    settings.apply_bindings()
    # D-053 · PSX look (screen effect + PSX material on imported models); F10 toggles it.
    psx_look = PsxLook.new()
    psx_look.gloves_enabled = settings.gloves_enabled
    add_child(psx_look)
    run_state = RunState.start(game_state)
    _setup_environment()
    _setup_range()
    player = PLAYER_SCENE.instantiate()
    player.capture_mouse_on_ready = capture_mouse_on_start
    player.effects = run_state.effects
    # H18 · loadout and ultimate saved in the arsenal (only assembled weapons, never duplicates)
    player.initial_loadout = game_state.saved_loadout()
    player.initial_ultimate = StringName(game_state.saved_ultimate())
    add_child(player)
    player.global_position = Vector3(0, 1.0, 10)
    var resumed_in_hideout := respawn_in_hideout
    respawn_in_hideout = false
    if resumed_in_hideout:
        player.global_position = Hideout.ENTRY_SPAWN
        player.rotation.y = Hideout.ENTRY_YAW
    player.dashed.connect(func(action: StringName): _feedback("DASH  %s" % String(action).trim_prefix("move_").to_upper(), 0.6))
    player.interacted.connect(func(target: Node):
        if not (target is ActionConsole or target is WeaponPickup or target is HideoutStation):
            _feedback("INTERACT (F)", 0.8))
    player.interaction_focus_changed.connect(_on_focus_changed)
    console = SWITCH_SCRIPT.new()
    add_child(console)
    console.global_position = Vector3(-4, 1.4, 4)
    _setup_weapon_pickups()
    ultimate_console = _add_console(Vector3(-12, 1.4, 4), "F  ·  ULTIMATES: switch the equipped ultimate",
            func(actor: Node) -> bool: return actor.ultimate.cycle_equipped())
    var selector_label := Label3D.new()
    selector_label.text = "ULTIMATES\nF · switch / Q · activate"
    selector_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    selector_label.position = Vector3(0, 1.05, 0)
    ultimate_console.add_child(selector_label)
    ultimate_console.used.connect(func(success: bool):
        if not success:
            _feedback("WAIT FOR THE ACTIVE ULTIMATE TO END", 1.5))
    _setup_targets_and_hazards()
    ninja_range = NinjaTestRange.new()
    ninja_range.name = "NinjaTestRange"
    add_child(ninja_range)
    difficulty_console = _add_console(Vector3(-16, 1.4, 4), "F  ·  DIFFICULTY: change (restarts the attempt)",
            _on_difficulty_console)
    var difficulty_label := Label3D.new()
    difficulty_label.text = "DIFFICULTY\nF · change"
    difficulty_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    difficulty_label.position = Vector3(0, 1.05, 0)
    difficulty_console.add_child(difficulty_label)
    _setup_contract_console()
    hideout = Hideout.new()
    hideout.name = "Hideout"
    hideout.game_state = game_state
    hideout.player = player
    add_child(hideout)
    hideout.notice.connect(_feedback)
    hideout.pc_view_changed.connect(_on_pc_view_changed)
    hideout.bay.effects_changed.connect(_on_delivery_effects_changed)
    sector = InfiltrationSector.new()
    sector.name = "InfiltrationSector"
    sector.effects = run_state.effects
    add_child(sector)
    if contract_session.get("active", false):
        _setup_contract()
    navigation = InfiltrationSector.bake_navigation(self)
    _setup_hud()
    apply_settings()
    hideout.terminal = terminal
    hideout.arsenal = arsenal
    var networks: Array[SecurityNetwork] = [sector.network]
    if contract != null:
        for floor_node in contract.floors:
            networks.append(floor_node.network)
    for network in networks:
        network.general_alarm_raised.connect(func(_origin: Vector3):
            _feedback("GENERAL ALARM! Stealth won't recover this attempt", 3.0))
        network.alarm_ghosted.connect(func(_panel: AlarmPanel):
            _feedback("NETWORK GHOST: general alarm cancelled (once per attempt)", 3.0))
        network.runner_assigned.connect(func(_enemy: Enemy, _panel: AlarmPanel):
            _feedback("A GUARD IS RUNNING TO RAISE THE ALARM", 1.5))
    player.health.health_changed.connect(_on_health_changed)
    player.health.damaged.connect(func(info: DamageInfo, applied: float): _feedback("DAMAGE -%d (%s)" % [ceili(applied), info.damage_type], 0.6))
    player.health.damaged.connect(func(info: DamageInfo, applied: float):
        damage_fx.on_damaged(info, applied, player.health.max_health))
    player.weapon_slots.loadout_changed.connect(_connect_weapons)
    _connect_weapons()
    player.weapon_equipped.connect(func(_slot: int, equipped: Weapon):
        _feedback("WEAPON: %s" % (equipped.data.display_name if equipped != null else "UNARMED"), 0.8))
    player.weapon_switch_blocked.connect(func(_slot: int): _feedback("NO ROOM TO DRAW THE WEAPON", 0.9))
    player.projectile_deflected.connect(func(_p: DamageProjectile): _feedback("BULLET DEFLECTED", 0.6))
    player.died.connect(_on_player_died)
    player.ultimate.activated.connect(func(id: StringName, seconds: float, _before: float):
        _feedback("%s ACTIVATED  %.1f s" % [player.ultimate.display_name(id), seconds], 1.0))
    player.ultimate.ended.connect(func(id: StringName): _feedback("%s ENDED" % player.ultimate.display_name(id), 0.8))
    player.ultimate.equipped_changed.connect(func(id: StringName): _feedback("ULTIMATE: %s" % player.ultimate.display_name(id), 0.8))
    player.energy.energy_changed.connect(_on_energy_changed)
    player.kill_confirmed.connect(func(_v: HealthComponent, gained: float):
        _feedback("KILL CONFIRMED  +%d ENERGY" % roundi(gained), 0.9))
    _on_health_changed(player.health.health, player.health.max_health)
    _on_energy_changed(player.energy.energy, player.energy.max_energy)
    if not game_state.notices.is_empty():
        _feedback("SAVE · " + " · ".join(game_state.notices), 8.0)
    elif contract != null:
        _feedback(_level_banner(), 3.0)
    elif resumed_in_hideout:
        _feedback("ATTEMPT RESTARTED IN THE SAFEHOUSE · changes applied", 2.5)
    if contract != null and briefing_enabled:
        _start_briefing()


## D-087 · Contract intro: the briefing camera takes over, the player and every floor wait frozen, the HUD
## hides and the contract clock stops (like the PC, D-075). When it ends (or is skipped) the player is on
## floor 1 exactly as without the intro.
func _start_briefing() -> void:
    briefing = ContractBriefing.new()
    briefing.lines.assign(LEVEL_BRIEFINGS.get(contract.run.level, []))
    add_child(briefing)
    contract.hold(true)
    player.input_enabled = false
    player.process_mode = Node.PROCESS_MODE_DISABLED
    _on_pc_view_changed(true)
    for sun: DirectionalLight3D in find_children("*", "DirectionalLight3D", true, false):
        if sun.visible:
            sun.visible = false
            _suns_off.append(sun)
    briefing.finished.connect(_on_briefing_finished, CONNECT_ONE_SHOT)
    briefing.begin()


func _on_briefing_finished(_skipped: bool) -> void:
    contract.hold(false)
    contract.place_player()
    player.process_mode = Node.PROCESS_MODE_INHERIT
    player.input_enabled = true
    player.camera.make_current()
    for sun in _suns_off:
        if is_instance_valid(sun):
            sun.visible = true
    _suns_off.clear()
    briefing.queue_free()
    briefing = null
    _on_pc_view_changed(false)
    _feedback(_level_banner(), 3.0)


## D-107 · "YAKUZA CONTRACT · LEVEL 2/5 · THE CASINO · NORMAL".
func _level_banner() -> String:
    return "YAKUZA CONTRACT · LEVEL %d/%d · %s · %s" % [contract.run.level, ContractRun.LEVEL_COUNT, contract.level_name(),
            DifficultyProfile.load_profile(contract.run.difficulty_id).display_name]


## B6 · H19 · Builds the contract level of this attempt and puts the player on its first floor (D-107).
func _setup_contract() -> void:
    contract = YakuzaContract.new()
    var progress: Dictionary = contract_session.get("progress", {})
    var difficulty := String(progress.get("difficulty", run_state.difficulty_id))
    contract.run = ContractRun.start(difficulty, "", int(contract_session.get("level", 1)))
    contract.run.carry(progress)
    contract.effects = run_state.effects
    contract.player = player
    add_child(contract)
    contract.place_player()
    contract.floor_changed.connect(func(floor_index: int, floor_title: String):
        _feedback("FLOOR %d · %s · ENERGY %d (health unchanged)" % [floor_index, floor_title,
                roundi(player.energy.energy)], 3.0))
    contract.elevator_refused.connect(func(_floor_index: int): _feedback("THE ELEVATOR IS NOT RESPONDING", 1.5))
    contract.objective_failed.connect(func(id: String):
        _feedback("OBJECTIVE LOST: %s" % contract.objective_name(id), 2.5))
    contract.boss_fight_started.connect(func(): _feedback("BOSS ROOM · %s" % contract.boss.config.display_name, 2.0))
    if contract.boss != null:
        contract.boss.phase_changed.connect(func(_phase: int): _feedback("THE BOSS CHANGES PHASE!", 2.0))
    contract.won.connect(_on_contract_won)
    contract.notice.connect(func(text: String):
        if text != "":
            _feedback(text, 4.0))
    contract.level_completed.connect(_on_level_completed)
    player.kill_confirmed.connect(func(_victim: HealthComponent, _gained: float): contract.run.add_kill())


## B6 · H19 · Contract board of the safehouse PC: starts the Yakuza contract at `difficulty` (saved as the
## setting first, like the difficulty console). P-011 (D-055): at least one weapon in the saved loadout.
## Returns {ok, code}. The contract starts on the next attempt (scene reload), on floor 1.
func start_contract(difficulty: String = "") -> Dictionary:
    if contract != null and contract.run.is_active():
        return {"ok": false, "code": "CONTRACT_ACTIVE"}
    if player.carried != null and is_instance_valid(player.carried):
        return {"ok": false, "code": "HANDS_FULL"}
    var blocker := game_state.contract_start_blocker()
    if blocker != "":
        return {"ok": false, "code": blocker}
    if difficulty != "" and difficulty != game_state.data.difficulty:
        var changed := game_state.set_difficulty(difficulty)
        if not changed.ok:
            return {"ok": false, "code": changed.code}
    # D-107 · a contract left halfway continues from its saved level, at the difficulty it was started with
    var progress := game_state.contract_progress()
    if not progress.is_empty() and progress.difficulty != game_state.data.difficulty:
        game_state.set_difficulty(progress.difficulty)  # the attempt's effects use the saved setting
    contract_session = {"active": true, "level": int(progress.get("level", 1)), "progress": progress}
    respawn_in_hideout = false
    if progress.is_empty():
        _feedback("YAKUZA CONTRACT ACCEPTED · %s" % DifficultyProfile.load_profile(game_state.data.difficulty).display_name, 2.0)
    else:
        _feedback("YAKUZA CONTRACT · CONTINUING AT LEVEL %d · %s" % [progress.level,
                DifficultyProfile.load_profile(progress.difficulty).display_name], 2.5)
    restart_left = 1.0
    return {"ok": true, "code": "OK"}


## B6 · H20/H21 · Boss defeated: one autosaved transaction (trophies, shuriken flag, payout, record), keyed
## by the attempt id so it can never pay twice; then back to the safehouse.
func _on_contract_won(run: ContractRun) -> void:
    var breakdown := contract_breakdown(run)
    contract_result = game_state.complete_contract(run.attempt_id, run.difficulty_id, breakdown,
            {"seconds": int(run.elapsed_s() + run.carried_seconds), "kills": run.kills + run.carried_kills})
    contract_result["breakdown"] = breakdown
    if contract_result.ok:
        _feedback("CONTRACT COMPLETE · TROPHY AND SHURIKENS (future weapon) UNLOCKED · +%d cr" % contract_result.delta, RETURN_AFTER_WIN_S)
    else:
        _feedback("CONTRACT COMPLETE · SAVE FAILED (%s)" % contract_result.code, RETURN_AFTER_WIN_S)
    contract_return_left = RETURN_AFTER_WIN_S
    result_panel.show_result(run, contract.config, breakdown, game_state.credits(), contract_result.ok)


## D-107 · Level exit used with the target down: the progress is saved (next level, contract-wide state) and
## the next attempt starts the next level.
func _on_level_completed(run: ContractRun) -> void:
    var progress := run.progress_after_level()
    var saved := game_state.save_contract_progress(run.attempt_id, progress)
    contract_session = {"active": true, "level": int(progress.level), "progress": SaveData.normalized_progress(progress)}
    var next_name: String = YakuzaContract.LEVEL_NAMES[int(progress.level) - 1]
    _feedback("LEVEL COMPLETE · %s CUT · NEXT: %s%s" % [YakuzaContract.FINGERS[run.level - 1], next_name,
            "" if saved.ok else " · SAVE FAILED (%s)" % saved.code], LEVEL_ADVANCE_S + 1.0)
    restart_left = LEVEL_ADVANCE_S


## H21 · Payout of a won run: base of its difficulty + bonuses of the objectives achieved in THIS attempt
## (ContractConfig, PROVISIONAL D-055). Only called on victory: a defeat or abandon pays nothing.
func contract_breakdown(run: ContractRun) -> Dictionary:
    return contract.config.payout(run.difficulty_id, run.completed_objectives())


## B6 · Leaves the contract without reward and goes back to the safehouse entrance.
func abandon_contract() -> bool:
    if contract == null:
        return false
    contract.run.abandon()
    end_contract_session()
    return true


## Ends the session: the next attempt starts at the safehouse entrance (contract not built).
func end_contract_session() -> void:
    contract_session = {}
    respawn_in_hideout = true
    _reload_scene()


## B4 · F on the difficulty console: next profile, saved as a setting (progress untouched); the attempt
## restarts so the whole sector uses it (difficulty applies per attempt, never mid-attempt).
func _on_difficulty_console(_actor: Node) -> bool:
    var target := game_state.next_difficulty()
    var result := game_state.set_difficulty(target)
    if not result.ok:
        _feedback("COULD NOT CHANGE DIFFICULTY (%s)" % result.code, 2.0)
        return false
    _feedback("DIFFICULTY %s · restarting attempt" % DifficultyProfile.load_profile(target).display_name, 2.0)
    restart_left = 1.5
    return true


## D-108 · Grey room shortcut to the contract: F on the red button accepts the Yakuza contract at the current
## difficulty (or continues the saved level), exactly like the safehouse board (P-011 still applies).
func _setup_contract_console() -> void:
    make_block(Vector3(-8, 0.4, 4), Vector3(1.4, 0.8, 1.0), Color("2b3644"))
    contract_console = CONSOLE_SCRIPT.new()
    contract_console.name = "ContractConsole"
    contract_console.prompt = "F  ·  START THE YAKUZA CONTRACT"
    contract_console.action = _on_contract_console
    contract_console.size = Vector3(0.9, 0.35, 0.7)  # low housing on the pedestal, the button on top
    add_child(contract_console)
    contract_console.global_position = Vector3(-8, 0.975, 4)
    contract_console._mesh.visible = false  # own look: black and yellow housing, big red button
    var housing := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = contract_console.size
    housing.mesh = box
    var dark := StandardMaterial3D.new()
    dark.albedo_color = Color("1c1c1e")
    housing.material_override = dark
    contract_console.add_child(housing)
    var stripe := MeshInstance3D.new()
    var band := BoxMesh.new()
    band.size = Vector3(0.92, 0.08, 0.72)
    stripe.mesh = band
    var yellow := StandardMaterial3D.new()
    yellow.albedo_color = Color("e8c020")
    stripe.material_override = yellow
    stripe.position = Vector3(0, 0.1, 0)
    contract_console.add_child(stripe)
    var button := MeshInstance3D.new()
    var cylinder := CylinderMesh.new()
    cylinder.top_radius = 0.24
    cylinder.bottom_radius = 0.28
    cylinder.height = 0.16
    button.mesh = cylinder
    var red := StandardMaterial3D.new()
    red.albedo_color = Color("d81e2a")
    red.emission_enabled = true
    red.emission = Color("ff2a2a")
    red.emission_energy_multiplier = 0.9
    button.material_override = red
    button.name = "ContractButton"
    button.position = Vector3(0, 0.255, 0)
    contract_console.add_child(button)
    var label := Label3D.new()
    label.text = "YAKUZA CONTRACT\nF · start"
    label.modulate = Color("ff6a6a")
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    label.position = Vector3(0, 1.0, 0)
    contract_console.add_child(label)


func _on_contract_console(_actor: Node) -> bool:
    var result := start_contract()
    if not result.ok:
        var why: String = {"NO_WEAPONS": "put at least one weapon in your loadout (safehouse arsenal)",
                "HANDS_FULL": "put the package down first", "CONTRACT_ACTIVE": "a contract is already running"}.get(
                result.code, result.code)
        _feedback("CONTRACT NOT STARTED · %s" % why, 2.5)
    return result.ok


func _console_label(target: Node3D, text: String) -> void:
    var label := Label3D.new()
    label.text = text
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    label.position = Vector3(0, 1.05, 0)
    target.add_child(label)


## B6 · Contract accepted on the PC: close the terminal and start it (or explain why not).
func _on_contract_requested(difficulty: String) -> void:
    var result := start_contract(difficulty)
    if not result.ok:
        _feedback("CONTRACT REJECTED: %s" % {"NO_WEAPONS": "equip at least one weapon in the ARSENAL",
                "HANDS_FULL": "drop the package first"}.get(result.code, result.code), 2.5)
        return
    terminal.close()


## Installed firmware / respec apply from the next attempt (single application point, no orphan buffs).
func _on_terminal_closed(effects_changed: bool) -> void:
    hideout.refresh_wall()
    if effects_changed:
        _feedback("FIRMWARE UPDATED · restarting attempt to apply it", 2.0)
        restart_left = 1.0


## H17 · An upgrade mounted or a firmware USB installed on the workbench: like B4, effects apply from the
## next attempt, which starts at the safehouse entrance.
## The bay already announced what was installed (and the restart); this only schedules it.
func _on_delivery_effects_changed(_key: String) -> void:
    restart_left = 1.5


## Restarts the attempt (new scene instance). From inside the safehouse the player comes back there.
## During a contract session the new attempt is the contract again, from floor 1.
func restart_attempt() -> void:
    respawn_in_hideout = contract == null and hideout != null and hideout.contains(player.global_position)
    _reload_scene()


## Every new attempt is a reload of this scene. Tests instantiate the game as a child of their runner, so
## they replace the reload with `reload_hook` and build the next attempt themselves.
func _reload_scene() -> void:
    if reload_hook.is_valid():
        reload_hook.call()
        return
    get_tree().reload_current_scene.call_deferred()


## Security network the player is in (HUD): the contract floor or the B3 sector.
func active_network() -> SecurityNetwork:
    return contract.current_network() if contract != null else sector.network


func progress_text() -> String:
    var pending := game_state.data.difficulty != run_state.difficulty_id
    return "CREDITS %d   |   DIFFICULTY %s%s" % [game_state.credits(),
            DifficultyProfile.load_profile(run_state.difficulty_id).display_name,
            " → %s" % DifficultyProfile.load_profile(game_state.data.difficulty).display_name if pending else ""]


func _process(delta: float) -> void:
    feedback_left -= delta
    if feedback_left <= 0.0:
        hud_feedback.text = ""
    hud_state.text = "DASH %s   |   %s   |   %s" % [
            "READY" if player.dash.cooldown_left <= 0.0 else "%.1f s" % player.dash.cooldown_left,
            weapon_status(), "HEALING (E)" if player.is_healing()
            else "REGEN %s" % ("ON" if player.health.is_regenerating() else "off")]
    hud_slots.text = slots_text()
    hud_ultimate.text = ultimate_text()
    hud_stealth.text = stealth_text()
    hud_alarm.text = active_network().alarm_text()
    hud_contract.text = contract.hud_text() if contract != null else ""
    hud_progress.text = progress_text()
    hud_prompt.text = prompt_of(player.focused_interactable)
    aimbot_hud.sync(player.ultimate, player.camera, crosshair.visible)
    dead_eye_hud.sync(player.ultimate, player.camera, crosshair.visible)
    if crosshair.crosshairDynamic:
        var velocity := player.velocity
        crosshair.set_motion(Vector2(velocity.x, velocity.z).length() / player.config.sprint_speed_mps)
    if contract_return_left > 0.0:
        contract_return_left -= delta
        if contract_return_left <= 0.0:
            end_contract_session()
    if restart_left > 0.0:
        restart_left -= delta
        if restart_left <= 0.0:
            restart_attempt()


func weapon_status() -> String:
    var equipped := player.weapon
    if equipped == null:
        return "UNARMED"
    var attack_states := ["READY", "ATTACK", "RECOVERY", "RELOAD", "DRAWING", "HOLSTERING"]
    var machine := equipped.attack_machine
    var ammo := "%d/%d" % [machine.ammo, machine.magazine_size] if equipped.data.uses_ammo() else "MELEE"
    var extra := ""
    if player.is_scoped():
        extra = "  SCOPE"
    elif player.is_deflecting():
        extra = "  GUARD"
    return "%s %s %s%s" % [equipped.data.display_name, attack_states[machine.state], ammo, extra]


## H11/H12 · Stealth status of the sector: worst enemy state, OCULTO when nobody is alerted (stealth
## recovered) and PERDIDO for the rest of the attempt after a general alarm (SecurityNetwork).
func stealth_text() -> String:
    return active_network().stealth_text()


func ultimate_text() -> String:
    var ult := player.ultimate
    if ult.is_active():
        return "%s ACTIVE  %.1f s" % [ult.display_name(ult.active_id), ult.time_left]
    if ult.can_activate():
        return "Q  ·  %s READY" % ult.display_name()
    return "Q  ·  %s  (needs 100 energy)" % ult.display_name()


func slots_text() -> String:
    var parts: Array[String] = []
    for slot in range(WeaponSlots.SLOT_COUNT):
        var label := "%d %s" % [slot + 1, player.weapon_slots.display_name(slot)]
        if slot == player.weapon_slots.selected_slot:
            label = "[%s%s]" % [label, " · HOLSTERED" if player.weapon == null else ""]
        parts.append(label)
    return "   ".join(parts)


func _add_console(pos: Vector3, prompt: String, action: Callable) -> ActionConsole:
    make_block(Vector3(pos.x, 0.4, pos.z), Vector3(1.4, 0.8, 1.0), Color("2b3644"))
    var created: ActionConsole = CONSOLE_SCRIPT.new()
    created.prompt = prompt
    created.action = action
    add_child(created)
    created.global_position = pos
    return created


func _setup_weapon_pickups() -> void:
    for index in range(WeaponSlots.CATALOG_ORDER.size()):
        var id := WeaponSlots.CATALOG_ORDER[index]
        var pos := Vector3(-9 + index * 3, 0, 8)
        _add_weapon_pickup(id, pos)
        if id == &"pistol_suppressed":
            var extras := WeaponSlots.extra_range_pistols()
            _add_weapon_pickup(extras[0], pos + Vector3.LEFT * 1.5)
            _add_weapon_pickup(extras[1], pos + Vector3.RIGHT * 1.5)
        elif id == &"deagle":
            _add_weapon_pickup(&"deagle_ps1", pos + Vector3.LEFT * 1.5)  # D-106 · compare both models


func _add_weapon_pickup(id: StringName, pos: Vector3) -> void:
    var pickup := WeaponPickup.new()
    pickup.weapon_id = id
    pickup.position = pos
    pickup.picked_up.connect(_on_pickup)
    add_child(pickup)


func _on_pickup(id: StringName, success: bool) -> void:
    if success:
        _feedback("%s · SLOT %d" % [player.weapon.data.display_name, player.weapon_slots.selected_slot + 1], 1.5)
    elif player.weapon_slots.loadout.has(id):
        _feedback("YOU ALREADY HAVE THAT WEAPON IN SLOT %d" % (player.weapon_slots.loadout.find(id) + 1), 1.5)
    elif player.weapon_slots.is_busy():
        _feedback("WAIT FOR THE WEAPON ACTION TO FINISH", 1.5)
    else:
        _feedback("NO ROOM TO DRAW THE WEAPON: STEP BACK A LITTLE", 1.5)


func _connect_weapons() -> void:
    for slot_weapon in player.weapon_slots.weapons:
        if slot_weapon != null and not slot_weapon.fired.is_connected(_on_weapon_fired):
            slot_weapon.fired.connect(_on_weapon_fired)


func _setup_environment() -> void:
    var world := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color("0b1018")
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color("8899af")
    environment.ambient_light_energy = 0.6
    world.environment = environment
    add_child(world)
    var light := DirectionalLight3D.new()
    light.rotation_degrees = Vector3(-55, -25, 0)
    light.light_energy = 1.3
    add_child(light)


func make_block(pos: Vector3, size: Vector3, color: Color) -> StaticBody3D:
    var body := StaticBody3D.new()
    body.collision_layer = PhysicsLayers.WORLD
    body.position = pos
    body.add_to_group(InfiltrationSector.NAV_GROUP)
    var mesh_instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mesh_instance.material_override = mat
    body.add_child(mesh_instance)
    var shape := BoxShape3D.new()
    shape.size = size
    var collider := CollisionShape3D.new()
    collider.shape = shape
    body.add_child(collider)
    add_child(body)
    return body


func _setup_range() -> void:
    make_block(Vector3(0, -0.5, 0), Vector3(40, 1, 40), Color("293442"))
    # north wall split by the sector door (x 6..10); west wall split by the safehouse door (z -10..-6)
    for wall in [[Vector3(-7, 3, -20), Vector3(26, 6, 1)], [Vector3(15, 3, -20), Vector3(10, 6, 1)],
            [Vector3(0, 3, 20), Vector3(40, 6, 1)],
            [Vector3(-20, 3, -15), Vector3(1, 6, 10)], [Vector3(-20, 3, 7), Vector3(1, 6, 26)],
            [Vector3(-20, 4.4, -8), Vector3(1, 3.2, 4)],
            [Vector3(20, 3, 0), Vector3(1, 6, 40)]]:
        make_block(wall[0], wall[1], Color("1d2530"))
    var door_sign := Label3D.new()
    door_sign.text = "SAFEHOUSE  ←\nPC · arsenal · workbench"
    door_sign.position = Vector3(-19.4, 3.3, -8)
    door_sign.rotation.y = PI * 0.5
    door_sign.font_size = 40
    door_sign.modulate = Color("9fffd8")
    add_child(door_sign)
    # dash lane with a wall at the end (CT-04) and a low step for jumps
    make_block(Vector3(10, 1.5, -2), Vector3(6, 3, 0.6), Color("536477"))
    make_block(Vector3(-10, 0.4, -6), Vector3(3, 0.8, 3), Color("3e6976"))
    make_block(Vector3(-4, 0.4, 4), Vector3(1.4, 0.8, 1.0), Color("2b3644"))  # console pedestal
    for i in range(9):
        make_block(Vector3(10, 0.01, 8 - i * 1.0), Vector3(1.2, 0.02, 0.08), Color("3c8999"))  # 1 m marks


func _setup_targets_and_hazards() -> void:
    for spec in [[Vector3(-6, 0, -12), 60.0, 0.0, "TARGET 60"], [Vector3(0, 0, -12), 80.0, 0.0, "TARGET 80"],
            [Vector3(6, 0, -12), 150.0, 100.0, "TANK 150 + ARM 100"]]:
        var dummy := TargetDummy.new()
        dummy.max_health = spec[1]
        dummy.armor = spec[2]
        dummy.label = spec[3]
        dummy.respawn_after_s = 3.0
        dummy.position = spec[0]
        if spec[0].x >= 0:
            dummy.motion_amplitude_m = 2.0
            dummy.motion_period_s = 4.0 if spec[0].x == 0 else 5.0
        add_child(dummy)
    var zone := Hazards.DamageZone.new(Vector3(3, 1, 3))
    add_child(zone)
    zone.global_position = Vector3(-12, 0.5, 10)
    var turret := Hazards.ProjectileTurret.new()
    turret.target = player
    add_child(turret)
    turret.global_position = Vector3(15, 0.6, 15)
    var marker := Label3D.new()
    marker.text = "DAMAGE ZONE 10/s"
    marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    marker.position = Vector3(-12, 1.6, 10)
    add_child(marker)


func _setup_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    layer.add_child(root)
    hud_root = root
    damage_fx = CyborgDamageFx.new()  # D-076: first child, so the HUD text stays on top of it
    damage_fx.name = "CyborgDamageFx"
    damage_fx.player = player
    root.add_child(damage_fx)
    health_bar = ProgressBar.new()
    health_bar.position = Vector2(24, 16)
    health_bar.size = Vector2(320, 26)
    health_bar.show_percentage = false
    health_bar.max_value = 100.0
    var fill := StyleBoxFlat.new()
    fill.bg_color = Color("d63a4a")
    health_bar.add_theme_stylebox_override("fill", fill)
    health_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(health_bar)
    health_label = _label(root, Vector2(32, 16), 18, Color("ffffff"))
    energy_bar = ProgressBar.new()
    energy_bar.position = Vector2(24, 46)
    energy_bar.size = Vector2(320, 22)
    energy_bar.show_percentage = false
    energy_bar.max_value = 150.0
    var energy_fill := StyleBoxFlat.new()
    energy_fill.bg_color = Color("3a7bd6")
    energy_bar.add_theme_stylebox_override("fill", energy_fill)
    energy_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(energy_bar)
    energy_label = _label(root, Vector2(32, 45), 16, Color("ffffff"))
    hud_state = _label(root, Vector2(24, 76), 18, Color("88dfe7"))
    hud_prompt = _label(root, Vector2(24, 104), 20, Color("efde99"))
    hud_feedback = _label(root, Vector2(24, 132), 20, Color("ddfaff"))
    hud_slots = _label(root, Vector2(24, 160), 18, Color("efde99"))
    hud_ultimate = _label(root, Vector2(24, 186), 18, Color("ff9fe8"))
    # D-095 · right column flush with the right edge: HomeVideo is wider than the old default font
    hud_stealth = _right_label(root, 16, 20, Color("ffc23d"), HORIZONTAL_ALIGNMENT_RIGHT)
    hud_alarm = _right_label(root, 44, 20, Color("ff4a4a"), HORIZONTAL_ALIGNMENT_RIGHT)
    hud_progress = _right_label(root, 72, 18, Color("9fe8b0"), HORIZONTAL_ALIGNMENT_RIGHT)
    hud_contract = _right_label(root, 100, 16, Color("ffcf6a"), HORIZONTAL_ALIGNMENT_LEFT)
    terminal = ShopTerminal.new()
    terminal.game_state = game_state
    terminal.player = player
    root.add_child(terminal)
    terminal.closed.connect(_on_terminal_closed)
    terminal.contract_requested.connect(_on_contract_requested)
    arsenal = ArsenalPanel.new()
    arsenal.game_state = game_state
    arsenal.player = player
    root.add_child(arsenal)
    result_panel = ContractResultPanel.new()
    root.add_child(result_panel)
    result_panel.continue_requested.connect(func():
        if contract_return_left > 0.0:
            contract_return_left = -1.0
            end_contract_session())
    aimbot_hud = AimbotHud.new()  # D-083: replaces the plain head diamonds
    root.add_child(aimbot_hud)
    dead_eye_hud = DeadEyeHud.new()  # D-091: mark X hit markers and burst
    root.add_child(dead_eye_hud)
    boss_bar = BossHealthBar.new()
    root.add_child(boss_bar)
    if contract != null:
        boss_bar.bind(contract.boss)
    help_label = _label(root, Vector2(24, 218), 16, Color("b6c4d6"))
    help_label.text = "WASD move  |  double tap WW/AA/SS/DD dash  |  SHIFT sprint  |  SPACE jump  |  F interact  |  E hold = heal\n" \
            + "1/2/3 slots (repeat = holster)  |  CLICK attack  |  RIGHT CLICK aim / 2 barrels / katana guard  |  R reload\n" \
            + "Q ultimate (DEAD EYE: CLICK mark, Q fire)  |  MOUSE look  |  ESC pause and options\n" \
            + "WEAPONS ON THE FLOOR: F pick up into the selected slot  |  ULTIMATES CONSOLE: F switch / Q activate\n" \
            + "DIFFICULTY CONSOLE: F change (restarts the attempt)  |  RED BUTTON: F start the contract\n" \
            + "SAFEHOUSE (west door): PC / ARSENAL / WORKBENCH with F\n" \
            + "F1 hide this help  |  F10 PSX effect"
    if settings.first_launch:
        # H22 · onboarding while no options file exists (opening the game writes nothing, B4); it goes away
        # once the player saves any option (F1, F10 or the pause menu)
        help_label.text = "WELCOME TO ALABARDA · enter the SAFEHOUSE (west door) and accept a contract on the PC\n" \
                + help_label.text
    pause_menu = PauseMenu.new()
    pause_menu.settings = settings
    pause_menu.recapture_mouse = capture_mouse_on_start
    pause_menu.can_open = func() -> bool: return not terminal.is_open() and not arsenal.is_open() \
            and not hideout.pc_access.busy()  # D-092: ESC on the PC desktop shuts it down
    pause_menu.in_contract = func() -> bool: return contract != null and contract.run.is_active()
    pause_menu.settings_changed.connect(apply_settings)
    pause_menu.opened.connect(func():
        if contract != null:
            contract.run.pause_clock())
    pause_menu.resumed.connect(func():
        if contract != null and briefing == null:  # D-087: the clock stays stopped during the intro
            contract.run.resume_clock())
    pause_menu.abandon_requested.connect(abandon_contract)
    pause_menu.quit_requested.connect(func():
        if quit_hook.is_valid():
            quit_hook.call()
        else:
            get_tree().quit())
    layer.add_child(pause_menu)
    crosshair = preload("res://scenes/ui/crosshair.tscn").instantiate()
    root.add_child(crosshair)
    for panel in [pause_menu, terminal, arsenal, result_panel]:
        panel.visibility_changed.connect(_refresh_crosshair)
    _refresh_crosshair()


## D-072 · During the laptop close-up only the shop panel is shown: the rest of the HUD hides and then
## gets back exactly the visibility each element had.
func _on_pc_view_changed(active: bool) -> void:
    if active:
        for child in hud_root.get_children():
            if child is CanvasItem and not child in [terminal, arsenal, result_panel, crosshair]:
                _hud_before_pc[child] = child.visible
                child.visible = false
    else:
        for child in _hud_before_pc:
            if is_instance_valid(child):
                child.visible = _hud_before_pc[child]
        _hud_before_pc.clear()
    if contract != null:  # D-075: the world is frozen at the PC, like the pause menu
        if active:
            contract.run.pause_clock()
        else:
            contract.run.resume_clock()
    _refresh_crosshair()


func _refresh_crosshair() -> void:
    crosshair.visible = not (pause_menu.visible or terminal.visible or arsenal.visible or hideout.pc_access.busy()
            or result_panel.visible or player.is_dead() or briefing != null)


func _label(parent: Control, pos: Vector2, font_size: int, color: Color) -> Label:
    var label := Label.new()
    label.position = pos
    label.add_theme_font_size_override("font_size", font_size)
    label.add_theme_color_override("font_color", color)
    label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(label)
    return label


## D-095 · HUD label anchored to the top-right corner: it grows leftwards, so long lines never leave the
## screen. `align` places the lines inside the block (RIGHT for one-liners, LEFT for lists).
func _right_label(parent: Control, top: float, font_size: int, color: Color, align: HorizontalAlignment) -> Label:
    var label := _label(parent, Vector2.ZERO, font_size, color)
    label.horizontal_alignment = align
    label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
    label.grow_horizontal = Control.GROW_DIRECTION_BEGIN
    label.offset_left = -24.0
    label.offset_right = -24.0
    label.offset_top = top
    return label


func _on_focus_changed(target: Variant) -> void:
    hud_prompt.text = prompt_of(target)


## Prompt of any interactable that exposes one (consoles, pickups, safehouse stations, packages).
static func prompt_of(target: Variant) -> String:
    if target == null or not is_instance_valid(target) or not target is Object:
        return ""
    var value: Variant = target.get(&"prompt")
    return String(value) if value != null else ""


func _on_health_changed(current: float, maximum: float) -> void:
    damage_fx.set_health(current, maximum)
    health_bar.max_value = maximum
    health_bar.value = current
    health_label.text = "HEALTH  %d / %d" % [ceili(current), int(maximum)]


func _on_energy_changed(current: float, maximum: float) -> void:
    energy_bar.max_value = maximum
    energy_bar.value = current
    energy_label.text = "ENERGY  %d / %d" % [floori(current), int(maximum)]


func _on_weapon_fired(result: Dictionary) -> void:
    if result.applied > 0.0:
        _feedback("HIT %s  -%d" % ["HEAD" if result.zone == DamageInfo.ZONE_HEAD else "BODY", ceili(result.applied)], 0.5)


func _on_player_died() -> void:
    crosshair.hide()
    if contract != null and not contract.run.fail():
        return  # the contract was already won (or left): its own flow returns to the safehouse
    var where := "  //  LEVEL %d restarts" % contract.run.level if contract != null else ""
    _feedback("YOU DIED%s  //  restart in %d s" % [where, int(RESTART_AFTER_DEATH_S)], RESTART_AFTER_DEATH_S + 1.0)
    restart_left = RESTART_AFTER_DEATH_S


## H22 · Applies the options to the player, audio, window, PSX look and help (bindings are applied
## by GameSettings itself when they change).
func apply_settings() -> void:
    player.apply_settings(settings)
    settings.apply_audio()
    settings.apply_window()
    if psx_look != null:
        if PsxLook.enabled != settings.psx_enabled:
            psx_look.set_enabled(settings.psx_enabled)
        psx_look.set_gloves(settings.gloves_enabled)
    help_label.visible = settings.help_visible
    crosshair.apply(settings.crosshair)
    if damage_fx != null:
        damage_fx.glitch_enabled = settings.glitch_enabled


func _unhandled_key_input(event: InputEvent) -> void:
    if event.pressed and not event.echo and event.keycode == KEY_F1:
        settings.help_visible = not settings.help_visible
        settings.save()
        apply_settings()
        get_viewport().set_input_as_handled()


func _feedback(message: String, duration: float) -> void:
    feedback_left = duration
    hud_feedback.text = message
