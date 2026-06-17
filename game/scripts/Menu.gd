extends Control

func _ready() -> void:
	$BestScore.text = "Best: " + str(GameState.high_score) if GameState.high_score > 0 else ""
	_spawn_stars()
	$PlayButton.pressed.connect(_on_play)
	$LeaderboardButton.pressed.connect(_on_leaderboard)

func _spawn_stars() -> void:
	for i in 100:
		var star = ColorRect.new()
		var sz   = randf_range(1.5, 4.0)
		star.size          = Vector2(sz, sz)
		star.color         = Color(1, 1, 1, randf_range(0.3, 1.0))
		star.position      = Vector2(randf_range(0, 390), randf_range(0, 844))
		star.mouse_filter  = Control.MOUSE_FILTER_IGNORE
		$StarLayer.add_child(star)
		var tw = star.create_tween().set_loops()
		tw.tween_property(star, "modulate:a", randf_range(0.1, 0.4), randf_range(0.8, 2.0))
		tw.tween_property(star, "modulate:a", 1.0, randf_range(0.8, 2.0))

func _on_play() -> void:
	get_tree().change_scene_to_file("res://scenes/Game.tscn")

func _on_leaderboard() -> void:
	$LeaderboardPanel.visible = true
	$LeaderboardPanel/LoadingLabel.visible = true
	$LeaderboardPanel/ScoreList.visible    = false
	Leaderboard.scores_loaded.connect(_on_scores_loaded, CONNECT_ONE_SHOT)
	Leaderboard.request_failed.connect(_on_lb_fail, CONNECT_ONE_SHOT)
	Leaderboard.fetch_scores()

func _on_scores_loaded(scores: Array) -> void:
	$LeaderboardPanel/LoadingLabel.visible = false
	var list = $LeaderboardPanel/ScoreList
	list.visible = true
	for child in list.get_children():
		child.queue_free()
	var medals = ["🥇", "🥈", "🥉"]
	for i in scores.size():
		var entry = scores[i]
		var lbl   = Label.new()
		lbl.text       = "%s  %s  —  %d" % [medals[i] if i < 3 else str(i+1)+".", entry.get("player_name","?"), entry.get("score",0)]
		lbl.add_theme_font_size_override("font_size", 17 if i < 3 else 15)
		lbl.add_theme_color_override("font_color", Color(1,0.85,0.2) if i == 0 else Color.WHITE)
		list.add_child(lbl)

func _on_lb_fail(_err: String) -> void:
	$LeaderboardPanel/LoadingLabel.text = "Could not load scores"

func _on_close_leaderboard() -> void:
	$LeaderboardPanel.visible = false
