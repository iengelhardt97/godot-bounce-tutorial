extends CharacterBody3D
signal squashed

@onready var nav_agent : NavigationAgent3D = $NavigationAgent3D	
var type : EnemyType
var move_target : Node3D
var point_value : int
var speed : float
var chase_range : int
var initialized := false

# Helper: Freezes enemy physics and throws error (red) message
func _fail_freezer(err_message : String) -> void:
	push_error(err_message)
	set_physics_process(false)

# Helper: Resets the y vector if the EnemyType cannot fly
func _check_flight(target : Vector3) -> Vector3:
	if not type.can_fly:
		target.y = position.y
	return target

# Helper: Safety net for enemies with prey_group ("",null)
func _fix_prey(param_type : EnemyType, param_def: String) -> Node3D:
	if param_type.prey_group == "":
		param_type.prey_group = param_def
		push_warning("Prey group is blank. Attempt: Set to " + param_def)
	var return_target = get_tree().get_first_node_in_group(param_type.prey_group)
	if return_target == null:
		_fail_freezer("Set prey type failed using " + param_type.prey_group + ". Enemy type does not have valid prey group.")
		return null
	return return_target

# Helper: Snaps the object to look in the direction of the specified target
func _look_at_target(target : Vector3) -> void:
	if position.distance_to(target) >= 0.01:
		look_at_from_position(position,target,Vector3.UP)

func squash():
	squashed.emit()
	queue_free()

# Routine: Adjusts look to target (if set) and updates movement
func _physics_process(delta: float) -> void:
	
	if not is_instance_valid(move_target):
		return # Skips if target is not valid (such as player not on map); enabled for respawn

	# Checks whether the type is not a charger and if they're within range of their prey to change direction
	if not type.prey_group == "" && position.distance_to(move_target.position) <= chase_range:
		var prey_position := move_target.global_position		

	# Sets aim to NavMesh's next point if type cannot fly
		if not type.can_fly:
			nav_agent.target_position = move_target.global_position
			prey_position = _check_flight(nav_agent.get_next_path_position())

	# All enemies with prey-in-range aim at it
		_look_at_target(prey_position)

	velocity = -transform.basis.z * speed
	move_and_slide()

# Setup: Sets base attributes for the instance
func initialize(param_position : Vector3, param_type : EnemyType) -> void:
	type = param_type
	point_value = type.point_value
	position = param_position
	speed = randf_range(type.speed_min,type.speed_max)
	chase_range = type.follow_distance
	initialized = true

# Setup: Checks missing (prey, type, initialize(), sets (material color, initial direction)
func _ready() -> void:
	if type == null:
		_fail_freezer("Enemy type not set")
		return
		
	if not initialized:
		initialize(position,type)

	if move_target == null:
		move_target = _fix_prey(type,"player")
		if move_target == null:
			return # Still checks after attempting _fix_prey() as it could still cause a crash at end-of-call

	var mat := StandardMaterial3D.new()
	mat.albedo_color = type.color
	%EnemyMesh.material_override = mat
	
	_look_at_target(_check_flight(move_target.position))

# Exit: Frees node when enemy is outside the camera's visibility
func _departed_from_screen() -> void:
	queue_free()
