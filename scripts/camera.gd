extends Camera2D

# Camera settings
@export var scroll_speed: float = 50.0  # Pixels per second the camera moves down
@export var game_started: bool = false  # Will be set by GameManager

# Player reference
@export var player: CharacterBody2D = null

# Death zone settings
@export var death_zone_offset: float = 400.0  # How far below camera center player can go before dying

func _ready():
	# Make this the active camera
	make_current()
	
	# IMPORTANT: Disable position smoothing to prevent camera following player
	position_smoothing_enabled = false
	
	# If player not assigned, try to find it
	if player == null:
		player = get_tree().get_first_node_in_group("player")
	
	# Ensure game is paused until start
	game_started = false

func _process(delta):
	if not game_started:
		return
	
	# Check if player has wings power-up
	var player_flying = false
	if player != null and player.has_method("is_invincible"):
		player_flying = player.is_invincible()
	
	if player_flying:
		# Follow the player upward when they have wings
		if player != null:
			# Smoothly move camera to keep player in view
			var target_y = player.position.y - 200.0  # Keep player 200px below camera center
			position.y = move_toward(position.y, target_y, scroll_speed * 3.0 * delta)
	else:
		# Normal upward scrolling
		position.y -= scroll_speed * delta
	
	# Check if player fell too far behind
	if player != null:
		check_player_death()

func check_player_death():
	# Calculate death line position (below the camera view)
	var death_line_y = position.y + death_zone_offset
	
	# Check if player is below the death line
	if player.position.y > death_line_y:
		player_died()

func player_died():
	# Stop the game
	game_started = false
	print("Player fell! Game Over")
	# You can emit a signal here or call a game manager
	# For now, we'll just restart after a delay
	await get_tree().create_timer(2.0).timeout
	get_tree().reload_current_scene()

# Call this function to start the game
func start_game():
	game_started = true

# Call this to change difficulty
func increase_speed(amount: float):
	scroll_speed += amount
