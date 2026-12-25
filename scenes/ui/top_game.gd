class_name TopGame
extends CanvasLayer
## The pambaram game: hold [E] to wind the string and pull, let go when the mark is in the green part.
## The better the moment, the longer the top spins. Three throws. [Q] leaves.

signal thrown(quality: float)
signal finished(best: float)

const THROWS := 3
const WIDE := 460.0

var playing := false
var quality := 0.0
## Middle and half width of the green part, 0 to 1.
var zone := Vector2(0.7, 0.10)

var _bar := Control.new()
var _text := Paper.caption("", 21)
var _mark := 0.0
var _holding := false
var _throw := 0
var _best := 0.0
var _wait := 0.0


func _ready() -> void:
	layer = 5
	add_child(_text)
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 128)
	_text.grow_horizontal = Control.GROW_DIRECTION_BOTH
	add_child(_bar)
	_bar.custom_minimum_size = Vector2(WIDE, 34)
	_bar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 78)
	_bar.draw.connect(_draw_bar)
	hide()


func start() -> void:
	playing = true
	_throw = 0
	_best = 0.0
	show()
	_next_throw()


func leave() -> void:
	if not playing:
		return
	playing = false
	_holding = false
	hide()
	finished.emit(_best)


## How good a release at this place is, 0 to 1.
func judge(mark: float) -> float:
	return clampf(1.0 - maxf(0.0, absf(mark - zone.x) - zone.y * 0.35) / (zone.y * 2.2), 0.0, 1.0)


func _next_throw() -> void:
	_throw += 1
	_mark = 0.0
	_holding = false
	zone = Vector2([0.66, 0.78, 0.55][_throw - 1], [0.12, 0.09, 0.065][_throw - 1])
	_text.text = "Throw %d of %d   ·   hold %s to wind the string, let go in the green   ·   %s to stop" % [_throw, THROWS, Settings.key_name("interact"), Settings.key_name("leave_game")]


func _process(delta: float) -> void:
	if not playing:
		return
	if _wait > 0.0:
		_wait -= delta
		if _wait <= 0.0:
			if _throw >= THROWS:
				leave()
			else:
				_next_throw()
	elif _holding:
		_mark += delta * (0.62 + 0.16 * _throw)
		if _mark >= 1.0:  # held too long: the string slips
			_mark = 1.0
			_release()
	_bar.queue_redraw()


func _release() -> void:
	_holding = false
	quality = judge(_mark)
	_best = maxf(_best, quality)
	_text.text = "Perfect! It sings!" if quality > 0.95 else "Good spin!" if quality > 0.6 else "It wobbles..." if quality > 0.2 else "Aiyo, it fell over"
	_wait = 1.6 + quality * 3.2
	thrown.emit(quality)


func _unhandled_input(event: InputEvent) -> void:
	if not playing:
		return
	if event.is_action_pressed("leave_game"):
		get_viewport().set_input_as_handled()
		leave()
	elif event.is_action("interact") and not event.is_echo():
		get_viewport().set_input_as_handled()
		if event.is_pressed() and _wait <= 0.0:
			_holding = true
		elif not event.is_pressed() and _holding:
			_release()


func _draw_bar() -> void:
	var box := StyleBoxFlat.new()
	box.set_corner_radius_all(16)
	box.bg_color = Color(0.20, 0.12, 0.08, 0.85)
	_bar.draw_style_box(box, Rect2(0, 0, WIDE, 34))
	box.bg_color = Color(0.86, 0.62, 0.22, 0.55)
	_bar.draw_style_box(box, Rect2((zone.x - zone.y * 1.9) * WIDE, 5, zone.y * 3.8 * WIDE, 24))
	box.bg_color = Color(0.36, 0.68, 0.30)
	_bar.draw_style_box(box, Rect2((zone.x - zone.y) * WIDE, 5, zone.y * 2.0 * WIDE, 24))
	_bar.draw_rect(Rect2(_mark * (WIDE - 8), -5, 8, 44), Paper.CREAM)
