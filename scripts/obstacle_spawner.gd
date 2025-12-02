extends Node2D

# Spawner settings
@export var rock_scene: PackedScene  # Assign your rock scene here
@export var moving_obstacle_scene: PackedScene  # Assign moving obstacle scene
@export var falling_obstacle_scene: PackedScene  # Assign falling obstacle scene
@export var wings_scene: PackedScene  # Assign wings power-up scene here
@export var spawn_interval: float = 2.0  # Time between spawns (seconds)
@export var spawn_distance_above_camera: float = 400.0  # How far above camera to spawn
@export var minimum_vertical_spacing: float = 200.0  # Minimum space between obstacle rows
@export var wings_spawn_chance: float = 0.15  # 15% chance to spawn wings instead of rocks
@export var special_obstacle_chance: float = 0.3  # 30% chance for moving/falling obstacles
@export var game_started: bool = false

# Lane positions (should match player's position_x)
var lane_positions: Array = [-200, 0, 200]  # LEFT, MIDDLE, RIGHT

# Spawning state
var spawn_timer: float = 0.0
var camera: Camera2D = null
var last_spawn_y: float = 0.0  # Track last spawn position

func _ready():
	# Find the camera
	camera = get_tree().get_first_node_in_group("camera")
	
	if camera == null:
		push_error("Camera not found! Add camera to 'camera' group")

func _process(delta):
	if not game_started or camera == null:
		return
	
	# Count down spawn timer
	spawn_timer -= delta
	
	if spawn_timer <= 0.0:
		# Randomly decide: spawn wings or obstacles?
		if randf() < wings_spawn_chance and wings_scene != null:
			spawn_wings()
		else:
			spawn_obstacle()
		
		spawn_timer = spawn_interval

func spawn_obstacle():
	if rock_scene == null:
		push_error("Rock scene not assigned to spawner!")
		return
	
	# Calculate spawn Y position
	var spawn_y = camera.position.y - spawn_distance_above_camera
	
	# Check if enough vertical space has passed since last spawn
	if last_spawn_y != 0.0 and abs(spawn_y - last_spawn_y) < minimum_vertical_spacing:
		# Not enough space yet, skip this spawn
		return
	
	# Update last spawn position
	last_spawn_y = spawn_y
	
	# Decide what type of obstacle to spawn
	var use_special = randf() < special_obstacle_chance
	
	if use_special and (moving_obstacle_scene != null or falling_obstacle_scene != null):
		# Spawn a special obstacle (moving or falling)
		spawn_special_obstacle(spawn_y)
	else:
		# Spawn regular rocks
		spawn_regular_rocks(spawn_y)

func spawn_regular_rocks(spawn_y: float):
	# Choose 1 or 2 random lanes to block (always leave at least one lane open)
	var num_rocks = randi_range(1, 2)
	
	# Get all available lane indices
	var available_lanes = [0, 1, 2]  # LEFT, MIDDLE, RIGHT
	
	# Randomly select lanes to block
	var blocked_lanes = []
	for i in range(num_rocks):
		if available_lanes.size() == 0:
			break
		
		var random_index = randi() % available_lanes.size()
		var lane_index = available_lanes[random_index]
		blocked_lanes.append(lane_index)
		available_lanes.remove_at(random_index)
	
	# Spawn rocks in the blocked lanes
	for lane_index in blocked_lanes:
		var new_rock = rock_scene.instantiate()
		var spawn_x = lane_positions[lane_index]
		new_rock.position = Vector2(spawn_x, spawn_y)
		get_parent().add_child(new_rock)

func spawn_special_obstacle(spawn_y: float):
	# Decide between moving or falling obstacle
	var obstacle_scene: PackedScene = null
	
	if moving_obstacle_scene != null and falling_obstacle_scene != null:
		# Both available, pick randomly
		obstacle_scene = moving_obstacle_scene if randf() > 0.5 else falling_obstacle_scene
	elif moving_obstacle_scene != null:
		obstacle_scene = moving_obstacle_scene
	elif falling_obstacle_scene != null:
		obstacle_scene = falling_obstacle_scene
	
	if obstacle_scene == null:
		return
	
	# Spawn in a random lane
	var lane_index = randi() % lane_positions.size()
	var obstacle = obstacle_scene.instantiate()
	var spawn_x = lane_positions[lane_index]
	obstacle.position = Vector2(spawn_x, spawn_y)
	get_parent().add_child(obstacle)
	
	print("Special obstacle spawned!")

func spawn_wings():
	if wings_scene == null:
		return
	
	# Calculate spawn position
	var spawn_y = camera.position.y - spawn_distance_above_camera
	
	# Check spacing
	if last_spawn_y != 0.0 and abs(spawn_y - last_spawn_y) < minimum_vertical_spacing:
		return
	
	last_spawn_y = spawn_y
	
	# Spawn wings in a random lane
	var lane_index = randi() % lane_positions.size()
	var wings = wings_scene.instantiate()
	var spawn_x = lane_positions[lane_index]
	wings.position = Vector2(spawn_x, spawn_y)
	get_parent().add_child(wings)
	print("Wings power-up spawned!")

func start_spawning():
	game_started = true
	spawn_timer = spawn_interval

func stop_spawning():
	game_started = false

# Adjust difficulty
func increase_difficulty():
	# Spawn obstacles faster (minimum 0.8 seconds)
	spawn_interval = max(0.8, spawn_interval - 0.15)
	print("Spawner: spawn interval now " + str(spawn_interval) + "s")
