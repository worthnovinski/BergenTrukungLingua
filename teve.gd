class_name NPC
extends StaticBody2D

@export var npc_name: String = "Tivin"
@export var default_portrait: Texture2D
## Map expression keys (e.g., "happy", "confused") to Texture2D files in the Inspector
@export var portraits: Dictionary[String, Texture2D] = {}

@export var dialogue_tree: Dictionary = {
	"start": {
		"text": "Hih trinjir, wochih kall yirselh?",
		"choices": [
			{ "label": "Continue", "next": "Nyland_1" }
		]
	},
	"Nyland_1": {
		"speaker": "EOIN",
		"portrait": "guide",
		"log_lexicon": false,
		"text": "It seems that the local way of speaking has shifted a little bit! Some of these words may seem recognizable, but some you will have to figure out based on context. Regardless, we can assume that they are asking for your name.",
		"choices": [
			{ "label": "Say “Arthur”", "next": "npc_reply" }
		]
	},
	"npc_reply": {
		"text": "Nais tu michu, aim Tivin, or Tiv, if yud laik.",
		"choices": [
			{ "label": "Continue", "next": "Nyland_2" }
		]
	},
	"Nyland_2": {
		"speaker": "EOIN",
		"portrait": "guide",
		"log_lexicon": false,
		"text": "The set of names Tiv and Tivin sound familiar, perhaps they correspond to the names Steve and Steven, which might imply a sound change rule dropping s before t, along with a sound change rule of the “ee” sound (as in meet) has moved closer to the “i” sound(as in mitt). You have unlocked 2 sound change rules! You can apply these to words whose meaning you do not know to try to reverse-engineer their meaning.",
		"choices": [
			{ "label": "Nod", "next": "Nodded" },
			{ "label": "[Attempt to greet back]", "next": "Greet_1" }
			
		]
	},
	"Nodded": {
		"text": "Ah du not no wir yu er frehm, beht ah kin til yir not frehm hir, beht yul hehv tu treht mih thet our tikimp izent, or wozent, olweyz laik this. Mehther necher hez not bin kaind, end our neberz letlih hevent bin ihther, swupin in tu etek es et our lo’est mont. ",
		"choices": []
	},
	"Greet_1": {
		"text": "[this still needs to be implemented]",
		"choices": [
			{ "label": "Nod", "next": "Nod" },
			
		]
	},
	
}

func get_portrait(key: String) -> Texture2D:
	if portraits.has(key) and portraits[key] != null:
		return portraits[key]
	return default_portrait
