extends Node3D
@export var roster: EnemyRoster
@export var mob_scene : PackedScene
#var window_ratio := Vector2(get_window().size).aspect()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _start_triggered() -> void:
	$MetaData/MobTimer.start()

func _on_mob_timeout() -> void:
	var mob = mob_scene.instantiate()
	
	var mob_spawn_location = get_node("SpawnPath/SpawnLocations")
	mob_spawn_location.progress_ratio = randf()
	var type : EnemyType = roster.types.pick_random()	
	# Initialize call: starting location, what node to target, boolean for if it flies
	mob.initialize(mob_spawn_location.position,type)
	
	add_child(mob)
	
	#Conn.ecting the mob to the scoring label as part of the spawn
	mob.squashed.connect($UserInterface/ScoreLabel._on_mob_squashed.bind(mob.point_value))

func _on_player_killed() -> void:
	$MetaData/MobTimer.stop()
