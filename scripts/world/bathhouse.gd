class_name Bathhouse
extends RefCounted
## D-090 · Scenario 1 of the Yakuza contract (D-087): the Kuroda bathhouse, floor 1. Laid out like a
## Japanese public bath (sento), from the street to the back:
##   lobby (z 8..16)        entrance with shoe lockers and a noren, reception counter with the
##                          receptionist, waiting lounge (sofas, TV, vending machine)
##   changing rooms (z -3..8) men's (west) and women's (east): rows of lockers, vanities, baskets; a
##                          staff room between them, behind the counter, opening into both
##   baths (z -16..-3)      men's and women's halls split by a tiled partition that stops short of the
##                          ceiling and of the back wall: washing stations along the outer walls, main
##                          pool, hot bath / cold plunge, sauna, a Mount Fuji mural on the back wall,
##                          steam that shortens the guards' sight (SteamZone); the service elevator up
##                          stands at the back, between both halls
## Three routes: through the men's side, the women's side, or the staff room (switching sides there).
## Structure, figures and textures are own primitives (D-045 palette); furniture comes from the OFFICE
## pack (A-006, D-088). The receptionist and the bathers are civilians: decoration, never targets.

const SIZE := Vector2(40, 32)
const WALL := 0.3
const LOBBY_Z := 8.0
const BATH_Z := -3.0
const PARTITION_END_Z := -11.0
const POOL_RIM := 0.55
const TILE := Color("c9d3cf")
const TILE_GROUT := Color("8e9a96")
const BATH_WALL := Color("a9bdb6")
const PLASTER := Color("b8ad96")
const WOOD := Color("4a3426")
const WATER := Color(0.36, 0.62, 0.72, 0.8)
const WATER_HOT := Color(0.5, 0.62, 0.58, 0.82)
const WATER_COLD := Color(0.26, 0.48, 0.7, 0.8)
const SKIN := Color("b08a6e")


## Builds floor 1 of the bathhouse into `f` (a closed ContractFloor of SIZE).
static func build_floor_1(f: ContractFloor) -> void:
    f.room(SIZE, Color("4b3a2e"), PLASTER, Color("2a2622"))
    f.spawn_local = Vector3(0, 1.0, 14.2)
    f.spawn_yaw = 0.0
    _floors(f)
    _walls(f)
    _lobby(f)
    for side in [-1.0, 1.0]:
        _changing_room(f, side)
        _bath_hall(f, side)
    _staff_room(f)
    f.elevator_cabin(Vector3(0, 0, -14.4), Vector3(0, 0, 1), true, 2, "staff_card")  # D-107 · staff keycard
    f.add_sign("STAFF ONLY", Vector3(0, 3.35, -12.85), 0.0, 30, Color("ffcf6a"))
    _security(f)


# --- Shell ------------------------------------------------------------------------------------------

## Floor finishes on top of the room floor (decoration, no collision): wood in the lobby, light wood in
## the changing rooms, tiles in the baths.
static func _floors(f: ContractFloor) -> void:
    var changing := _texture_material(_plank_image(Color("8a6a48"), Color("6e5236")), Vector2(1.2, 1.2))
    _overlay(f, Vector3(0, 0.006, (LOBBY_Z + BATH_Z) * 0.5), Vector3(SIZE.x, 0.012, LOBBY_Z - BATH_Z), changing)
    var tiles := _texture_material(_tile_image(TILE, TILE_GROUT), Vector2(0.4, 0.4))
    var bath_depth := BATH_Z + SIZE.y * 0.5
    _overlay(f, Vector3(0, 0.006, BATH_Z - bath_depth * 0.5), Vector3(SIZE.x, 0.012, bath_depth), tiles)


static func _walls(f: ContractFloor) -> void:
    # lobby | changing rooms: men's door (west), staff door behind the counter, women's door (east)
    for span in [[-20.0, -11.5], [-8.5, -1.0], [1.0, 8.5], [11.5, 20.0]]:
        _wall_x(f, LOBBY_Z, span[0], span[1], PLASTER)
    # changing rooms | staff room, with a door each side (z 1..3)
    for x in [-2.0, 2.0]:
        for span in [[BATH_Z, 1.0], [3.0, LOBBY_Z]]:
            _wall_z(f, x, span[0], span[1], PLASTER)
    # changing rooms | baths: one door per side
    for span in [[-20.0, -8.0], [-5.0, 5.0], [8.0, 20.0]]:
        _wall_x(f, BATH_Z, span[0], span[1], BATH_WALL)
    # tiled partition between the halls, 2.4 m high and short of the back wall (the halls meet at the
    # service elevator)
    var partition := f.block(Vector3(0, 1.2, (BATH_Z + PARTITION_END_Z) * 0.5), Vector3(0.3, 2.4,
            BATH_Z - PARTITION_END_Z), BATH_WALL)
    (partition.get_child(0) as MeshInstance3D).material_override = _texture_material(_tile_image(Color("b9cbc4"),
            Color("7f938c")), Vector2(0.3, 0.3))
    # tiles on the bath walls, up to 2.6 m
    var wall_tiles := _texture_material(_tile_image(Color("b9cbc4"), Color("7f938c")), Vector2(0.3, 0.3))
    var back := -SIZE.y * 0.5
    for side in [-1.0, 1.0]:
        _overlay(f, Vector3(side * (SIZE.x * 0.5 - 0.02), 1.3, (BATH_Z + back) * 0.5), Vector3(0.04, 2.6, BATH_Z - back),
                wall_tiles)
    _overlay(f, Vector3(0, 1.3, BATH_Z - WALL * 0.5 - 0.02), Vector3(SIZE.x, 2.6, 0.04), wall_tiles)


static func _wall_x(f: ContractFloor, z: float, from_x: float, to_x: float, color: Color) -> void:
    f.block(Vector3((from_x + to_x) * 0.5, ContractFloor.CEILING_Y * 0.5, z), Vector3(to_x - from_x,
            ContractFloor.CEILING_Y, WALL), color)


static func _wall_z(f: ContractFloor, x: float, from_z: float, to_z: float, color: Color) -> void:
    f.block(Vector3(x, ContractFloor.CEILING_Y * 0.5, (from_z + to_z) * 0.5), Vector3(WALL, ContractFloor.CEILING_Y,
            to_z - from_z), color)


# --- Lobby ------------------------------------------------------------------------------------------

static func _lobby(f: ContractFloor) -> void:
    var south := SIZE.y * 0.5
    # entrance: glass sliding doors to the street (closed), shoe lockers both sides, noren to walk through
    f.decor(Vector3(0, 1.25, south - 0.08), Vector3(3.4, 2.5, 0.08), Color("1d2326"))
    for x in [-0.82, 0.82]:
        var glass := f.decor(Vector3(x, 1.2, south - 0.14), Vector3(1.5, 2.2, 0.03), Color(0.35, 0.45, 0.5))
        glass.material_override = _glass_material()
    var shoes := _texture_material(_cubby_image(Color("6b4a32"), Color("2e2018")), Vector2(0.32, 0.32))
    for side in [-1.0, 1.0]:
        # 2 m high: they hide the arrival from the lounge guard (a head above 1.5 m would show)
        var cubbies := f.block(Vector3(side * 4.2, 1.0, 13.6), Vector3(0.5, 2.0, 4.0), WOOD)
        (cubbies.get_child(0) as MeshInstance3D).material_override = shoes
    f.add_sign("SHOES OFF", Vector3(-3.9, 2.25, 13.6), PI * 0.5, 26, Color("ffe7b0"))
    _noren(f, Vector3(0, 0, 11.9), 4.0, Color("2b3a5c"), "BATHHOUSE")
    # reception counter facing the entrance, the receptionist behind it
    var counter := f.block(Vector3(0, 0.55, 10.3), Vector3(5.0, 1.1, 0.7), WOOD)
    counter.name = "ReceptionCounter"
    f.decor(Vector3(0, 1.125, 10.3), Vector3(5.1, 0.05, 0.85), Color("7a5a3e"))
    f.furniture("computer_monitor", Vector3(1.5, 1.15, 10.2), PI, 0.8, false)
    f.furniture("desk_phone_with_cable", Vector3(-1.3, 1.15, 10.35), PI + 0.3, 1.0, false)
    f.furniture("paper_stack", Vector3(-0.4, 1.15, 10.45), 0.2, 1.0, false)
    f.furniture("office_chair_grey", Vector3(-1.4, 0, 9.2), PI, 1.0, false)
    receptionist(f, Vector3(0.6, 0, 9.35))
    f.add_sign("RECEPTION", Vector3(0, 2.9, LOBBY_Z + 0.2), 0.0, 40, Color("ffcf6a"))
    f.furniture("wall_clock", Vector3(2.9, 2.55, LOBBY_Z + WALL * 0.5 + 0.01), 0.0, 1.0, false)
    # waiting lounge (west): sofa and armchairs round an old TV, vending machine, water cooler
    f.furniture("couch_pattern", Vector3(-15.0, 0, 15.25), PI)
    f.furniture("file_cabinet_large", Vector3(-15.0, 0, 9.4))
    f.furniture("TV", Vector3(-15.0, 0.71, 9.4), 0.0, 0.9, false)
    f.furniture("armchair_red", Vector3(-18.6, 0, 12.6), PI * 0.5)
    f.furniture("coffee_machine", Vector3(-19.3, 0, 9.4), PI * 0.5)
    f.furniture("water_cooler_bottle_attached", Vector3(-6.2, 0, 15.4), PI)
    # east: magazines, a sofa and an armchair
    f.furniture("book_case_with_back", Vector3(19.73, 0, 12.0), -PI * 0.5)
    f.furniture("couch_red", Vector3(14.0, 0, 15.25), PI)
    f.furniture("armchair_red", Vector3(10.6, 0, 15.0), PI - 0.4)
    f.add_sign("MEN", Vector3(-10.0, 3.0, LOBBY_Z + 0.2), 0.0, 44, Color("7fb8ff"))
    f.add_sign("WOMEN", Vector3(10.0, 3.0, LOBBY_Z + 0.2), 0.0, 44, Color("ff8aa8"))
    _noren(f, Vector3(-10.0, 0, LOBBY_Z), 3.0, Color("23407a"), "")
    _noren(f, Vector3(10.0, 0, LOBBY_Z), 3.0, Color("8a2436"), "")
    f.add_sign("BATHHOUSE · FLOOR 1", Vector3(0, 3.5, south - 0.2), PI, 36, Color("9fffd8"))
    for spec in [Vector3(-13, 0, 12), Vector3(0, 0, 12.5), Vector3(13, 0, 12)]:
        f.fluorescent(spec, Color("ffe2b0"), 1.1)


## Split curtain hanging in a doorway: strips of cloth from 2.6 m down to 1.85 m, above eye height, that
## the player walks under.
static func _noren(f: ContractFloor, at: Vector3, width: float, color: Color, text: String) -> void:
    var strips := 3 if width < 3.5 else 4
    var strip := width / strips
    for i in strips:
        var x := at.x - width * 0.5 + strip * (i + 0.5)
        var cloth := f.decor(Vector3(x, 2.225, at.z), Vector3(strip - 0.05, 0.75, 0.02), color)
        cloth.name = "Noren"
        cloth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    f.decor(Vector3(at.x, 2.62, at.z), Vector3(width + 0.2, 0.04, 0.04), Color("2a2018"))
    if text != "":
        for facing in [0.0, PI]:
            var label := f.add_sign(text, Vector3(at.x, 2.25, at.z + (0.02 if facing == 0.0 else -0.02)), facing, 30,
                    Color("f2ead8"))
            label.outline_size = 0


# --- Changing rooms ---------------------------------------------------------------------------------

## `side` -1 = men's (west), 1 = women's (east). Two rows of lockers, a vanity along the outer wall,
## a bench, basket shelves and a massage chair.
static func _changing_room(f: ContractFloor, side: float) -> void:
    var lockers := _texture_material(_locker_image(Color("7d8a84") if side < 0 else Color("94807f"),
            Color("3a423f")), Vector2(0.45, 1.0))
    for x in [16.0, 12.0]:
        var row := f.block(Vector3(side * x, 1.0, 3.0), Vector3(0.9, 2.0, 6.0), Color("7d8a84"))
        row.name = "Lockers%s%d" % ["Men" if side < 0 else "Women", int(x)]
        (row.get_child(0) as MeshInstance3D).material_override = lockers
    var vanity_x := side * 19.7
    f.block(Vector3(vanity_x, 0.4, 2.0), Vector3(0.6, 0.8, 8.0), Color("d8d0c0"))
    var mirror := f.decor(Vector3(side * 19.97, 1.45, 2.0), Vector3(0.02, 0.9, 7.6), Color(0.7, 0.78, 0.8))
    mirror.material_override = _glass_material(Color(0.62, 0.7, 0.74), 0.15)
    for z in [-1.0, 1.0, 3.0, 5.0]:
        f.decor(Vector3(side * 19.2, 0.22, z), Vector3(0.35, 0.44, 0.35), Color("c9b79a"))  # stool
    f.block(Vector3(side * 5.5, 0.22, 2.5), Vector3(0.45, 0.44, 4.0), Color("8a6a48"))  # bench
    var shelf := f.block(Vector3(side * 4.5, 0.8, 7.55), Vector3(3.0, 1.6, 0.5), WOOD)
    shelf.name = "BasketShelfMen" if side < 0 else "BasketShelfWomen"
    for i in 6:
        var bx := side * 4.5 - 1.0 + (i % 3) * 1.0
        f.decor(Vector3(bx, 0.55 + int(i / 3) * 0.7, 7.25), Vector3(0.75, 0.32, 0.12), Color("b89a5e"))
    f.furniture("armchair_red", Vector3(side * 3.4, 0, -1.6), -PI * 0.5 * side)
    f.furniture("water_cooler_bottle_attached", Vector3(side * 2.6, 0, 5.5), -PI * 0.5 * side)
    f.add_sign("BATH", Vector3(side * 6.5, 3.0, BATH_Z + 0.2), 0.0, 40, Color("9fffd8"))
    f.add_sign("MEN'S CHANGING ROOM" if side < 0 else "WOMEN'S CHANGING ROOM", Vector3(side * 10.0, 3.0,
            LOBBY_Z - 0.2), PI, 30, Color("efde99"))
    for z in [5.0, 0.0]:
        f.fluorescent(Vector3(side * 14.0, 0, z), Color("eef2e0"), 1.0)
        f.fluorescent(Vector3(side * 6.0, 0, z), Color("eef2e0"), 0.9)


# --- Staff room -------------------------------------------------------------------------------------

static func _staff_room(f: ContractFloor) -> void:
    var shelf := f.block(Vector3(-1.55, 0.9, -1.2), Vector3(0.6, 1.8, 2.8), WOOD)
    shelf.name = "TowelShelf"
    for level in 3:
        for i in 4:
            f.decor(Vector3(-1.5, 0.35 + level * 0.55, -2.3 + i * 0.7), Vector3(0.45, 0.2, 0.55), Color("ece8dc"))
    for z in [-2.35, -1.8]:
        f.furniture("file_cabinet_small", Vector3(1.62, 0, z), -PI * 0.5)
    f.block(Vector3(1.3, 0.3, 6.6), Vector3(0.6, 0.6, 0.8), Color("8a8f86"))  # laundry cart
    f.decor(Vector3(1.3, 0.62, 6.6), Vector3(0.5, 0.08, 0.7), Color("ece8dc"))
    f.drug_packs(Vector3(1.3, 0.66, 6.6), 3, 0.0)  # D-106 · hidden under the towels of the cart
    f.drug_packs(Vector3(-1.5, 1.45, -0.2), 2, PI * 0.5)  # D-106 · behind the towels of the shelf
    f.fluorescent(Vector3(0, 0, 2.5), Color("eef2e0"), 0.8, 6.0)


# --- Baths ------------------------------------------------------------------------------------------

## `side` -1 = men's hall (west), 1 = women's (east).
static func _bath_hall(f: ContractFloor, side: float) -> void:
    var back := -SIZE.y * 0.5
    # washing stations along the outer wall: stool, bucket, tap, shower and a mirror each
    var stations_to := -4.0 if side < 0 else -8.0
    var z := -12.2
    while z <= stations_to + 0.01:
        _washing_station(f, Vector3(side * 19.75, 0, z), side)
        z += 1.4
    var main := pool(f, Vector3(side * 10.5, 0, -9.5), Vector2(9.0, 5.0), WATER, "PoolMen" if side < 0 else "PoolWomen")
    var small_color := WATER_HOT if side < 0 else WATER_COLD
    pool(f, Vector3(side * 16.7, 0, -14.2), Vector2(3.0, 2.4), small_color, "HotBath" if side < 0 else "ColdPlunge")
    f.add_sign("HOT BATH" if side < 0 else "COLD BATH", Vector3(side * 16.7, 1.6, back + 0.25), 0.0, 28,
            Color("ffb080") if side < 0 else Color("9fd8ff"))
    if side > 0:
        _sauna(f, Vector3(17.2, 0, -4.9))
    mural(f, Vector3(side * 11.0, 0, back + 0.03), 15.0)
    # bathers soaking (civilians, decoration)
    var middle := Vector3(main.position.x, 0, main.position.z)
    bather(f, middle + Vector3(-2.2 * side, 0, -1.0), 0.4 * side)
    bather(f, middle + Vector3(1.8 * side, 0, 1.2), PI - 0.5 * side)
    if side < 0:
        bather(f, Vector3(-16.2, 0, -14.4), 0.3)
    else:
        bather(f, middle + Vector3(3.2, 0, -1.4), -0.9)
    var steam := SteamZone.new()
    steam.name = "SteamMen" if side < 0 else "SteamWomen"
    steam.size = Vector3(SIZE.x * 0.5, ContractFloor.CEILING_Y, BATH_Z - back)
    steam.position = Vector3(side * SIZE.x * 0.25, 0, (BATH_Z + back) * 0.5)
    f.add_child(steam)
    for spec in [Vector3(side * 6.0, 0, -6.0), Vector3(side * 15.0, 0, -6.0), Vector3(side * 10.0, 0, -13.0)]:
        f.fluorescent(spec, Color("d8ecff"), 1.0)


## Tiled tub: a solid rim (low cover, part of the bake) with the water surface on top and steam rising.
static func pool(f: ContractFloor, center: Vector3, size: Vector2, water: Color, label: String) -> StaticBody3D:
    var rim := f.block(center + Vector3(0, POOL_RIM * 0.5, 0), Vector3(size.x, POOL_RIM, size.y), TILE)
    rim.name = label
    (rim.get_child(0) as MeshInstance3D).material_override = _texture_material(_tile_image(Color("d6dedb"),
            Color("9aa6a2")), Vector2(0.25, 0.25))
    var surface := f.decor(center + Vector3(0, POOL_RIM + 0.012, 0), Vector3(size.x - 0.36, 0.02, size.y - 0.36), water)
    surface.name = label + "Water"
    surface.material_override = _water_material(water)
    var amount := clampi(int(size.x * size.y * 1.2), 10, 48)
    var steam := SteamZone.emitter(center + Vector3(0, POOL_RIM + 0.05, 0), size * 0.8, amount)
    steam.name = label + "Steam"
    f.add_child(steam)
    return rim


static func _washing_station(f: ContractFloor, wall: Vector3, side: float) -> void:
    var inward := -side
    f.decor(wall + Vector3(inward * 0.2, 0.17, 0), Vector3(0.32, 0.34, 0.32), Color("e6e2d6"))  # stool
    var bucket := f.decor(wall + Vector3(inward * 0.55, 0.12, 0.25), Vector3(0.24, 0.24, 0.24), Color("e8c23a"))
    bucket.name = "Bucket"
    f.decor(wall + Vector3(inward * 0.06, 0.75, 0), Vector3(0.12, 0.08, 0.3), Color("b8bcbc"))  # taps
    f.decor(wall + Vector3(inward * 0.08, 1.95, 0), Vector3(0.12, 0.12, 0.12), Color("9ea4a4"))  # shower head
    var mirror := f.decor(wall + Vector3(inward * 0.02, 1.25, 0), Vector3(0.02, 0.6, 0.45), Color(0.7, 0.78, 0.8))
    mirror.material_override = _glass_material(Color(0.6, 0.68, 0.72), 0.2)


static func _sauna(f: ContractFloor, at: Vector3) -> void:
    var cabin := f.block(at + Vector3(0, 1.2, 0), Vector3(3.4, 2.4, 3.0), Color("8a5a36"))
    cabin.name = "Sauna"
    (cabin.get_child(0) as MeshInstance3D).material_override = _texture_material(_plank_image(Color("a06a40"),
            Color("6e4426")), Vector2(0.6, 0.6))
    f.decor(at + Vector3(-1.71, 1.0, 0.3), Vector3(0.02, 2.0, 0.8), Color("5a3820"))  # door
    var window := f.decor(at + Vector3(-1.72, 1.55, 0.3), Vector3(0.02, 0.35, 0.3), Color("ffb060"), true)
    window.name = "SaunaWindow"
    f.add_sign("SAUNA", Vector3(at.x - 1.75, 2.6, at.z), -PI * 0.5, 30, Color("ffcf6a"))


## Mount Fuji mural over the baths (the classic sento wall painting), own primitives: sky, a lake band,
## the mountain with its snow cap and a few clouds.
static func mural(f: ContractFloor, at: Vector3, width: float) -> Node3D:
    var root := Node3D.new()
    root.name = "FujiMural%d" % f.get_child_count()
    root.position = at
    f.add_child(root)
    var bottom := 1.9
    var top := 4.0
    var sky := _flat_quad(Vector3(-width * 0.5, bottom, 0), Vector3(width * 0.5, top, 0), Color("8fc4de"), Color("d8ecf2"))
    root.add_child(sky)
    var lake := _flat_quad(Vector3(-width * 0.5, bottom, 0.005), Vector3(width * 0.5, bottom + 0.3, 0.005), Color("3d6f8e"),
            Color("4f86a4"))
    root.add_child(lake)
    var peak := Vector3(0, top - 0.2, 0.01)
    var base_y := bottom + 0.25
    root.add_child(_triangle(Vector3(-width * 0.36, base_y, 0.01), peak, Vector3(width * 0.36, base_y, 0.01), Color("4a6a8c")))
    var cap := 0.27
    root.add_child(_triangle(peak.lerp(Vector3(-width * 0.36, base_y, 0.01), cap) + Vector3(0, 0, 0.005),
            peak + Vector3(0, 0, 0.005), peak.lerp(Vector3(width * 0.36, base_y, 0.01), cap) + Vector3(0, 0, 0.005),
            Color("f4f6f6")))
    for cloud in [Vector3(-width * 0.33, top - 0.45, 0.02), Vector3(width * 0.27, top - 0.65, 0.02)]:
        root.add_child(_flat_quad(cloud - Vector3(0.9, 0.12, 0), cloud + Vector3(0.9, 0.12, 0), Color("ffffff"),
                Color("f0f4f6")))
    return root


# --- Civilians --------------------------------------------------------------------------------------

## The receptionist behind the counter: dark happi coat, hair in a bun, a slow bow now and then.
static func receptionist(f: ContractFloor, at: Vector3) -> Node3D:
    var figure := Node3D.new()
    figure.name = "Receptionist"
    figure.position = at
    f.add_child(figure)
    var coat := _plain(Color("2b3a5c"))
    var skin := _plain(SKIN)
    var hair := _plain(Color("141212"))
    _part(figure, Vector3(0, 0.45, 0), Vector3(0.36, 0.9, 0.24), _plain(Color("1c1f26")))
    var torso := Node3D.new()
    torso.name = "Torso"
    torso.position = Vector3(0, 0.9, 0)
    figure.add_child(torso)
    _part(torso, Vector3(0, 0.3, 0), Vector3(0.42, 0.6, 0.26), coat)
    _part(torso, Vector3(0, 0.3, 0.135), Vector3(0.1, 0.5, 0.01), _plain(Color("c9b48a")))  # collar band
    _part(torso, Vector3(0, 0.64, 0), Vector3(0.1, 0.1, 0.1), skin)
    _part(torso, Vector3(0, 0.8, 0), Vector3(0.2, 0.24, 0.2), skin)  # head
    _part(torso, Vector3(0, 0.88, -0.03), Vector3(0.22, 0.12, 0.2), hair)
    _part(torso, Vector3(0, 0.92, -0.13), Vector3(0.12, 0.12, 0.12), hair)  # bun
    for s in [-1.0, 1.0]:
        _part(torso, Vector3(s * 0.25, 0.25, 0.05), Vector3(0.1, 0.5, 0.12), coat)
        _part(torso, Vector3(s * 0.12, 0.0, 0.17), Vector3(0.08, 0.08, 0.1), skin)  # hands folded in front
    var tween := figure.create_tween().set_loops()
    tween.tween_interval(3.5)
    tween.tween_property(torso, "rotation:x", 0.35, 0.6).set_trans(Tween.TRANS_SINE)
    tween.tween_interval(0.5)
    tween.tween_property(torso, "rotation:x", 0.0, 0.7).set_trans(Tween.TRANS_SINE)
    return figure


## A bather soaking up to the shoulders, folded towel on the head, bobbing gently.
static func bather(f: ContractFloor, at: Vector3, yaw: float) -> Node3D:
    var figure := Node3D.new()
    figure.name = "Bather%d" % f.get_child_count()
    figure.position = at
    figure.rotation.y = yaw
    f.add_child(figure)
    var skin := _plain(SKIN)
    var body := Node3D.new()
    body.position = Vector3(0, POOL_RIM - 0.05, 0)
    figure.add_child(body)
    _part(body, Vector3(0, 0.05, 0), Vector3(0.5, 0.2, 0.28), skin)  # shoulders at the surface
    _part(body, Vector3(0, 0.2, 0), Vector3(0.11, 0.1, 0.11), skin)
    _part(body, Vector3(0, 0.35, 0), Vector3(0.21, 0.24, 0.21), skin)
    _part(body, Vector3(0, 0.49, 0), Vector3(0.22, 0.05, 0.18), _plain(Color("f2f0ea")))  # towel
    var tween := figure.create_tween().set_loops()
    tween.tween_property(body, "position:y", POOL_RIM - 0.02, 2.2).set_trans(Tween.TRANS_SINE)
    tween.tween_property(body, "position:y", POOL_RIM - 0.07, 2.2).set_trans(Tween.TRANS_SINE)
    return figure


static func _part(parent: Node3D, at: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh.mesh = box
    mesh.material_override = material
    mesh.position = at
    parent.add_child(mesh)
    return mesh


# --- Security ---------------------------------------------------------------------------------------

## Five guards and two cameras, two alarm panels (lobby and staff room). Nobody watches the entrance:
## the lobby guard walks the west lounge, out of the arrival view behind the shoe lockers.
static func _security(f: ContractFloor) -> void:
    f.spawn_enemy(InfiltrationSector.SQUISHY, [Vector3(-12, 0, 9.4), Vector3(-12, 0, 14.6)])
    f.spawn_enemy(InfiltrationSector.TANK, [Vector3(-14, 0, 6.8), Vector3(-14, 0, -1.8), Vector3(-7, 0, -1.8),
            Vector3(-7, 0, 6.8)])
    f.spawn_enemy(InfiltrationSector.RANGED, [Vector3(-17.2, 0, -6.0), Vector3(-17.2, 0, -5.0)])
    # D-107 · between the women's pool and the back wall (the D-106 spot by the sauna had no navigation path)
    f.spawn_enemy(InfiltrationSector.NINJA, [Vector3(4.0, 0, -14.4), Vector3(12.5, 0, -14.4)])
    f.spawn_enemy(InfiltrationSector.NINJA, [Vector3(-11, 0, -4.5), Vector3(-3, 0, -12.0), Vector3(3, 0, -12.0),
            Vector3(11, 0, -4.5)])
    var lobby_panel := f.add_panel(Vector3(-6.0, 1.2, LOBBY_Z + 0.4), Vector3.BACK)
    var staff_panel := f.add_panel(Vector3(0, 1.2, BATH_Z + 0.4), Vector3.BACK)
    f.add_camera(Vector3(19.4, 3.4, 15.4), Vector3(-1, 0, -0.6), lobby_panel)
    f.add_camera(Vector3(19.4, 3.4, 7.4), Vector3(-1, 0, -1), staff_panel)


# --- Materials and procedural textures --------------------------------------------------------------

static func _overlay(f: ContractFloor, at: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
    var mesh := f.decor(at, size, Color.WHITE)
    mesh.material_override = material
    mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return mesh


## Triplanar material in object space: `cell` metres per texture repeat.
static func _texture_material(image: Image, cell: Vector2) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_texture = ImageTexture.create_from_image(image)
    material.uv1_triplanar = true
    material.uv1_scale = Vector3(1.0 / cell.x, 1.0 / cell.y, 1.0 / cell.x)
    material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
    material.roughness = 0.7
    return material


static func _tile_image(tile: Color, grout: Color) -> Image:
    var image := Image.create(32, 32, true, Image.FORMAT_RGB8)
    image.fill(tile)
    for i in 32:
        for line in [0, 1]:
            image.set_pixel(i, line, grout)
            image.set_pixel(line, i, grout)
    for i in 40:  # faint wear
        var p := Vector2i((i * 37) % 30 + 2, (i * 53) % 30 + 2)
        image.set_pixel(p.x, p.y, tile.darkened(0.06))
    image.generate_mipmaps()
    return image


static func _plank_image(wood: Color, seam: Color) -> Image:
    var image := Image.create(32, 32, true, Image.FORMAT_RGB8)
    for y in 32:
        for x in 32:
            var grain := 0.04 * sin(x * 0.9 + (y / 8) * 2.1) + (0.05 if (y / 8) % 2 == 0 else 0.0)
            image.set_pixel(x, y, wood.darkened(grain) if y % 8 != 0 else seam)
    image.generate_mipmaps()
    return image


## One locker door per repeat: frame, vent slots, a handle and a number plate.
static func _locker_image(metal: Color, line: Color) -> Image:
    var image := Image.create(32, 64, true, Image.FORMAT_RGB8)
    image.fill(metal)
    for i in 64:
        image.set_pixel(0, i, line)
        image.set_pixel(31, i, line)
    for i in 32:
        image.set_pixel(i, 0, line)
        image.set_pixel(i, 63, line)
    for slot in 4:
        for x in range(10, 22):
            image.set_pixel(x, 8 + slot * 3, line)
    for y in range(30, 38):
        image.set_pixel(25, y, Color("c8c8c0"))
        image.set_pixel(26, y, Color("c8c8c0"))
    for y in range(4, 7):
        for x in range(12, 20):
            image.set_pixel(x, y, Color("e8e0c8"))
    image.generate_mipmaps()
    return image


static func _cubby_image(wood: Color, dark: Color) -> Image:
    var image := Image.create(32, 32, true, Image.FORMAT_RGB8)
    image.fill(wood)
    for i in 32:
        for edge in [0, 1, 30, 31]:
            image.set_pixel(i, edge, dark)
            image.set_pixel(edge, i, dark)
    for y in range(20, 24):
        for x in range(13, 19):
            image.set_pixel(x, y, Color("c8b080"))  # little wooden tag lock
    image.generate_mipmaps()
    return image


static func _water_material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    material.roughness = 0.08
    material.metallic = 0.2
    material.emission_enabled = true
    material.emission = Color(color.r, color.g, color.b) * 0.25
    return material


static func _glass_material(color: Color = Color(0.4, 0.5, 0.55), alpha: float = 0.35) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(color.r, color.g, color.b, alpha)
    material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    material.roughness = 0.1
    material.metallic = 0.4
    return material


static func _plain(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.85
    return material


## Vertical quad facing +Z from `lo` (bottom left) to `hi` (top right), vertical colour gradient.
static func _flat_quad(lo: Vector3, hi: Vector3, bottom: Color, top: Color) -> MeshInstance3D:
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var corners := [Vector3(lo.x, lo.y, lo.z), Vector3(hi.x, lo.y, lo.z), Vector3(hi.x, hi.y, lo.z), Vector3(lo.x, hi.y, lo.z)]
    var colors := [bottom, bottom, top, top]
    for index in [0, 2, 1, 0, 3, 2]:
        st.set_color(colors[index])
        st.set_normal(Vector3.BACK)
        st.add_vertex(corners[index])
    return _painted(st)


static func _triangle(a: Vector3, b: Vector3, c: Vector3, color: Color) -> MeshInstance3D:
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for point in [a, b, c]:
        st.set_color(color)
        st.set_normal(Vector3.BACK)
        st.add_vertex(point)
    return _painted(st)


static func _painted(st: SurfaceTool) -> MeshInstance3D:
    var mesh := MeshInstance3D.new()
    mesh.mesh = st.commit()
    var material := StandardMaterial3D.new()
    material.vertex_color_use_as_albedo = true
    material.cull_mode = BaseMaterial3D.CULL_DISABLED
    material.roughness = 0.9
    mesh.material_override = material
    mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return mesh
