extends Node

@export var robot_scene: PackedScene
@export var player: CharacterBody3D
@export var spawn_box: CollisionShape3D
@export var world_node: Node3D
@export var robot_group: Node3D

var minimum_player_radius: int = 20

var current_robots_to_spawn = 1
var robots_spawned = false

func _process(_delta: float):
	if robots_spawned and robot_group.get_child_count() == 0:
		robots_spawned = false
		current_robots_to_spawn = current_robots_to_spawn * 2
		spawn_robots(current_robots_to_spawn)
	
func _ready() -> void:
	spawn_robots(current_robots_to_spawn)

func spawn_robots(amount: int):
	for i in amount:
		spawn_robot()
	robots_spawned = true

func spawn_robot() -> void:
	if not robot_scene or not player or not spawn_box or not world_node or not robot_group:
		return
	
	var spawn_pos = _find_spawn_location()
	if spawn_pos == Vector3.ZERO:
		print("COULD NOT FIND SPAWN POSITION FOR ROBOT")
		return
	var robot = robot_scene.instantiate()
	robot.world_node = world_node
	robot.player = player
	robot_group.add_child(robot)
	robot.global_position = spawn_pos
	

func _find_spawn_location() -> Vector3:
	var box = spawn_box.shape
	var half_extents = box.size * 0.5
	var player_pos = player.global_position
	
	for i in 30:
		var point = Vector3(
			randf_range(-half_extents.x, half_extents.x),
			-2,
			randf_range(-half_extents.z, half_extents.z)
		)
		var world_point = spawn_box.global_transform * point
		
		if world_point.distance_to(player_pos) >= minimum_player_radius:
			return world_point
	
	return Vector3.INF # COULD NOT FIND SPAWN POS
