extends CharacterBody2D

enum State {
	IDLE,
	RUN,
	JUMP,
	FALL
}

signal state_switched(weight: int)

const SPEED = 300.0
const JUMP_VELOCITY = -400.0

var current_state : State = State.IDLE
var current_direction : int
var last_faced_direction : int

var jump_state_weight := 2
var nonjump_state_weight := 1

@onready var sprite := $Sprite

func _process(delta: float) -> void:
	match current_state:
		State.IDLE:
			play_idle_animation()
		State.RUN:
			play_run_animation()
		State.JUMP:
			play_jump_animation()
		State.FALL:
			play_fall_animation()

func play_idle_animation():
	sprite.play("idle")
	sprite.flip_h = last_faced_direction < 0

func play_run_animation():
	sprite.play("run")
	sprite.flip_h = last_faced_direction < 0

func play_jump_animation():
	sprite.play("jump")
	sprite.flip_h = last_faced_direction < 0

func play_fall_animation():
	sprite.play("fall")
	sprite.flip_h = last_faced_direction < 0

func _physics_process(delta: float) -> void:
	match current_state:
		State.IDLE:
			play_idle_logic()
		State.RUN:
			play_run_logic()
		State.JUMP:
			play_jump_logic(delta)
		State.FALL:
			play_fall_logic(delta)
	
	move_and_slide()

func play_idle_logic():
	# What should be important to run
	
	# Transitions
	current_direction = Input.get_axis("left", "right")
	if current_direction != 0:
		print("IDLE -> RUN")
		current_state = State.RUN
		state_switched.emit(nonjump_state_weight)
		return
	
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		print("IDLE -> JUMP")
		current_state = State.JUMP
		state_switched.emit(jump_state_weight)
		return
	
	if not is_on_floor():
		print("IDLE -> FALL")
		current_state = State.FALL
		state_switched.emit(nonjump_state_weight)
		return
		
	# Logic
	velocity = Vector2.ZERO
	
func play_run_logic():
	# Transitions
	# RUN to IDLE
	current_direction = Input.get_axis("left", "right")
	if current_direction == 0:
		print("RUN -> IDLE")
		current_state = State.IDLE
		state_switched.emit(nonjump_state_weight)
		return
	
	# RUN to JUMP
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		print("RUN -> JUMP")
		current_state = State.JUMP
		state_switched.emit(jump_state_weight)
		return
	
	# RUN to FALL
	if not is_on_floor():
		print("RUN -> FALL")
		current_state = State.FALL
		state_switched.emit(nonjump_state_weight)
		return
	
	# Logic
	velocity.x = SPEED * current_direction
	last_faced_direction = current_direction

func play_jump_logic(delta: float):
	# Transitions
	current_direction = Input.get_axis("left", "right")
	if is_on_floor():
		# JUMP to RUN
		if current_direction != 0:
			print("JUMP -> RUN")
			current_state = State.RUN
			state_switched.emit(nonjump_state_weight)
			return
		
		# JUMP to IDLE
		elif  current_direction == 0:
			print("JUMP -> IDLE")
			current_state = State.IDLE
			state_switched.emit(nonjump_state_weight)
			return
	
	if velocity.y > 0:
		print("JUMP -> FALL")
		current_state = State.FALL
		state_switched.emit(nonjump_state_weight)
		return
	
	# Logic
	velocity += get_gravity() * delta
	velocity.x = SPEED * current_direction
	last_faced_direction = current_direction

func play_fall_logic(delta: float):
	# Transitions
	current_direction = Input.get_axis("left", "right")
	if is_on_floor():
		if current_direction == 0:
			print("FALL -> IDLE")
			current_state = State.IDLE
			state_switched.emit(nonjump_state_weight)
			return
		elif current_direction != 0:
			print("FALL -> RUN")
			current_state = State.RUN
			state_switched.emit(nonjump_state_weight)
			return
	
	# Logic
	velocity += get_gravity() * delta
	velocity.x = SPEED * current_direction
	last_faced_direction = current_direction
