extends Node

signal lexicon_updated

# Master dictionary of all words in your game world (lowercase keys)
var master_dictionary: Dictionary = {
	"hello": "hello",
	"arthur": "A name. My name, to be exact.",
	"Hih": "Hey",
	"trinjir": "stranger",
	"wochih": "what do you",
	"kall": "call",
	"yirselh": "yourself",
	"nais": "nice", 
	"tu" : "to",
	"michu" : "meet you",
	"aim" : "I'm",
	"tivin" : "The name of a farmer you met.",
	"or" : "or",
	"tiv" : "See Tivin",
	"if" : "if",
	"yud" : "you'd",
	"laik" : "like"
}

# Arthur's discovered words: { "word": "definition or ???" }
var discovered_words: Dictionary = {}

# Words Arthur already understands at the start of the game
var known_words: Dictionary = {
	"hello": true,
	"arthur": true,
	"kall": true,
	"tu": true,
	"nais": true,
	"aim": true,
	"tivin": true,
	"or": true,
	"tiv": true,
	"if": true,
	"yud": true,
	"laik": true
	
}

func record_sentence(sentence: String) -> void:
	var regex := RegEx.new()
	regex.compile("[A-Za-z'-]+") # Extracts words while ignoring punctuation
	
	var changed := false
	for match_result in regex.search_all(sentence):
		var raw_word: String = match_result.get_string()
		var key: String = raw_word.to_lower()
		
		if not discovered_words.has(key):
			discovered_words[key] = get_definition(key)
			changed = true
			
	if changed:
		lexicon_updated.emit()

func get_definition(word: String) -> String:
	var key := word.to_lower()
	if known_words.has(key) and master_dictionary.has(key):
		return master_dictionary[key]
	return "???"

func learn_word(word: String) -> void:
	var key := word.to_lower()
	known_words[key] = true
	discovered_words[key] = get_definition(key)
	lexicon_updated.emit()
