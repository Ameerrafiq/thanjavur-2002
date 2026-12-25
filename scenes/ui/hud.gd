class_name Hud
extends CanvasLayer
## The time, what to do next, what [E] does here, and short thoughts. For a while also the keys.

@export var player: Player

var _now := Paper.caption("", 17)
var _goal := Paper.caption("", 21)
var _where := Paper.caption("", 16)
var _hint := Paper.caption("", 13)
var _thought := Paper.caption("", 20)
var _prompt := Paper.panel(Color(0.98, 0.93, 0.82, 0.92), 8, 20)
var _prompt_text := Paper.label("", 19)
var _key := Paper.label("", 17, Paper.CREAM)
var _thinking: Tween
var _call := Paper.caption("", 15)


func _ready() -> void:
	_now.position = Vector2(26, 18)
	_goal.position = Vector2(26, 42)
	_where.position = Vector2(26, 72)
	_goal.add_theme_font_override("font", Paper.serif())
	for part: Control in [_now, _goal, _where, _hint, _thought, _prompt, _call]:
		add_child(part)
	_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 24)
	_thought.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 150)
	_thought.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_thought.modulate.a = 0.0
	_call.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 60)
	_call.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_call.modulate.a = 0.0
	EventBus.overheard.connect(func(who: String, words: String) -> void:
		_call.text = "%s: %s" % [who, words]
		var show := create_tween()
		show.tween_property(_call, "modulate:a", 0.85, 0.3)
		show.tween_interval(2.4)
		show.tween_property(_call, "modulate:a", 0.0, 0.6))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var key := Paper.panel(Paper.RED, 3, 9)
	key.add_child(_key)
	row.add_child(key)
	row.add_child(_prompt_text)
	_prompt.add_child(row)
	_prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 92)
	_prompt.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_prompt.hide()
	if player:
		(player.get_node("Interactor") as Interactor).target_changed.connect(_show_prompt)
	EventBus.thought.connect(think)
	Festivals.changed.connect(func(_festival: Festivals.Festival) -> void: _show_now())
	TimeManager.changed.connect(func(_hour: float) -> void: _show_now())
	QuestManager.changed.connect(func(_step: QuestManager.Step) -> void: _show_goal())
	Settings.changed.connect(_show_keys)
	Pocket.changed.connect(_show_keys)
	_show_keys()
	_show_now()
	_show_goal()
	var fade := create_tween()
	fade.tween_interval(24.0)
	fade.tween_property(_hint, "modulate:a", 0.0, 2.0)


## The keys as the player has set them.
func _show_keys() -> void:
	var key := Settings.key_name
	_key.text = "  %s  " % key.call("interact")
	_where.text = "[ %s ]  show it on the map" % key.call("show_map")
	_hint.text = "   ·   ".join(["Click and move the mouse to look", "%s %s %s %s walk" % ["move_forward", "move_left", "move_back", "move_right"].map(key),
		key.call("sprint") + " run", key.call("jump") + " jump", key.call("interact") + " talk or take", key.call("show_list") + (" notebook" if Pocket.awake else " list"), key.call("show_map") + " map"] + ([key.call("chew") + " chew"] if Pocket.awake else []) + [
		key.call("next_festival") + " next festival", key.call("fast_time") + " faster time", "Esc settings"])


func think(text: String) -> void:
	_thought.text = text
	if _thinking:
		_thinking.kill()
	_thinking = create_tween()
	_thinking.tween_property(_thought, "modulate:a", 1.0, 0.4)
	_thinking.tween_interval(1.6 + text.length() * 0.05)
	_thinking.tween_property(_thought, "modulate:a", 0.0, 0.8)


func _show_prompt(target: Interactable) -> void:
	_prompt.visible = target != null
	if target:
		_prompt_text.text = target.prompt + "  "
		_prompt.reset_size()


func _show_goal() -> void:
	_goal.text = QuestManager.goal()
	_goal.modulate = Color(1.0, 0.86, 0.45, 0.0)
	var show := create_tween()
	show.tween_property(_goal, "modulate:a", 1.0, 0.6)
	show.tween_property(_goal, "modulate", Color.WHITE, 2.0)


func _process(_delta: float) -> void:
	_hint.visible = not player or not player.locked
	_where.visible = _hint.visible and _goal.text != ""


func _show_now() -> void:
	_now.text = "%s   ·   %s%s%s" % [TimeManager.date(), TimeManager.clock(), "" if Festivals.current == Festivals.Festival.EVERYDAY else "   ·   " + Festivals.title(), "   ▸▸" if TimeManager.fast else ""]
