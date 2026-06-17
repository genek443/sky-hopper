extends Control

var final_score: int = 0

func _ready() -> void:
	$ScoreLabel.text = str(final_score)

	var best = GameState.high_score
	if final_score >= best:
		$NewHighScore.visible = true
		$BestLabel.visible    = false
	else:
		$NewHighScore.visible = false
		$BestLabel.text       = "Best: " + str(best)

	var saved_name = GameState.player_name
	if saved_name != "":
		$NameInput.text = saved_name

	$PlayAgainButton.pressed.connect(_on_play_again)
	$MenuButton.pressed.connect(_on_menu)
	$SubmitButton.pressed.connect(_on_submit)
	Leaderboard.score_submitted.connect(_on_submitted)
	Leaderboard.request_failed.connect(_on_submit_fail)

func _on_play_again() -> void:
	queue_free()
	get_tree().change_scene_to_file("res://scenes/Game.tscn")

func _on_menu() -> void:
	queue_free()
	get_tree().change_scene_to_file("res://scenes/Menu.tscn")

func _on_submit() -> void:
	var name = $NameInput.text.strip_edges().left(16)
	if name.is_empty():
		$StatusLabel.text = "Enter your name first!"
		return
	GameState.save_player_name(name)
	$SubmitButton.disabled = true
	$StatusLabel.text = "Submitting…"
	Leaderboard.submit_score(name, final_score)

func _on_submitted(rank: int) -> void:
	$StatusLabel.text = "✓ You're ranked #%d!" % rank if rank > 0 else "✓ Score submitted!"
	$SubmitButton.disabled = true

func _on_submit_fail(err: String) -> void:
	$StatusLabel.text = "⚠ " + err
	$SubmitButton.disabled = false
