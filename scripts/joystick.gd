class_name FloatingJoystick
extends Control
## Yüzen sanal joystick: ekranda basılan yerde belirir, parmak kalkınca kaybolur.
## Yönü okumak için: joystick.direction (uzunluğu 0 ile 1 arasında).

## Parmağın merkezden en fazla ne kadar uzaklaşınca tam hız vereceği (piksel).
@export var radius: float = 140.0
## Bu orandan küçük sürüklemeler yok sayılır (titremeyi önler).
@export_range(0.0, 0.9) var dead_zone: float = 0.1
## Kapatılırsa joystick basılıyken de tamamen görünmez olur.
@export var show_while_pressed: bool = true

var direction: Vector2 = Vector2.ZERO

var _touch_index: int = -1
var _center: Vector2 = Vector2.ZERO
var _knob: Vector2 = Vector2.ZERO


# _unhandled_input: ileride eklenecek butonlara basmak joystick'i tetiklemez.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch := make_input_local(event) as InputEventScreenTouch
		if touch.pressed and _touch_index == -1:
			_press(touch.index, touch.position)
		elif not touch.pressed and touch.index == _touch_index:
			_release()
	elif event is InputEventScreenDrag and event.index == _touch_index:
		_drag((make_input_local(event) as InputEventScreenDrag).position)


func _notification(what: int) -> void:
	# Uygulama arka plana geçerse parmak kalkmış say, karakter kendi kendine yürümesin.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		_release()


func _press(index: int, at: Vector2) -> void:
	_touch_index = index
	_center = at
	_drag(at)


func _drag(to: Vector2) -> void:
	_knob = (to - _center).limit_length(radius)
	var strength := _knob.length() / radius
	if strength <= dead_zone:
		direction = Vector2.ZERO
	else:
		direction = _knob.normalized() * inverse_lerp(dead_zone, 1.0, strength)
	queue_redraw()


func _release() -> void:
	_touch_index = -1
	direction = Vector2.ZERO
	queue_redraw()


func _draw() -> void:
	if _touch_index == -1 or not show_while_pressed:
		return
	draw_circle(_center, radius, Color(1, 1, 1, 0.15))
	draw_circle(_center + _knob, radius * 0.4, Color(1, 1, 1, 0.45))
