extends CharacterBody3D

signal killed

@export var health_max := 10
var health := health_max
@export var speed_move := 10
@export var speed_turn := 1
@export var speed_jump := 5
@export var gravity := 10
@export var speed_bounce := 3
@export var max_jumps := 2

var target_velocity := Vector3.ZERO
var current_jumps := 0
var score := 0

func _on_mob_detection_body_entered(body: Node3D) -> void:
	health -= 1
	if health <= 0:
		die()
	
func die():
	killed.emit()
	queue_free()

func _physics_process(delta: float) -> void:
	if is_on_floor():
		current_jumps = 0
		
	var direction = Vector3.ZERO
	
	# Key Input definitions
	if Input.is_action_pressed("move_forward"):
		direction.z -= 1
	if Input.is_action_pressed("move_backward"):
		direction.z += 1
	if Input.is_action_pressed("move_left"):
		direction.x -= 1		
	if Input.is_action_pressed("move_right"):
		direction.x += 1
	if current_jumps < max_jumps && Input.is_action_just_pressed("jump"):
		target_velocity.y = speed_jump
		current_jumps += 1
	
	for index in range (get_slide_collision_count()):
		var collision = get_slide_collision(index)
	
		if collision.get_collider() == null:
			continue
		
		if collision.get_collider().is_in_group("mob"):
			var mob = collision.get_collider()
			if Vector3.UP.dot(collision.get_normal()) > 0.1:
				mob.squash()
				target_velocity.y += speed_bounce
				break
	
	# Direction and speed definitions
	if direction != Vector3.ZERO:
		direction = direction.normalized()
		$PlayerMesh.basis = Basis.looking_at(direction)
		$PlayerAnimation.speed_scale = 4
	else:
		$PlayerAnimation.speed_scale = 1	

	target_velocity.x = direction.x * speed_move
	target_velocity.z = direction.z * speed_move
	
	if not is_on_floor():
		target_velocity.y = target_velocity.y - (gravity * delta)
		
	velocity = target_velocity
	

	move_and_slide()
	# Added mesh arcing to ensure character animation aligns with turning	
	$PlayerMesh.rotation.x = PI / 6 * velocity.y / speed_jump
	
