class_name TownMap
extends CanvasLayer
## The town as Arjun drew it, on a page of his notebook. A red pencil circle shows where the story goes on, an arrow where he is
## and which way he looks. The streets and houses are read from the town itself, so the map cannot be wrong. [Tab] shows and hides it.
## It opens by itself when he is sent home for the first time, and after Continue.

const Step := QuestManager.Step
const SIZE := Vector2(476, 668)
## Where the top left corner of the town lies on the page, and how many points a metre is.
const CORNER := Vector3(-40, 0, -112)
const EDGE := Vector2(32, 52)
const METRE := 3.0
const INK := Color(0.12, 0.18, 0.50)
const PENCIL := Color(0.78, 0.10, 0.08)
const PAGE := Color(0.97, 0.95, 0.86)
const EARTH := Color(0.90, 0.82, 0.66)
## In these steps he has to look for something himself. Only the street is circled.
const SEARCH := {Step.TEA: "TempleStreet", Step.COMB: "BazaarStreet", Step.SONG: "BazaarStreet"}

@export var player: Player
@export var evening: Evening
@export var dare: Dare
@export var star: Star
@export var trail: Trail

var _paper := Control.new()  # the town: drawn once each time the map is opened
var _marks := Control.new()  # the circle and the arrow: they move
var _font := Paper.handwriting()
var _open := false
var _time := 0.0


func _ready() -> void:
	layer = 3
	add_child(_paper)
	_paper.size = SIZE
	_paper.pivot_offset = SIZE / 2
	_paper.rotation = deg_to_rad(-1.2)
	_paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_paper.draw.connect(_draw_town)
	_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marks.draw.connect(_draw_marks)
	_paper.add_child(_marks)
	_paper.hide()
	dare.sent_home.connect(func() -> void:
		open()
		EventBus.thought.emit("My map of the town! The red circle is home, the green arrow is me."))


func is_open() -> bool:
	return _open


func open() -> void:
	_open = true
	evening.list.close()
	_time = 0.0
	var room := _paper.get_viewport_rect().size
	_paper.position = Vector2(room.x - SIZE.x - 26, (room.y - SIZE.y) / 2)
	_paper.modulate.a = 0.0
	_paper.show()
	_paper.queue_redraw()
	create_tween().tween_property(_paper, "modulate:a", 1.0, 0.2)
	EventBus.play("paper")


func close() -> void:
	_open = false
	var move := create_tween()
	move.tween_property(_paper, "modulate:a", 0.0, 0.2)
	move.tween_callback(func() -> void: _paper.visible = _open)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("show_map"):
		if _open:
			close()
		elif not player.locked:
			open()


func _process(delta: float) -> void:
	if not _open:
		return
	if player.locked or evening.list.is_open():  # a talk begins, or he takes the other page
		close()
		return
	_time += delta
	_marks.queue_redraw()


## Where the story goes on. Vector3.INF when there is nowhere to go, or when he has to search: then see SEARCH.
func goal_place() -> Vector3:
	var shops := trail.bazaar.shops
	match QuestManager.step:
		Step.STAR, Step.THINK, Step.DONE, Step.TEA, Step.COMB, Step.SONG:
			return Vector3.INF
		Step.ARRIVE, Step.KARTHI, Step.NEWS:
			return evening.karthi.global_position
		Step.SHOP, Step.PAY:
			return evening.shop.global_position
		Step.PLATE, Step.HIDE, Step.TRAP:
			return dare.house.outside()
		Step.PROFESSOR, Step.WARN, Step.NINE:
			return dare.professor.global_position
		Step.MILKMAN, Step.COW:
			return star.milkman.global_position
		Step.CRATER:
			return star.look_place.global_position
		Step.JEWELLER, Step.SAFE, Step.TORCH:
			return (shops["ANNAI JEWELLERS"] as Node3D).global_position
		Step.BANK:
			return (shops["PONNI BANK"] as Node3D).global_position
		Step.BARBER, Step.RELEASED:
			return (shops["MURUGAN SALOON"] as Node3D).global_position
		Step.PHOTO, Step.WINDOW, Step.BAIT:
			return (shops["KALAI STUDIO"] as Node3D).global_position
		Step.TAPE, Step.RADIO:
			return (shops["SELVAM RADIOS"] as Node3D).global_position
		Step.POLICE, Step.CELL, Step.RUN:
			return trail.main_road.police.global_position
		Step.KUPPAN:
			return (trail.neighbours.get_node("KuppanThatha") as Node3D).global_position
		Step.KEY:
			return trail.key_place.global_position
		Step.CLOTH:
			return trail.cloth_place.global_position
	return evening.at_home(0, 0, 2.0)


func on_page(place: Vector3) -> Vector2:
	return EDGE + Vector2(place.x - CORNER.x, place.z - CORNER.z) * METRE


## Where he is. The hall of the dark house lies deep under the town, so there the arrow stays at its door.
func here() -> Vector3:
	return dare.house.outside() if dare.house.inside else player.global_position


# --- drawing

func _draw_town() -> void:
	_paper.draw_rect(Rect2(Vector2(7, 9), SIZE), Color(0, 0, 0, 0.25))
	_paper.draw_rect(Rect2(Vector2.ZERO, SIZE), PAGE)
	for i in 23:  # squared paper, as for sums
		_paper.draw_line(Vector2(0, 28 + i * 28), Vector2(SIZE.x, 28 + i * 28), Color(0.45, 0.62, 0.82, 0.20))
	for i in 16:
		_paper.draw_line(Vector2(28 + i * 28, 0), Vector2(28 + i * 28, SIZE.y), Color(0.45, 0.62, 0.82, 0.20))
	_write("My town", Vector2(20, 34), 25)
	var ways := _ways()
	for way: Array in ways:  # first all edges, then all roads, so that the crossings stay open
		_paper.draw_polyline(way[0], INK, way[1] * METRE + 3.0, true)
	for way: Array in ways:
		_paper.draw_polyline(way[0], EARTH, way[1] * METRE, true)
	var town := get_parent()
	for house: House in town.find_children("*", "House", true, false):
		_box(house.global_transform, house.width, house.depth)
	for shop: Shop in town.find_children("*", "Shop", true, false):
		_box(shop.global_transform, shop.width, Shop.DEPTH)
	_landmarks()
	_names()


## Every road as points on the page, and how wide it is in metres.
func _ways() -> Array[Array]:
	var town := get_parent()
	var made: Array[Array] = []
	for row: Array in [["HomeLane/Route", 6.0], ["FestivalStreet/Route", 6.0], ["TempleStreet/Route", 7.0], ["BazaarStreet/Route", 7.0], ["MainRoad/Route", 8.5], ["MainRoad/Alley", 3.0]]:
		var curve := (town.get_node(row[0] as String) as Path3D).curve
		var points := PackedVector2Array()
		var long := curve.get_baked_length()
		for i in ceili(long / 2.0) + 1:
			points.append(on_page(curve.sample_baked(minf(i * 2.0, long))))
		if row[0] == "HomeLane/Route":  # through the gate, and to the first bend of the next street
			points.insert(0, on_page(Vector3(0, 0, 4)))
			points.append_array([on_page(TempleStreet.GATE), on_page(TempleStreet.GATE + Vector3(-0.6, 0, -7))])
		elif row[0] == "BazaarStreet/Route":
			points.insert(0, on_page(Vector3(41.5, 0, -77.7)))
			points.append(on_page(Vector3(49.6, 0, 1)))
		elif row[0] == "MainRoad/Alley":
			points.insert(0, on_page(Vector3(0, 0, 3)))
			points.append(on_page(Vector3(38, 0, 8)))
		made.append([points, row[1]])
	return made


## A house from above: its front is +Z.
func _box(at: Transform3D, wide: float, deep: float) -> void:
	var points := PackedVector2Array()
	for corner: Vector2 in [Vector2(-0.5, 0), Vector2(0.5, 0), Vector2(0.5, -1), Vector2(-0.5, -1), Vector2(-0.5, 0)]:
		points.append(on_page(at * Vector3(corner.x * wide, 0, corner.y * deep)))
	_paper.draw_colored_polygon(points.slice(0, 4), Color(0.62, 0.70, 0.86, 0.35))
	_paper.draw_polyline(points, Color(INK, 0.55), 1.0, true)


func _landmarks() -> void:
	# the temple tower, floor above floor
	var foot := on_page(TempleStreet.TOWER) + Vector2(0, 4)
	for i in 5:
		var half := 17.0 - i * 2.8
		_paper.draw_rect(Rect2(foot + Vector2(-half, -7.0 - i * 6.5), Vector2(half * 2, 6.5)), Color(0.93, 0.68, 0.25, 0.55))
		_paper.draw_rect(Rect2(foot + Vector2(-half, -7.0 - i * 6.5), Vector2(half * 2, 6.5)), INK, false, 1.2)
	# the tank with its water
	var tank := Rect2(on_page(Vector3(Ground.HOLE.position.x, 0, Ground.HOLE.position.y)), Ground.HOLE.size * METRE)
	_paper.draw_rect(tank, Color(0.45, 0.68, 0.85, 0.55))
	_paper.draw_rect(tank, INK, false, 1.4)
	# the dark house, scribbled black
	var dark := on_page(dare.house.global_position + Vector3(-1.0, 0, 0))
	for i in 9:
		_paper.draw_line(dark + Vector2(-11, -13 + i * 3), dark + Vector2(11, -15 + i * 3.4), Color(0.10, 0.10, 0.16, 0.85), 2.0, true)
	# mosque: a dome with its pool. church: a cross
	var dome := on_page(FestivalStreet.MOSQUE)
	_paper.draw_circle(dome, 11, Color(0.45, 0.72, 0.52, 0.6))
	_paper.draw_arc(dome, 11, 0, TAU, 24, INK, 1.4, true)
	var cross := on_page(FestivalStreet.CHURCH)
	_paper.draw_line(cross + Vector2(0, -11), cross + Vector2(0, 9), INK, 3.0, true)
	_paper.draw_line(cross + Vector2(-7, -4), cross + Vector2(7, -4), INK, 3.0, true)
	if star.crater.visible:
		var hole := on_page(star.crater.global_position)
		for i in 8:
			var way := Vector2.from_angle(i * TAU / 8)
			_paper.draw_line(hole + way * 4, hole + way * (11 if i % 2 else 8), PENCIL.lerp(Paper.GOLD, 0.6), 2.0, true)


func _names() -> void:
	_along("Home Lane", Vector3(3.4, 0, -26), 0.0)
	_along("Temple Street", Vector3(16, 0, -80.9), 1.0)
	_along("Bazaar Street", Vector3(47.9, 0, -27), 0.0)
	_along("Main Road", Vector3(35.0, 0, 29), 0.0)
	_along("Festival Street", Vector3(3.6, 0, 33), 0.0)
	var shops := trail.bazaar.shops
	for row: Array in [
			["Home", evening.at_home(0, 0, 0), -1], ["Annachi", evening.shop.global_position, 1],
			["Jeweller", (shops["ANNAI JEWELLERS"] as Node3D).global_position, -1],
			["Radios", (shops["SELVAM RADIOS"] as Node3D).global_position, -1], ["Barber", (shops["MURUGAN SALOON"] as Node3D).global_position, 1],
			["Photo studio", (shops["KALAI STUDIO"] as Node3D).global_position, 1], ["Bank", (shops["PONNI BANK"] as Node3D).global_position, 1],
			["Bakery", trail.main_road.bakery.global_position + Vector3(0, 0, -4), -1]]:
		_beside(row[0], on_page(row[1]), row[2])
	_write("Temple", on_page(TempleStreet.TOWER) + Vector2(24, -14), 15)
	_write("Tank", on_page(Vector3(-26, 0, -96.5)), 15)
	_write("Dark", on_page(Vector3(-46, 0, -70)), 15)
	_write("house", on_page(Vector3(-46, 0, -65)), 15)
	_write("Professor", on_page(Vector3(-28, 0, -64)), 15)
	_write("Police", on_page(trail.main_road.police.global_position) + Vector2(-16, -24), 15)
	_write("Mosque", on_page(FestivalStreet.MOSQUE) + Vector2(-70, 5), 15)
	_write("Church", on_page(FestivalStreet.CHURCH) + Vector2(16, 5), 15)
	_write("Bus stop", on_page(trail.main_road.shelter) + Vector2(-14, 24), 15)
	if star.crater.visible:
		_write("The star", on_page(star.crater.global_position) + Vector2(14, 14), 15)


## Next to a building, on the side away from its street.
func _beside(text: String, at: Vector2, side: int) -> void:
	var wide := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
	_write(text, at + Vector2(24 if side > 0 else -24 - wide, 5), 15)


func _write(text: String, at: Vector2, size: int) -> void:
	_paper.draw_string_outline(_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 5, PAGE)
	_paper.draw_string(_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, INK)


## The name of a street, on the street. "flat" is 1 when the street runs from left to right.
func _along(text: String, middle: Vector3, flat: float) -> void:
	var wide := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	_paper.draw_set_transform(on_page(middle), 0.0 if flat else -PI / 2)
	_paper.draw_string(_font, Vector2(-wide / 2, 5), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, INK)
	_paper.draw_set_transform(Vector2.ZERO)


func _draw_marks() -> void:
	var done := clampf(_time / 0.6, 0.0, 1.0)  # the pencil draws the circle while he looks
	var place := goal_place()
	if place.is_finite():
		_circle(on_page(place), Vector2(19, 17), done)
	elif SEARCH.has(QuestManager.step):
		var curve := (get_parent().get_node((SEARCH[QuestManager.step] as String) + "/Route") as Path3D).curve
		var area := Rect2(on_page(curve.sample_baked(0)), Vector2.ZERO)
		for i in 21:
			area = area.expand(on_page(curve.sample_baked(curve.get_baked_length() * i / 20.0)))
		_circle(area.get_center(), area.size * 0.52 + Vector2(24, 24), done)
	var look := -player.get_viewport().get_camera_3d().global_basis.z
	var way := Vector2(look.x, look.z).normalized()
	var at := on_page(here())
	var side := way.orthogonal()
	var arrow := PackedVector2Array([at + way * 12, at - way * 8 + side * 7.5, at - way * 4, at - way * 8 - side * 7.5])
	_marks.draw_colored_polygon(arrow, Color(0.05, 0.42, 0.20))
	arrow.append(arrow[0])
	_marks.draw_polyline(arrow, PAGE, 1.6, true)


## Twice around with a red pencil, not quite on the same line.
func _circle(middle: Vector2, half: Vector2, done: float) -> void:
	var line := PackedVector2Array()
	var count := int(72 * done)
	for i in count + 1:
		var turn := -2.2 + i * TAU / 38.0
		line.append(middle + Vector2.from_angle(turn) * half * (1.0 + 0.05 * sin(turn * 1.5)))
	if line.size() > 1:
		_marks.draw_polyline(line, PENCIL, 2.4, true)
