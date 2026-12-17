class_name BossHealthBar
extends Control
## D-089 · Health bar of the contract boss, top centre of the HUD: name, phase, a red bar with a notch
## where phase 2 starts, and a pale trail that catches up after each hit so chunks of damage read. It is
## shown while the fight is on (boss active) and hides when the boss goes down or no boss is bound.
## Reads the boss every frame; it never changes it.

const FONT := preload("res://resources/art_samples/font/HomeVideo-Regular.ttf")
const WIDTH := 460.0
const BAR_HEIGHT := 14.0
const TOP := 14.0
const FILL := Color("d63a4a")
const TRAIL := Color("f2d6b8")
const BACK := Color(0.05, 0.05, 0.06, 0.78)
const FRAME := Color("ff8a6a")
## Seconds before the trail starts to follow the bar, and its speed (fraction of the bar per second).
const TRAIL_DELAY_S := 0.45
const TRAIL_SPEED := 0.6

var boss: YakuzaBoss
## Fractions of max health (0..1).
var ratio := 1.0
var trail := 1.0
var _trail_wait := 0.0


func _ready() -> void:
    name = "BossHealthBar"
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    visible = false


func bind(target: YakuzaBoss) -> void:
    boss = target
    ratio = 1.0
    trail = 1.0
    refresh(0.0)


## True while the bar must be on screen: the fight has started and the boss is still standing.
func should_show() -> bool:
    return boss != null and is_instance_valid(boss) and boss.is_active()


func _process(delta: float) -> void:
    refresh(delta)


func refresh(delta: float) -> void:
    var showing := should_show()
    if visible != showing:
        visible = showing
    if not showing:
        return
    var target := clampf(boss.health.health / maxf(boss.health.max_health, 1.0), 0.0, 1.0)
    if target < ratio:
        _trail_wait = TRAIL_DELAY_S
    ratio = target
    if trail < ratio:
        trail = ratio
    elif trail > ratio:
        _trail_wait -= delta
        if _trail_wait <= 0.0:
            trail = maxf(ratio, trail - TRAIL_SPEED * delta)
    queue_redraw()


func bar_rect() -> Rect2:
    var screen := get_viewport_rect().size
    return Rect2((screen.x - WIDTH) * 0.5, TOP + 22.0, WIDTH, BAR_HEIGHT)


func _draw() -> void:
    if boss == null or not is_instance_valid(boss):
        return
    var bar := bar_rect()
    var title := "%s  ·  PHASE %d" % [boss.config.display_name, boss.phase]
    var title_size := 18
    var title_width := FONT.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, title_size).x
    draw_string(FONT, Vector2(bar.get_center().x - title_width * 0.5, bar.position.y - 6.0), title,
            HORIZONTAL_ALIGNMENT_LEFT, -1, title_size, FRAME)
    draw_rect(bar.grow(3.0), BACK)
    draw_rect(Rect2(bar.position, Vector2(bar.size.x * trail, bar.size.y)), TRAIL)
    draw_rect(Rect2(bar.position, Vector2(bar.size.x * ratio, bar.size.y)), FILL)
    if boss.phase == 1:
        var notch := bar.position.x + bar.size.x * boss.config.phase_2_threshold
        draw_line(Vector2(notch, bar.position.y - 3.0), Vector2(notch, bar.end.y + 3.0), FRAME, 2.0)
    draw_rect(bar.grow(3.0), FRAME, false, 1.0)
