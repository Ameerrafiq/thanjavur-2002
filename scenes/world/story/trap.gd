class_name Trap
extends Node3D
## Part five, the evening of 11 November 2002: Arjun waits in the dark house, covers the great mirror, locks the door and runs to
## the police. Whoever is caught begins again behind the chair. Then the morning, the end, and Christmas.

enum Phase { OFF, WAIT, WATCH, SNEAK, BLIND }

const Step := QuestManager.Step
const HIDING := Vector3(3.75, 0.02, -1.35)
const BEFORE_MIRROR := Vector3(0.0, 0.0, -5.9)
const TOUCH := 0.85
const BLIND_SPEED := 2.7
const SUNDAR := {"Top": [Color(0.70, 0.24, 0.30), Color.WHITE, Color(0.96, 0.80, 0.50), 3, 0.05], "Bottom": [Color(0.86, 0.84, 0.78)], "skin": 0.96}

@export var player: Player
@export var evening: Evening
@export var trail: Trail
@export var dialogue: Dialogue
@export var curtain: Curtain
@export var temple: TempleStreet

var phase := Phase.OFF
var sundar := PersonModel.new()
var hide_place: Interactable
var cover_place: Interactable
## 0 is quiet; at 1 he has heard or seen Arjun.
var alarm := 0.0

var _house: HauntedHouse
var _cloth: MeshInstance3D
var _shot := Camera3D.new()
var _heard := Vector3.ZERO
var _wait := 0.0
var _next_knock := 0.0
var _warned := false
var _cast: Array[Node3D] = []


func _ready() -> void:
	_house = temple.haunted
	sundar.person = "appa"
	sundar.other_colors = SUNDAR
	_house.hall.add_child(sundar)
	hide_place = Interactable.make(_house.hall, "Hide behind the chair", Vector3(3.3, 0.9, -1.5), 1.5)
	hide_place.used.connect(func(_who: Player) -> void: _hide())
	cover_place = Interactable.make(_house.hall, "Throw the cloth over the mirror", Vector3(1.75, 1.2, -7.4), 1.0)
	cover_place.used.connect(func(_who: Player) -> void: _cover())
	_cloth = Clues.cloth(Vector2(2.35, 3.05), Color(0.62, 0.55, 0.42))
	_cloth.layers = HauntedHouse.INDOORS
	_house.hall.add_child(_cloth)
	_shot.fov = 52.0
	_shot.cull_mask = 0xFFFFF
	add_child(_shot)
	reset()


func reset() -> void:
	phase = Phase.OFF
	alarm = 0.0
	sundar.hide()
	sundar.set_process(false)
	_cloth.hide()
	hide_place.enabled = false
	cover_place.enabled = false
	_house.way_out.prompt = "Go out"
	_house.way_out.enabled = true
	for one in _cast:
		one.queue_free()
	_cast.clear()


func resume(step: Step) -> void:
	reset()
	if step == Step.TRAP:  # once more from the door
		QuestManager.go_to(Step.HIDE)
	if step in [Step.HIDE, Step.TRAP, Step.RUN]:
		karthi_at_the_door()


func karthi_at_the_door() -> void:
	evening.karthi.global_transform = _house.global_transform * Transform3D(Basis(Vector3.UP, 0.3), Vector3(1.75, 0.0, 2.9))
	evening.karthi.reset_physics_interpolation()


## True when the door has something to do with the trap.
func at_the_door() -> bool:
	if QuestManager.step == Step.HIDE:
		await _enter()
		return true
	if QuestManager.step == Step.RUN:
		EventBus.thought.emit("No. This door stays closed until the police are here.")
		return true
	return false


func _enter() -> void:
	EventBus.play("creak", _house.door.global_position)
	QuestManager.go_to(Step.TRAP)
	TimeManager.running = false
	_house.light()
	_house.mirror.dust = 0.0
	for place: Interactable in [_house.lamp_place, _house.mirror_place, _house.clock_place, _house.board_place]:
		place.enabled = false
	_house.way_out.enabled = false
	_house.inside = true
	phase = Phase.WAIT
	await evening.through(_house.arrival(), -_house.global_basis.z)
	TimeManager.set_hour(Trail.NINE)
	hide_place.enabled = true
	EventBus.thought.emit("The lamp burns, the mirror is clean. He will go to it first. Now I need a place to hide.")


## Behind the chair he sees how the door opens.
func _hide() -> void:
	hide_place.enabled = false
	phase = Phase.WATCH
	alarm = 0.0
	_warned = false
	player.locked = true
	player.set_physics_process(false)
	player.global_position = _house.hall.to_global(HIDING)
	player.model.pose = PersonModel.Pose.SIT_FLOOR
	player.model.global_rotation.y = _house.global_rotation.y - 1.9
	player.model.animate(0.0, true)
	_shot.look_at_from_position(_house.hall.to_global(Vector3(4.1, 1.9, -0.5)), _house.hall.to_global(Vector3(-0.6, 0.9, -4.4)))
	_shot.make_current()
	await get_tree().create_timer(1.6).timeout
	EventBus.play("creak", _house.way_out.global_position, 1.0, 0.8)
	sundar.position = Vector3(0, 0, -0.7)
	sundar.rotation.y = PI
	sundar.act = PersonModel.Act.NONE
	sundar.pose = PersonModel.Pose.STAND
	sundar.mood = 0.2
	sundar.animate(0.0, true)
	sundar.show()
	sundar.set_process(true)
	await _says(0)
	await _walk_to(BEFORE_MIRROR, 1.25)
	sundar.act = PersonModel.Act.COMB
	await _says(1)
	player.model.pose = PersonModel.Pose.STAND
	player.set_physics_process(true)
	evening.back_to_player()
	evening.move_player(player.global_position, _house.global_basis * Vector3(0.05, 0, -1))
	player.locked = false
	cover_place.enabled = true
	phase = Phase.SNEAK
	EventBus.thought.emit("Softly now. Hold [%s] and walk along the wall, where the mirror does not show me." % Settings.key_name("walk"))


func _says(number: int) -> void:
	var line: Array = Lines.of("sundar/trap")[number]
	dialogue.say("sundar", line)
	EventBus.overheard.emit("Sundar", line[1])
	sundar.talking = true
	var voice := Lines.spoken("sundar", line)
	await get_tree().create_timer((voice.sound.get_length() if voice else 2.0) + 0.4).timeout
	sundar.talking = false


func _walk_to(goal: Vector3, speed: float) -> void:
	while sundar.position.distance_to(goal) > 0.06 and is_inside_tree():
		var delta := get_physics_process_delta_time()
		_step_to(goal, speed, delta)
		await get_tree().physics_frame
	sundar.animate(0.0, true)


func _step_to(goal: Vector3, speed: float, delta: float) -> void:
	var way := (goal - sundar.position) * Vector3(1, 0, 1)
	sundar.position = sundar.position.move_toward(Vector3(goal.x, 0, goal.z), speed * delta)
	if way.length() > 0.05:
		sundar.rotation.y = lerp_angle(sundar.rotation.y, atan2(way.x, way.z), 1.0 - exp(-7.0 * delta))
	sundar.animate(speed, true)


func _physics_process(delta: float) -> void:
	match phase:
		Phase.SNEAK: _listen(delta)
		Phase.BLIND: _search(delta)
	if QuestManager.step == Step.RUN and phase == Phase.OFF:
		_on_the_run(delta)


## Quick steps can be heard, and in the mirror he sees everything between its edges.
func _listen(delta: float) -> void:
	if player.locked:
		return
	var here := _house.hall.to_local(player.global_position)
	var speed := (player.velocity * Vector3(1, 0, 1)).length()
	var eye := HauntedHouse.ROOM.z * 2.0 + BEFORE_MIRROR.z  # his eyes, as far behind the glass as he stands before it
	var in_sight := here.z < -2.2 and absf(here.x) < 0.95 * (here.z + eye) / (eye - HauntedHouse.ROOM.z) * 0.8
	var grows := 0.0
	if speed > Player.WALK_SPEED + 0.5:
		grows += 1.3
	if in_sight:
		grows += 0.9
	if here.distance_to(sundar.position) < 1.3:
		grows += 2.0
	alarm = clampf(alarm + (grows if grows > 0.0 else -0.35) * delta, 0.0, 1.0)
	if alarm > 0.45 and not _warned:
		_warned = true
		sundar.act = PersonModel.Act.NONE
		_says(2)
	elif alarm < 0.1 and _warned:
		_warned = false
		sundar.act = PersonModel.Act.COMB
	if alarm >= 1.0:
		_caught("He saw me. Once more, and softly.")


func _caught(why: String) -> void:
	phase = Phase.WATCH
	cover_place.enabled = false
	_house.way_out.enabled = false
	player.locked = true
	player.velocity = Vector3.ZERO
	sundar.act = PersonModel.Act.NONE
	EventBus.play("thud", sundar.global_position)
	await curtain.dark(0.35)
	curtain.words("", why, 1.4)
	await get_tree().create_timer(2.4).timeout
	_cloth.hide()
	_house.light()
	_house.mirror_place.enabled = false
	_house.clock_place.enabled = false
	sundar.hide()
	curtain.light(0.6)
	_hide()


## The cloth falls over the glass, the lamp goes out, and he is blind.
func _cover() -> void:
	cover_place.enabled = false
	phase = Phase.WATCH
	player.locked = true
	player.velocity = Vector3.ZERO
	player.face(_house.mirror.global_position)
	await evening.reach(true)
	EventBus.play("paper", _house.mirror.global_position, 1.0, 0.6)
	var hangs := Vector3(0, 1.74, -HauntedHouse.ROOM.z + 0.24)
	_cloth.position = hangs + Vector3(0, 1.5, 0.5)
	_cloth.show()
	var falls := create_tween()
	falls.tween_property(_cloth, "position", hangs, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await falls.finished
	sundar.act = PersonModel.Act.NONE
	sundar.mood = -1.0
	_house.dim(0.35)
	_says(3)
	evening.reach(false)
	player.locked = false
	_heard = BEFORE_MIRROR
	_wait = 1.3
	_house.way_out.prompt = "Out, and lock the door"
	_house.way_out.enabled = true
	phase = Phase.BLIND
	EventBus.thought.emit("RUN!")


## Without a mirror he sees nothing any more. He goes to where he last heard steps.
func _search(delta: float) -> void:
	_wait -= delta
	var here := _house.hall.to_local(player.global_position)
	if (player.velocity * Vector3(1, 0, 1)).length() > Player.WALK_SPEED + 0.5:
		_heard = here
	if _wait > 0.0 or player.locked:
		sundar.animate(0.0, true)
		return
	if sundar.position.distance_to(_heard) > 0.3:
		_step_to(_heard, BLIND_SPEED, delta)
	else:
		sundar.rotation.y += delta * 2.0
		sundar.animate(0.0, true)
	if sundar.position.distance_to(here) < TOUCH:
		_caught("He got hold of my sleeve. Once more.")


## Out, and the key turns. Dare asks this when the boy uses the inner door.
func lock() -> bool:
	if QuestManager.step != Step.TRAP:
		return false
	phase = Phase.OFF
	_house.way_out.enabled = false
	karthi_at_the_door()
	EventBus.play("creak", _house.way_out.global_position, 1.0, 1.4)
	await evening.through(_house.outside(), _house.global_basis.z)
	_house.inside = false
	sundar.set_process(false)
	EventBus.play("clank", _house.door.global_position, 1.0, 0.8)
	Pocket.note("11 November, nine o'clock. Sundar is locked in the dark house.")
	QuestManager.go_to(Step.RUN)
	_next_knock = 1.2
	EventBus.thought.emit("The key turns. He is in!")
	return true


func _on_the_run(delta: float) -> void:
	_next_knock -= delta
	var far := player.global_position.distance_to(_house.door.global_position)
	if _next_knock < 0.0 and far < 45.0:
		_next_knock = randf_range(0.5, 1.6)
		EventBus.play("thud", _house.door.global_position, 1.3, randf_range(0.7, 0.9))
	if not TimeManager.power and player.global_position.distance_to(trail.inspector.global_position) < 42.0:
		TimeManager.power = true
		EventBus.thought.emit("The power is back!")


# --- the end

func finish() -> void:
	var police := trail.inspector
	await dialogue.talk(player, police.model, police.who, "kathiravan/key")
	player.locked = true
	await curtain.dark(1.4)
	player.set_physics_process(false)
	TimeManager.running = false
	TimeManager.set_day(12, 6.35)
	TimeManager.power = true
	(get_node("../Hud") as CanvasLayer).hide()
	evening.karthi.hide()
	_place_everybody()
	_shot.fov = 40.0
	_shot.look_at_from_position(_house.global_transform * Vector3(3.4, 1.7, 8.2), _house.global_transform * Vector3(-0.3, 1.35, 0.6))
	_shot.make_current()
	curtain.words("Tuesday, 12 November 2002", "Before the sun is up", 2.6)
	await get_tree().create_timer(4.6).timeout
	EventBus.play("creak", _house.door.global_position, 1.2, 0.8)
	await curtain.light(1.6)
	var prisoner := _cast[0] as PersonModel
	var guard := _cast[1] as PersonModel
	prisoner.show()
	guard.show()
	var seconds := 0.0
	var line := 0
	var next := 1.4
	var words: Array = Lines.of("night/end")
	while seconds < 15.5:
		var delta := get_process_delta_time()
		seconds += delta
		var share := clampf((seconds - 0.8) / 11.0, 0.0, 1.0)
		var walks := share > 0.0 and share < 1.0
		for row: Array in [[prisoner, Vector3(-0.1, 0.62, 0.5), Vector3(-1.1, 0.0, 6.4)], [guard, Vector3(0.55, 0.62, 0.1), Vector3(-0.35, 0.0, 6.0)]]:
			var at: Vector3 = (row[1] as Vector3).lerp(row[2], share)
			at.y = clampf(0.62 - (at.z - 0.7) * 0.62, 0.0, 0.62)
			(row[0] as PersonModel).global_position = _house.global_transform * at
			(row[0] as PersonModel).animate(0.55 if walks else 0.0, true)
		_shot.global_position = _house.global_transform * Vector3(3.4 - 0.5 * share, 1.7, 8.2 + 0.7 * share)
		if line < words.size() and seconds > next:
			dialogue.say("night", words[line])
			curtain.words("", words[line][1] if words[line][0] == "me" else "%s: %s" % [{"kathiravan": "Inspector", "murugesan": "Murugesan"}[words[line][0]], words[line][1]], 2.8)
			next += 5.0
			line += 1
		await get_tree().process_frame
	await curtain.dark(1.6)
	_shot.fov = 52.0
	EventBus.play("temple_bell")
	for page: Array in [["The 4:30 Star", "நாலரை நட்சத்திரம்"], ["", "The tape was in his pocket. The gold was behind the portraits."], ["", "Professor Raghavan · Durai · Selvam"], ["The End", "Thanjavur, November 2002"]]:
		await curtain.words(page[0], page[1], 2.8)
	reset()
	evening.karthi.show()
	evening.karthi_home()
	evening.back_to_player()
	player.set_physics_process(true)
	(get_node("../Hud") as CanvasLayer).show()
	Pocket.give("adhirasam", 3)
	Pocket.note("The comet did not choose who is good. We did.")
	curtain.words("Christmas Eve", "The town is yours", 2.6)
	TimeManager.set_day(54, 17.2)
	TimeManager.running = true
	evening.move_player(evening.at_home(0.55, 0.05, 3.1), evening.home_transform().basis * Vector3(0.6, 0, 1))
	QuestManager.go_to(Step.DONE)
	await get_tree().create_timer(3.0).timeout
	await curtain.light(1.5)
	player.locked = false
	EventBus.thought.emit("Some people still hide a memory. At night, %s goes on to the next morning." % Settings.key_name("fast_time"))


## Sundar with his hands behind his back, the police, and everybody who helped.
func _place_everybody() -> void:
	for row: Array in [
			["appa", SUNDAR, Vector3(-0.1, 0.62, 0.5), 0.0], ["appa", Trail.POLICE, Vector3(0.55, 0.62, 0.1), -0.1],
			["appa", Trail.POLICE, Vector3(1.9, 0, 3.4), -1.0], ["friend", {}, Vector3(-2.9, 0, 4.2), 1.7], ["appa", Trail.BARBER, Vector3(-3.4, 0, 5.2), 1.9],
			["thatha", (trail.neighbours.get_node("KuppanThatha") as Townsperson).colors, Vector3(2.7, 0, 4.8), -1.5], ["annachi", trail.star.milkman.colors, Vector3(3.2, 0, 3.3), -1.2], ["boy", {}, Vector3(-2.3, 0, 3.0), 1.4]]:
		var one := PersonModel.new()
		one.person = row[0]
		one.other_colors = row[1]
		add_child(one)
		one.global_transform = _house.global_transform * Transform3D(Basis(Vector3.UP, row[3]), row[2])
		one.animate(0.0, true)
		_cast.append(one)
	var prisoner := _cast[0] as PersonModel
	prisoner.mood = -1.0
	prisoner.behind = true
	prisoner.hide()
	(_cast[1] as PersonModel).hide()
	Clues.cap(_cast[1])
	Clues.cap(_cast[2])
	for i in range(2, _cast.size()):
		(_cast[i] as PersonModel).looks_at = prisoner
