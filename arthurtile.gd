extends CharacterBody2D

@export var tile_size: int = 16
@export var move_speed: float = 0.25 # Time in seconds to move one tile

@onready var ray: RayCast2D = $RayCast2D
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var is_moving: bool = false
var facing: String = "south"

var inputs := {
	"ui_right": Vector2.RIGHT,
	"ui_left": Vector2.LEFT,
	"ui_up": Vector2.UP,
	"ui_down": Vector2.DOWN
}

var dir_names := {
	"ui_right": "east",
	"ui_left": "west",
	"ui_up": "north",
	"ui_down": "south"
}

@export var dialogue_box: DialogueBox
var is_talking: bool = false

func _ready() -> void:
	if dialogue_box:
		dialogue_box.dialogue_finished.connect(func(): is_talking = false)

func _unhandled_input(event: InputEvent) -> void:
	if is_talking or is_moving:
		return
		
	if event.is_action_pressed("interact"):
		_try_interact()


func _try_interact() -> void:
	print("Interact pressed! Facing: ", facing, " | Ray target: ", ray.target_position)
	ray.force_raycast_update()
	print("Ray colliding: ", ray.is_colliding(), " | Collider: ", ray.get_collider(), " | DialogueBox assigned: ", dialogue_box != null)
	if ray.is_colliding():
		var collider := ray.get_collider()
		if collider is NPC and dialogue_box:
			is_talking = true
			_play_idle()
			dialogue_box.start_dialogue(collider)




func _physics_process(_delta: float) -> void:
	if is_moving or is_talking:
		return
		
	for dir in inputs.keys():
		if Input.is_action_pressed(dir):
			move(dir)
			return
			
	_play_idle()


func move(dir: String) -> void:
	facing = dir_names[dir]
	ray.target_position = inputs[dir] * tile_size
	ray.force_raycast_update()
	
	if !ray.is_colliding():
		is_moving = true
		anim.play("walk" + facing)
		var target_pos: Vector2 = position + (inputs[dir] * tile_size)
		
		var tween := create_tween()
		tween.tween_property(self, "position", target_pos, move_speed).set_trans(Tween.TRANS_LINEAR)
		await tween.finished
		
		is_moving = false
	else:
		_play_idle()


func _play_idle() -> void:
	if facing == "south":
		anim.play("default")
	else:
		anim.play("default" + facing)
