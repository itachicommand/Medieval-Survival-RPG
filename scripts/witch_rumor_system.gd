extends Node
class_name WitchRumorSystem

signal rumor_started(victim: Dictionary, rumor_text: String)

const SUSPECTS_PATH := "res://data/witch_suspects.json"
const MIN_DAYS_BETWEEN_RUMORS := 18
const DAILY_CHANCE := 0.02

var last_rumor_day := -MIN_DAYS_BETWEEN_RUMORS
var suspects: Array = []

func _ready() -> void:
	_load_suspects()

func _load_suspects() -> void:
	if not FileAccess.file_exists(SUSPECTS_PATH):
		push_warning("Lista de suspeitas de bruxaria não encontrada.")
		return
	var file := FileAccess.open(SUSPECTS_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) == TYPE_DICTIONARY:
		suspects = parsed.get("suspects", [])

func try_trigger_daily_rumor() -> void:
	if suspects.size() != 199:
		push_warning("A lista de NPCs precisa conter exatamente 199 mulheres.")
		return
	if GameState.day - last_rumor_day < MIN_DAYS_BETWEEN_RUMORS:
		return
	if randf() >= DAILY_CHANCE:
		return
	var victim: Dictionary = suspects.pick_random()
	last_rumor_day = GameState.day
	var text := "Você ouviu um boato: %s, %d anos, foi acusada de bruxaria." % [victim.get("name", "Uma mulher"), int(victim.get("age", 18))]
	rumor_started.emit(victim, text)
	GameState.notification_requested.emit(text)
