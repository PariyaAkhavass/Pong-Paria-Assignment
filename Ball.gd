extends Node2D

signal hit
signal scored(side: String)

@export var radius: float = 8.0
@export var initial_speed: float = 350.0
@export var speed_increase: float = 20.0
@export var max_bounce_angle_degree: float = 45.0

var velocity: Vector2 = Vector2.ZERO
var playfield_rect: Rect2
var left_paddle: Node = null
var right_paddle: Node = null

var scored_flag := false

func _ready():
	randomize()


func reset(kick_to_right := true):
	scored_flag = false
	position = playfield_rect.position + playfield_rect.size * 0.5
	var angle = randf_range(-PI / 8.0, PI / 8.0)
	var direction = (1 if kick_to_right else -1)
	velocity = Vector2(cos(angle) * direction, sin(angle)).normalized() * initial_speed

func _physics_process(delta):
	if scored_flag:
		return

	position += velocity * delta

	# --- Top & bottom wall collisions ---
	if position.y - radius <= playfield_rect.position.y:
		position.y = playfield_rect.position.y + radius
		velocity.y = -velocity.y
		emit_signal("hit")

	elif position.y + radius >= playfield_rect.position.y + playfield_rect.size.y:
		position.y = playfield_rect.position.y + playfield_rect.size.y - radius
		velocity.y = -velocity.y
		emit_signal("hit")

	# --- Left paddle ---
	if left_paddle:
		var left_rect = Rect2(left_paddle.position - left_paddle.size * 0.5, left_paddle.size)
		if circle_intersects_rect(position, radius, left_rect):
			position.x = left_rect.position.x + left_rect.size.x + radius
			bounce_off_paddle(left_paddle, true)
			emit_signal("hit")

	# --- Right paddle ---
	if right_paddle:
		var right_rect = Rect2(right_paddle.position - right_paddle.size * 0.5, right_paddle.size)
		if circle_intersects_rect(position, radius, right_rect):
			position.x = right_rect.position.x - radius
			bounce_off_paddle(right_paddle, false)
			emit_signal("hit")

	# --- Scoring ---
	if position.x < playfield_rect.position.x - radius:
		scored_flag = true
		velocity = Vector2.ZERO
		emit_signal("scored", "right")

	elif position.x > playfield_rect.position.x + playfield_rect.size.x + radius:
		scored_flag = true
		velocity = Vector2.ZERO
		emit_signal("scored", "left")


func circle_intersects_rect(circle_pos: Vector2, r: float, rect: Rect2) -> bool:
	var closest_x = clamp(circle_pos.x, rect.position.x, rect.position.x + rect.size.x)
	var closest_y = clamp(circle_pos.y, rect.position.y, rect.position.y + rect.size.y)
	var dx = circle_pos.x - closest_x
	var dy = circle_pos.y - closest_y
	return (dx * dx + dy * dy) <= (r * r)


func bounce_off_paddle(paddle, is_left_paddle: bool):
	var relative_y = (position.y - paddle.position.y) / (paddle.size.y * 0.5)
	relative_y = clamp(relative_y, -1.0, 1.0)
	var angle_rad = relative_y * deg_to_rad(max_bounce_angle_degree)
	var dir_x = (1 if is_left_paddle else -1)
	var new_speed = velocity.length() + speed_increase
	var new_dir = Vector2(cos(angle_rad) * dir_x, sin(angle_rad)).normalized()
	velocity = new_dir * new_speed
