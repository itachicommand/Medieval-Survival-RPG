extends Node

signal state_changed
signal notification_requested(message: String)
signal day_changed(day: int)
signal jail_sequence_started
signal relationship_changed

const SAVE_PATH := "user://medieval_survival_save.json"
const STARTING_COINS := 50
const MAX_HEALTH := 100
const GIRLFRIEND_COOLDOWN_DAYS := 4
const JAIL_DAYS := 210 # Aproximadamente sete meses no calendário do jogo.

var player_name := "Hyato Corvü"
var player_age := 18
var coins := STARTING_COINS
var health := MAX_HEALTH
var civil_status := "Solteiro"
var girlfriend_id := ""
var girlfriend_name := ""
var day := 1
var hour := 6
var is_in_jail := false
var jail_days_remaining := 0
var girlfriend_breakup_chance := 0.20
var next_romance_day := 1
var girlfriend_blocked_until_day := 1
var last_hit_warning := {}
var apples := 0
var game_minutes_per_second := 1.0

func _ready() -> void:
	load_game()

func advance_hour() -> void:
	hour += 1
	if hour >= 24:
		hour = 0
		day += 1
		day_changed.emit(day)
		_process_new_day()
	state_changed.emit()

func sleep_until_morning() -> void:
	hour = 6
	day += 1
	day_changed.emit(day)
	_process_new_day()
	state_changed.emit()

func _process_new_day() -> void:
	if is_in_jail:
		jail_days_remaining -= 1
		if jail_days_remaining <= 0:
			_release_from_jail()
	save_game()

func buy_apple() -> bool:
	if coins < 5:
		notification_requested.emit("Você não tem moedas suficientes.")
		return false
	coins -= 5
	apples += 1
	notification_requested.emit("Você comprou uma maçã por 5 moedas.")
	state_changed.emit()
	save_game()
	return true

func sell_apple(price: int) -> bool:
	if apples <= 0:
		notification_requested.emit("Você não tem maçãs para vender.")
		return false
	if not [5, 10, 40, 99].has(price):
		return false
	apples -= 1
	coins += price
	notification_requested.emit("Maçã vendida por %d moedas." % price)
	state_changed.emit()
	save_game()
	return true

func hit_npc(npc_id: String) -> void:
	if not last_hit_warning.get(npc_id, false):
		last_hit_warning[npc_id] = true
		notification_requested.emit("Cuidado! Não agrida os moradores.")
	else:
		last_hit_warning[npc_id] = false
		notification_requested.emit("O morador gritou por ajuda! Os guardas estão chegando.")
		start_trial()

func start_trial() -> void:
	# A audiência decide aleatoriamente. 70% de absolvição.
	if randf() < 0.70:
		notification_requested.emit("O tribunal decidiu lhe dar uma chance. Você foi solto.")
	else:
		_enter_jail()

func _enter_jail() -> void:
	is_in_jail = true
	jail_days_remaining = JAIL_DAYS
	notification_requested.emit("Você foi condenado. 7 meses depois...")
	if girlfriend_id != "" and randf() < girlfriend_breakup_chance:
		girlfriend_id = ""
		girlfriend_name = ""
		civil_status = "Solteiro"
		relationship_changed.emit()
		notification_requested.emit("Sua namorada terminou o relacionamento.")
	elif girlfriend_id != "":
		girlfriend_blocked_until_day = day + 7
	jail_sequence_started.emit()
	save_game()

func _release_from_jail() -> void:
	is_in_jail = false
	jail_days_remaining = 0
	health = MAX_HEALTH
	notification_requested.emit("7 meses depois... Você voltou para casa.")
	state_changed.emit()
	save_game()

func can_visit_girlfriend() -> bool:
	return girlfriend_id != "" and day >= next_romance_day and not is_in_jail

func visit_girlfriend() -> String:
	if girlfriend_id == "":
		return "Você não está namorando ninguém."
	if is_in_jail:
		return "Você não pode visitá-la agora."
	if day < girlfriend_blocked_until_day:
		return "Sua namorada está brava e triste com você, saia."
	if health < 69:
		health = MAX_HEALTH
		state_changed.emit()
		return "Sua namorada cuidou de você, você está com a vida completa."
	return "Ela recebeu você com carinho."

func start_relationship(npc_id: String, npc_name: String) -> bool:
	if day < next_romance_day:
		notification_requested.emit("Você precisa esperar mais %d dias." % (next_romance_day - day))
		return false
	if girlfriend_id != "":
		notification_requested.emit("Você já está em um relacionamento.")
		return false
	girlfriend_id = npc_id
	girlfriend_name = npc_name
	civil_status = "Namorando"
	relationship_changed.emit()
	state_changed.emit()
	save_game()
	return true

func betray_girlfriend(new_npc_name: String) -> void:
	if girlfriend_id == "":
		notification_requested.emit("Você precisa estar namorando para isso.")
		return
	girlfriend_id = ""
	girlfriend_name = ""
	civil_status = "Solteiro"
	next_romance_day = day + GIRLFRIEND_COOLDOWN_DAYS
	relationship_changed.emit()
	notification_requested.emit("Sua namorada descobriu! Ela terminou com você. %s chamou você de tarado." % new_npc_name)
	state_changed.emit()
	save_game()

func save_game() -> void:
	var data := {
		"player_name": player_name,
		"player_age": player_age,
		"coins": coins,
		"health": health,
		"civil_status": civil_status,
		"girlfriend_id": girlfriend_id,
		"girlfriend_name": girlfriend_name,
		"day": day,
		"hour": hour,
		"is_in_jail": is_in_jail,
		"jail_days_remaining": jail_days_remaining,
		"next_romance_day": next_romance_day,
		"girlfriend_blocked_until_day": girlfriend_blocked_until_day,
		"apples": apples
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data, "\t"))

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	player_name = str(parsed.get("player_name", player_name))
	player_age = int(parsed.get("player_age", player_age))
	coins = int(parsed.get("coins", coins))
	health = int(parsed.get("health", health))
	civil_status = str(parsed.get("civil_status", civil_status))
	girlfriend_id = str(parsed.get("girlfriend_id", girlfriend_id))
	girlfriend_name = str(parsed.get("girlfriend_name", girlfriend_name))
	day = int(parsed.get("day", day))
	hour = int(parsed.get("hour", hour))
	is_in_jail = bool(parsed.get("is_in_jail", is_in_jail))
	jail_days_remaining = int(parsed.get("jail_days_remaining", jail_days_remaining))
	next_romance_day = int(parsed.get("next_romance_day", next_romance_day))
	girlfriend_blocked_until_day = int(parsed.get("girlfriend_blocked_until_day", girlfriend_blocked_until_day))
	apples = int(parsed.get("apples", apples))
	state_changed.emit()
