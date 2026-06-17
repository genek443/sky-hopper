extends CharacterBody2D

signal died

const JUMP_VELOCITY   := -1050.0
const SPRING_VELOCITY := -1680.0
const GRAVITY         := 2200.0
const MOVE_SPEED      := 320.0

var _screen_width: float
var is_dead := false

func _ready() -> void:
	_screen_width = get_viewport_rect().size.x

func _physics_process(delta: float) -> void:
	if is_dead:
		return

	velocity.y += GRAVITY * delta

	# Keyboard / tilt input (tilt via Input.get_accelerometer on device)
	var tilt := 0.0
	if OS.get_name() in ["Android", "iOS"]:
		tilt = -Input.get_accelerometer().x / 9.8
	else:
		tilt = Input.get_axis("move_left", "move_right")

	velocity.x = tilt * MOVE_SPEED

	move_and_slide()
	_wrap_horizontal()

func _wrap_horizontal() -> void:
	if position.x < -20:
		position.x = _screen_width + 20
	elif position.x > _screen_width + 20:
		position.x = -20

func jump() -> void:
	velocity.y = JUMP_VELOCITY
	$AnimationPlayer.play("jump") if has_node("AnimationPlayer") else null

func spring_jump() -> void:
	velocity.y = SPRING_VELOCITY

func die() -> void:
	if is_dead:
		return
	is_dead = true
	emit_signal("died")

func _draw() -> void:
	# Body
	draw_rect(Rect2(-22, -52, 44, 40), Color(0.22, 0.82, 0.38), true, 0.0, true)
	# Highlight
	draw_rect(Rect2(-18, -50, 16, 10), Color(1, 1, 1, 0.2), true)
	# Left eye white
	draw_circle(Vector2(-9, -36), 9.0, Color.WHITE)
	# Right eye white
	draw_circle(Vector2(9, -36), 9.0, Color.WHITE)
	# Left pupil
	draw_circle(Vector2(-7, -35), 5.5, Color(0.1, 0.1, 0.85))
	# Right pupil
	draw_circle(Vector2(11, -35), 5.5, Color(0.1, 0.1, 0.85))
	# Shine
	draw_circle(Vector2(-4, -38), 2.0, Color.WHITE)
	draw_circle(Vector2(14, -38), 2.0, Color.WHITE)
	# Left leg
	draw_rect(Rect2(-18, -12, 13, 20), Color(0.22, 0.82, 0.38), true)
	# Right leg
	draw_rect(Rect2(5, -12, 13, 20), Color(0.22, 0.82, 0.38), true)
	# Left foot
	draw_rect(Rect2(-22, 6, 20, 8), Color(0.82, 0.52, 0.12), true)
	# Right foot
	draw_rect(Rect2(3, 6, 20, 8), Color(0.82, 0.52, 0.12), true)
