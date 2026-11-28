extends Node
class_name NPCDialogueSystem

const MAX_EXCHANGES := 2000
const BANK_PATH := "res://data/dialogue_bank.json"

var exchange_count := 0
var current_npc_name := "Moradora"
var mood := 0
var last_topic := "neutral"
var accusation_used := false
var dialogue_bank: Dictionary = {}
var category_counts := {"neutral": 0, "positive": 0, "negative": 0, "accusation": 0}

var negative_options := [
	"Não enche a paciência.",
	"Isso não é problema meu.",
	"Você fala demais.",
	"Tanto faz, não me importo."
]
var neutral_options := [
	"Como está a vila hoje?",
	"Você mora por aqui?",
	"O que costuma fazer durante o dia?",
	"Sabe de alguma novidade?"
]
var positive_options := [
	"Você parece muito simpática.",
	"Adorei conversar com você.",
	"Espero que seu dia seja ótimo.",
	"Posso te fazer companhia?"
]
var accusation_options := [
	"Estão dizendo que você é uma bruxa.",
	"Acho que você roubou alguém.",
	"Você está escondendo alguma coisa.",
	"Quero ouvir sua versão."
]

func _ready() -> void:
	var file := FileAccess.open(BANK_PATH, FileAccess.READ)
	if file == null:
		push_error("Não foi possível abrir o banco de diálogos: " + BANK_PATH)
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		dialogue_bank = parsed
	else:
		push_error("O banco de diálogos está em formato inválido.")

func begin(npc_name: String) -> Dictionary:
	current_npc_name = npc_name
	var saved: Dictionary = GameState.dialogue_progress.get(npc_name, {})
	exchange_count = int(saved.get("exchange_count", 0))
	mood = int(saved.get("mood", 0))
	last_topic = str(saved.get("last_topic", "neutral"))
	accusation_used = bool(saved.get("accusation_used", false))
	category_counts = saved.get("category_counts", {"neutral": 0, "positive": 0, "negative": 0, "accusation": 0}).duplicate()
	return {
		"npc": "%s: Olá. Você queria conversar comigo?" % current_npc_name,
		"options": neutral_options.duplicate(),
		"category": "Neutra"
	}

func respond(category: String, option_index: int) -> Dictionary:
	if exchange_count >= MAX_EXCHANGES:
		return {
			"npc": "%s: Acho que já conversamos bastante por hoje. Até mais." % current_npc_name,
			"options": [],
			"ended": true
		}

	var options: Array = neutral_options
	var bank_key := "neutral"
	match category:
		"Negativa":
			options = negative_options
			bank_key = "negative"
			mood -= 1
		"Positiva":
			options = positive_options
			bank_key = "positive"
			mood += 1
		"Acusa":
			options = accusation_options
			bank_key = "accusation"
		_:
			options = neutral_options
			bank_key = "neutral"

	var chosen := str(options[clampi(option_index, 0, options.size() - 1)])
	exchange_count += 1
	last_topic = category
	var reply := _npc_reply(category, chosen, bank_key)
	var ended := category == "Negativa" and mood <= -3
	var next_options: Array = [] if ended else _options_for_mood()
	GameState.dialogue_progress[current_npc_name] = {
		"exchange_count": exchange_count,
		"mood": mood,
		"last_topic": last_topic,
		"accusation_used": accusation_used,
		"category_counts": category_counts.duplicate()
	}
	GameState.save_game()
	return {
		"npc": "%s: %s" % [current_npc_name, reply],
		"options": next_options,
		"ended": ended,
		"count": exchange_count
	}

func _npc_reply(category: String, chosen: String, bank_key: String) -> String:
	if category == "Acusa":
		if chosen.contains("bruxa"):
			accusation_used = true
			return "NÃO! Por favor, pare com isso! Eu não sou uma bruxa! Você vai arruinar minha vida!"
		if chosen.contains("roubou"):
			return "Como ousa me chamar de ladra?! Vá embora, seu mal-educado! @!?#!"
		return _next_scripted_line("accusation")
	if category == "Negativa" and mood <= -3:
		return "Chega! Não quero mais falar com você. Vá embora!"
	return _next_scripted_line(bank_key)

func _next_scripted_line(bank_key: String) -> String:
	var lines: Array = dialogue_bank.get(bank_key, [])
	if lines.is_empty():
		return "Não sei bem o que responder. Podemos conversar sobre outra coisa?"
	var index: int = int(category_counts.get(bank_key, 0))
	category_counts[bank_key] = index + 1
	return str(lines[index % lines.size()])

func _options_for_mood() -> Array:
	if mood <= -3:
		return []
	if mood >= 2:
		return positive_options.duplicate()
	return neutral_options.duplicate()
