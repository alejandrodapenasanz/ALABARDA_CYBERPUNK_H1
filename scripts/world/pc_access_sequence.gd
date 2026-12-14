class_name PcAccessSequence
extends Node
## D-072 · Terminal access of the safehouse laptop, like opening a terminal in a classic RPG:
## F (only from the front) -> the camera glides from the player's view to a close-up of the laptop
## screen and floats gently -> login animation (PcLoginScreen) -> loading bar -> the existing shop
## panel opens (D-044), fitted inside the laptop screen as seen from the close-up. Closing the panel
## (Esc/Tab) glides the camera back to the player's view. The close-up holds still (no sway).
## The animation always plays and cannot be skipped (creator's choice); while it runs every input is
## swallowed, so neither the pause menu nor the world reacts. Uses its own Camera3D: the player's camera,
## weapon and hands are hidden meanwhile and restored afterwards.
## D-075 · While the player is at the PC (from F until the camera is back) the whole world is frozen,
## like the pause menu (SceneTree.paused): only this sequence and the shop terminal keep running.

enum State { IDLE, APPROACH, LOGIN, PANEL, RETURN }

const APPROACH_S := 1.4
const RETURN_S := 0.9
## Fraction of the view height covered by the laptop screen in the close-up.
const SCREEN_FILL := 0.84
## Margin kept between the shop panel and the edges of the laptop screen (fraction of its size).
const PANEL_INSET := 0.035

var state := State.IDLE
var hideout: Hideout
var camera: Camera3D
var screen: PcLoginScreen
var player: PlayerController
var _time := 0.0
var _from: Transform3D
var _target: Transform3D


func setup(owner: Hideout) -> void:
    hideout = owner
    process_mode = Node.PROCESS_MODE_ALWAYS
    camera = Camera3D.new()
    camera.name = "PcCamera"
    camera.near = 0.02
    add_child(camera)
    screen = PcLoginScreen.new()
    screen.name = "PcLogin"


func _exit_tree() -> void:
    if busy() and is_inside_tree():
        get_tree().paused = false
    # The login screen lives in the laptop's viewport only once used; free it if it never was.
    if is_instance_valid(screen) and screen.get_parent() == null:
        screen.free()


func busy() -> bool:
    return state != State.IDLE


func start(actor: Node) -> bool:
    var terminal := hideout.terminal
    player = actor as PlayerController
    if state != State.IDLE or player == null or terminal == null or terminal.is_open():
        return false
    player.input_enabled = false
    player.manual_heal.stop()
    player.set_secondary_held(false)
    camera.fov = player.camera.fov
    _from = player.camera.global_transform
    _target = close_up_transform(camera.fov)
    camera.global_transform = _from
    camera.make_current()
    get_tree().paused = true
    player.camera.visible = false  # weapon and hands hang from it
    if PsxLook.current != null:
        PsxLook.current.set_close_up(true)  # the pixel effect must not eat the ASCII text
    hideout.workstation.begin_login(screen)
    screen.reset()
    _time = 0.0
    state = State.APPROACH
    hideout.pc_view_changed.emit(true)  # after the state change: the HUD asks busy()
    return true


## Camera in front of the laptop screen, looking straight at it, so the screen fills SCREEN_FILL of the
## view height whatever the player's FOV.
func close_up_transform(fov_deg: float) -> Transform3D:
    var frame := hideout.workstation.laptop_screen_frame()
    var distance: float = frame.height / SCREEN_FILL * 0.5 / tan(deg_to_rad(fov_deg) * 0.5)
    var at: Vector3 = frame.center + frame.normal * distance
    return Transform3D(Basis(), at).looking_at(frame.center, Vector3.UP)


func _process(delta: float) -> void:
    advance(delta)


func advance(delta: float) -> void:
    match state:
        State.APPROACH:
            _time += delta
            camera.global_transform = _from.interpolate_with(_target, smoothstep(0.0, 1.0, _time / APPROACH_S))
            if _time >= APPROACH_S:
                _time = 0.0
                state = State.LOGIN
        State.LOGIN:
            _time += delta
            camera.global_transform = _target
            screen.set_time(_time)
            if screen.is_done():
                _open_panel()
        State.PANEL:
            camera.global_transform = _target
        State.RETURN:
            _time += delta
            var back := player.camera.global_transform
            camera.global_transform = _from.interpolate_with(back, smoothstep(0.0, 1.0, _time / RETURN_S))
            if _time >= RETURN_S:
                _finish()


func _open_panel() -> void:
    var terminal := hideout.terminal
    if not terminal.closed.is_connected(_on_terminal_closed):
        terminal.closed.connect(_on_terminal_closed)
    state = State.PANEL
    camera.global_transform = _target
    terminal.fit_to(laptop_screen_rect())
    if terminal.open(ShopTerminal.SHOP):
        hideout.workstation.set_session_active(true)
    else:
        _begin_return()


func _on_terminal_closed(_effects_changed: bool) -> void:
    if state == State.PANEL:
        _begin_return()


## Viewport rectangle of the laptop screen seen from the close-up, minus PANEL_INSET on each side.
func laptop_screen_rect() -> Rect2:
    var corners: Array = hideout.workstation.laptop_screen_corners()
    var rect := Rect2(camera.unproject_position(corners[0]), Vector2.ZERO)
    for corner in corners:
        rect = rect.expand(camera.unproject_position(corner))
    return rect.grow_individual(-rect.size.x * PANEL_INSET, -rect.size.y * PANEL_INSET,
            -rect.size.x * PANEL_INSET, -rect.size.y * PANEL_INSET)


func _begin_return() -> void:
    hideout.terminal.fit_to(Rect2())
    player.input_enabled = false  # the terminal gives control back; the camera is still away
    _from = camera.global_transform
    _time = 0.0
    state = State.RETURN


func _finish() -> void:
    get_tree().paused = false
    player.camera.visible = true
    player.camera.make_current()
    player.input_enabled = true
    hideout.workstation.end_login()
    hideout.workstation.set_session_active(false)
    if PsxLook.current != null:
        PsxLook.current.set_close_up(false)
    state = State.IDLE
    hideout.pc_view_changed.emit(false)


func _input(event: InputEvent) -> void:
    if state in [State.APPROACH, State.LOGIN, State.RETURN]:
        get_viewport().set_input_as_handled()
