extends CharacterBody2D

@export var max_speed: float = 300.0
@export var acceleration: float = 1500.0
@export var friction: float = 1200.0

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var facing := "south"


func _physics_process(delta: float) -> void:
	var input_direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	if input_direction != Vector2.ZERO:
		velocity = velocity.move_toward(input_direction * max_speed, acceleration * delta)
		_update_facing(input_direction)
		anim.play("walk" + facing)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
		if facing == "south":
			anim.play("default")
		else:
			anim.play("default" + facing)
		
	move_and_slide()
	print("Anim: ", anim.animation, " | Playing: ", anim.is_playing(), " | Frame: ", anim.frame)


func _update_facing(dir: Vector2) -> void:
	if abs(dir.x) > abs(dir.y):
		facing = "east" if dir.x > 0 else "west"
	else:
		facing = "south" if dir.y > 0 else "north"
