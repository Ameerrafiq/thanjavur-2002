class_name Trail
extends Node3D
## Parts three and four, 5 to 11 November 2002: the thefts, the wrong man, three evenings at nine, and the habit that gives the
## murderer away. Every step is set up by _set_up alone, so that a saved game can go on anywhere.

const Step := QuestManager.Step
const NINE := 21.0
## So near he must be before the power is cut.
const NEAR := 13.0
const DURAI := {"Top": [Color(0.42, 0.44, 0.40)], "Bottom": [Color(0.30, 0.30, 0.32)], "skin": 0.66}
const POLICE := {"Top": [Color(0.60, 0.47, 0.29)], "Bottom": [Color(0.56, 0.44, 0.27)], "skin": 0.78}
const BARBER := {"Top": [Color(0.86, 0.86, 0.80), Color.WHITE, Color(0.55, 0.70, 0.72), 1, 0.05], "Bottom": [Color(0.44, 0.30, 0.40), Color(0.24, 0.16, 0.24), Color(0.32, 0.22, 0.30), 1, 0.06], "skin": 0.72}
const ARJUN := {}

## Step: who has something to say, which words, what he writes down, and the next step.
const TALKS := {
	Step.NEWS: ["karthi", "karthi/news", "5 November. The gold of Annai Jewellers is gone. The safe was opened, not broken.", Step.JEWELLER],
	Step.JEWELLER: ["durai", "durai/safe", "", Step.SAFE],
	Step.COW: ["govindan", "govindan/cow", "Lakshmi saw shiny shoes, and smelled jasmine hair oil. (She sneezed.)", Step.BARBER],
	Step.BARBER: ["murugesan", "murugesan/blamed", "Murugesan the barber: mirrors, combs, jasmine oil. The whole bazaar says it was him.", Step.PHOTO],
	Step.PHOTO: ["sundar", "sundar/photo", "Sundar took my portrait. He asked what I saw at half past four.", Step.WARN],
	Step.WARN: ["professor", "raghavan/mirrors", "The professor waits for me tomorrow at nine. His portrait hangs at the studio.", Step.NINE],
	Step.POLICE: ["kathiravan", "kathiravan/listen", "", Step.CELL],
	Step.CELL: ["murugesan", "murugesan/cell", "Somebody buys a new comb from Murugesan every week.", Step.TORCH],
	Step.RELEASED: ["murugesan", "murugesan/comb", "The barber was in the cell when Durai died. It was not him.", Step.TAPE],
	Step.TAPE: ["radio", "radio/tape", "Selvam has the voice on tape. And his portrait hangs at the studio.", Step.RADIO],
	Step.KUPPAN: ["kuppan", "kuppan/key", "The red fish in the temple tank keeps the key.", Step.KEY],
	Step.BAIT: ["sundar", "sundar/bait", "He knows where I am tonight. He combed his hair while I told him.", Step.HIDE],
}
## Step that begins a new day: day, hour, and the words on the dark screen.
const DAYS := {
	Step.NEWS: [5, 8.4, "Tuesday, 5 November 2002", "Part three: Things disappear"],
	Step.NINE: [6, 20.55, "Wednesday, 6 November", "Ramadan begins. It is nearly nine"],
	Step.POLICE: [7, 8.0, "Thursday, 7 November", "They found Professor Raghavan in the morning"],
	Step.TORCH: [8, 20.55, "Friday, 8 November", "Durai wants to tell you something, at nine"],
	Step.RELEASED: [9, 9.5, "Saturday, 9 November", "Durai the watchman is dead. The barber is free"],
	Step.RADIO: [10, 20.55, "Sunday, 10 November", "Selvam waits with his tape, at nine"],
	Step.WINDOW: [11, 9.0, "Monday, 11 November", "Part five: The dark house"],
	Step.HIDE: [11, 20.4, "The same evening", "It is nearly nine"],
}
## Whose portrait hangs in the window from this step on, and what Arjun thinks when he sees it.
const PORTRAITS: Array[Array] = [
	[Step.WINDOW, "Arjun", "boy", ARJUN, ""],
	[Step.RELEASED, "Selvam", "appa", "", "A new portrait in the window: Selvam the radio man."],
	[Step.POLICE, "Durai", "appa", DURAI, "A new portrait in the window: Durai, the watchman."],
	[Step.WARN, "Professor Raghavan", "thatha", "", "In the window hangs Professor Raghavan, and smiles."],
	[Step.ARRIVE, "a bride", "amma", {"Top": [Color(0.60, 0.10, 0.18), Color.WHITE, Color(0.9, 0.7, 0.3), 2, 0.03, 0.4]}, ""],
]

@export var player: Player
@export var evening: Evening
@export var star: Star
@export var dare: Dare
@export var dialogue: Dialogue
@export var curtain: Curtain
@export var neighbours: Neighbours
@export var bazaar: BazaarStreet
@export var main_road: MainRoad
@export var temple: TempleStreet
@export var deduction: Deduction

var durai := Townsperson.new()
var murugesan := Townsperson.new()
var inspector := Townsperson.new()
var window := PortraitWindow.new()
var window_place: Interactable
var key_place: Interactable
var cloth_place: Interactable
## Per step: the memory he has to see, and the thing he can look at.
var memories: Dictionary = {}
var looks: Dictionary = {}
var cloth: MeshInstance3D

var _tea := Clues.tea()
var _torch := Clues.torch()
var _radio := Clues.radio()
var _light := SpotLight3D.new()
var _song := AudioStreamPlayer3D.new()
var _spots: Dictionary = {}  # step -> where the power is cut
var _busy := false
var _seen_portrait := ""


func _ready() -> void:
	var jeweller: Shop = bazaar.shops["ANNAI JEWELLERS"]
	var bank: Shop = bazaar.shops["PONNI BANK"]
	var salon: Shop = bazaar.shops["MURUGAN SALOON"]
	var radios: Shop = bazaar.shops["SELVAM RADIOS"]
	var studio: Shop = bazaar.shops["KALAI STUDIO"]
	var porch := temple.front(13.8, 1.0, 4.9)
	_person(durai, "appa", "Durai the watchman", "durai", DURAI, jeweller.global_transform * Street.at(-0.9, 0.0, 1.15))
	_person(murugesan, "appa", "Murugesan the barber", "murugesan", BARBER, _barbers_place(false))
	_person(inspector, "appa", "Inspector Kathiravan", "kathiravan", POLICE, main_road.police.global_transform * Transform3D(Basis(), main_road.police.keeper))
	inspector.talk_place.position = Vector3(0, 0.8, 1.1)
	Clues.cap(inspector.model)
	for row: Array in [["Sundar", "sundar"], ["Selvam", "radio"], ["KuppanThatha", "kuppan"]]:
		var who: Townsperson = neighbours.get_node(row[0])
		who.on_talk = _talk_neighbour.bind(who)
	# the things he finds
	var case := Clues.show_case()
	case.transform = jeweller.global_transform * Street.at(1.42, 0.0, 0.82)
	add_child(case)
	var mirror := Clues.wall_mirror()
	mirror.transform = porch * Street.at(-1.06, 1.62, 0.05)
	add_child(mirror)
	cloth = Clues.cloth(Vector2(0.62, 0.86), Color(0.70, 0.62, 0.46))
	cloth.transform = porch * Street.at(-1.06, 1.60, 0.07)
	add_child(cloth)
	_tea.transform = porch * Street.at(-2.0, 0.0, 0.62)
	_torch.transform = jeweller.global_transform * Street.at(-0.7, 0.0, 1.35)
	_radio.transform = radios.global_transform * Street.at(0.9, Shop.STEP + 0.93, 0.05)
	for thing: Node3D in [_tea, _torch, _radio]:
		add_child(thing)
	_song.stream = load("res://assets/sounds/music_evening.wav")
	_song.unit_size = 2.5
	_song.volume_db = -4.0
	_song.pitch_scale = 0.97
	_radio.add_child(_song)
	window.transform = studio.global_transform * Transform3D(Basis(Vector3.UP, -0.12), Vector3(-1.50, 0.0, 0.95))
	add_child(window)
	window_place = Interactable.make(window, "Look at the portrait", Vector3(0, 1.2, 0.4), 1.6)
	window_place.used.connect(func(_who: Player) -> void: _look_at_window())
	cloth_place = Interactable.make(cloth, "Take the cloth", Vector3(0, -0.3, 0.6), 1.4)
	cloth_place.used.connect(func(_who: Player) -> void: _take_cloth())
	key_place = Interactable.make(self, "Give the red fish something sweet", Vector3(-20.5, -0.4, -91.9), 1.6)
	key_place.used.connect(func(_who: Player) -> void: _feed_the_fish())
	_look(Step.TEA, "Look at the glasses", _tea.global_transform * Vector3(0.5, 0.7, 0.5), "Two glasses of tea. Both cold. And nobody has drunk from them.")
	_look(Step.COMB, "Look at what lies there", _torch.global_transform * Vector3(0.3, 0.3, 0.5), "A torch that still burns. And a comb of horn. It smells of jasmine.")
	_look(Step.SONG, "Look at the radio", _radio.global_transform * Vector3(0, -0.2, 0.9), "The radio still plays, on batteries. The box of the cassette is empty.")
	_spots = {Step.NINE: _tea.global_position, Step.TORCH: _torch.global_position, Step.RADIO: _radio.global_position}
	_memories(jeweller.global_transform, bank.global_transform, radios.global_transform, porch)
	_light.position = Vector3(0.22, 1.15, 0.35)
	_light.rotation = Vector3(-0.10, PI, 0)
	_light.light_color = Color(1.0, 0.90, 0.70)
	_light.light_energy = 7.0
	_light.spot_range = 17.0
	_light.spot_angle = 27.0
	_light.spot_attenuation = 0.8
	_light.shadow_enabled = true
	_light.light_volumetric_fog_energy = 1.5
	_light.visible = false
	player.model.add_child(_light)
	QuestManager.changed.connect(_set_up)
	_set_up(QuestManager.step)


## After the crater the first of these days begins.
func start() -> void:
	await _new_day(Step.NEWS)


## Has this person something to say for the story? The others keep their everyday words.
func talk(who: String, model: PersonModel, called: String) -> bool:
	var row: Array = TALKS.get(QuestManager.step, [])
	if row.is_empty() or row[0] != who or _busy:
		return false
	_busy = true
	var step := QuestManager.step
	if step == Step.COW:
		EventBus.play("thud", star.cow.global_position, 0.8, 1.5)
	await dialogue.talk(player, model, called, row[1])
	if step == Step.PHOTO:
		await _flash()
	elif step == Step.COW:
		EventBus.play("moo", star.cow.global_position)
	if row[2]:
		Pocket.note(row[2])
	_busy = false
	await _on(row[3])
	return true


## To the next step, through the night when it is on another day.
func _on(next: Step) -> void:
	if DAYS.has(next):
		await _new_day(next)
	else:
		QuestManager.go_to(next)


func _new_day(step: Step) -> void:
	_busy = true
	var row: Array = DAYS[step]
	player.locked = true
	await curtain.dark(1.2)
	curtain.words(row[2], row[3], 2.6)
	Pocket.stop()
	Pocket.full = 0.0
	Pocket.ache = 0.0
	if step != Step.HIDE:  # Paati and Amma never let him go hungry
		if Pocket.food.get("adhirasam", 0) < 2:
			Pocket.give("adhirasam", 2)
		Pocket.money += 10
		Pocket.changed.emit()
	TimeManager.running = true
	TimeManager.set_day(row[0], row[1])
	evening.move_player(evening.at_home(0.55, 0.05, 3.1), evening.home_transform().basis * Vector3(0.6, 0, 1))
	QuestManager.go_to(step)
	await get_tree().create_timer(3.4).timeout
	await curtain.light(1.2)
	player.locked = false
	_busy = false


# --- everything where it belongs at this step

func resume(step: Step) -> void:
	_busy = false
	if step in [Step.TEA, Step.COMB, Step.SONG]:
		TimeManager.running = false
	_set_up(step)
	if step == Step.THINK:
		_think()


func _set_up(step: Step) -> void:
	var over := step == Step.DONE
	dare.professor.gone = step >= Step.NINE
	durai.gone = step >= Step.TORCH
	(neighbours.get_node("Selvam") as Townsperson).gone = step >= Step.RADIO
	(neighbours.get_node("Sundar") as Townsperson).gone = step >= Step.HIDE
	var held := step in [Step.POLICE, Step.CELL, Step.TORCH, Step.COMB]
	murugesan.transform = _barbers_place(held)
	murugesan.reset_physics_interpolation()
	murugesan.model.act = PersonModel.Act.NONE if held else PersonModel.Act.WORK
	murugesan.talk_place.position = Vector3(0, 0.8, 1.2 if held else 0.7)
	_show(_tea, step in [Step.NINE, Step.TEA])
	_show(_torch, step in [Step.TORCH, Step.COMB])
	_show(_radio, step in [Step.RADIO, Step.SONG])
	if _radio.visible != _song.playing:
		_song.playing = _radio.visible
	cloth.visible = step >= Step.NINE and step <= Step.CLOTH
	cloth_place.enabled = step == Step.CLOTH
	key_place.enabled = step == Step.KEY
	for at: Step in looks:
		looks[at].enabled = step == at
	for at: Step in memories:
		memories[at].enabled = step == at
	TimeManager.power = not step in [Step.TEA, Step.COMB, Step.SONG, Step.TRAP, Step.RUN]
	for row in PORTRAITS:
		if step >= row[0]:
			window.show_person(row[1], row[2], row[3] if row[3] is Dictionary else dare.professor.colors if row[0] == Step.WARN else (neighbours.get_node("Selvam") as Townsperson).colors)
			break
	window.visible = not over
	window_place.enabled = not over
	TimeManager.endless = over


func _barbers_place(held: bool) -> Transform3D:
	if held:
		return main_road.police.global_transform * Street.at(1.6, Shop.STEP, -Shop.DEEP + 0.55)
	return (bazaar.shops["MURUGAN SALOON"] as Shop).global_transform * Transform3D(Basis(), (bazaar.shops["MURUGAN SALOON"] as Shop).keeper)


func _process(_delta: float) -> void:
	_light.visible = not TimeManager.power and player.global_position.y > -5.0
	if player.locked or _busy:
		return
	var step := QuestManager.step
	if _spots.has(step) and player.global_position.distance_to(_spots[step]) < NEAR:
		_cut(step)
	if window.shows != _seen_portrait and player.global_position.distance_to(window.global_position) < 5.0:
		_seen_portrait = window.shows
		for row in PORTRAITS:
			if row[1] == window.shows and row[4]:
				EventBus.thought.emit(row[4])


## Nine o'clock. As every evening, the whole town goes dark.
func _cut(step: Step) -> void:
	TimeManager.running = false
	TimeManager.set_hour(NINE)
	EventBus.play("clank", Vector3.INF, 0.5, 0.5)
	EventBus.thought.emit({Step.NINE: "Nine o'clock, and the power is gone. Sir? ... Professor?", Step.TORCH: "Dark again. There is a light on the ground, where Durai always stands.", Step.RADIO: "Nine. I am too late. Only the radio plays."}[step])
	QuestManager.go_to(step + 1 as Step)


# --- the talks

func _person(who: Townsperson, body: String, called: String, voice: String, colors: Dictionary, at: Transform3D) -> void:
	who.name = voice.capitalize()
	who.person = body
	who.who = called
	who.voice = voice
	who.colors = colors
	who.transform = at
	who.on_talk = _talk_neighbour.bind(who)
	add_child(who)


func _talk_neighbour(_who: Player, person: Townsperson) -> void:
	if person == inspector and QuestManager.step == Step.RUN:
		await evening.trap.finish()
		return
	if not await talk(person.voice, person.model, person.who):
		await dialogue.talk(player, person.model, person.who, "kathiravan/after" if person == inspector and QuestManager.step > Step.COMB and QuestManager.step < Step.DONE else Lines.today(person.voice))


func _flash() -> void:
	var light := OmniLight3D.new()
	light.position = player.global_position + Vector3(0, 2.0, 0) - player.facing() * -1.4
	light.light_energy = 0.0
	light.omni_range = 9.0
	add_child(light)
	EventBus.play("burst", player.global_position, 0.6, 1.6)
	var pop := create_tween()
	pop.tween_property(light, "light_energy", 40.0, 0.05)
	pop.tween_property(light, "light_energy", 0.0, 0.5)
	await pop.finished
	light.queue_free()


# --- looking, and the memories

func _look(step: Step, prompt: String, at: Vector3, thought: String) -> void:
	var place := Interactable.make(self, prompt, at, 1.5)
	place.used.connect(func(_who: Player) -> void:
		player.face(at)
		EventBus.thought.emit(thought + " Something happened here."))
	looks[step] = place


func _memories(jeweller: Transform3D, bank: Transform3D, radios: Transform3D, porch: Transform3D) -> void:
	const P := PersonModel.Pose
	const A := PersonModel.Act
	_memory(Step.SAFE, "safe/memory", jeweller * Street.at(1.4, 0, 1.6), [
		{"person": "appa", "voice": "stranger", "path": [[0.0, Vector3(5.0, 0, 1.6), 0.0, P.STAND, A.NONE], [4.0, Vector3(0, 0, 0.2), PI, P.STAND, A.NONE], [4.6, Vector3(0, 0, 0.2), PI, P.STAND, A.COMB], [19.0, Vector3(0, 0, 0.2), PI, P.STAND, A.COMB], [23.0, Vector3(-5.0, 0, 1.6), 0.0, P.STAND, A.NONE]]}],
		[5.0, 13.0], 21.0, Step.BANK, "He combs his hair in the dark glass. In it he sees how the owner opens his safe.")
	_memory(Step.BANK, "atm/memory", bank * Street.at(-0.9, 0, 1.2), [
		{"person": "annachi", "voice": "", "path": [[0.0, Vector3(0, Shop.STEP, -1.25), PI, P.STAND, A.WORK], [3.0, Vector3(0, Shop.STEP, -1.25), PI, P.STAND, A.WORK], [6.0, Vector3(3.5, 0, 1.4), 0.0, P.STAND, A.NONE], [9.0, Vector3(8.0, 0, 2.0), 0.0, P.STAND, A.NONE], [30.0, Vector3(8.0, -9, 2.0), 0.0, P.STAND, A.NONE]]},
		{"person": "appa", "voice": "stranger", "path": [[0.0, Vector3(-4.6, 0, 1.8), 1.5, P.STAND, A.NONE], [4.5, Vector3(-4.6, 0, 1.8), 1.5, P.STAND, A.NONE], [7.6, Vector3(0, Shop.STEP, -1.15), PI, P.STAND, A.NONE], [8.2, Vector3(0, Shop.STEP, -1.15), PI, P.STAND, A.COMB], [24.0, Vector3(0, Shop.STEP, -1.15), PI, P.STAND, A.COMB]]}],
		[8.4, 17.0], 22.0, Step.COW, "At the bank he looks in the small mirror, and sees which buttons the man before him pressed.")
	_memory(Step.TEA, "tea/memory", porch * Street.at(-1.4, 0, 1.6), [
		{"person": "thatha", "voice": "raghavan", "path": [[0.0, Vector3(-0.6, 0, -0.98), 0.0, P.SIT, A.READ], [4.0, Vector3(-0.6, 0, -0.98), 0.3, P.SIT, A.NONE], [30.0, Vector3(-0.6, 0, -0.98), 0.3, P.SIT, A.NONE]]},
		{"person": "appa", "voice": "stranger", "path": [[0.0, Vector3(5.0, 0, 3.4), 0.0, P.STAND, A.NONE], [4.4, Vector3(0.6, 0, 0.5), PI, P.STAND, A.NONE], [9.8, Vector3(0.6, 0, 0.5), PI, P.STAND, A.NONE], [10.8, Vector3(0.34, 0, -0.3), PI, P.STAND, A.NONE], [11.4, Vector3(0.34, 0, -0.3), PI, P.STAND, A.COMB], [21.1, Vector3(0.34, 0, -0.3), PI, P.STAND, A.COMB], [21.6, Vector3(0.34, 0, -0.3), -1.2, P.STAND, A.NONE], [40.0, Vector3(0.34, 0, -0.3), -1.2, P.STAND, A.NONE]]}],
		[4.8, 10.4, 16.8, 22.0], 28.0, Step.POLICE, "6 November, nine o'clock, no power. First he went to the mirror. Professor Raghavan is dead.")
	_memory(Step.COMB, "torch/memory", jeweller * Street.at(0.4, 0, 1.7), [
		{"person": "appa", "voice": "durai", "path": [[0.0, Vector3(-1.3, 0, -0.4), 0.0, P.STAND, A.NONE], [4.0, Vector3(-1.3, 0, -0.4), 1.0, P.STAND, A.NONE], [40.0, Vector3(-1.3, 0, -0.4), 1.0, P.STAND, A.NONE]]},
		{"person": "appa", "voice": "stranger", "path": [[0.0, Vector3(6.0, 0, 2.0), 0.0, P.STAND, A.NONE], [5.0, Vector3(1.0, 0, 0.1), PI, P.STAND, A.NONE], [8.0, Vector3(1.0, 0, 0.1), PI, P.STAND, A.COMB], [18.4, Vector3(1.0, 0, 0.1), PI, P.STAND, A.COMB], [19.0, Vector3(1.0, 0, 0.1), -1.6, P.STAND, A.NONE], [40.0, Vector3(1.0, 0, 0.1), -1.6, P.STAND, A.NONE]]}],
		[4.2, 8.6, 14.8, 19.2], 27.0, Step.RELEASED, "8 November, nine o'clock, no power. First the hair, always first the hair. Durai is dead.")
	_memory(Step.SONG, "radio/memory", radios * Street.at(0.2, 0, 1.3), [
		{"person": "appa", "voice": "radio", "path": [[0.0, Vector3(0, Shop.STEP, -2.0), 0.0, P.STAND, A.WORK], [4.0, Vector3(0, Shop.STEP, -2.0), 0.0, P.STAND, A.NONE], [40.0, Vector3(0, Shop.STEP, -2.0), 0.0, P.STAND, A.NONE]]},
		{"person": "appa", "voice": "stranger", "path": [[0.0, Vector3(-6.0, 0, 2.0), 0.0, P.STAND, A.NONE], [4.6, Vector3(0.3, 0, -0.35), PI, P.STAND, A.NONE], [9.4, Vector3(0.3, 0, -0.35), PI, P.STAND, A.COMB], [22.0, Vector3(0.3, 0, -0.35), PI, P.STAND, A.COMB], [40.0, Vector3(0.3, 0, -0.35), PI, P.STAND, A.NONE]]}],
		[4.8, 9.4, 16.4, 20.6], 27.0, Step.THINK, "10 November, nine o'clock, no power. He said: You looked so good in my window yesterday. They all did.")


func _memory(step: Step, key: String, at: Transform3D, figures: Array[Dictionary], times: Array[float], seconds: float, next: Step, note: String) -> void:
	var past := Memory.new()
	past.name = key.get_slice("/", 0).capitalize() + "Memory"
	past.key = key
	past.transform = at
	past.near = 6.0
	past.figures = figures
	past.times = times
	past.seconds = seconds
	past.note = note
	past.enabled = false
	past.seen.connect(func() -> void: _on_seen(step, next))
	add_child(past)
	memories[step] = past


func _on_seen(step: Step, next: Step) -> void:
	if QuestManager.step != step or _busy:
		return
	_busy = true
	await get_tree().create_timer(1.6).timeout
	_busy = false
	if next == Step.THINK:
		QuestManager.go_to(next)
		await _think()
	else:
		await _on(next)


## The notebook: when, what first, the day before, and who.
func _think() -> void:
	_busy = true
	player.locked = true
	await get_tree().create_timer(0.8).timeout
	await deduction.ask()
	Pocket.note("The habit: the portrait on the day before. At nine, without power. First the mirror. It is Sundar.")
	var line: Array = Lines.of("night/habit")[0]
	await curtain.dark(1.0)
	dialogue.say("night", line)
	await curtain.words("", line[1], 6.0)
	await _new_day(Step.WINDOW)


# --- the last day

func _look_at_window() -> void:
	if QuestManager.step != Step.WINDOW:
		EventBus.thought.emit({"a bride": "A bride, with all her gold. Kalai Studio, since 1988.", "Arjun": "I look happy. I did not know anything yet."}.get(window.shows, "%s. The best portrait in the bazaar." % window.shows))
		return
	_busy = true
	var line: Array = Lines.of("night/window")[0]
	player.locked = true
	player.face(window.global_position)
	dialogue.say("night", line)
	await curtain.words("", line[1], 4.0)
	player.locked = false
	Pocket.note("My own portrait hangs in the window. So he comes tonight, at nine. I need a house with a great mirror and a strong door.")
	_busy = false
	QuestManager.go_to(Step.KUPPAN)


func _feed_the_fish() -> void:
	if Pocket.food.is_empty():
		EventBus.thought.emit("My pockets are empty. Paati always has something sweet.")
		return
	var sweet: String = Pocket.chosen if Pocket.food.has(Pocket.chosen) else Pocket.food.keys()[0]
	key_place.enabled = false
	player.locked = true
	Pocket.food[sweet] -= 1
	if Pocket.food[sweet] <= 0:
		Pocket.food.erase(sweet)
		Pocket.chosen = "" if Pocket.food.is_empty() else Pocket.food.keys()[0]
	Pocket.changed.emit()
	await evening.reach(true)
	EventBus.play("splash", key_place.global_position, 0.7, 1.2)
	EventBus.thought.emit("There she is. As long as my arm, and as red as a chilli...")
	await get_tree().create_timer(2.2).timeout
	await evening.reach(false)
	EventBus.play("clank", key_place.global_position, 0.8, 1.4)
	player.locked = false
	EventBus.thought.emit("The key! Cold, heavy, and forty years old.")
	Pocket.note("I have the key of the dark house.")
	QuestManager.go_to(Step.CLOTH)


func _take_cloth() -> void:
	player.locked = true
	player.face(cloth.global_position)
	await evening.reach(true)
	EventBus.play("paper", cloth.global_position)
	QuestManager.go_to(Step.BAIT)
	await evening.reach(false)
	player.locked = false
	EventBus.thought.emit("You covered your mirror with this, sir. Tonight I cover his.")


static func _show(what: Node3D, yes: bool) -> void:
	what.visible = yes
