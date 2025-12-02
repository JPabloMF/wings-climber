extends Node

# Game state
var score: int = 0
var high_score: int = 0
var game_active: bool = false
var start_position_y: float = 0.0
var game_time: float = 0.0  # Track how long the game has been running

# Difficulty settings
@export var difficulty_increase_interval: float = 10.0  # Increase difficulty every 10 seconds
var difficulty_timer: float = 0.0
var difficulty_level: int = 0

# References
var player: CharacterBody2D = null
var camera: Camera2D = null
var ui: Control = null

# Signals
signal score_changed(new_score: int)
signal game_over(final_score: int)
signal game_started()

func _ready():
	# Load high score from save file
	load_high_score()
	
	# Find game objects
	player = get_tree().get_first_node_in_group("player")
	camera = get_tree().get_first_node_in_group("camera")
	
	# Wait a frame for UI to be ready
	await get_tree().process_frame
	ui = get_tree().get_first_node_in_group("ui")

func _process(delta):
	if not game_active or player == null:
		return
	
	# Track game time
	game_time += delta
	
	# Calculate score based on distance climbed (negative Y = up)
	var distance_climbed = start_position_y - player.position.y
	var new_score = int(distance_climbed / 10)  # 1 point per 10 pixels climbed
	
	if new_score > score:
		score = new_score
		score_changed.emit(score)
	
	# Progressive difficulty
	difficulty_timer += delta
	if difficulty_timer >= difficulty_increase_interval:
		difficulty_timer = 0.0
		increase_difficulty()

func start_game():
	game_active = true
	score = 0
	game_time = 0.0
	difficulty_level = 0
	difficulty_timer = 0.0
	
	if player != null:
		start_position_y = player.position.y
	
	# Start camera and spawner
	if camera != null and camera.has_method("start_game"):
		camera.start_game()
	
	var spawner = get_tree().get_first_node_in_group("spawner")
	if spawner != null and spawner.has_method("start_spawning"):
		spawner.start_spawning()
	
	game_started.emit()

func end_game():
	if not game_active:
		return
	
	game_active = false
	
	# Update high score
	if score > high_score:
		high_score = score
		save_high_score()
	
	game_over.emit(score)
	
	# Restart after delay
	await get_tree().create_timer(2.0).timeout
	get_tree().reload_current_scene()

func load_high_score():
	if FileAccess.file_exists("user://high_score.save"):
		var file = FileAccess.open("user://high_score.save", FileAccess.READ)
		high_score = file.get_32()
		file.close()

func save_high_score():
	var file = FileAccess.open("user://high_score.save", FileAccess.WRITE)
	file.store_32(high_score)
	file.close()

func increase_difficulty():
	difficulty_level += 1
	
	print("Difficulty increased to level " + str(difficulty_level))
	
	# Increase camera speed
	if camera != null and camera.has_method("increase_speed"):
		camera.increase_speed(5.0)  # Add 5 pixels/sec to camera speed
	
	# Increase obstacle spawn rate
	var spawner = get_tree().get_first_node_in_group("spawner")
	if spawner != null and spawner.has_method("increase_difficulty"):
		spawner.increase_difficulty()
