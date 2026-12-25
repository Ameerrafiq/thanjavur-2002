class_name GroceryList
extends CanvasLayer
## The notebook. During the shopping it holds Amma's list, later what Arjun has found out. What is in the bag gets crossed out. [L] shows and hides it.

const NOTES := {"Milk packet": "Milk – 1 packet", "Coriander": "Coriander – 1 bunch, fresh!", "Mysore pak": "Mysore pak – 250 g"}
const SIZE := Vector2(330, 330)

var _page := Control.new()
var _open := false
var _pencil := 0.0
var _font := Paper.handwriting()  # kept, because a drawing does not hold on to its font


func _ready() -> void:
	layer = 4
	add_child(_page)
	_page.custom_minimum_size = SIZE
	_page.size = SIZE
	_page.pivot_offset = SIZE / 2
	_page.rotation = deg_to_rad(3.0)
	_page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_page.draw.connect(_draw_page)
	_page.hide()
	QuestManager.item_taken.connect(func(_item: String) -> void: peek())
	get_viewport().size_changed.connect(_settle)


func is_open() -> bool:
	return _open


func toggle() -> void:
	if _open:
		close()
	else:
		open()


func open() -> void:
	_open = true
	_page.show()
	_settle()
	_page.modulate.a = 0.0
	var move := create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var goal := _page.position
	_page.position = goal + Vector2(120, 40)
	move.tween_property(_page, "position", goal, 0.45)
	move.tween_property(_page, "modulate:a", 1.0, 0.25)
	EventBus.play("paper")


func close() -> void:
	_open = false
	var move := create_tween()
	move.tween_property(_page, "modulate:a", 0.0, 0.25)
	move.tween_callback(func() -> void: _page.visible = _open)


## Shows the list for a moment while the pencil crosses something out.
func peek() -> void:
	if not _open:
		open()
	_pencil = 0.0
	var draw := create_tween()
	draw.tween_interval(0.5)
	draw.tween_method(func(value: float) -> void:
		_pencil = value
		_page.queue_redraw(), 0.0, 1.0, 0.45)
	draw.tween_interval(2.0)
	draw.tween_callback(close)


func _settle() -> void:
	_page.queue_redraw()
	_page.position = Vector2(_page.get_viewport_rect().size.x - SIZE.x - 46, 60)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("show_list") and QuestManager.step > QuestManager.Step.AMMA:
		toggle()


func _draw_page() -> void:
	if QuestManager.step > QuestManager.Step.HOME:
		_draw_notes()
		return
	_page.draw_rect(Rect2(Vector2(7, 9), SIZE), Color(0, 0, 0, 0.25))
	_page.draw_rect(Rect2(Vector2.ZERO, SIZE), Color(0.97, 0.95, 0.86))
	for i in 10:
		_page.draw_line(Vector2(0, 62 + i * 28), Vector2(SIZE.x, 62 + i * 28), Color(0.45, 0.62, 0.82, 0.45), 1.0)
	_page.draw_line(Vector2(46, 0), Vector2(46, SIZE.y), Color(0.85, 0.35, 0.35, 0.6), 1.5)
	for i in 9:  # torn from the notebook
		_page.draw_circle(Vector2(14 + i * 37.5, 3), 5.0, Color(0.25, 0.16, 0.10, 0.35))
	var ink := Color(0.12, 0.18, 0.50)
	_page.draw_string(_font, Vector2(60, 56), "Maligai kadai", HORIZONTAL_ALIGNMENT_LEFT, -1, 25, ink)
	for i in QuestManager.ITEMS.size():
		var item := QuestManager.ITEMS[i]
		var at := Vector2(60, 110 + i * 56)
		_page.draw_string(_font, at, NOTES[item], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, ink)
		if item in QuestManager.bag:
			var share := _pencil if item == QuestManager.bag[-1] else 1.0
			var wide := _font.get_string_size(NOTES[item], HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 12
			var line := PackedVector2Array()
			for k in 13:
				line.append(at + Vector2(-6 + wide * share * k / 12.0, -7 + sin(k * 1.9 + i) * 2.2))
			_page.draw_polyline(line, Color(0.70, 0.12, 0.10), 2.6, true)
	_page.draw_string(_font, Vector2(76, 292), "Come home before dark!  – Amma", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, ink)


## The newest notes on two pages' height, newest last.
func _draw_notes() -> void:
	const WIDE := 430.0
	var lines: Array[PackedStringArray] = []
	var high := 74.0
	var first := Pocket.notes.size()
	while first > 0:
		var part := _wrapped("– " + Pocket.notes[first - 1], WIDE - 84.0)
		if high + part.size() * 25.0 + 8.0 > 600.0:
			break
		first -= 1
		high += part.size() * 25.0 + 8.0
		lines.push_front(part)
	var left := SIZE.x - WIDE
	var ink := Color(0.12, 0.18, 0.50)
	_page.draw_rect(Rect2(Vector2(left + 7, 9), Vector2(WIDE, maxf(high + 20, 200))), Color(0, 0, 0, 0.25))
	_page.draw_rect(Rect2(Vector2(left, 0), Vector2(WIDE, maxf(high + 20, 200))), Color(0.97, 0.95, 0.86))
	_page.draw_line(Vector2(left + 40, 0), Vector2(left + 40, maxf(high + 20, 200)), Color(0.85, 0.35, 0.35, 0.6), 1.5)
	_page.draw_string(_font, Vector2(left + 56, 44), "What I know", HORIZONTAL_ALIGNMENT_LEFT, -1, 25, ink)
	var y := 80.0
	if lines.is_empty():
		_page.draw_string(_font, Vector2(left + 56, y), "Nothing yet.", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, ink)
	for part in lines:
		for line in part:
			_page.draw_string(_font, Vector2(left + 56, y), line, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, ink)
			y += 25.0
		y += 8.0


func _wrapped(text: String, wide: float) -> PackedStringArray:
	var made := PackedStringArray()
	var line := ""
	for word in text.split(" "):
		if line and _font.get_string_size(line + " " + word, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x > wide:
			made.append(line)
			line = "   " + word
		else:
			line = word if not line else line + " " + word
	made.append(line)
	return made
