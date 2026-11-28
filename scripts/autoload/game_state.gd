extends Node
signal state_changed
signal notification_requested(message: String)
signal day_changed(day: int)
signal jail_sequence_started
signal relationship_changed
signal betrayal_started(npc_name: String)

const SAVE_PATH := "user://medieval_survival_save.json"
const MAX_HEALTH := 100
const JAIL_SENTENCE_DAYS := 210

var player_name := "Hyato Corvü"
var player_age := 18
var coins := 50
var health := 100
var hunger := 100
var thirst := 100
var civil_status := "Solteiro"
var girlfriend_id := ""
var girlfriend_name := ""
var day := 1
var hour := 6
var is_in_jail := false
var jail_days_remaining := 0
var next_romance_day := 1
var girlfriend_blocked_until_day := 1
var hit_counts: Dictionary = {}
var apples := 0
var total_houses := 200
var last_witch_rumor_day := -1000
var court_trials_survived := 0
var achievements: Dictionary = {}
var has_been_jailed := false
var ring_owned := false
var loan_npc_id := ""
var loan_amount := 0
var loan_due_day := -1
var girlfriend_last_seen_day := 1
var history_entries: Array[String] = []
var player_world_position := Vector2(650, 550)
var npc_snapshots: Dictionary = {}
var dialogue_progress: Dictionary = {}
var settings_snapshot: Dictionary = {}
var girlfriend_day_off := false
var married := false
var is_sleeping := false
var inventory: Dictionary = {"knife": 0, "water": 0}
var dead_npc_ids: Array[String] = []
var night_kill_records: Array[Dictionary] = []
var guard_suspicion := 0
var witch_event_day := -1
var is_petrified := false
var petrification_seconds_left := 0.0
var night_swoon_prevented_day := -1
var marta_generosity := 0
var is_inside_house := false

func _ready() -> void:
	randomize()
	load_game()

func advance_hour() -> void:
	if is_in_jail or is_sleeping: return
	hour += 1
	hunger = maxi(0, hunger - 3)
	thirst = maxi(0, thirst - 4)
	if hunger == 0:
		health = maxi(0, health - 4)
	if thirst == 0:
		health = maxi(0, health - 7)
	if hunger <= 20:
		notification_requested.emit("Hyato está com muita fome. Procure comida!")
	if thirst <= 20:
		notification_requested.emit("Hyato está com sede. Encontre água!")
	if hour == 5 and night_swoon_prevented_day != day:
		health = maxi(0, health - 10)
		hour = 6
		day += 1
		_report_night_disappearances()
		notification_requested.emit("Hyato desmaiou ao amanhecer e acordou no dia seguinte, exausto.")
		day_changed.emit(day)
	elif hour >= 24:
		hour = 0
		day += 1
		_report_night_disappearances()
		day_changed.emit(day)
		state_changed.emit()
	save_game()
	state_changed.emit()

func sleep_until_morning() -> void:
	if is_in_jail: return
	is_sleeping = false
	hour = 6
	day += 1
	_report_night_disappearances()
	day_changed.emit(day)
	state_changed.emit()
	save_game()

func eat_apple() -> bool:
	if apples <= 0:
		notification_requested.emit("Você não tem maçãs para comer.")
		return false
	apples -= 1
	hunger = mini(100, hunger + 28)
	notification_requested.emit("Hyato comeu uma maçã. Fome: %d/100." % hunger)
	_changed()
	return true

func drink_water() -> void:
	thirst = mini(100, thirst + 35)
	notification_requested.emit("Hyato bebeu água. Sede: %d/100." % thirst)
	_changed()

func buy_apple() -> bool:
	if coins < 5:
		notification_requested.emit("Você não tem moedas suficientes.")
		return false
	coins -= 5
	apples += 1
	notification_requested.emit("Você comprou uma maçã por 5 moedas.")
	_changed()
	return true

func sell_apple(price: int) -> bool:
	if apples <= 0:
		notification_requested.emit("Você não tem maçãs para vender.")
		return false
	if not [5, 10, 40, 99].has(price): return false
	apples -= 1
	coins += price
	notification_requested.emit("Maçã vendida por %d moedas." % price)
	_changed()
	return true

func hit_npc(npc_id: String) -> void:
	var hits := int(hit_counts.get(npc_id, 0)) + 1
	hit_counts[npc_id] = hits
	if hits == 1:
		notification_requested.emit("Cuidado! Não agrida os moradores.")
	elif hits == 2:
		notification_requested.emit("O morador gritou: Guardas! Socorro!")
		start_trial()
	else:
		notification_requested.emit("Os guardas já conhecem esse conflito.")
	_changed()

func start_trial() -> void:
	if is_in_jail: return
	notification_requested.emit("JUIZ: SILÊNCIO NA CORTE! O destino deste homem pende por um fio... ou por uma martelada!")
	notification_requested.emit("DEFENSOR IMPROVISADO: Meritíssimo, ele só bateu porque a mão escorregou... três vezes!")
	if randf() < 0.35:
		notification_requested.emit("TESTEMUNHA: Eu vi tudo às 3 da tarde! (A testemunha claramente não sabe que já era noite.)")
	else:
		notification_requested.emit("TESTEMUNHA: Ele estava de armadura dourada! (Hyato está com sua roupa normal.)")
	var social = get_tree().get_first_node_in_group("social_system")
	if social: social.record_action("court")
	if randf() < 0.70:
		court_trials_survived += 1
		notification_requested.emit("TRIBUNAL: você recebeu uma chance e foi absolvido!")
	else:
		_enter_jail()
	save_game()

func _enter_jail() -> void:
	is_in_jail = true
	has_been_jailed = true
	jail_days_remaining = JAIL_SENTENCE_DAYS
	notification_requested.emit("Você foi condenado. As portas da prisão se fecham...")
	if girlfriend_id != "" and randf() < 0.20:
		girlfriend_id = ""
		girlfriend_name = ""
		civil_status = "Solteiro"
		relationship_changed.emit()
		notification_requested.emit("Sua Girlfriend terminou o relacionamento após sua prisão.")
	elif girlfriend_id != "":
		girlfriend_blocked_until_day = day + 217
	jail_sequence_started.emit()
	save_game()
	state_changed.emit()

func complete_jail_sentence() -> void:
	if not is_in_jail: return
	is_in_jail = false
	jail_days_remaining = 0
	day += JAIL_SENTENCE_DAYS
	hour = 6
	health = MAX_HEALTH
	if girlfriend_id != "":
		girlfriend_blocked_until_day = day + 7
	notification_requested.emit("7 meses depois... Hyato voltou para casa. Você está livre.")
	state_changed.emit()
	day_changed.emit(day)
	save_game()

func visit_girlfriend() -> String:
	if girlfriend_id == "": return "Você não está namorando ninguém."
	if is_in_jail: return "Você não pode visitá-la agora."
	if day < girlfriend_blocked_until_day: return "Sua namorada está brava e triste com você, saia."
	if health < 69:
		health = MAX_HEALTH
		state_changed.emit()
		save_game()
		return "Vou cuidar de você, meu bem. Sua namorada cuidou de você, você está com a vida completa."
	return "Ela recebeu você com carinho."

func start_relationship(npc_id: String, npc_name: String) -> bool:
	if is_in_jail:
		notification_requested.emit("Você não pode namorar enquanto está preso.")
		return false
	if day < next_romance_day:
		notification_requested.emit("Espere mais %d dias para namorar novamente." % (next_romance_day - day))
		return false
	if girlfriend_id != "":
		notification_requested.emit("Você já está em um relacionamento.")
		return false
	girlfriend_id = npc_id
	girlfriend_name = npc_name
	girlfriend_last_seen_day = day
	civil_status = "Namorando"
	relationship_changed.emit()
	notification_requested.emit("%s agora é sua Girlfriend!" % npc_name)
	_changed()
	return true

func betray_girlfriend(new_npc_id: String, new_npc_name: String) -> void:
	if girlfriend_id == "":
		start_relationship(new_npc_id, new_npc_name)
		return
	if girlfriend_id == new_npc_id: return
	var former_name := girlfriend_name
	girlfriend_id = ""
	girlfriend_name = ""
	civil_status = "Solteiro"
	next_romance_day = day + 4
	relationship_changed.emit()
	betrayal_started.emit(former_name)
	notification_requested.emit("%s chamou você de tarado! %s descobriu e terminou. Espere 4 dias." % [new_npc_name, former_name])
	_changed()

func buy_knife() -> bool:
	if int(inventory.get("knife", 0)) > 0:
		notification_requested.emit("Você já possui uma faca.")
		return false
	if coins < 77:
		notification_requested.emit("Você precisa de 77 moedas para comprar a faca.")
		return false
	coins -= 77
	inventory["knife"] = 1
	notification_requested.emit("Você comprou uma faca por 77 moedas.")
	_changed()
	return true

func assassinate_npc(npc_id: String, npc_name: String) -> bool:
	var is_night := hour >= 20 or hour <= 4
	if not is_night:
		notification_requested.emit("Essa ação só está disponível durante a noite.")
		return false
	if int(inventory.get("knife", 0)) <= 0:
		notification_requested.emit("Você precisa ter uma faca no inventário.")
		return false
	if npc_id == "princess_abbe" or npc_id == "witch_morwen" or npc_id == "guard_edric" or npc_id == "noble_isolde":
		notification_requested.emit("Esse personagem não pode ser alvo dessa ação.")
		return false
	if dead_npc_ids.has(npc_id):
		return false
	dead_npc_ids.append(npc_id)
	night_kill_records.append({"npc_id": npc_id, "name": npc_name, "day": day, "hour": hour})
	night_swoon_prevented_day = day
	record_history("Uma pessoa desapareceu durante a noite.")
	notification_requested.emit("%s foi eliminado. A faca continua no inventário." % npc_name)
	_changed()
	return true

func start_petrification() -> void:
	if is_petrified or witch_event_day == day or is_in_jail or is_sleeping:
		return
	witch_event_day = day
	is_petrified = true
	petrification_seconds_left = 20.0
	notification_requested.emit("Morwen lançou uma maldição! Hyato virou pedra por 20 segundos.")
	save_game()

func donate_to_marta() -> bool:
	if coins < 5:
		notification_requested.emit("Você precisa de 5 moedas para ajudar Marta.")
		return false
	coins -= 5
	marta_generosity += 1
	notification_requested.emit("Você doou 5 moedas para Marta. Ela agradece e promete se lembrar da sua bondade.")
	_changed()
	return true

func buy_harvest() -> bool:
	if coins < 8:
		notification_requested.emit("Você precisa de 8 moedas para comprar a colheita.")
		return false
	coins -= 8
	apples += 2
	notification_requested.emit("Você comprou duas maçãs frescas de Lina por 8 moedas.")
	_changed()
	return true

func respond_to_guard(choice: int) -> void:
	if choice == 0 or choice == 2:
		guard_suspicion = mini(100, guard_suspicion + 15)
		notification_requested.emit("Edric percebeu uma contradição na sua resposta. Suspeita: %d%%." % guard_suspicion)
	elif choice == 1:
		guard_suspicion = maxi(0, guard_suspicion - 5)
		notification_requested.emit("Edric parece aceitar sua explicação.")
	else:
		guard_suspicion = mini(100, guard_suspicion + 5)
		notification_requested.emit("Edric anotou sua resposta, mas ainda não tem provas.")
	_changed()

func reset_new_game() -> void:
	player_name = "Hyato Corvü"
	player_age = 18
	coins = 50
	health = MAX_HEALTH
	hunger = 100
	thirst = 100
	civil_status = "Solteiro"
	girlfriend_id = ""
	girlfriend_name = ""
	day = 1
	hour = 6
	is_in_jail = false
	jail_days_remaining = 0
	next_romance_day = 1
	girlfriend_blocked_until_day = 1
	hit_counts.clear()
	apples = 0
	total_houses = 200
	last_witch_rumor_day = -1000
	court_trials_survived = 0
	achievements.clear()
	has_been_jailed = false
	ring_owned = false
	loan_npc_id = ""
	loan_amount = 0
	loan_due_day = -1
	girlfriend_last_seen_day = 1
	history_entries.clear()
	player_world_position = Vector2(650, 550)
	npc_snapshots.clear()
	dialogue_progress.clear()
	girlfriend_day_off = false
	married = false
	is_sleeping = false
	inventory = {"knife": 0, "water": 0}
	dead_npc_ids.clear()
	night_kill_records.clear()
	guard_suspicion = 0
	witch_event_day = -1
	is_petrified = false
	petrification_seconds_left = 0.0
	night_swoon_prevented_day = -1
	marta_generosity = 0
	is_inside_house = false
	save_game()
	state_changed.emit()

func record_history(message: String) -> void:
	history_entries.push_front(message)
	if history_entries.size() > 100:
		history_entries.resize(100)
	save_game()

func capture_world_state() -> void:
	var player := get_tree().get_first_node_in_group("world_player")
	if is_instance_valid(player):
		player_world_position = player.global_position
	var saved_npcs: Dictionary = {}
	for actor in get_tree().get_nodes_in_group("persistent_npc"):
		if not is_instance_valid(actor): continue
		var id := str(actor.get("npc_id"))
		if id.is_empty(): continue
		saved_npcs[id] = {
			"name": str(actor.get("npc_name")),
			"skin_id": str(actor.get("skin_id")),
			"is_female": bool(actor.get("is_female")),
			"x": actor.global_position.x,
			"y": actor.global_position.y
		}
	if not saved_npcs.is_empty():
		npc_snapshots = saved_npcs

func _changed() -> void:
	state_changed.emit()
	save_game()

func save_game() -> void:
	capture_world_state()
	var data := {
		"save_version": 2,
		"player_name": player_name, "player_age": 18,
		"coins": coins, "health": health, "hunger": hunger, "thirst": thirst, "civil_status": civil_status,
		"girlfriend_id": girlfriend_id, "girlfriend_name": girlfriend_name,
		"day": day, "hour": hour, "is_in_jail": is_in_jail,
		"jail_days_remaining": jail_days_remaining, "next_romance_day": next_romance_day,
		"girlfriend_blocked_until_day": girlfriend_blocked_until_day,
		"apples": apples, "hit_counts": hit_counts, "last_witch_rumor_day": last_witch_rumor_day,
		"court_trials_survived": court_trials_survived, "achievements": achievements,
		"has_been_jailed": has_been_jailed, "ring_owned": ring_owned,
		"loan_npc_id": loan_npc_id, "loan_amount": loan_amount, "loan_due_day": loan_due_day,
		"girlfriend_last_seen_day": girlfriend_last_seen_day,
		"history_entries": history_entries, "player_world_position": [player_world_position.x, player_world_position.y],
		"npc_snapshots": npc_snapshots, "dialogue_progress": dialogue_progress,
		"settings_snapshot": settings_snapshot, "girlfriend_day_off": girlfriend_day_off, "married": married,
		"inventory": inventory, "dead_npc_ids": dead_npc_ids, "night_kill_records": night_kill_records,
		"guard_suspicion": guard_suspicion, "witch_event_day": witch_event_day,
		"night_swoon_prevented_day": night_swoon_prevented_day, "marta_generosity": marta_generosity
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data, "\t"))
	else:
		push_error("Falha ao salvar o jogo: " + SAVE_PATH)

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH): return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_error("Não foi possível abrir o arquivo de save.")
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Save corrompido ou em formato inválido.")
		return
	player_name = str(parsed.get("player_name", player_name))
	player_age = 18
	coins = int(parsed.get("coins", coins))
	health = clampi(int(parsed.get("health", health)), 0, MAX_HEALTH)
	hunger = clampi(int(parsed.get("hunger", 100)), 0, 100)
	thirst = clampi(int(parsed.get("thirst", 100)), 0, 100)
	girlfriend_id = str(parsed.get("girlfriend_id", ""))
	girlfriend_name = str(parsed.get("girlfriend_name", ""))
	civil_status = str(parsed.get("civil_status", "Namorando" if girlfriend_id != "" else "Solteiro"))
	day = maxi(1, int(parsed.get("day", day)))
	hour = clampi(int(parsed.get("hour", hour)), 0, 23)
	is_in_jail = bool(parsed.get("is_in_jail", false))
	jail_days_remaining = int(parsed.get("jail_days_remaining", 0))
	next_romance_day = int(parsed.get("next_romance_day", 1))
	girlfriend_blocked_until_day = int(parsed.get("girlfriend_blocked_until_day", 1))
	apples = int(parsed.get("apples", 0))
	hit_counts = parsed.get("hit_counts", {})
	last_witch_rumor_day = int(parsed.get("last_witch_rumor_day", -1000))
	court_trials_survived = int(parsed.get("court_trials_survived", 0))
	achievements = parsed.get("achievements", {})
	has_been_jailed = bool(parsed.get("has_been_jailed", false))
	ring_owned = bool(parsed.get("ring_owned", false))
	loan_npc_id = str(parsed.get("loan_npc_id", ""))
	loan_amount = int(parsed.get("loan_amount", 0))
	loan_due_day = int(parsed.get("loan_due_day", -1))
	girlfriend_last_seen_day = int(parsed.get("girlfriend_last_seen_day", day))
	history_entries.clear()
	for entry in parsed.get("history_entries", []):
		history_entries.append(str(entry))
	var pos: Array = parsed.get("player_world_position", [650.0, 550.0])
	if pos.size() >= 2:
		player_world_position = Vector2(float(pos[0]), float(pos[1]))
	npc_snapshots = parsed.get("npc_snapshots", {})
	dialogue_progress = parsed.get("dialogue_progress", {})
	settings_snapshot = parsed.get("settings_snapshot", {})
	girlfriend_day_off = bool(parsed.get("girlfriend_day_off", false))
	married = bool(parsed.get("married", civil_status == "Casado"))
	inventory = parsed.get("inventory", {"knife": 0, "water": 0})
	dead_npc_ids.clear()
	for dead_id in parsed.get("dead_npc_ids", []): dead_npc_ids.append(str(dead_id))
	night_kill_records.clear()
	for record in parsed.get("night_kill_records", []):
		if typeof(record) == TYPE_DICTIONARY:
			night_kill_records.append(record)
	guard_suspicion = int(parsed.get("guard_suspicion", 0))
	witch_event_day = int(parsed.get("witch_event_day", -1))
	night_swoon_prevented_day = int(parsed.get("night_swoon_prevented_day", -1))
	marta_generosity = int(parsed.get("marta_generosity", 0))
	is_petrified = false
	petrification_seconds_left = 0.0
	is_inside_house = false
	state_changed.emit()


func _report_night_disappearances() -> void:
	for record_index in range(night_kill_records.size()):
		var record: Dictionary = night_kill_records[record_index]
		if int(record.get("day", day)) < day and not bool(record.get("reported", false)):
			record["reported"] = true
			night_kill_records[record_index] = record
			notification_requested.emit("Rumor na vila: %s desapareceu durante a noite. Ninguém sabe quem foi." % str(record.get("name", "Um morador")))
