class_name Deduction
extends CanvasLayer
## The page of the notebook where Arjun puts the clues together. The keys to walk choose an answer, [E] writes it down.

signal solved

## The question, three answers, which one is right, and what he thinks when it is wrong.
const QUESTIONS: Array[Array] = [
	["When does he come?", ["At half past four, like the star", "At nine, when the power is cut", "On Sundays, after the temple bell"], 1, "No. Look at the clock of all three evenings."],
	["What does he do first?", ["He breaks the lock", "He puts out the lamp", "He looks for a mirror and combs his hair"], 2, "No. Every time, he asks for one thing first."],
	["And on the day before?", ["The portrait hangs at Kalai Studio", "Murugesan sells a comb", "Lakshmi sneezes"], 0, "No. What did all three tell me proudly?"],
	["Then who is it?", ["Murugesan the barber", "Selvam the radio man", "Sundar of Kalai Studio"], 2, "No. He was in the cell, or he is dead."],
]

var at := 0
var chosen := 0

var _box := Paper.panel(Color(0.96, 0.94, 0.84, 0.98), 40, 6)
var _question := Paper.label("", 34, Color(0.14, 0.20, 0.52), Paper.handwriting())
var _answers: Array[Label] = []
var _remark := Paper.label("", 20, Paper.RED, Paper.handwriting())
var _keys := Paper.label("", 15, Paper.INK.lightened(0.3))


func _ready() -> void:
	layer = 6
	add_child(_box)
	_box.custom_minimum_size = Vector2(720, 0)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	_box.add_child(column)
	column.add_child(Paper.label("What I know", 20, Paper.RED, Paper.handwriting()))
	column.add_child(_question)
	for i in 3:
		var answer := Paper.label("", 26, Paper.INK, Paper.handwriting())
		_answers.append(answer)
		column.add_child(answer)
	column.add_child(_remark)
	column.add_child(_keys)
	_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_box.grow_vertical = Control.GROW_DIRECTION_BOTH
	hide()


## Wait for it with await.
func ask() -> void:
	at = 0
	chosen = 0
	_remark.text = " "
	EventBus.play("paper")
	_write()
	show()
	_box.reset_size()
	_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	await solved
	hide()


func _write() -> void:
	_question.text = QUESTIONS[at][0]
	for i in 3:
		_answers[i].text = ("▸  " if i == chosen else "    ") + (QUESTIONS[at][1][i] as String)
		_answers[i].modulate.a = 1.0 if i == chosen else 0.6
	_keys.text = "%s  %s  choose        %s  write it down" % [Settings.key_name("move_forward"), Settings.key_name("move_back"), Settings.key_name("interact")]


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("move_forward") or event.is_action_pressed("move_back"):
		chosen = posmod(chosen + (1 if event.is_action_pressed("move_back") else -1), 3)
	elif event.is_action_pressed("interact"):
		if chosen != QUESTIONS[at][2]:
			_remark.text = QUESTIONS[at][3]
			EventBus.play("wood", Vector3.INF, 0.5)
		else:
			_remark.text = " "
			EventBus.play("paper", Vector3.INF, 0.7)
			chosen = 0
			at += 1
			if at == QUESTIONS.size():
				at = 0
				get_viewport().set_input_as_handled()
				solved.emit()
				return
	else:
		return
	get_viewport().set_input_as_handled()
	_write()
