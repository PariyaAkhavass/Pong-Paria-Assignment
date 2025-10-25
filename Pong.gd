extends Node2D

@export var paddle_offset: float = 40.0
@export var ai_speed: float = 220.0
@export var ai_reaction_chance: float = 85.0

var left_paddle
var right_paddle
var ball
var score_left_label
var score_right_label
var serve_timer
var playfield: Rect2

var score_left := 0
var score_right := 0


func _ready():
	left_paddle = $PaddleLeft
	right_paddle = $PaddleRight
	ball = $Ball

	score_left_label = $UI/ScoreLeft
	score_right_label = $UI/ScoreRight
	serve_timer = $ServeTimer

	playfield = Rect2(Vector2.ZERO, get_viewport_rect().size)

	left_paddle.position = Vector2(paddle_offset, playfield.size.y * 0.5)
	right_paddle.position = Vector2(playfield.size.x - paddle_offset, playfield.size.y * 0.5)

	ball.playfield_rect = playfield
	ball.left_paddle = left_paddle
	ball.right_paddle = right_paddle

	ball.connect("hit", Callable(self, "_on_ball_hit"))
	ball.connect("scored", Callable(self, "_on_ball_scored"))
	serve_timer.timeout.connect(_on_serve_timer_timeout)

	ball.reset(true)
	update_score_ui()


func _physics_process(_delta):
	# AI movement
	var target_y = ball.position.y
	var difference = target_y - right_paddle.position.y
	var deadzone = 8.0
	
	if abs(difference) > deadzone:
		if randi() % 100 < ai_reaction_chance:
			var jitter = randf_range(-0.12, 0.12)
			right_paddle.velocity = Vector2(0, sign(difference) * ai_speed * (1.0 + jitter))
		else:
			right_paddle.velocity = Vector2.ZERO
	else:
		right_paddle.velocity = Vector2.ZERO

	var half = right_paddle.size.y * 0.5
	right_paddle.position.y = clamp(right_paddle.position.y, playfield.position.y + half, playfield.position.y + playfield.size.y - half)
	right_paddle.move_and_slide()

	# Restart key
	if Input.is_action_just_pressed("restart"):
		reset_game()


func _on_ball_hit():
	$SfxHit.play()

func _on_ball_scored(side: String):
	if side == "left":
		score_left += 1
	else:
		score_right += 1

	update_score_ui()
	left_paddle.position = Vector2(paddle_offset, playfield.size.y * 0.5)
	right_paddle.position = Vector2(playfield.size.x - paddle_offset, playfield.size.y * 0.5)
	serve_timer.start()


func _on_serve_timer_timeout():
	var kick_right = randi() % 2 == 0
	ball.reset(kick_right)


func update_score_ui():
	score_left_label.text = str(score_left)
	score_right_label.text = str(score_right)


func reset_game():
	score_left = 0
	score_right = 0
	update_score_ui()
	left_paddle.position = Vector2(paddle_offset, playfield.size.y * 0.5)
	right_paddle.position = Vector2(playfield.size.x - paddle_offset, playfield.size.y * 0.5)
	ball.reset(true)
