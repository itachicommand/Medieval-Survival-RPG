extends Node
class_name NPCInteraction
signal dialogue_requested(text: String)
signal kiss_scene_requested(npc_id: String, skin_id: String)
signal npc_reacted(npc_id: String, text: String)
var npc_id := ""
var npc_name := "Moradora"
var skin_id := "village_woman_01"
var is_female := true
func configure(id: String, display_name: String, appearance_id: String, female: bool = true) -> void:
	npc_id=id
	npc_name=display_name
	skin_id=appearance_id
	is_female=female
func talk() -> void:
	var social = get_tree().get_first_node_in_group("social_system")
	if social:
		social.recognize_ex_convict()
		if GameState.loan_due_day < 0 and randf() < 0.12:
			social.request_loan(npc_id, 10 if randf() < 0.5 else 20)
			return
	dialogue_requested.emit("%s: Olá! Como vai?" % npc_name)
func kiss() -> void:
	if not is_female:
		npc_reacted.emit(npc_id, "%s se afastou." % npc_name)
		return
	kiss_scene_requested.emit(npc_id, skin_id)
	var social = get_tree().get_first_node_in_group("social_system")
	if social: social.record_action("kiss", npc_name)
func ask_for_relationship() -> void:
	if not is_female: return
	if GameState.girlfriend_id != "" and GameState.girlfriend_id != npc_id:
		GameState.betray_girlfriend(npc_id, npc_name)
	elif GameState.girlfriend_id == npc_id:
		npc_reacted.emit(npc_id, "Vocês já estão namorando.")
	else:
		var reaction := randf()
		if reaction < 0.55:
			GameState.start_relationship(npc_id, npc_name)
		elif reaction < 0.80:
			npc_reacted.emit(npc_id, "Hmm... será que você aguenta o tranco?")
		else:
			npc_reacted.emit(npc_id, "Kkkk, você é engraçado, vai procurando outra.")
func hit() -> void:
	GameState.hit_npc(npc_id)
func visit_as_girlfriend() -> void:
	if GameState.girlfriend_id != npc_id:
		npc_reacted.emit(npc_id, "Esta NPC não é sua Girlfriend atual.")
	else:
		var social = get_tree().get_first_node_in_group("social_system")
		if social: npc_reacted.emit(npc_id, social.girlfriend_visit())
		else: npc_reacted.emit(npc_id, GameState.visit_girlfriend())
