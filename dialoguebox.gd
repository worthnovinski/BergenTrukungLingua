class_name DialogueBox
extends CanvasLayer

signal dialogue_finished

@export var guide_portrait: Texture2D

@onready var name_label: Label = $NinePatchRect/NameLabel
@onready var portrait_rect: TextureRect = $NinePatchRect/Portrait
@onready var dialogue_text: RichTextLabel = $NinePatchRect/DialogueText
@onready var choices_container: VBoxContainer = $NinePatchRect/ChoicesContainer
@onready var hover_tooltip: PanelContainer = %HoverToolTip
@onready var hover_label: Label = %HoverLabel

var current_npc: NPC = null
var current_tree: Dictionary = {}

func _ready() -> void:
	hide()
	hover_tooltip.hide()
	dialogue_text.meta_hover_started.connect(_on_word_hover_started)
	dialogue_text.meta_hover_ended.connect(_on_word_hover_ended)

func _process(_delta: float) -> void:
	if hover_tooltip.visible:
		hover_tooltip.global_position = get_viewport().get_mouse_position() + Vector2(12, 16)

func _format_hoverable_text(text: String) -> String:
	var regex := RegEx.new()
	regex.compile("[A-Za-z'-]+")
	var result := text
	var matches := regex.search_all(text)
	
	for i in range(matches.size() - 1, -1, -1):
		var m := matches[i]
		var word := m.get_string()
		var key := word.to_lower()
		var tag := '[url="%s"]%s[/url]' % [key, word]
		if Lexicon.get_definition(key) == "???":
			tag = '[color=#ffd966][url="%s"]%s[/url][/color]' % [key, word]
		result = result.substr(0, m.get_start()) + tag + result.substr(m.get_end())
	return result

func start_dialogue(npc: NPC) -> void:
	current_npc = npc
	current_tree = npc.dialogue_tree
	show()
	_show_node("start")

func _show_node(node_id: String) -> void:
	if node_id == "" or not current_tree.has(node_id):
		close_dialogue()
		return

	var node_data: Dictionary = current_tree[node_id]
	var raw_text: String = node_data.get("text", "")
	
	# 1. Update speaker name (defaults to current_npc.npc_name)
	name_label.text = node_data.get("speaker", current_npc.npc_name)
	
	# 2. Update portrait texture
	var portrait_key: String = node_data.get("portrait", "")
	if portrait_key == "guide" and guide_portrait != null:
		portrait_rect.texture = guide_portrait
	else:
		portrait_rect.texture = current_npc.get_portrait(portrait_key)
	portrait_rect.visible = portrait_rect.texture != null
	
	# 3. Log words and format hover tags only if log_lexicon is true (default)
	if node_data.get("log_lexicon", true):
		Lexicon.record_sentence(raw_text)
		dialogue_text.text = _format_hoverable_text(raw_text)
	else:
		dialogue_text.text = raw_text

	# 4. Rebuild choice buttons
	for child in choices_container.get_children():
		child.queue_free()

	var choices: Array = node_data.get("choices", [])
	if choices.is_empty():
		_add_choice_button("Continue", "")
	else:
		for choice in choices:
			_add_choice_button(choice["label"], choice["next"])

func _add_choice_button(label_text: String, next_id: String) -> void:
	var btn := Button.new()
	btn.text = label_text
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.pressed.connect(func(): _show_node(next_id))
	choices_container.add_child(btn)

func close_dialogue() -> void:
	current_npc = null
	hide()
	hover_tooltip.hide()
	dialogue_finished.emit()

func _on_word_hover_started(meta: Variant) -> void:
	var word_key := str(meta)
	hover_label.text = "%s: %s" % [word_key.capitalize(), Lexicon.get_definition(word_key)]
	hover_tooltip.show()

func _on_word_hover_ended(_meta: Variant) -> void:
	hover_tooltip.hide()
