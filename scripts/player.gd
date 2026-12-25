extends CharacterBody2D
## Oyuncu: joystick yönüne doğru yumuşakça hızlanır, bırakınca yumuşakça durur.

## En yüksek hız (piksel/saniye).
@export var max_speed: float = 600.0
## Hızlanma ve yön değiştirme (piksel/saniye²). Küçük değer daha kaygan hissettirir.
@export var acceleration: float = 3000.0
## Joystick bırakılınca yavaşlama (piksel/saniye²).
@export var deceleration: float = 2400.0
@export var joystick: FloatingJoystick

# Görselin kapladığı alan. (0, 0) noktası karakterin ayaklarının ortasıdır.
const BODY_RECT := Rect2(-52, -236, 104, 240)


func _physics_process(delta: float) -> void:
	var direction := joystick.direction if joystick else Vector2.ZERO
	var rate := deceleration if direction.is_zero_approx() else acceleration
	velocity = velocity.move_toward(direction * max_speed, rate * delta)
	move_and_slide()
	_keep_on_screen()


# Şimdilik kamera yok: karakter ekranın dışına çıkıp kaybolmasın.
func _keep_on_screen() -> void:
	var clamped := position.clamp(-BODY_RECT.position, get_viewport_rect().size - BODY_RECT.end)
	if clamped.x != position.x:
		velocity.x = 0.0
	if clamped.y != position.y:
		velocity.y = 0.0
	position = clamped
