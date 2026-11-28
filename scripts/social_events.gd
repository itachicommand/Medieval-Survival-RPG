extends Node
class_name SocialEvents
signal girlfriend_icon_changed(visible: bool)
var girlfriend_day_off := false
var married := false

var last_duplicate_check := 0.0

func _ready() -> void:
	add_to_group("social_system")
	randomize()
	GameState.day_changed.connect(_on_day_changed)

func _on_day_changed(new_day: int) -> void:
	girlfriend_day_off = GameState.girlfriend_id != "" and randf() < 0.18
	if not GameState.ring_owned and randf() < 0.03:
		GameState.ring_owned = true
		GameState.notification_requested.emit("Você encontrou uma rara aliança medieval!")
		GameState.save_game()
	if GameState.loan_due_day == new_day:
		GameState.notification_requested.emit("O caloteiro: Ah, hoje tá difícil... deixa pra próxima vida.")
	if GameState.girlfriend_id != "" and new_day - GameState.girlfriend_last_seen_day >= 3:
		GameState.notification_requested.emit("%s: Sumiu por quantos dias mesmo? Achei que tinha virado comida de dragão ou ido parar na cadeia!" % GameState.girlfriend_name)
		GameState.girlfriend_last_seen_day = new_day
	GameState.save_game()

func record_action(action: String, detail: String = "") -> void:
	match action:
		"kiss":
			unlock("first_kiss", "Primeiro beijo")
			gossip("Ei, o tal do Hyato beijou %s e saiu andando como se nada tivesse acontecido!" % detail)
		"court":
			unlock("court_survivor", "Sobreviveu ao tribunal")
			gossip("Lá vai o Hyato... dizem que quase virou hóspede do castelo-prisão.")
		"apple_99":
			unlock("apple_99", "Vendeu maçã a 99 moedas")
			gossip("Tentou cobrar 99 moedas numa maçã? Achou que tava vendendo ouro líquido?")
		"witch":
			unlock("witch_witness", "Presenciou o caso de bruxaria")

func gossip(message: String) -> void:
	GameState.notification_requested.emit("Fofoqueiro da praça: " + message)

func request_loan(npc_id: String, amount: int) -> void:
	if GameState.loan_due_day >= 0 or not [10, 20].has(amount):
		GameState.notification_requested.emit("Ninguém está oferecendo empréstimo agora.")
		return
	GameState.loan_npc_id = npc_id
	GameState.loan_amount = amount
	GameState.loan_due_day = GameState.day + 1
	GameState.coins += amount
	GameState.notification_requested.emit("Prometo pela minha honra que amanhã te devolvo! Você recebeu %d moedas." % amount)
	GameState._changed()

func collect_loan() -> void:
	if GameState.loan_due_day < 0:
		GameState.notification_requested.emit("Você não tem ninguém para cobrar.")
	elif GameState.day < GameState.loan_due_day:
		GameState.notification_requested.emit("O prazo do empréstimo ainda não chegou.")
	else:
		GameState.notification_requested.emit("Ah, hoje tá difícil... deixa pra próxima vida.")
		GameState.loan_due_day = -1
		GameState.loan_amount = 0
		GameState.save_game()

func wear_ring() -> void:
	if not GameState.ring_owned:
		GameState.notification_requested.emit("Você ainda não encontrou uma aliança medieval rara.")
		return
	if GameState.girlfriend_id == "":
		GameState.notification_requested.emit("Você precisa estar namorando para usar a aliança.")
		return
	married = true
	GameState.ring_owned = false
	GameState.civil_status = "Casado"
	GameState.notification_requested.emit("A aliança medieval brilhou. Hyato e %s agora são casados!" % GameState.girlfriend_name)
	GameState._changed()

func girlfriend_visit() -> String:
	if girlfriend_day_off:
		return "Hoje é meu dia de folga, meu bem. Tenta outro dia."
	GameState.girlfriend_last_seen_day = GameState.day
	GameState.save_game()
	return GameState.visit_girlfriend()

func check_jealousy(near_woman: bool) -> void:
	var show_icon := GameState.girlfriend_id != "" and near_woman
	girlfriend_icon_changed.emit(show_icon)

func check_duplicate_skins(npcs: Array) -> void:
	for i in range(npcs.size()):
		var a = npcs[i]
		if not is_instance_valid(a): continue
		for j in range(i + 1, npcs.size()):
			var b = npcs[j]
			if not is_instance_valid(b): continue
			if a.get("skin_id") == b.get("skin_id") and a.global_position.distance_to(b.global_position) < 42 and randf() < 0.15:
				gossip("Ué... você não tava ali agora há pouco?")
				return

func recognize_ex_convict() -> void:
	if GameState.has_been_jailed and randf() < 0.25:
		gossip("Ó lá... é o ex-presidiário. Fica esperto, voltou da cadeia há pouco.")

func unlock(key: String, title: String) -> void:
	if GameState.achievements.has(key): return
	GameState.achievements[key] = title
	GameState.notification_requested.emit("CONQUISTA: " + title)
	GameState.save_game()

func damage(amount: int, reason: String = "pancada") -> void:
	GameState.health = maxi(0, GameState.health - maxi(0, amount))
	GameState.notification_requested.emit("Hyato sofreu %d de dano por %s! ☆ %d/100" % [amount, reason, GameState.health])
	GameState.state_changed.emit()
	GameState.save_game()
