class_name Evening
extends Node3D
## The story of the evening: Amma's list, the shop, the top game, Appa's parotta, and the stars from the terrace.
## It places the people of the story and moves QuestManager from one step to the next.

const Step := QuestManager.Step
const DUSK := 18.75
const APPA_COMES := 20.0
const STARS := 21.4

@export var player: Player
@export var home_lane: Node3D
@export var street: FestivalStreet
@export var dialogue: Dialogue
@export var list: GroceryList
@export var curtain: Curtain
@export var top_game: TopGame
@export var dare: Dare
@export var star: Star
@export var trail: Trail
@export var trap: Trap

var amma := Townsperson.new()
var annachi := Townsperson.new()
var karthi := Townsperson.new()
var appa := Townsperson.new()
var bike := Motorbike.new()
var terrace := Terrace.new()
var shop := MaligaiKadai.new()
var shelves: Dictionary = {}  # item -> Interactable
var seat: Interactable
var door: Interactable

var _house: TownHouse
var _rider := PersonModel.new()
var _top: Node3D
var _spin := 0.0
var _spin_time := 0.0
var _parcel: Node3D
var _sky := Camera3D.new()
var _treats: Array[String] = []
## While the start menu is open nothing is written down.
var asleep := false
var _loading := false
var _started := false
var _karthis_place: Transform3D


func _ready() -> void:
	_house = home_lane.get_node("Houses/House17")
	_place_shop()
	_place_people()
	terrace.name = "Terrace"
	terrace.transform = _house.global_transform * Transform3D(Basis(), Vector3(0, _house.height(), 0))
	add_child(terrace)
	terrace.mat_place.used.connect(func(_who: Player) -> void: _lie_down())
	terrace.stairs.used.connect(func(_who: Player) -> void: _go_down())
	seat = Interactable.make(self, "Sit on the thinnai and wait for Appa", at_home(-1.55, 0.6, 1.1), 1.0)
	seat.used.connect(func(_who: Player) -> void: _wait_on_thinnai())
	door = Interactable.make(self, "Go up to the terrace", at_home(0, 1.0, 0.45), 1.2)
	door.used.connect(func(_who: Player) -> void: _go_up())
	_sky.fov = 62.0
	_sky.far = 400.0
	add_child(_sky)
	TimeManager.changed.connect(_on_time)
	begin.call_deferred()
	QuestManager.changed.connect(func(_step: Step) -> void: keep())
	QuestManager.item_taken.connect(func(_item: String) -> void: keep())


## Writes down how far the evening is. The last scene is not kept: after it a new evening begins.
func keep() -> void:
	if asleep or _loading or QuestManager.step == Step.AMMA and not _started:
		return
	_started = true
	SavedGame.write({"step": QuestManager.step, "bag": QuestManager.bag, "hour": TimeManager.hour, "day": TimeManager.day, "festival": Festivals.current,
		"money": Pocket.money, "food": Pocket.food, "notes": Pocket.notes, "seen": Pocket.seen,
		"place": player.global_position if not player.locked and player.global_position.y > -5.0 else dare.house.outside() if QuestManager.step in [Step.PLATE, Step.PROFESSOR, Step.HIDE, Step.TRAP] else at_home(0.55, 0.05, 3.1)})


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():
		keep()


## Goes on where the player left: every step is set up as if he had just reached it.
func resume(saved: Dictionary) -> void:
	_loading = true
	begin()
	curtain.clear()
	TimeManager.day = saved["day"]
	Festivals.choose(saved["festival"])
	Pocket.money = saved["money"]
	Pocket.food = (saved["food"] as Dictionary).duplicate()
	Pocket.chosen = "" if Pocket.food.is_empty() else Pocket.food.keys()[0]
	Pocket.notes.assign(saved["notes"])
	Pocket.seen.assign(saved["seen"])
	TimeManager.endless = saved["step"] == Step.DONE
	QuestManager.bag.assign(saved["bag"])
	var step: Step = saved["step"]
	QuestManager.go_to(step)
	TimeManager.set_hour(saved["hour"])
	for item: String in shelves:
		shelves[item].enabled = step == Step.SHOP and not item in QuestManager.bag
		((shelves[item] as Interactable).get_parent() as Node3D).visible = step <= Step.SHOP and not item in QuestManager.bag
	player.carry_bag(step in [Step.SHOP, Step.PAY, Step.HOME])
	seat.enabled = step == Step.WAIT
	if step >= Step.APPA and step < Step.BATH:
		bike.process_mode = Node.PROCESS_MODE_INHERIT
		bike.show()
		bike.global_transform = Transform3D(_house.global_basis * Basis(Vector3.UP, PI / 2), at_home(1.0, 0, 3.2))
		_on_appa_home()
		QuestManager.go_to(step)
	if step in [Step.TERRACE, Step.SKY]:
		_take_parcel()
		door.enabled = true
	if step == Step.SKY:
		door.enabled = false
		_set_table()
		terrace.mat_place.enabled = true
		move_player(terrace.global_transform * terrace.arrival, terrace.global_basis * Vector3(0.90, 0, -0.42))
	elif step != Step.ARRIVE:
		move_player(saved["place"] as Vector3 + Vector3.UP * 0.05, player.global_basis.z)
	dare.resume(step)
	star.resume(step)
	trail.resume(step)
	trap.resume(step)
	Pocket.changed.emit()
	_loading = false
	keep()


## The start of the evening: he stands in front of his house, and Amma waits at the door. The game itself begins with Dare.arrive.
func begin(step := Step.AMMA) -> void:
	_put_back()
	Pocket.reset()
	TimeManager.endless = false
	dare.resume(Step.AMMA)
	star.before()
	trap.reset()
	QuestManager.start(step)
	player.global_position = at_home(0.55, 0.05, 3.1)
	player.model.rotation.y = 0.0
	var way := amma.global_position - player.global_position
	player.rotation.y = 0.0
	player.model.rotation.y = atan2(way.x, way.z)
	var rig: CameraRig = player.get_node("CameraRig")
	rig.yaw = atan2(-way.x, -way.z) + 0.35
	rig.global_position = player.global_position + Vector3.UP * CameraRig.HEIGHT
	curtain.words("Thanjavur", "Sunday, 3 November 2002", 3.0)


## Everybody and everything where they were at half past five. Also used when the evening starts again.
func _put_back() -> void:
	for item: String in shelves:
		var spot: Node3D = (shelves[item] as Interactable).get_parent()
		spot.position = shop.shelves[item]
		spot.scale = Vector3.ONE
		spot.show()
		shelves[item].enabled = false
	amma.model.pose = PersonModel.Pose.STAND
	amma.global_transform = Transform3D(_house.global_basis, at_home(0.1, 0.09, 0.62))
	amma.talk_place.position = Vector3(0, 0.8, 0.2)
	appa.model.pose = PersonModel.Pose.STAND
	appa.model.carries = false
	appa.model.act = PersonModel.Act.NONE
	appa.talk_place.position = Vector3(0, 0.8, 0.2)
	_show_person(appa, false)
	_rider.show()
	bike.hide()
	bike.process_mode = Node.PROCESS_MODE_DISABLED
	bike.global_position = Vector3(0, -30, 0)
	if is_instance_valid(_parcel):
		_parcel.queue_free()
	terrace.plates.hide()
	for place: Interactable in [terrace.mat_place, seat, door]:
		place.enabled = false
	player.model.carries = false
	player.carry_bag(false)


## A place at the house: metres to the right of the door, up, and into the street.
func at_home(x: float, y: float, z: float) -> Vector3:
	return _house.global_transform * Vector3(x, y, z)


func _place_shop() -> void:
	shop.name = "MaligaiKadai"
	shop.width = 6.2
	shop.depth = 7.0
	shop.floors = 2
	shop.tint = Color(0.93, 0.80, 0.52)
	shop.shutters = Color(0.16, 0.36, 0.40)
	shop.parapet = TownHouse.Parapet.BALUSTERS
	shop.transform = street.shop_place()
	add_child(shop)
	for item: String in shop.shelves:
		var spot := Node3D.new()
		spot.position = shop.shelves[item]
		shop.add_child(spot)
		var thing := Goods.by_name(item)
		spot.add_child(thing)
		var take := Interactable.make(spot, "Take: " + item.to_lower(), Vector3(0, 0, 0.3), 0.95)
		take.enabled = false
		take.used.connect(func(_who: Player) -> void: _take(item, spot, take))
		shelves[item] = take


func _place_people() -> void:
	_put(amma, "amma", "Amma", Transform3D(_house.global_basis, at_home(0.1, 0.09, 0.62)), _talk_amma)
	_put(annachi, "annachi", "Annachi", shop.global_transform * Transform3D(Basis(), shop.keeper), _talk_annachi)
	annachi.talk_place.position = Vector3(0, 0.8, 1.0)
	_top = Goods.top()
	var lane := (home_lane.get_node("Route") as Path3D).curve
	var spot := lane.sample_baked(15.2)
	_put(karthi, "friend", "Karthi", Transform3D(Basis(Vector3.UP, -0.4), spot + Vector3(-1.4, 0, 0)), _talk_karthi)
	_karthis_place = karthi.transform
	_top.position = karthi.position + Vector3(0.10, 0.0, 0.95)
	_top.rotation.z = 1.25
	add_child(_top)
	top_game.thrown.connect(_on_thrown)
	top_game.finished.connect(_on_top_finished)
	_put(appa, "appa", "Appa", Transform3D(_house.global_basis * Basis(Vector3.UP, PI), at_home(-0.6, 0.0, 3.0)), _talk_appa)
	bike.name = "Motorbike"
	bike.add_to_group("in_the_way")
	add_child(bike)
	_rider.person = "appa"
	_rider.pose = PersonModel.Pose.RIDE
	_rider.seat_height = Motorbike.SEAT + 0.03
	_rider.position = Vector3(0, 0, -0.24)
	bike.add_child(_rider)
	bike.arrived.connect(_on_appa_home)


func _put(who: Townsperson, body: String, called: String, at: Transform3D, talk: Callable) -> void:
	who.name = called
	who.person = body
	who.who = called
	who.transform = at
	who.on_talk = talk
	add_child(who)


func _show_person(who: Townsperson, yes: bool) -> void:
	who.visible = yes
	who.process_mode = Node.PROCESS_MODE_INHERIT if yes else Node.PROCESS_MODE_DISABLED
	who.talk_place.enabled = yes


func _talk_amma(_who: Player) -> void:
	match QuestManager.step:
		Step.AMMA:
			await dialogue.talk(player, amma.model, "Amma", "amma/start")
			await dialogue.talk(player, amma.model, "Amma", "amma/list")
			QuestManager.go_to(Step.SHOP)
			for item: Interactable in shelves.values():
				item.enabled = true
			player.carry_bag(true)
			list.open()
			await get_tree().create_timer(6.0).timeout
			if list.is_open():
				list.close()
		Step.SHOP, Step.PAY:
			await dialogue.talk(player, amma.model, "Amma", "amma/where")
		Step.HOME:
			await dialogue.talk(player, amma.model, "Amma", "amma/bag")
			player.carry_bag(false)
			QuestManager.go_to(Step.KARTHI)
			if TimeManager.hour < DUSK:
				glide(DUSK, 7.0)
				EventBus.thought.emit("The sun goes down behind the temple. The street lights flicker on.")
		Step.WAIT:
			await dialogue.talk(player, amma.model, "Amma", "amma/wait")
		_:
			await dialogue.talk(player, amma.model, "Amma", Lines.mood("amma") if Lines.mood("amma") else "amma/bag_later" if QuestManager.step in [Step.KARTHI, Step.PLATE, Step.PROFESSOR] else "amma/morning" if QuestManager.step >= Step.BATH else "amma/up" if QuestManager.step == Step.TERRACE else "amma/sky" if QuestManager.step >= Step.SKY else "amma/appa")


func _talk_annachi(_who: Player) -> void:
	match QuestManager.step:
		Step.PAY:
			await dialogue.talk(player, annachi.model, "Annachi", "annachi/pay")
			EventBus.play("coins", annachi.global_position)
			QuestManager.go_to(Step.HOME)
		Step.SHOP:
			var left := QuestManager.ITEMS.filter(func(item: String) -> bool: return not item in QuestManager.bag)
			await dialogue.talk(player, annachi.model, "Annachi", {"Milk packet": "annachi/milk", "Coriander": "annachi/coriander", "Mysore pak": "annachi/mysorepak"}[left[0]])
		Step.AMMA:
			await dialogue.talk(player, annachi.model, "Annachi", "annachi/nolist")
		_:
			await dialogue.talk(player, annachi.model, "Annachi", Lines.mood("annachi") if Lines.mood("annachi") else "annachi/late" if TimeManager.hour > 19.0 else "annachi/everyday")


func _take(item: String, spot: Node3D, take: Interactable) -> void:
	take.enabled = false
	player.locked = true
	player.face(spot.global_position)
	await _reach(true)
	var fly := create_tween()
	fly.tween_property(spot, "global_position", player.model.hand("Left") + Vector3.DOWN * 0.15, 0.4).set_trans(Tween.TRANS_SINE)
	fly.parallel().tween_property(spot, "scale", Vector3.ONE * 0.4, 0.4)
	await fly.finished
	spot.hide()
	await _reach(false)
	player.locked = false
	QuestManager.take(item)


func _reach(out: bool) -> void:
	await create_tween().tween_property(player.model, "reach", 1.0 if out else 0.0, 0.28).finished


func _player_camera() -> Camera3D:
	return player.get_node("CameraRig/SpringArm3D/Camera3D")


## Moves the clock smoothly to a later hour.
func glide(hour: float, seconds: float) -> void:
	TimeManager.running = false
	var move := create_tween()
	move.tween_method(TimeManager.set_hour, TimeManager.hour, hour, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await move.finished
	TimeManager.running = true


# --- the top game

func _talk_karthi(_who: Player) -> void:
	if await trail.talk("karthi", karthi.model, "Karthi"):
		return
	if await dare.talk_karthi():
		return
	await dialogue.talk(player, karthi.model, "Karthi", "karthi/proud" if QuestManager.step == Step.DONE else "karthi/start")
	player.locked = true
	player.face(_top.global_position)
	var side := (_top.global_position - karthi.global_position).cross(Vector3.UP).normalized()
	_sky.look_at_from_position(_top.global_position + side * 1.5 + Vector3.UP * 0.95 + (player.global_position - _top.global_position) * 0.35, _top.global_position + Vector3.UP * 0.18)
	_sky.make_current()
	top_game.start()


func _on_thrown(quality: float) -> void:
	_spin = quality
	_spin_time = 0.0
	EventBus.play("top_spin" if quality > 0.2 else "wood", _top.global_position)


func _on_top_finished(best: float) -> void:
	_player_camera().make_current()
	player.locked = false
	EventBus.used.emit("top game", _top.global_position)
	var words := "karthi/great" if best > 0.95 else "karthi/good" if best > 0.6 else "karthi/bad"
	await dialogue.talk(player, karthi.model, "Karthi", words)


func _process(delta: float) -> void:
	_spin_time += delta
	var lasts := 0.7 + _spin * 4.2
	var left := clampf(1.0 - _spin_time / lasts, 0.0, 1.0) if _spin > 0.0 else 0.0
	if left > 0.0:
		var lean := 0.04 + pow(1.0 - left, 5.0) * 1.2 + (1.0 - _spin) * 0.25
		var round := _spin_time * 7.0
		_top.basis = Basis(Vector3(cos(round), 0, sin(round)), lean) * Basis(Vector3.UP, _spin_time * 60.0 * left)
	elif _spin > 0.0:
		_spin = 0.0
		_top.basis = Basis(Vector3.BACK, 1.25)


# --- Appa

func _on_time(hour: float) -> void:
	if hour >= APPA_COMES and QuestManager.step == Step.WAIT and not bike.riding:
		_appa_comes()


func _appa_comes() -> void:
	var lane := (home_lane.get_node("Route") as Path3D).curve
	var road := (street.get_node("Route") as Path3D).curve
	var places := PackedVector3Array()
	for along: float in [26.0, 20.0, 14.0, 8.0, 3.0]:
		places.append(road.sample_baked(along) + Vector3(0.5, 0, 0))
	var here := lane.get_closest_offset(at_home(0, 0, 3.0))
	var along := 3.0
	while along < here - 7.0:
		places.append(lane.sample_baked(along) + Vector3(0.35, 0, 0))
		along += 5.0
	places.append(at_home(-2.6, 0, 3.5))
	places.append(at_home(1.0, 0, 3.2))
	bike.process_mode = Node.PROCESS_MODE_INHERIT
	bike.show()
	bike.ride(places, _rider)
	EventBus.play("horn", places[0])
	EventBus.thought.emit("A headlight at the corner... that is Appa's motorbike!")


func _on_appa_home() -> void:
	bike.lit(false)
	_rider.hide()
	appa.global_transform = Transform3D(_house.global_basis, at_home(-0.35, 0, 2.55))
	_show_person(appa, true)
	appa.model.carries = true
	_parcel = Goods.parcel()
	_hold(appa.model, _parcel)
	if seat_taken:
		_stand_up()
	seat.enabled = false
	QuestManager.go_to(Step.APPA)


func _hold(who: PersonModel, thing: Node3D) -> void:
	var chest := BoneAttachment3D.new()
	who.find_children("*", "Skeleton3D", true, false)[0].add_child(chest)
	chest.bone_name = "Spine"
	if thing.get_parent():
		thing.get_parent().remove_child(thing)
	chest.add_child(thing)
	thing.position = Vector3(0, 0.13, 0.31)


func _talk_appa(_who: Player) -> void:
	if QuestManager.step != Step.APPA:
		await dialogue.talk(player, appa.model, "Appa", "appa/wash" if QuestManager.step == Step.TERRACE else "appa/roof" if QuestManager.step < Step.BATH else "appa/morning")
		return
	await dialogue.talk(player, appa.model, "Appa", "appa/home")
	_take_parcel()
	QuestManager.go_to(Step.TERRACE)
	door.enabled = true


## Appa gives him the warm parcel.
func _take_parcel() -> void:
	appa.model.carries = false
	player.model.carries = true
	_hold(player.model, _parcel)


# --- waiting on the thinnai

var seat_taken := false


func _wait_on_thinnai() -> void:
	seat_taken = true
	seat.enabled = false
	player.locked = true
	player.set_physics_process(false)
	var move := create_tween()
	move.tween_property(player, "global_position", at_home(-1.55, 0, 0.62), 0.5)
	player.model.rotation.y = atan2(_house.global_basis.z.x, _house.global_basis.z.z)
	player.model.seat_height = House.THINNAI_HEIGHT
	player.model.pose = PersonModel.Pose.SIT
	player.model.animate(0.0, true)
	_sky.look_at_from_position(at_home(1.0, 1.75, 4.3), at_home(-4.2, 0.75, 1.9))
	_sky.make_current()
	EventBus.thought.emit("The crows go home. Somebody fries onions. Somewhere a radio plays...")
	if TimeManager.hour < APPA_COMES:
		await glide(APPA_COMES, 9.0)


func _stand_up() -> void:
	seat_taken = false
	_player_camera().make_current()
	player.model.pose = PersonModel.Pose.STAND
	var move := create_tween()
	move.tween_property(player, "global_position", at_home(-1.2, 0.05, 1.7), 0.6)
	await move.finished
	player.set_physics_process(true)
	player.locked = false


# --- the terrace

func _go_up() -> void:
	player.locked = true
	door.enabled = false
	await curtain.dark()
	if QuestManager.step == Step.TERRACE:
		_set_table()
		QuestManager.go_to(Step.SKY)
		terrace.mat_place.enabled = true
	move_player(terrace.global_transform * terrace.arrival, terrace.global_basis * Vector3(0.90, 0, -0.42))
	await curtain.light()
	player.locked = false
	if TimeManager.hour < STARS:
		glide(STARS, 8.0)


func _go_down() -> void:
	player.locked = true
	await curtain.dark()
	move_player(at_home(0, 0.05, 1.9), _house.global_basis.z)
	door.enabled = true
	await curtain.light()
	player.locked = false


func move_player(at: Vector3, way: Vector3) -> void:
	player.velocity = Vector3.ZERO
	player.global_position = at
	player.model.rotation.y = atan2(way.x, way.z)
	var rig: CameraRig = player.get_node("CameraRig")
	rig.yaw = atan2(-way.x, -way.z)
	rig.global_position = at + Vector3.UP * CameraRig.HEIGHT


## The parotta is on the plates, and Amma and Appa sit with the children.
func _set_table() -> void:
	player.model.carries = false
	_parcel.hide()
	terrace.plates.show()
	for row: Array in [[amma, Vector3(-0.2, 0.02, 1.35), 2.7], [appa, Vector3(0.95, 0.02, 1.55), -2.7]]:
		var who: Townsperson = row[0]
		who.model.pose = PersonModel.Pose.SIT_FLOOR
		who.global_transform = terrace.global_transform * Transform3D(Basis(Vector3.UP, row[2]), Terrace.MAT + (row[1] as Vector3))
		who.talk_place.position = Vector3(0, 0.6, 0.1)
		who.reset_physics_interpolation()


## He lies on the mat, and the camera slowly turns from him up to the Milky Way.
func _lie_down() -> void:
	player.locked = true
	terrace.mat_place.enabled = false
	player.set_physics_process(false)
	if TimeManager.hour < STARS:
		TimeManager.set_hour(STARS)
	var there := terrace.global_transform * Transform3D(Basis(), Terrace.MAT)
	await curtain.dark(0.5)
	player.global_position = there * Vector3(-0.45, 0.13, 0.55)
	player.model.pose = PersonModel.Pose.LIE
	player.model.animate(0.0, true)
	player.model.global_basis = there.basis * Basis(Vector3.RIGHT, -PI / 2)
	var from := Transform3D(Basis(), there * Vector3(-1.6, 1.25, 0.9)).looking_at(there * Vector3(-0.2, 0.15, -0.3))
	var up := Transform3D(Basis(), there * Vector3(-0.45, 0.55, -0.4)).looking_at(there * Vector3(-0.45, 0.55, -0.4) + Vector3(-0.41, 0.91, 0.0), there.basis * Vector3(-0.25, 0, -1))
	_sky.global_transform = from
	_sky.make_current()
	await curtain.light(1.2)
	(get_node("../Hud") as CanvasLayer).hide()
	await get_tree().create_timer(2.0).timeout
	var turn := create_tween()
	turn.tween_method(func(t: float) -> void: _sky.global_transform = from.interpolate_with(up, t), 0.0, 1.0, 7.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await turn.finished
	for line: Array in Lines.of("night/sky"):
		dialogue.say("night", line)
		await curtain.words("", line[1] if line[0] == "me" else "%s: %s" % [(line[0] as String).capitalize(), line[1]], 2.4)
	await curtain.words("Thanjavur, 2002", "The evening when everybody was at home", 5.0)
	await curtain.dark(1.5)
	player.model.pose = PersonModel.Pose.STAND
	player.model.basis = Basis(Vector3.UP, PI)
	player.set_physics_process(true)
	back_to_player()
	(get_node("../Hud") as CanvasLayer).show()
	await star.wake()
	player.locked = false


# --- for the other parts of the story

func home_transform() -> Transform3D:
	return _house.global_transform


## From now on Appa may come home.
func wait_for_appa() -> void:
	seat.enabled = true
	_on_time(TimeManager.hour)


func karthi_home() -> void:
	karthi.transform = _karthis_place
	karthi.reset_physics_interpolation()


func player_wears(colors: Dictionary) -> void:
	player.model.wear(colors)


func back_to_player() -> void:
	_player_camera().make_current()


func reach(out: bool) -> void:
	await _reach(out)


## Through a door, with a dark moment in between.
func through(to: Vector3, way: Vector3) -> void:
	player.locked = true
	await curtain.dark()
	move_player(to, way)
	await get_tree().create_timer(0.25).timeout
	await curtain.light()
	player.locked = false


## Deepavali morning: Amma at the door, and Appa on the other side of it with the newspaper.
func morning_people() -> void:
	_put_back()
	_show_person(appa, true)
	appa.model.pose = PersonModel.Pose.SIT
	appa.model.act = PersonModel.Act.READ
	appa.global_transform = _house.global_transform * Transform3D(Basis(), Vector3(-1.75, 0, 0.62))
	appa.talk_place.position = Vector3(0, 0.8, 0.2)
	_rider.hide()
