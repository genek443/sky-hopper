extends StaticBody2D

enum Type { NORMAL, MOVING, CRUMBLING }

const WIDTH  := 82.0
const HEIGHT := 16.0

@export var type: Type = Type.NORMAL

var _broken   := false
var _move_dir := 1.0
var _bounds   := Vector2(60.0, 330.0)

const MOVE_SPEED := 95.0
const COLORS := {
	Type.NORMAL:    Color(0.20, 0.85, 0.35),
	Type.MOVING:    Color(0.20, 0.55, 1.00),
	Type.CRUMBLING: Color(0.95, 0.55, 0.15),
}

func _physics_process(delta: float) -> void:
	if type == Type.MOVING:
		position.x += _move_dir * MOVE_SPEED * delta
		if position.x > _bounds.y:
			_move_dir = -1.0
		elif position.x < _bounds.x:
			_move_dir = 1.0

func on_player_landed() -> void:
	if type == Type.CRUMBLING and not _broken:
		_broken = true
		$CollisionShape2D.set_deferred("disabled", true)
		var tween = create_tween()
		tween.tween_property(self, "modulate:a", 0.0, 0.22)
		tween.tween_callback(queue_free)

func _draw() -> void:
	var color = COLORS.get(type, Color.WHITE)
	var rect  = Rect2(-WIDTH/2, -HEIGHT/2, WIDTH, HEIGHT)
	# Body
	draw_rect(rect, color, true)
	# Top highlight
	draw_rect(Rect2(-WIDTH/2 + 4, -HEIGHT/2 + 2, WIDTH - 8, HEIGHT * 0.38), Color(1,1,1,0.30), true)
	# Bottom shadow
	draw_rect(Rect2(-WIDTH/2 + 2, HEIGHT*0.1, WIDTH - 4, HEIGHT * 0.32), Color(0,0,0,0.22), true)

	if type == Type.MOVING:
		# Arrow indicators
		var pts_l = PackedVector2Array([Vector2(-WIDTH/2+6, 0), Vector2(-WIDTH/2+14, -5), Vector2(-WIDTH/2+14, 5)])
		var pts_r = PackedVector2Array([Vector2(WIDTH/2-6, 0), Vector2(WIDTH/2-14, -5), Vector2(WIDTH/2-14, 5)])
		draw_colored_polygon(pts_l, Color(1,1,1,0.55))
		draw_colored_polygon(pts_r, Color(1,1,1,0.55))

	if type == Type.CRUMBLING:
		# Crack lines
		draw_line(Vector2(-10, -HEIGHT/2), Vector2(-4, HEIGHT/2), Color(0,0,0,0.28), 1.5)
		draw_line(Vector2(8, -HEIGHT/2),  Vector2(2, HEIGHT/2),  Color(0,0,0,0.28), 1.5)
