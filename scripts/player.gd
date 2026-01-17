extends CharacterBody2D

@export var normal_speed: float = 150
@export var sprint_factor: float = 1.5
@export var jump_force: int = 400
@export var double_jump_force: int = 300
@export var dash_factor: float = 3
@export var dash_cooldown: float = 0.2
@export var gravity: int = 999
@export var max_jump_count: int = 2

@onready var anim: AnimatedSprite2D = %anim
@onready var dash_timer: Timer = $timers/dash_cooldown

var speed = normal_speed
var jump_count: int = 0
var able_to_dash: bool = true

func _ready():
	# set values
	dash_timer.wait_time = dash_cooldown

func _physics_process(delta):
	# apply gravity
	if not is_on_floor():
		velocity.y += gravity * delta
	# handle user input for movement
	movement()
	# handle animation
	animation()

func movement():
	# handle jump
	if Input.is_action_just_pressed("ui_accept"):
		if is_on_floor():
			velocity.y = - jump_force
			jump_count = 1
		else:
			if jump_count < max_jump_count:
				velocity.y = - double_jump_force
				jump_count += 1

	# reset jump count
	if is_on_floor() and not Input.is_action_just_pressed("ui_accept"):
		jump_count = 0
		
	# handle movement  a
	var direction = Input.get_axis("ui_left", "ui_right")

	# handle dash
	handle_dash_input()
	
	# calculate velocity
	if Input.is_action_pressed("sprint"):
		velocity.x = direction * (speed * sprint_factor)
	else:
		velocity.x = direction * speed
	
	# flip based on the direction
	if direction > 0:
		anim.flip_h = false
	elif direction < 0:
		anim.flip_h = true
	
	# move player
	move_and_slide()


func animation():
	if is_on_floor():
		if velocity.x != 0:
			anim.play("run")
		else:
			anim.play("idle")
	else:
		if velocity.y < 0:
			anim.play("jump")
		else:
			anim.play("fall")


func handle_dash_input():
	if Input.is_action_just_pressed("dash") and able_to_dash:
		speed = speed * dash_factor
		able_to_dash = false
		dash_timer.start()


func _on_dash_cooldown_timeout() -> void:
	speed = normal_speed
	able_to_dash = true
