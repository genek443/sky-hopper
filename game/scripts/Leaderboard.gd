extends Node

const BASE_URL = "https://skyhopper-api.eastus.azurecontainer.io"

signal scores_loaded(scores: Array)
signal score_submitted(rank: int)
signal request_failed(error: String)

func fetch_scores() -> void:
	var http = HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_fetch_complete.bind(http))
	var err = http.request(BASE_URL + "/scores?limit=10")
	if err != OK:
		emit_signal("request_failed", "Network error")
		http.queue_free()

func submit_score(player_name: String, score: int) -> void:
	var device_id = OS.get_unique_id()
	var body = JSON.stringify({
		"player_name": player_name,
		"score": score,
		"device_id": device_id
	})
	var headers = ["Content-Type: application/json"]
	var http = HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_submit_complete.bind(http))
	var err = http.request(BASE_URL + "/scores", headers, HTTPClient.METHOD_POST, body)
	if err != OK:
		emit_signal("request_failed", "Network error")
		http.queue_free()

func _on_fetch_complete(result: int, _code: int, _headers: PackedStringArray, body: PackedByteArray, http: HTTPRequest) -> void:
	http.queue_free()
	if result != HTTPRequest.RESULT_SUCCESS:
		emit_signal("request_failed", "Request failed")
		return
	var json = JSON.new()
	if json.parse(body.get_string_from_utf8()) != OK:
		emit_signal("request_failed", "Parse error")
		return
	var data = json.get_data()
	emit_signal("scores_loaded", data.get("scores", []))

func _on_submit_complete(result: int, _code: int, _headers: PackedStringArray, body: PackedByteArray, http: HTTPRequest) -> void:
	http.queue_free()
	if result != HTTPRequest.RESULT_SUCCESS:
		emit_signal("request_failed", "Submit failed")
		return
	var json = JSON.new()
	if json.parse(body.get_string_from_utf8()) != OK:
		emit_signal("request_failed", "Parse error")
		return
	var data = json.get_data()
	emit_signal("score_submitted", data.get("player_rank", 0))
