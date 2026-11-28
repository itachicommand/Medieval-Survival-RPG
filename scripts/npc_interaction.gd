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
	npc_id = id
	npc_name = display_name
	skin_id = appearance_id
	is_female = female

func talk() -> void:
	dialogue_requested.emit("%s: Olá! Como vai?" % npc_name)

func kiss() -> void:
	if not is_female:
		npc_reacted.emit(npc_id, "%s se afastou." % npc_name)
		return
	# O visual recebe a skin exata da NPC selecionada.
	kiss_scene_requested.emit(npc_id, skin_id)

func ask_for_relationship() -> void:
	if not is_female:
		return
	if GameState.girlfriend_id != "" and GameState.girlfriend_id != npc_id:
		GameState.betray_girlfriend(npc_name)
		return
	if GameState.start_relationship(npc_id, npc_name):
		npc_reacted.emit(npc_id, "%s aceitou namorar com você!" % npc_name)

func hit() -> void:
	GameState.hit_npc(npc_id)

func visit_as_girlfriend() -> void:
	if GameState.girlfriend_id != npc_id:
		npc_reacted.emit(npc_id, "Esta NPC não é sua Girlfriend atual.")
		return
	npc_reacted.emit(npc_id, GameState.visit_girlfriend())
