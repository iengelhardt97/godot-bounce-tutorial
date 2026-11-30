class_name EnemyType
extends Resource

# Set attributes
@export var speed_min := 5
@export var speed_max := 8
@export var enemy_spd_turn := 4 #in radians
@export var point_value := 1

# Set behavior
@export var can_fly : bool
@export var prey_group : String
@export var follow_distance := 1

# Allow setting appearance
@export var color : Color = Color.WHITE
