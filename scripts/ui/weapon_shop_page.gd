class_name WeaponShopPage
extends Control
## D-093 · The WEAPONS option of the laptop desktop as an early-2000s web shop, "KAGE ARMS", shown by the
## ShopTerminal in place of its text panel when the browser window opens WEAPONS (ShopTerminal.WEB_PAGES).
## - Header banner with the account balance, scrolling marquee, grey sidebar with category links
##   (All products, Sidearms, SMGs, Rifles, Shotguns, Melee), hit counter and period badges, footer.
## - Catalog: a grid of product cards (photo, name, price, stock status, blinking NEW! on what can be
##   bought). The photos are the weapons' own 3D models rendered side-on into small SubViewports.
## - Click a card: product page with a big photo, description, specs table (from WeaponData), price,
##   status and BUY NOW! (the same GameState purchase as the terminal: couriered to the door).
## Everything is mouse driven (links, cards, buttons); ESC/TAB close the window (ShopTerminal).
## `terminal` is typed loosely on purpose: a ShopTerminal type hint here would close a script cycle.

const BASE_WIDTH := 800.0
const HEADER_H := 66.0
const MARQUEE_H := 18.0
const SIDEBAR_W := 150.0
const MAIN_X := 160.0
const MAIN_W := 630.0
const FOOTER_H := 20.0
const GRID_COLUMNS := 4
const CARD := Vector2(150.0, 150.0)
const CARD_GAP := 10.0
const PHOTO_SIZE := Vector2i(320, 192)
const CATEGORIES: Array[Dictionary] = [
    {"id": "all", "label": "All products"},
    {"id": "sidearms", "label": "Sidearms"},
    {"id": "smgs", "label": "SMGs"},
    {"id": "rifles", "label": "Rifles"},
    {"id": "shotguns", "label": "Shotguns"},
    {"id": "melee", "label": "Melee"},
]
const CATEGORY_OF := {
    &"pistol_suppressed": "sidearms", &"revolver": "sidearms", &"uzi": "smgs",
    &"tec9": "sidearms", &"deagle": "sidearms", &"smg_suppressed": "smgs", &"mac10": "smgs",
    &"rifle_suppressed": "rifles", &"shotgun_double": "shotguns", &"katana": "melee", &"chainsword": "melee",
}
const BLURBS := {
    &"katana": "Hand-forged katana with a monomolecular edge. Silent, never needs ammo and, while you hold the right button, sends incoming bullets back the way they came. A classic for the discreet professional.",
    &"pistol_suppressed": "Compact sidearm with an integrated suppressor. Quiet enough for stealth work and accurate enough for everything else. Standard issue for every operative.",
    &"shotgun_double": "Double-barrel shotgun firing a wide spread of pellets. Right button fires both barrels at once. Loud and devastating up close.",
    &"rifle_suppressed": "Suppressed precision rifle with a mounted scope (hold the right button). Few rounds, huge damage: one shot, one problem solved.",
    &"chainsword": "Motorized chain blade. Hits harder than the katana with every swing. Messy, unsubtle and absolutely reliable.",
    &"revolver": "Heavy-calibre six-shooter. Massive damage per round and a report that everyone in the building will hear.",
    &"uzi": "Compact automatic SMG with a large magazine. Spray, reload, repeat.",
    &"smg_suppressed": "Integrally suppressed submachine gun. Steady automatic fire that stays quiet enough to keep the building asleep.",
    &"tec9": "Machine pistol with a fast trigger. Not as quick as a real SMG, but it fits in one hand and empties a magazine in a hurry.",
    &"deagle": "Heavy .50 pistol with an under-barrel laser sight. Seven rounds, each one ends the argument. Loud.",
    &"mac10": "Tiny SMG with a furious rate of fire. Hard to control, impossible to ignore. The magazine is gone before you blink.",
}
const BANNER_ADS := ["drone", "visitor", "money"]
const SIDE_ADS := ["smileys", "ringtones", "chrome"]
const MARQUEE := "***  FREE DOOR DELIVERY ON EVERY ORDER  ***  ASSEMBLE IT ON YOUR WORKBENCH  ***  NO QUESTIONS ASKED  ***  NEW IN STOCK: UZI  ***  KAGE ARMS: TRUSTED SINCE 1999  "
const LINK := Color("0000ee")
const LINK_ACTIVE := Color("cc0000")
const NAVY := Color("000080")
const PRICE := Color("cc0000")
const STOCK := Color("008000")
const MUTED := Color("707070")
const TRANSIT := Color("d06000")

## A ShopTerminal (game_state, purchase_weapon, weapon_status_text).
var terminal: Control
var category := "all"
## Weapon id of the product page; &"" = catalog grid.
var product: StringName = &""
## Result of the last purchase, shown in a yellow box on the product page.
var notice := ""
## D-096 · Period banner ads; a click opens their pop-up (modal while open).
var ads := RetroAds.new()
var _rect := Rect2()
var _canvas: Control
## Clickable areas of the last paint: [{rect: Rect2 (page units), action: Callable}].
var _hits: Array[Dictionary] = []
## Weapon id → SubViewport with its product photo.
var _photos: Dictionary = {}
var _time := 0.0
var _font: Font
var _bold: Font
## D-095 · Logo (Impact) and digital readouts (Courier New bold).
var _logo: Font
var _mono: Font


func _ready() -> void:
    name = "WeaponShopPage"
    process_mode = Node.PROCESS_MODE_ALWAYS
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    # D-095 · period web fonts: a 2000s web shop in Verdana, its logo in Impact
    _font = WebFonts.verdana()
    _bold = WebFonts.verdana(true)
    _logo = WebFonts.impact()
    _mono = WebFonts.courier(true)
    _canvas = Control.new()
    _canvas.name = "Page"
    _canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _canvas.clip_contents = true
    _canvas.draw.connect(_paint)
    add_child(_canvas)


## Viewport rectangle of the browser page area.
func fit_to(rect: Rect2) -> void:
    _rect = rect
    if _canvas != null:
        _canvas.position = rect.position
        _canvas.size = rect.size
        _canvas.queue_redraw()


func page_rect() -> Rect2:
    return _rect


## Fresh visit: home page (all products), no notice.
func open_page() -> void:
    category = "all"
    product = &""
    notice = ""
    ads.close()
    for id in WeaponSlots.CATALOG_ORDER:
        _photo(id)
    refresh()


func refresh() -> void:
    if _canvas != null:
        _canvas.queue_redraw()


func page_scale() -> float:
    return _rect.size.x / BASE_WIDTH if _rect.size.x > 0.0 else 1.0


func logical_height() -> float:
    return _rect.size.y / page_scale()


func _process(delta: float) -> void:
    if is_visible_in_tree():
        _time += delta
        _canvas.queue_redraw()  # marquee and blinking badges


# --- Shop state ------------------------------------------------------------------------------------

func products(category_id: String = category) -> Array[StringName]:
    var ids: Array[StringName] = []
    for id in WeaponSlots.CATALOG_ORDER:
        if category_id == "all" or CATEGORY_OF.get(id, "") == category_id:
            ids.append(id)
    return ids


func category_label(category_id: String) -> String:
    for entry in CATEGORIES:
        if entry.id == category_id:
            return entry.label
    return category_id


func is_standard_issue(id: StringName) -> bool:
    return SaveData.initial_weapon_ids().has(String(id))


func cost_of(id: StringName) -> int:
    var item: ShopItem = terminal.game_state.catalog.item(String(id))
    return item.cost if item != null else 0


func can_buy(id: StringName) -> bool:
    return not is_standard_issue(id) and terminal.game_state.catalog.item(String(id)) != null \
            and terminal.game_state.weapon_shop_status(String(id)) == GameState.AVAILABLE


## [text, colour] of the stock line.
func status_of(id: StringName) -> Array:
    if is_standard_issue(id):
        return ["STANDARD ISSUE · OWNED", MUTED]
    var status: String = terminal.game_state.weapon_shop_status(String(id))
    if status == GameState.AVAILABLE:
        return ["IN STOCK", STOCK]
    if status == SaveData.PENDING_DELIVERY:
        return [terminal.weapon_status_text(String(id)), TRANSIT]
    return ["ALREADY OWNED", MUTED]


static func price_text(cost: int) -> String:
    var digits := str(cost)
    var grouped := ""
    for i in digits.length():
        if i > 0 and (digits.length() - i) % 3 == 0:
            grouped += ","
        grouped += digits[i]
    return "%s cr" % grouped


## Spec rows [label, value] read from the weapon's data.
static func specs(data: WeaponData) -> Array:
    var rows: Array = []
    var firearm := data.is_firearm()
    rows.append(["Type", "Firearm" if firearm else "Melee"])
    var damage := "%d" % roundi(data.damage)
    if data.pellets_per_shot > 1:
        damage = "%d × %d pellets" % [roundi(data.damage), data.pellets_per_shot]
    rows.append(["Damage", damage])
    if firearm:
        rows.append(["Magazine", "%d rounds" % data.magazine_size])
        rows.append(["Range", "%d m" % roundi(data.range_m)])
        rows.append(["Noise", "Suppressed" if data.suppressed else "Loud"])
    else:
        rows.append(["Reach", "%.1f m" % data.melee_reach_m])
        rows.append(["Ammo", "None needed"])
    var secondary := {WeaponData.Secondary.SCOPE: "Scope (hold)", WeaponData.Secondary.DOUBLE_BARREL: "Both barrels",
            WeaponData.Secondary.DEFLECT: "Deflect bullets (hold)"}
    rows.append(["Right button", secondary.get(data.secondary, "—")])
    return rows


func select_category(category_id: String) -> void:
    category = category_id
    product = &""
    notice = ""
    refresh()


func open_product(id: StringName) -> void:
    product = id
    notice = ""
    refresh()


func back_to_catalog() -> void:
    product = &""
    notice = ""
    refresh()


func buy(id: StringName) -> void:
    if not can_buy(id):
        return
    notice = terminal.purchase_weapon(String(id))
    refresh()


## Left click at a viewport position: the topmost link, card or button under it.
func handle_click(pos: Vector2) -> bool:
    var local := (pos - _rect.position) / page_scale()
    for index in range(_hits.size() - 1, -1, -1):
        if _hits[index].rect.has_point(local):
            _hits[index].action.call()
            return true
    return false


## Viewport centre of the clickable area whose rect was registered under `key` (tests and tooling).
func hit_center(key: String) -> Vector2:
    for hit in _hits:
        if hit.get("key", "") == key:
            return _rect.position + hit.rect.get_center() * page_scale()
    return Vector2(-1, -1)


func has_hit(key: String) -> bool:
    for hit in _hits:
        if hit.get("key", "") == key:
            return true
    return false


# --- Product photos ---------------------------------------------------------------------------------

func _photo(id: StringName) -> Texture2D:
    if not _photos.has(id):
        _photos[id] = _make_photo(id)
    var viewport: SubViewport = _photos[id]
    return viewport.get_texture() if viewport != null else null


## Side-on catalogue shot of the weapon's world model (barrel to the right) on a transparent background.
func _make_photo(id: StringName) -> SubViewport:
    var data := WeaponSlots.data_for(id)
    if data == null:
        return null
    var viewport := SubViewport.new()
    viewport.name = "Photo_%s" % String(id)
    viewport.size = PHOTO_SIZE
    viewport.own_world_3d = true
    viewport.transparent_bg = true
    viewport.msaa_3d = Viewport.MSAA_4X
    viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
    add_child(viewport)
    var environment := Environment.new()
    environment.background_mode = Environment.BG_CLEAR_COLOR
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color.WHITE
    environment.ambient_light_energy = 0.7
    var world := WorldEnvironment.new()
    world.environment = environment
    viewport.add_child(world)
    var key := DirectionalLight3D.new()
    key.rotation_degrees = Vector3(-35.0, 70.0, 0.0)
    key.light_energy = 1.3
    viewport.add_child(key)
    var weapon := Weapon.new()
    weapon.first_person = false
    weapon.data = data
    viewport.add_child(weapon)
    var bounds := _bounds(weapon.model)
    var center := bounds.get_center()
    var camera := Camera3D.new()
    camera.projection = Camera3D.PROJECTION_ORTHOGONAL
    var aspect := float(PHOTO_SIZE.x) / float(PHOTO_SIZE.y)
    camera.size = maxf(bounds.size.y, bounds.size.z / aspect) * 1.25
    camera.near = 0.01
    camera.far = 50.0
    viewport.add_child(camera)
    camera.global_transform = Transform3D(Basis(), center + Vector3(5.0, 0.0, 0.0)).looking_at(center, Vector3.UP)
    camera.current = true
    viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
    return viewport


func _bounds(root: Node) -> AABB:
    var box := AABB()
    var found := false
    var stack: Array[Node] = [root]
    while not stack.is_empty():
        var node: Node = stack.pop_back()
        var mesh := node as MeshInstance3D
        if mesh != null and mesh.mesh != null:
            var part := mesh.global_transform * mesh.get_aabb()
            box = part if not found else box.merge(part)
            found = true
        stack.append_array(node.get_children())
    return box if found else AABB(Vector3(-0.1, -0.1, -0.3), Vector3(0.2, 0.2, 0.6))


# --- Drawing (page units, BASE_WIDTH wide) ---------------------------------------------------------

func _paint() -> void:
    _hits.clear()
    if terminal == null:
        return
    var s := page_scale()
    var h := logical_height()
    _canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2(s, s))
    _canvas.draw_rect(Rect2(0, 0, BASE_WIDTH, h), Color.WHITE)
    _draw_header()
    _draw_marquee()
    _draw_sidebar(h)
    if product != &"":
        _draw_product(product)
    else:
        _draw_catalog()
    _draw_footer(h)
    if ads.is_open():
        _hits.clear()  # modal: only the pop-up answers
        ads.draw_popup(_canvas, BASE_WIDTH, h, _hit)
    _canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_header() -> void:
    var bands := 32
    for i in bands:
        var x := BASE_WIDTH * i / bands
        _canvas.draw_rect(Rect2(x, 0, BASE_WIDTH / bands + 1.0, HEADER_H),
                Color("1a0000").lerp(Color("8a0000"), float(i) / bands))
    _canvas.draw_string(_logo, Vector2(20, 42), "KAGE ARMS", HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color.BLACK)
    _canvas.draw_string(_logo, Vector2(18, 40), "KAGE ARMS", HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color("ffd000"))
    _txt(Vector2(20, 58), "Quality hardware for discreet professionals  ·  Est. 1999", 10, Color("ffcc99"))
    _link(Vector2(250, 30), "[ HOME ]", 11, select_category.bind("all"), Color("ffffff"), "home_banner")
    _ad(Rect2(390, 6, 208, 44), "banner", BANNER_ADS)
    var account := Rect2(610, 12, 176, 42)
    _canvas.draw_rect(account, Color.BLACK)
    _canvas.draw_rect(account, Color("c0c0c0"), false, 1.0)
    _txt(account.position + Vector2(8, 14), "ACCOUNT BALANCE", 10, Color("c0c0c0"))
    _canvas.draw_string(_mono, account.position + Vector2(8, 36), price_text(terminal.game_state.credits()),
            HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("40ff40"))


func _draw_marquee() -> void:
    var bar := Rect2(0, HEADER_H, BASE_WIDTH, MARQUEE_H)
    _canvas.draw_rect(bar, NAVY)
    var width := _font.get_string_size(MARQUEE, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
    var x := BASE_WIDTH - fmod(_time * 60.0, width + BASE_WIDTH)
    _txt(Vector2(x, HEADER_H + 13), MARQUEE, 11, Color.WHITE)


func _draw_sidebar(h: float) -> void:
    var top := HEADER_H + MARQUEE_H
    _canvas.draw_rect(Rect2(0, top, SIDEBAR_W, h - top - FOOTER_H), Color("dcdcdc"))
    _canvas.draw_line(Vector2(SIDEBAR_W, top), Vector2(SIDEBAR_W, h - FOOTER_H), Color("808080"), 1.0)
    _canvas.draw_rect(Rect2(6, top + 8, SIDEBAR_W - 12, 18), NAVY)
    _txt(Vector2(12, top + 21), "CATEGORIES", 11, Color.WHITE, _bold)
    for i in CATEGORIES.size():
        var entry: Dictionary = CATEGORIES[i]
        var at := Vector2(12, top + 46 + i * 20)
        var active: bool = product == &"" and entry.id == category
        _txt(at, "»", 12, Color("404040"))
        if active:
            _txt(at + Vector2(12, 0), entry.label, 12, LINK_ACTIVE, _bold)
            _hit(Rect2(at + Vector2(12, -12), Vector2(120, 16)), select_category.bind(entry.id), "category_%s" % entry.id)
        else:
            _link(at + Vector2(12, 0), entry.label, 12, select_category.bind(entry.id), LINK, "category_%s" % entry.id)
    var y := top + 46 + CATEGORIES.size() * 20 + 16
    _txt(Vector2(12, y), "VISITORS", 10, Color("505050"), _bold)
    var counter := Rect2(12, y + 6, 92, 20)
    _canvas.draw_rect(counter, Color.BLACK)
    _canvas.draw_string(_mono, counter.position + Vector2(5, 16), "%07d" % (31337 + terminal.game_state.contracts_completed()),
            HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("40ff40"))
    var badge := Rect2(12, y + 36, 112, 18)
    _canvas.draw_rect(badge, Color("ffd000"))
    _canvas.draw_rect(badge, Color("806000"), false, 1.0)
    _txt(badge.position + Vector2(6, 13), "128-BIT SECURE", 10, Color("402000"), _bold)
    _txt(Vector2(12, y + 72), "Best viewed at 800x600", 9, Color("606060"))
    _txt(Vector2(12, y + 85), "with KageNet Navigator 4", 9, Color("606060"))
    var ad_top := y + 106
    _txt(Vector2(12, ad_top - 2), "advertisement", 8, Color("909090"))
    _ad(Rect2(12, ad_top, SIDEBAR_W - 24, h - FOOTER_H - 8 - ad_top), "side", SIDE_ADS, 1)


func _draw_catalog() -> void:
    var top := HEADER_H + MARQUEE_H + 18
    var x := MAIN_X
    x += _link(Vector2(x, top), "Home", 11, select_category.bind("all"), LINK, "crumb_home")
    _txt(Vector2(x, top), "  »  %s" % category_label(category), 11, Color("404040"))
    _txt(Vector2(MAIN_X, top + 24), category_label(category), 18, NAVY, _bold)
    var ids := products()
    _txt(Vector2(MAIN_X + MAIN_W - 120, top + 24), "%d product%s found" % [ids.size(), "" if ids.size() == 1 else "s"],
            10, MUTED)
    _canvas.draw_line(Vector2(MAIN_X, top + 32), Vector2(MAIN_X + MAIN_W, top + 32), Color("a0a0a0"), 1.0)
    for i in ids.size():
        var cell := Vector2(i % GRID_COLUMNS, i / GRID_COLUMNS)
        _draw_card(ids[i], Rect2(Vector2(MAIN_X, top + 42) + cell * (CARD + Vector2.ONE * CARD_GAP), CARD))


func _draw_card(id: StringName, card: Rect2) -> void:
    _canvas.draw_rect(card, Color.WHITE)
    _canvas.draw_rect(card, Color("a0a0a0"), false, 1.0)
    var photo := Rect2(card.position + Vector2(4, 4), Vector2(card.size.x - 8, 82))
    _draw_photo(id, photo)
    if can_buy(id) and int(_time * 2.0) % 2 == 0:
        var badge := Rect2(photo.end.x - 36, photo.position.y + 2, 34, 14)
        _canvas.draw_rect(badge, Color("ff0000"))
        _txt(badge.position + Vector2(4, 11), "NEW!", 10, Color("ffff00"), _bold)
    var data := WeaponSlots.data_for(id)
    _canvas.draw_multiline_string(_bold, card.position + Vector2(6, 102), data.display_name, HORIZONTAL_ALIGNMENT_LEFT,
            card.size.x - 12, 11, 2, NAVY)
    var price := "Included" if is_standard_issue(id) else price_text(cost_of(id))
    _txt(card.position + Vector2(6, 132), price, 12, PRICE, _bold)
    var status := status_of(id)
    _txt(card.position + Vector2(6, 145), status[0], 9, status[1])
    _hit(card, open_product.bind(id), "card_%s" % String(id))


func _draw_photo(id: StringName, area: Rect2) -> void:
    _canvas.draw_rect(area, Color("f4f4f4"))
    var texture := _photo(id)
    if texture == null:
        return
    var image := Vector2(PHOTO_SIZE)
    var fit := minf(area.size.x / image.x, area.size.y / image.y)
    var size := image * fit
    _canvas.draw_texture_rect(texture, Rect2(area.position + (area.size - size) * 0.5, size), false)


func _draw_product(id: StringName) -> void:
    var data := WeaponSlots.data_for(id)
    var top := HEADER_H + MARQUEE_H + 18
    var x := MAIN_X
    x += _link(Vector2(x, top), "Home", 11, select_category.bind("all"), LINK, "crumb_home")
    _txt(Vector2(x, top), "  »  ", 11, Color("404040"))
    x += _font.get_string_size("  »  ", HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
    var group: String = CATEGORY_OF.get(id, "all")
    x += _link(Vector2(x, top), category_label(group), 11, select_category.bind(group), LINK, "crumb_category")
    _txt(Vector2(x, top), "  »  %s" % data.display_name, 11, Color("404040"))
    # Photo on the left.
    var frame := Rect2(MAIN_X, top + 12, 290, 174)
    _canvas.draw_rect(frame, Color("a0a0a0"), false, 1.0)
    _draw_photo(id, frame.grow(-3.0))
    _txt(Vector2(MAIN_X, frame.end.y + 14), "Actual product. Delivered to your door.", 9, MUTED)
    # Name, price, status, specs and the buy button on the right.
    var right := MAIN_X + 305.0
    var width := MAIN_X + MAIN_W - right
    _canvas.draw_multiline_string(_bold, Vector2(right, top + 30), data.display_name, HORIZONTAL_ALIGNMENT_LEFT,
            width, 18, 2, NAVY)
    var price := "Included with your kit" if is_standard_issue(id) else price_text(cost_of(id))
    _txt(Vector2(right, top + 56), price, 18, PRICE, _bold)
    var status := status_of(id)
    _txt(Vector2(right, top + 74), status[0], 11, status[1], _bold)
    var y := top + 84
    var rows := specs(data)
    for i in rows.size():
        var row := Rect2(right, y + i * 17, width, 17)
        _canvas.draw_rect(row, Color("eeeef8") if i % 2 == 0 else Color.WHITE)
        _canvas.draw_rect(Rect2(row.position, Vector2(104, row.size.y)), Color("d8d8ec"))
        _txt(row.position + Vector2(6, 13), rows[i][0], 10, Color("202040"), _bold)
        _txt(row.position + Vector2(112, 13), rows[i][1], 10, Color("202020"))
    _canvas.draw_rect(Rect2(right, y, width, rows.size() * 17), Color("a0a0c0"), false, 1.0)
    var button := Rect2(right, y + rows.size() * 17 + 10, 160, 28)
    if can_buy(id):
        _bevel(button, Color("ffd000"))
        _txt(button.position + Vector2(22, 19), "BUY NOW!  »", 13, Color("402000"), _bold)
        _hit(button, buy.bind(id), "buy")
    else:
        _bevel(button, Color("c8c8c8"))
        var label := "ON ITS WAY" if status[1] == TRANSIT else "IN YOUR ARSENAL"
        _txt(button.position + Vector2(16, 19), label, 12, Color("808080"), _bold)
    # Description across the page.
    var desc_top := frame.end.y + 34
    _txt(Vector2(MAIN_X, desc_top), "Product description", 13, NAVY, _bold)
    _canvas.draw_line(Vector2(MAIN_X, desc_top + 5), Vector2(MAIN_X + MAIN_W, desc_top + 5), Color("a0a0a0"), 1.0)
    _canvas.draw_multiline_string(_font, Vector2(MAIN_X, desc_top + 22), BLURBS.get(id, ""), HORIZONTAL_ALIGNMENT_LEFT,
            MAIN_W, 12, 4, Color("202020"))
    var after := desc_top + 82
    if notice != "":
        var box := Rect2(MAIN_X, after - 12, MAIN_W, 22)
        _canvas.draw_rect(box, Color("ffffcc"))
        _canvas.draw_rect(box, Color("e0c000"), false, 1.0)
        _txt(box.position + Vector2(8, 15), notice, 11, Color("403000"))
        after += 18
    _link(Vector2(MAIN_X, after + 18), "« Back to catalog", 12, back_to_catalog, LINK, "back")


func _draw_footer(h: float) -> void:
    var top := h - FOOTER_H
    _canvas.draw_rect(Rect2(0, top, BASE_WIDTH, FOOTER_H), Color("eeeeee"))
    _canvas.draw_line(Vector2(0, top), Vector2(BASE_WIDTH, top), Color("a0a0a0"), 1.0)
    var text := "© 1999-2003 KAGE ARMS  ·  All sales final  ·  Orders are untraceable  ·  webmaster@kagemori.net"
    var width := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
    _txt(Vector2((BASE_WIDTH - width) * 0.5, top + 14), text, 9, MUTED)


# --- Primitives ----------------------------------------------------------------------------------

## D-096 · One ad slot: the ad of `pool` for the current time; a click opens its pop-up.
func _ad(rect: Rect2, slot: String, pool: Array, offset: int = 0) -> void:
    if rect.size.x < 60.0 or rect.size.y < 30.0:
        return
    var id := RetroAds.rotating(pool, _time, offset)
    ads.draw_ad(_canvas, rect, id, _time)
    _hit(rect, ads.open.bind(id), "ad_%s" % slot)


func _txt(pos: Vector2, text: String, size: int, color: Color, font: Font = null) -> void:
    _canvas.draw_string(font if font != null else _font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


## Underlined link; registers its click area. Returns its width (for breadcrumbs).
func _link(pos: Vector2, text: String, size: int, action: Callable, color: Color, key: String) -> float:
    var width := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
    _txt(pos, text, size, color)
    _canvas.draw_line(pos + Vector2(0, 2), pos + Vector2(width, 2), color, 1.0)
    _hit(Rect2(pos + Vector2(-2, -size), Vector2(width + 4, size + 6)), action, key)
    return width


func _hit(rect: Rect2, action: Callable, key: String) -> void:
    _hits.append({"rect": rect, "action": action, "key": key})


func _bevel(rect: Rect2, fill: Color) -> void:
    _canvas.draw_rect(rect, fill)
    _canvas.draw_line(rect.position, Vector2(rect.end.x, rect.position.y), Color.WHITE, 1.0)
    _canvas.draw_line(rect.position, Vector2(rect.position.x, rect.end.y), Color.WHITE, 1.0)
    _canvas.draw_line(Vector2(rect.position.x, rect.end.y), rect.end, Color("404040"), 1.0)
    _canvas.draw_line(Vector2(rect.end.x, rect.position.y), rect.end, Color("404040"), 1.0)
