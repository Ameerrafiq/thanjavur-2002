class_name Star
extends Node3D
## Deepavali morning, 4 November 2002: the oil bath, the stolen sweet, the star at half past four, and what came with it.

const Step := QuestManager.Step
const FALLS := 4.5
const NEW_SHIRT := {"Top": [Color(0.44, 0.10, 0.20), Color(0.90, 0.70, 0.30), Color(0.86, 0.62, 0.26), 2, 0.05, 0.4], "Bottom": [Color(0.86, 0.82, 0.72)], "skin": 0.86}

@export var player: Player
@export var evening: Evening
@export var dialogue: Dialogue
@export var curtain: Curtain
@export var main_road: MainRoad

var paati := Townsperson.new()
var milkman := Townsperson.new()
var cow := Cow.new()
var crater := Crater.new()
var sweets: Interactable
var look_place: Interactable
var paati_past: Memory
var crater_past: Memory

var _plate := Node3D.new()
var _comet := Node3D.new()
var _shot := Camera3D.new()
var _tail_look := ShaderMaterial.new()


func _ready() -> void:
	paati.name = "Paati"
	paati.person = "paati"
	paati.who = "Paati"
	paati.voice = "paatti"
	paati.pose = PersonModel.Pose.SIT
	paati.transform = evening.home_transform() * Transform3D(Basis(), Vector3(1.75, 0, 0.62))
	paati.on_talk = _talk_paati
	add_child(paati)
	var lane := (evening.home_lane.get_node("Route") as Path3D).curve
	var spot := lane.sample_baked(33.0)
	cow.name = "Lakshmi"
	cow.transform = Transform3D(Basis(Vector3.UP, 0.25), spot + Vector3(1.75, 0.0, 0))
	add_child(cow)
	milkman.name = "Govindan"
	milkman.person = "annachi"
	milkman.who = "Govindan the milkman"
	milkman.voice = "govindan"
	milkman.colors = {"Top": [Color(0.74, 0.70, 0.56), Color.WHITE, Color(0.50, 0.42, 0.30), 1, 0.06], "Bottom": [Color(0.42, 0.50, 0.40), Color(0.24, 0.30, 0.22), Color(0.30, 0.38, 0.28), 1, 0.07], "Hair": Color(0.10, 0.09, 0.09), "skin": 0.62}
	milkman.transform = Transform3D(Basis(Vector3.UP, PI / 2 + 0.2), spot + Vector3(0.75, 0.0, -0.75))
	milkman.on_talk = _talk_milkman
	add_child(milkman)
	_place_crater()
	_place_sweets()
	_make_comet()
	_shot.fov = 60.0
	_shot.far = 400.0
	add_child(_shot)
	paati_past = _paatis_father()
	crater_past = _stranger()
	paati_past.seen.connect(func() -> void: _reach(Step.MEMORY, Step.TELL, "Paati, as a little girl. And her father, who went to the war."))
	crater_past.seen.connect(_on_stranger_seen)
	before()


## How the town is before that night.
func before() -> void:
	_show(cow, false)
	_show(milkman, false)
	_show(crater, false)
	look_place.enabled = false
	sweets.enabled = false
	_plate.hide()
	_comet.hide()
	paati_past.enabled = false


func resume(step: Step) -> void:
	before()
	paati_past.enabled = step >= Step.MEMORY
	if step < Step.BATH:
		return
	evening.morning_people()
	evening.player_wears(NEW_SHIRT if step > Step.BATH else {})
	Pocket.awake = step > Step.STAR
	if step in [Step.BATH, Step.SWEET, Step.STAR]:
		TimeManager.running = false
		TimeManager.set_hour(4.1)
	if step in [Step.SWEET, Step.STAR]:
		QuestManager.go_to(Step.SWEET)
		_put_sweets()
	if step > Step.STAR:
		_after_the_star()


# --- four in the morning

func wake() -> void:
	TimeManager.running = false
	TimeManager.set_day(4, 4.1)
	evening.morning_people()
	evening.move_player(evening.at_home(0.7, 0.05, 2.6), evening.home_transform().basis * Vector3(0.4, 0, -1))
	QuestManager.go_to(Step.BATH)
	await curtain.light(1.5)
	curtain.words("Deepavali", "Monday, 4 November 2002, four in the morning", 3.0)


func _talk_paati(_who: Player) -> void:
	match QuestManager.step:
		Step.BATH:
			await _say("paatti/bath")
			player.locked = true
			await curtain.dark(0.8)
			for i in 3:
				EventBus.play("splash", Vector3.INF, 0.9, 0.8 + i * 0.1)
				await get_tree().create_timer(0.7).timeout
			evening.player_wears(NEW_SHIRT)
			await curtain.light(0.8)
			player.locked = false
			await dialogue.talk(player, evening.amma.model, "Amma", "amma/sweets")
			_put_sweets()
			QuestManager.go_to(Step.SWEET)
		Step.PAATI:
			await _say("paatti/morning")
			Pocket.give("adhirasam", 3)
			Pocket.money += 30
			Pocket.changed.emit()
			EventBus.thought.emit("And thirty rupees for Deepavali!")
			paati_past.enabled = true
			QuestManager.go_to(Step.MEMORY)
		Step.MEMORY:
			if Pocket.food.is_empty():
				Pocket.give("adhirasam", 2)
			await _say("paatti/chew")
		Step.TELL:
			await _say("paatti/after")
			Pocket.note("It is true: the sandals are still under the thinnai. While I chew, I see what was.")
			QuestManager.go_to(Step.MILKMAN)
			EventBus.play("moo", cow.global_position)
		_:
			await _say("paatti/everyday")


func _say(key: String) -> void:
	await dialogue.talk(player, paati.model, "Paati", key)


# --- the stolen sweet, and the star

func _place_sweets() -> void:
	var kit := MeshKit.new()
	kit.box(Materials.wood(), Vector3(0.62, 0.07, 0.42), Street.at(0, 0.24, 0), Color(0.44, 0.30, 0.20), 0.02)
	for x: float in [-0.25, 0.25]:
		kit.box(Materials.wood(), Vector3(0.06, 0.22, 0.36), Street.at(x, 0.11, 0), Color(0.38, 0.26, 0.17), 0.01)
	kit.lathe(Materials.polished(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.24, 0.0), Vector2(0.27, 0.035), Vector2(0.255, 0.035), Vector2(0.23, 0.012), Vector2(0.0, 0.012)]), Street.at(0, 0.28, 0), Color(0.76, 0.78, 0.80), 26)
	for i in 12:
		var a := i * 2.4
		var far := 0.055 * sqrt(float(i % 7))
		kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.045, 0.002), Vector2(0.054, 0.011), Vector2(0.044, 0.020), Vector2(0.012, 0.016), Vector2(0.0, 0.010)]), Street.at(cos(a) * far, 0.295 + 0.021 * (i / 7), sin(a) * far), Color(0.60, 0.30, 0.12), 14)
	kit.commit(_plate)
	add_child(_plate)
	_plate.global_transform = evening.terrace.global_transform * Street.at(0.9, 0.0, -1.5)
	sweets = Interactable.make(_plate, "Take one adhirasam. Nobody is looking", Vector3(0, 0.4, 0), 1.2)
	sweets.used.connect(func(_who: Player) -> void: _steal())


func _put_sweets() -> void:
	_plate.show()
	sweets.enabled = true
	evening.door.enabled = true
	_show(evening.terrace.priya, false)
	_show(evening.terrace.babu, false)
	evening.terrace.mat_place.enabled = false


## He chews, and looks up at the wrong moment. Or the right one.
func _steal() -> void:
	sweets.enabled = false
	player.locked = true
	QuestManager.go_to(Step.STAR)
	player.face(_plate.global_position)
	await evening.reach(true)
	await evening.reach(false)
	player.model.chewing = true
	Pocket.now = "adhirasam"
	Pocket.left = 30.0
	EventBus.thought.emit("Still warm. One. Nobody counts them.")
	await evening.glide(FALLS - 0.02, 3.0)
	TimeManager.running = false
	await _fall()
	TimeManager.set_hour(FALLS + 0.03)
	for line: Array in Lines.of("night/star"):
		dialogue.say("night", line)
		await curtain.words("", line[1] if line[0] == "me" else "%s: %s" % [(line[0] as String).capitalize(), line[1]], 2.2)
	await curtain.dark(1.2)
	Pocket.stop()
	curtain.words("The 4:30 Star", "நாலரை நட்சத்திரம்", 4.0)
	await get_tree().create_timer(5.4).timeout
	evening.back_to_player()
	_plate.hide()
	Pocket.awake = true
	Pocket.note("Half past four, on Deepavali. Something fell from the sky, behind the bus stop. I was eating an adhirasam.")
	_after_the_star()
	TimeManager.set_hour(6.8)
	TimeManager.running = true
	evening.move_player(evening.at_home(0.2, 0.05, 3.0), evening.home_transform().basis * Vector3(0.5, 0, -1))
	QuestManager.go_to(Step.PAATI)
	await curtain.light(1.4)
	player.locked = false


## Six seconds from the edge of the sky to the rice field.
func _fall() -> void:
	var here := player.global_position
	var target := crater.global_position + Vector3.UP * 0.5
	var from := here + Vector3(-150, 118, -170)
	var over := here + Vector3(-6, 74, -22)
	var way := func(t: float) -> Vector3: return from.lerp(over, t).lerp(over.lerp(target, t), t)
	var toward := (target - here) * Vector3(1, 0, 1)
	var eye := here - toward.normalized() * 2.3 + toward.normalized().cross(Vector3.UP) * 0.9 + Vector3.UP * 1.25
	_comet.show()
	_shot.make_current()
	EventBus.play("comet")
	var look := from
	var time := 0.0
	const LASTS := 6.0
	while time < LASTS:
		await get_tree().process_frame
		time += get_process_delta_time()
		var t := pow(clampf(time / LASTS, 0.0, 1.0), 1.35)
		var at: Vector3 = way.call(t)
		var next: Vector3 = way.call(minf(t + 0.01, 1.01))
		var back := (at - next).normalized()
		_comet.global_transform = Transform3D(Basis(Quaternion(Vector3.UP, back)), at)
		look = look.lerp(at, 1.0 - exp(-5.0 * get_process_delta_time()))
		var shake := Vector3(randf() - 0.5, randf() - 0.5, 0) * 0.05 * smoothstep(0.45, 1.0, t)
		_shot.look_at_from_position(eye + shake, look.lerp(player.global_position + Vector3.UP * 1.5, 0.10 * (1.0 - t)) + Vector3.UP * 9.0 * t * t)
		player.model.rotation.y = lerp_angle(player.model.rotation.y, atan2(at.x - here.x, at.z - here.z), 0.08)
		_brightness(1.0 + 0.55 * pow(t, 4.0))
	_comet.hide()
	_show(crater, true)
	main_road.burn(crater.global_position, Crater.RADIUS + 1.2)
	EventBus.play("boom")
	var flash := create_tween()
	flash.tween_method(_brightness, 2.6, 1.0, 1.9).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	var shaken := _shot.global_transform
	for i in 40:
		await get_tree().process_frame
		_shot.global_transform = shaken.translated(Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.10 * (1.0 - i / 40.0))
	await get_tree().create_timer(1.6).timeout


func _brightness(value: float) -> void:
	(get_node("../WorldEnvironment") as WorldEnvironment).environment.adjustment_brightness = value


func _make_comet() -> void:
	const LONG := 95.0
	var kit := MeshKit.new()
	kit.lathe(Materials.light("comet_head", 9.0, 1.0), PackedVector2Array([Vector2(0.0, -2.4), Vector2(1.5, -1.5), Vector2(1.9, 0.0), Vector2(1.3, 1.7), Vector2(0.0, 3.4)]), Transform3D(), Color(1.0, 0.92, 0.74), 18)
	kit.commit(_comet)
	_tail_look.shader = load("res://assets/materials/comet.gdshader")
	_tail_look.set_shader_parameter("long", LONG)
	for layer: Array in [[2.2, 1.0, 1.8], [3.6, 0.7, 0.7], [7.0, 0.5, 0.25]]:
		var tail := MeshKit.new()
		var look := _tail_look.duplicate() as ShaderMaterial
		look.set_shader_parameter("power", layer[2])
		var profile := PackedVector2Array()
		for i in 13:
			var share := i / 12.0
			profile.append(Vector2((layer[0] as float) * (0.55 + 0.9 * share) * (1.0 - pow(share, 3.0)), LONG * (layer[1] as float) * share))
		tail.lathe(look, profile, Transform3D(), Color.WHITE, 16)
		tail.commit(_comet)
	for part: MeshInstance3D in _comet.find_children("*", "MeshInstance3D", true, false):
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		part.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.82, 0.55)
	light.light_energy = 30.0
	light.omni_range = 95.0
	light.omni_attenuation = 0.7
	light.light_volumetric_fog_energy = 0.0
	_comet.add_child(light)
	add_child(_comet)


# --- the morning after

func _after_the_star() -> void:
	_show(crater, true)
	main_road.burn(crater.global_position, Crater.RADIUS + 1.2)
	_show(cow, true)
	_show(milkman, true)
	milkman.model.act = PersonModel.Act.WORK
	look_place.enabled = true
	evening.door.enabled = true
	_show(evening.terrace.priya, true)
	_show(evening.terrace.babu, true)


func _talk_milkman(_who: Player) -> void:
	if QuestManager.step == Step.MILKMAN:
		EventBus.play("thud", cow.global_position, 0.8, 1.5)
		await dialogue.talk(player, milkman.model, "Govindan", "govindan/meet")
		Pocket.note("Govindan the milkman has it too. He must pat the behind of an animal, and then he sees what it saw.")
		QuestManager.go_to(Step.CRATER)
		return
	EventBus.play("moo", cow.global_position)
	await dialogue.talk(player, milkman.model, "Govindan", "govindan/everyday")


func _place_crater() -> void:
	crater.name = "Crater"
	crater.position = Vector3(48.6, 0.0, 16.4)
	add_child(crater)
	var road := main_road.route.curve
	var near := road.get_closest_point(crater.position)
	look_place = Interactable.make(self, "Look at the crater", near + (crater.position - near).normalized() * 4.7 + Vector3.UP, 1.9)
	look_place.used.connect(func(_who: Player) -> void:
		EventBus.thought.emit("The rice is burnt in a ring. The stone is black, and it hums. Now I need something to chew." if not "crater/memory" in Pocket.seen else "It is still warm. Nobody else seems to hear it hum."))


func _on_stranger_seen() -> void:
	if QuestManager.step != Step.CRATER:
		return
	Pocket.note("The third one: a man who combs his hair in a small mirror. He sees people's secrets while he looks at himself.")
	player.locked = true
	var line: Array = Lines.of("night/crater")[0]
	dialogue.say("night", line)
	await curtain.words("", line[1], 4.0)
	await curtain.words("Half past four", "End of part two", 4.5)
	TimeManager.endless = true
	QuestManager.go_to(Step.DONE)
	player.locked = false
	EventBus.thought.emit("The town is yours. Some people hide a memory. At night, %s goes on to the next morning." % Settings.key_name("fast_time"))


func _reach(from: Step, to: Step, note: String) -> void:
	Pocket.note(note)
	if QuestManager.step == from:
		QuestManager.go_to(to)


# --- the two memories of the story

func _paatis_father() -> Memory:
	const P := PersonModel.Pose
	const A := PersonModel.Act
	var past := Memory.new()
	past.name = "PaatisFather"
	past.key = "paatti/memory"
	past.transform = evening.home_transform() * Street.at(0.6, 0, 1.6)
	past.near = 7.0
	past.figures = [
		{"person": "girl", "voice": "littlepaatti", "size": 0.80, "path": [[0.0, Vector3(1.9, 0, 0.1), PI, P.SIT_FLOOR, A.WORK], [4.0, Vector3(1.9, 0, 0.1), PI, P.STAND, A.NONE], [5.4, Vector3(0.6, 0, 0.7), -2.2, P.STAND, A.NONE],
			[15.0, Vector3(0.6, 0, 0.7), -0.5, P.STAND, A.NONE], [17.0, Vector3(-0.2, 0, 1.9), -0.7, P.STAND, A.NONE], [30.0, Vector3(-0.2, 0, 1.9), -0.7, P.STAND, A.NONE]]},
		{"person": "appa", "voice": "father", "path": [[0.0, Vector3(-0.7, 0, -0.2), 0.2, P.STAND, A.NONE], [2.6, Vector3(-0.7, 0, -0.2), 0.2, P.STAND, A.NONE], [4.2, Vector3(-0.6, 0, 1.3), 1.2, P.STAND, A.NONE],
			[13.5, Vector3(-0.6, 0, 1.3), 1.2, P.STAND, A.NONE], [15.0, Vector3(-1.6, 0, 2.6), 0.0, P.STAND, A.NONE], [23.0, Vector3(-7.4, 0, 3.6), 0.0, P.STAND, A.NONE]]}]
	past.times = [5.6, 10.2, 16.6]
	past.seconds = 22.0
	add_child(past)
	return past


func _stranger() -> Memory:
	const P := PersonModel.Pose
	const A := PersonModel.Act
	var past := Memory.new()
	past.name = "Stranger"
	past.key = "crater/memory"
	# he stands on Arjun's side of the crater: z points to the road
	var road := look_place.position - crater.position
	past.transform = Transform3D(Basis(Vector3.UP, atan2(road.x, road.z)), crater.position)
	past.near = 13.5
	const SPOT := Vector3(1.9, 0, 5.1)
	past.figures = [{"person": "appa", "voice": "stranger", "path": [[0.0, Vector3(8.5, 0, 4.4), 0.0, P.STAND, A.NONE], [5.0, SPOT, 2.8, P.STAND, A.NONE], [10.0, SPOT, 2.8, P.STAND, A.NONE],
		[10.5, SPOT, 0.7, P.STAND, A.COMB], [21.0, SPOT, 0.7, P.STAND, A.COMB], [26.0, Vector3(9.0, 0, 5.0), 0.0, P.STAND, A.NONE]]}]
	past.times = [5.6, 12.0]
	past.seconds = 24.0
	add_child(past)
	return past


static func _show(who: Node3D, yes: bool) -> void:
	who.visible = yes
	who.process_mode = Node.PROCESS_MODE_INHERIT if yes else Node.PROCESS_MODE_DISABLED
