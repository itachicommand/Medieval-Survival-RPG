extends Node
class_name WitchRumorSystem
signal rumor_started(victim: Dictionary, rumor_text: String)
signal newspaper_ready(article: String)
const SUSPECTS_PATH := "res://data/witch_suspects.json"
const MIN_DAYS_BETWEEN_RUMORS := 18
const DAILY_CHANCE := 0.02
var suspects: Array = []
func _ready() -> void:
	randomize()
	_load_suspects()
	GameState.day_changed.connect(_on_day_changed)
func _load_suspects() -> void:
	if not FileAccess.file_exists(SUSPECTS_PATH): return
	var file := FileAccess.open(SUSPECTS_PATH, FileAccess.READ)
	if file == null: return
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) == TYPE_DICTIONARY: suspects=parsed.get("suspects", [])
	if suspects.size() != 199: push_warning("A lista precisa conter exatamente 199 mulheres.")
func _on_day_changed(_day: int) -> void:
	try_trigger_daily_rumor()
func try_trigger_daily_rumor() -> void:
	if GameState.is_in_jail or suspects.size() != 199: return
	if GameState.day - GameState.last_witch_rumor_day < MIN_DAYS_BETWEEN_RUMORS: return
	if randf() >= DAILY_CHANCE: return
	var victim: Dictionary=suspects.pick_random()
	GameState.last_witch_rumor_day=GameState.day
	var rumor_text := "Você ouviu um boato: %s, %d anos, foi acusada de bruxaria." % [victim.get("name","Uma mulher"),int(victim.get("age",18))]
	rumor_started.emit(victim,rumor_text)
	var outcome := "ela foi queimada...." if randf() < 0.5 else "ela foi acusada injustamente... era uma inocente, e ninguém sabia."
	var article := "JORNAL DA VILA\\n%s, %d anos\\nAcusação: %s\\nDesfecho: %s" % [victim.get("name","Uma mulher"),int(victim.get("age",18)),rumor_text,outcome]
	newspaper_ready.emit(article)
	GameState.notification_requested.emit("A praça inteira está em pânico! Você ouviu o que disseram na praça?! Eu não saio de casa hoje nem a pau!")
	GameState.notification_requested.emit(article)
	var social = get_tree().get_first_node_in_group("social_system")
	if social: social.record_action("witch")
	GameState.save_game()
