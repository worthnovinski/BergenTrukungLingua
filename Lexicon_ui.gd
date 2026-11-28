extends CanvasLayer

@onready var word_list: VBoxContainer = %WordList

func _ready() -> void:
	hide()
	Lexicon.lexicon_updated.connect(_refresh_list)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("Lexicon"):
		visible = !visible
		if visible:
			_refresh_list()

func _refresh_list() -> void:
	for child in word_list.get_children():
		child.queue_free()
		
	var words := Lexicon.discovered_words.keys()
	words.sort() # Alphabetical order
	
	for word in words:
		var lbl := Label.new()
		lbl.text = "%s — %s" % [word.capitalize(), Lexicon.discovered_words[word]]
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		word_list.add_child(lbl)
