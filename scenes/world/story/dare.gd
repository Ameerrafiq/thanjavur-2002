class_name Dare
extends Node3D
## The first evening, before Appa comes: Karthi at the bus stop, his dare, the haunted house, and the professor who reads the plate.

## Karthi has sent him home. For the first time the player has to find a way.
signal sent_home

const Step := QuestManager.Step
## Where the bus lets Arjun out, and where Karthi waits.
const BUS := Vector3(57.4, 0.05, 2.6)
const KARTHI := Vector3(54.9, 0.03, 3.3)
const TAMIL := "வால் நட்சத்திரம் திரும்பி வரும் நாளில்\nவிடியலுக்கு முன் நாலரை மணிக்கு\nதீ▒ சக்தி ஒன்று இந்த ஊரில் இறங்கும்.\nஅதைக் கண்டவர், காணாததையும் காண்பர்.\n\n௧௬௬௧"
const ENGLISH := "On the day the star with the tail returns,\nat half past four before dawn,\nan evi▒ force will come down on this town.\nWho sees it, will see what is not to be seen.\n\n1661"

@export var player: Player
@export var evening: Evening
@export var dialogue: Dialogue
@export var curtain: Curtain
@export var temple: TempleStreet
@export var page: Page

var professor := Townsperson.new()
var house: HauntedHouse

var _shot := Camera3D.new()
var _at_the_bus := false


func _ready() -> void:
	house = temple.haunted
	var home := temple.front(13.8, 1.0, 4.9)
	professor.name = "Professor"
	professor.person = "thatha"
	professor.who = "Professor Raghavan"
	professor.voice = "raghavan"
	professor.pose = PersonModel.Pose.SIT
	professor.colors = {"Top": [Color(0.78, 0.70, 0.54), Color.WHITE, Color(0.62, 0.50, 0.36), 1, 0.03], "Bottom": [Color(0.94, 0.92, 0.86), Color(0.20, 0.30, 0.50)], "skin": 0.94}
	professor.transform = home * Transform3D(Basis(), Vector3(-2.0, 0, 0.62))
	professor.on_talk = _talk_professor
	add_child(professor)
	professor.model.act = PersonModel.Act.READ
	_shot.fov = 46.0
	_shot.cull_mask = 0xFFFFF
	add_child(_shot)
	house.door.used.connect(func(_who: Player) -> void: _enter())
	house.way_out.used.connect(func(_who: Player) -> void: _leave())
	house.lamp_place.used.connect(func(_who: Player) -> void: _use(house.light))
	house.mirror_place.used.connect(func(_who: Player) -> void: _wipe())
	house.clock_place.used.connect(func(_who: Player) -> void: EventBus.thought.emit("Half past four. The hands do not move, but the wood is warm..."))
	house.board_place.used.connect(func(_who: Player) -> void: _use(house.lift))
	house.found.connect(_found)


func _process(_delta: float) -> void:
	if house.inside:
		house.hold_match(player.global_position + Vector3.UP * 1.35 + player.facing() * 0.35)
	if _at_the_bus and QuestManager.step != Step.ARRIVE and player.global_position.distance_to(evening.karthi.global_position) > 26.0:
		_at_the_bus = false
		evening.karthi_home()


## The very first moment of the game: the bus has just stopped.
func arrive() -> void:
	evening.begin(Step.ARRIVE)
	_at_the_bus = true
	evening.karthi.global_transform = Transform3D(Basis(Vector3.UP, PI / 2), KARTHI)
	evening.karthi.reset_physics_interpolation()
	evening.move_player(BUS, Vector3(-1, 0, 0.2))
	evening.player_wears({})


## Karthi at the bus stop. Later in the evening he has the dare.
func talk_karthi() -> bool:
	match QuestManager.step:
		Step.ARRIVE:
			await dialogue.talk(player, evening.karthi.model, "Karthi", "karthi/arrive")
			QuestManager.go_to(Step.AMMA)
			sent_home.emit()
			return true
		Step.KARTHI:
			await dialogue.talk(player, evening.karthi.model, "Karthi", "karthi/dare")
			QuestManager.go_to(Step.PLATE)
			return true
		Step.PLATE:
			await dialogue.talk(player, evening.karthi.model, "Karthi", "karthi/waits")
			return true
		Step.HIDE, Step.RUN:
			await dialogue.talk(player, evening.karthi.model, "Karthi", "karthi/trap" if QuestManager.step == Step.HIDE else "karthi/hold")
			return true
	return _at_the_bus


func resume(step: Step) -> void:
	_at_the_bus = false
	house.start()
	house.inside = false
	professor.model.pose = PersonModel.Pose.SIT
	if step == Step.ARRIVE:
		arrive()


func _enter() -> void:
	if await evening.trap.at_the_door():
		return
	if QuestManager.step < Step.PLATE:
		EventBus.play("clank", house.door.global_position)
		EventBus.thought.emit("A rusty chain. Everybody says that nobody has opened this door for forty years.")
		return
	EventBus.play("creak", house.door.global_position)
	await evening.through(house.arrival(), -house.global_basis.z)
	house.inside = true
	if QuestManager.step == Step.PLATE and not house.is_lit:
		EventBus.thought.emit("It smells of dust and old oil. There is a lamp on the table.")


func _leave() -> void:
	if await evening.trap.lock():
		return
	EventBus.play("creak", house.way_out.global_position)
	await evening.through(house.outside(), house.global_basis.z)
	house.inside = false
	house.man_in_the_mirror(false)


## Something with his hands: he stretches out an arm, and it happens.
func _use(what: Callable) -> void:
	player.locked = true
	await evening.reach(true)
	what.call()
	await evening.reach(false)
	player.locked = false


func _wipe() -> void:
	player.locked = true
	player.face(house.mirror.global_position)
	await evening.reach(true)
	await house.wipe()
	await evening.reach(false)
	player.locked = false
	EventBus.thought.emit("There is writing on the wall behind me. In the mirror I can read it!")


## The plate. The clock strikes, and for a moment the mirror shows that he is not alone.
func _found() -> void:
	player.locked = true
	await get_tree().create_timer(0.7).timeout
	await page.read(TAMIL, ENGLISH)
	player.locked = true
	EventBus.play("church_bell", house.clock_place.global_position, 1.0, 0.62)
	EventBus.thought.emit("The clock... it strikes!")
	await get_tree().create_timer(1.6).timeout
	player.global_position = house.hall.to_global(Vector3(-0.35, 0.02, -4.6))
	player.model.global_rotation.y = atan2(-house.global_basis.z.x, -house.global_basis.z.z)
	player.model.animate(0.0, true)
	house.man_in_the_mirror(true)
	_shot.look_at_from_position(house.hall.to_global(Vector3(0.75, 1.62, -3.9)), house.hall.to_global(Vector3(-0.05, 1.62, -8.0)))
	_shot.make_current()
	await get_tree().create_timer(3.4).timeout
	EventBus.play("creak", house.way_out.global_position, 0.8, 1.2)
	await curtain.dark(0.12)
	house.man_in_the_mirror(false)
	evening.back_to_player()
	evening.move_player(player.global_position, -house.global_basis.z)
	await get_tree().create_timer(0.5).timeout
	await curtain.light(0.5)
	player.locked = false
	EventBus.thought.emit("Somebody stood behind me. I saw him in the mirror. And now... nobody.")
	Pocket.note("A copper plate from 1661, under the clock of the haunted house. One letter is damaged.")
	Pocket.note("In the mirror of the haunted house a man stood behind me, combing his hair.")
	QuestManager.go_to(Step.PROFESSOR)


func _talk_professor(_who: Player) -> void:
	if await evening.trail.talk("professor", professor.model, professor.who):
		return
	var words := "raghavan/everyday"
	if QuestManager.step == Step.PROFESSOR:
		words = "raghavan/plate"
	elif Pocket.awake:
		words = "raghavan/after"
	await dialogue.talk(player, professor.model, professor.who, words)
	if QuestManager.step == Step.PROFESSOR:
		QuestManager.go_to(Step.WAIT)
		evening.wait_for_appa()
	elif words == "raghavan/after":
		Pocket.note("Professor Raghavan: if three people looked up, then three people can see.")
