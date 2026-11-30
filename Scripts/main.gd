extends Node3D
@export var roster: EnemyRoster
@export var mob_scene : PackedScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$UserInterface/PlayAgain_Bkg.hide()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

# Helper: Catches any pressed events
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") and $UserInterface/PlayAgain_Bkg.visible:
		get_tree().reload_current_scene()

# Signal (Listener): Starts MobTimer when called
func _start_triggered() -> void:
	$MetaData/MobTimer.start()

# Signal (Listener): Instantiates and initializes a new mob along the SpawnPath/SpawnLocations
# 	+ also handles point collection when a mob is killed
func _on_mob_timeout() -> void:
	var mob = mob_scene.instantiate()
	
	var mob_spawn_location = get_node("SpawnPath/SpawnLocations")
	mob_spawn_location.progress_ratio = randf()
	var type : EnemyType = roster.types.pick_random()	
	# Initialize call: starting location, what node to target, boolean for if it flies
	mob.initialize(mob_spawn_location.position,type)
	
	add_child(mob)
	
	#Conn.ecting the mob to the scoring label as part of the spawn
	mob.squashed.connect($UserInterface/Score_Label._on_mob_squashed.bind(mob.point_value))

# Signal (Listener): Stops MobTimer and reveals PlayAgain* nodes when called
func _on_player_killed() -> void:
	$MetaData/MobTimer.stop()
	$UserInterface/PlayAgain_Bkg.show()
