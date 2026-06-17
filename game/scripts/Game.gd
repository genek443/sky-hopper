extends Node2D

const PLATFORM_SCENE = preload("res://scenes/Platform.tscn")
const VIEWPORT_W    := 390.0
const VIEWPORT_H    := 844.0
const BASE_GAP      := 112.0
const MAX_GAP_BONUS := 65.0
const PREGEN_AHEAD  := 1100.0
const DEATH_MARGIN  := 120.0

var _score          := 0
var _highest_y      := 0.0   # most upward position reached (smallest Y)
var _next_spawn_y   := 0.0
var _platforms      : Array  = []
var _game_over      := false

@onready var _player     : CharacterBody2D = $Player
@onready var _camera     : Camera2D        = $Camera2D
@onready var _score_lbl  : Label           = $HUD/ScoreLabel
@onready var _alt_lbl    : Label           = $HUD/AltLabel
@onready var _bg         : ColorRect       = $Background

func _ready() -> void:
	_player.died.connect(_on_player_died)
	_highest_y = _player.position.y
	_camera.position.y = _player.position.y
	_spawn_initial_platforms()

func _physics_process(delta: float) -> void:
	if _game_over:
		return

	_update_camera()
	_update_score()
	_generate_platforms()
	_cull_platforms()
	_check_death()
	_update_bg()

# ── Camera ──────────────────────────────────────────────────────────────────

func _update_camera() -> void:
	if _player.position.y < _highest_y:
		_highest_y = _player.position.y
	var target_y = _highest_y + VIEWPORT_H * 0.38
	_camera.position.y = lerp(_camera.position.y, target_y, 0.10)

# ── Score ────────────────────────────────────────────────────────────────────

func _update_score() -> void:
	var new_score = int((-_highest_y + VIEWPORT_H * 0.85) / 5.5)
	new_score = max(new_score, 0)
	if new_score > _score:
		_score = new_score
		_score_lbl.text = str(_score)
		_alt_lbl.text   = str(_score / 10) + " m"
		if _score % 500 == 0 and _score > 0:
			var tw = create_tween()
			tw.tween_property(_score_lbl, "scale", Vector2(1.4, 1.4), 0.08)
			tw.tween_property(_score_lbl, "scale", Vector2(1.0, 1.0), 0.08)

# ── Platform generation ───────────────────────────────────────────────────────

func _spawn_initial_platforms() -> void:
	# Guaranteed normal platform right under player
	var start := _spawn_platform(_player.position.x, _player.position.y + 80.0, Platform.Type.NORMAL)
	_platforms.append(start)
	_next_spawn_y = _player.position.y + 80.0 - BASE_GAP

	_generate_platforms()

func _generate_platforms() -> void:
	var top = _camera.position.y - PREGEN_AHEAD
	while _next_spawn_y > top:
		var progress  = clampf(float(_score) / 3000.0, 0.0, 1.0)
		var gap       = BASE_GAP + MAX_GAP_BONUS * progress + randf_range(-12, 12)
		var x         = randf_range(50.0, VIEWPORT_W - 50.0)
		var ptype     = _random_type(progress)
		var p         = _spawn_platform(x, _next_spawn_y, ptype)
		_platforms.append(p)
		_next_spawn_y -= gap

func _spawn_platform(x: float, y: float, ptype: Platform.Type) -> StaticBody2D:
	var p = PLATFORM_SCENE.instantiate()
	p.type = ptype
	p.position = Vector2(x, y)
	if ptype == Platform.Type.MOVING:
		p._bounds = Vector2(55.0, VIEWPORT_W - 55.0)
		p._move_dir = [-1.0, 1.0].pick_random()
	add_child(p)
	return p

func _random_type(progress: float) -> Platform.Type:
	var r := randf()
	if progress > 0.15 and r < 0.20:
		return Platform.Type.MOVING
	if progress > 0.35 and r < 0.38:
		return Platform.Type.CRUMBLING
	return Platform.Type.NORMAL

func _cull_platforms() -> void:
	var cutoff = _camera.position.y + VIEWPORT_H
	_platforms = _platforms.filter(func(p):
		if p.position.y > cutoff:
			p.queue_free()
			return false
		return true
	)

# ── Collision (manual check) ──────────────────────────────────────────────────

func _physics_process_collision() -> void:
	pass  # handled in _check_landing below

func _process(_delta: float) -> void:
	if _game_over:
		return
	_check_landing()

func _check_landing() -> void:
	if _player.velocity.y <= 0:
		return
	var feet_y = _player.position.y + 14.0
	for p in _platforms:
		if p._broken if p.has_method("_broken") else false:
			continue
		var dx = abs(_player.position.x - p.position.x)
		var dy = feet_y - p.position.y
		if dx < 46.0 and dy >= -4.0 and dy <= 14.0:
			p.on_player_landed()
			_player.jump()
			break

# ── Death ────────────────────────────────────────────────────────────────────

func _check_death() -> void:
	if _player.position.y > _camera.position.y + VIEWPORT_H / 2 + DEATH_MARGIN:
		_player.die()

func _on_player_died() -> void:
	_game_over = true
	GameState.save_score(_score)
	await get_tree().create_timer(0.6).timeout
	var scene = load("res://scenes/GameOver.tscn").instantiate()
	scene.final_score = _score
	get_tree().root.add_child(scene)
	queue_free()

# ── Background ────────────────────────────────────────────────────────────────

func _update_bg() -> void:
	var t = clampf(-_highest_y / (VIEWPORT_H * 25.0), 0.0, 1.0)
	var r = lerp(0.05, 0.02, t)
	var g = lerp(0.05, 0.02, t)
	var b = lerp(0.22, 0.06, t)
	_bg.color = Color(r, g, b)
