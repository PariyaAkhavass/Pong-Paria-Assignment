extends CharacterBody2D

@export var speed: float = 400.0
@export var size: Vector2 = Vector2(16, 100)
@export var up_action: String = "ui_up"
@export var down_action: String = "ui_down"
@export var is_player: bool = true

func _physics_process(delta):
	if is_player:
		var dir = Input.get_action_strength(down_action) - Input.get_action_strength(up_action)
		velocity = Vector2(0, dir * speed)

	move_and_slide()

	var viewport = get_viewport_rect()
	var half_h = size.y * 0.5
	position.y = clamp(position.y, half_h, viewport.size.y - half_h)
