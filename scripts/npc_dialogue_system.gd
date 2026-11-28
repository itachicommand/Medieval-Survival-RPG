extends Node
class_name NPCDialogueSystem

const MAX_EXCHANGES := 2000
var exchange_count := 0
var current_npc_name := "Moradora"
var mood := 0
var last_topic := "neutral"
var accusation_used := false

var negative_lines := [
	"Você sempre fala assim com as pessoas?","Não gostei nem um pouco disso.","Que comentário cruel. Você nem me conhece.",
	"Está tentando me provocar?","Isso foi desnecessário."
]
var neutral_lines := [
	"Entendo. E o que mais você gostaria de saber?","Interessante... nunca pensei nisso.",
	"Talvez você tenha razão. Como foi seu dia?","A vila anda cheia de novidades.",
	"Não sei bem o que responder, mas estou ouvindo."
]
var positive_lines := [
	"Que gentil da sua parte!","Gosto de conversar com alguém educado.",
	"Você conseguiu melhorar meu dia.","Hahaha! Você é divertido.",
	"É bom encontrar alguém tão atencioso."
]
var negative_options := [
	"Não enche a paciência.","Isso não é problema meu.","Você fala demais.","Tanto faz, não me importo."
]
var neutral_options := [
	"Como está a vila hoje?","Você mora por aqui?","O que costuma fazer durante o dia?","Sabe de alguma novidade?"
]
var positive_options := [
	"Você parece muito simpática.","Adorei conversar com você.","Espero que seu dia seja ótimo.","Posso te fazer companhia?"
]
var accusation_options := [
	"Estão dizendo que você é uma bruxa.","Acho que você roubou alguém.","Você está escondendo alguma coisa.","Quero ouvir sua versão."
]

func begin(npc_name: String) -> Dictionary:
	current_npc_name = npc_name
	exchange_count = 0
	mood = 0
	last_topic = "neutral"
	accusation_used = false
	return {"npc": "%s: Olá. Você queria conversar comigo?" % current_npc_name, "options": neutral_options.duplicate(), "category": "Neutra"}

func respond(category: String, option_index: int) -> Dictionary:
	if exchange_count >= MAX_EXCHANGES:
		return {"npc": "%s: Acho que já conversamos bastante por hoje. Até mais." % current_npc_name, "options": [], "ended": true}
	var options: Array = neutral_options
	match category:
		"Negativa":
			options = negative_options
			mood -= 1
		"Positiva":
			options = positive_options
			mood += 1
		"Acusa":
			options = accusation_options
		_:
			options = neutral_options
	var chosen := str(options[clampi(option_index, 0, options.size()-1)])
	exchange_count += 1
	last_topic = category
	var reply := _npc_reply(category, chosen)
	var next_options: Array = _options_for_mood()
	return {"npc": "%s: %s" % [current_npc_name, reply], "options": next_options, "ended": false, "count": exchange_count}

func _npc_reply(category: String, chosen: String) -> String:
	if category == "Acusa":
		if chosen.contains("bruxa"):
			accusation_used = true
			return "NÃO! Por favor, pare com isso! Eu não sou uma bruxa! Você vai arruinar minha vida!"
		if chosen.contains("roubou"):
			return "Como ousa me chamar de ladra?! Vá embora, seu mal-educado! @!?#!"
		return "Que acusação absurda! Você não tem prova nenhuma."
	if category == "Negativa":
		if mood <= -3: return "Chega! Não quero mais falar com você. Vá embora!"
		return negative_lines[randi() % negative_lines.size()]
	if category == "Positiva":
		return positive_lines[randi() % positive_lines.size()]
	return neutral_lines[randi() % neutral_lines.size()]

func _options_for_mood() -> Array:
	if mood <= -3:
		return []
	if mood >= 2:
		return positive_options.duplicate()
	return neutral_options.duplicate()
