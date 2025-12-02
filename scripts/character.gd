extends CharacterBody2D

# Movement configuration
enum Position { LEFT, MIDDLE, RIGHT }
var current_position: Position = Position.MIDDLE
var is_moving: bool = false
var game_active: bool = false  # Controlled by GameManager

# Wings power-up state
var has_wings: bool = false
var wings_timer: float = 0.0
@export var wings_duration: float = 3.0  # How long wings last
@export var wings_fly_speed: float = 300.0  # How fast you fly upward

# Sprite references
@onready var sprite: Sprite2D = $Sprite2D if has_node("Sprite2D") else null
@export var normal_texture: Texture2D  # Assign normal sprite in Inspector
@export var wings_texture: Texture2D   # Assign wings sprite in Inspector
var original_scale: Vector2

# Position coordinates (X values for each lane)
var position_x: Dictionary = {
	Position.LEFT: -200,
	Position.MIDDLE: 0,
	Position.RIGHT: 200
}

# Movement settings
@export var move_duration: float = 0.3  # Time to complete one move (seconds)
@export var climb_distance: float = 150  # How far up the character moves per jump

# Animation tracking
var move_timer: float = 0.0
var start_pos: Vector2
var target_pos: Vector2

func _ready():
	# Set initial position
	position = Vector2(position_x[current_position], position.y)
	
	# Store original sprite scale
	if sprite != null:
		original_scale = sprite.scale
		# If textures aren't assigned, try to use current texture as normal
		if normal_texture == null and sprite.texture != null:
			normal_texture = sprite.texture
	
	# Wait for game to start
	var game_manager = get_tree().get_first_node_in_group("game_manager")
	if game_manager != null:
		game_manager.game_started.connect(_on_game_started)

func _on_game_started():
	game_active = true

func _process(delta):
	# Handle wings power-up
	if has_wings:
		wings_timer -= delta
		
		# Fly upward rapidly
		position.y -= wings_fly_speed * delta
		
		# Check if wings expired
		if wings_timer <= 0.0:
			deactivate_wings()
		
		return  # Skip normal movement when flying
	
	# Handle normal movement animation
	if is_moving:
		move_timer += delta
		var progress = move_timer / move_duration
		
		if progress >= 1.0:
			# Movement complete
			position = target_pos
			is_moving = false
			move_timer = 0.0
		else:
			# Smooth interpolation (ease-out for natural feel)
			var ease_progress = ease_out_cubic(progress)
			position = start_pos.lerp(target_pos, ease_progress)

func _input(event):
	# Only accept input when game is active and not currently moving
	if not game_active or is_moving:
		return
	
	# Can't manually move while flying
	if has_wings:
		return
	
	if event.is_action_pressed("move_left"):  # Q key
		move_to_position(Position.LEFT)
	elif event.is_action_pressed("move_middle"):  # W key
		move_to_position(Position.MIDDLE)
	elif event.is_action_pressed("move_right"):  # E key
		move_to_position(Position.RIGHT)
	elif event.is_action_pressed("jump_up"):  # SPACE key
		jump_straight_up()

func move_to_position(new_position: Position):
	# Don't move if already at target position
	if new_position == current_position:
		# If pressing the same lane key, jump straight up instead
		jump_straight_up()
		return
	
	# Start movement
	current_position = new_position
	is_moving = true
	move_timer = 0.0
	
	start_pos = position
	target_pos = Vector2(position_x[new_position], position.y - climb_distance)

func jump_straight_up():
	# Jump straight up in the current lane
	is_moving = true
	move_timer = 0.0
	
	start_pos = position
	target_pos = Vector2(position.x, position.y - climb_distance)

# Wings power-up functions
func activate_wings():
	has_wings = true
	wings_timer = wings_duration
	is_moving = false  # Cancel any current movement
	print("Wings activated! Flying for " + str(wings_duration) + " seconds")
	
	# Change sprite to wings version
	if sprite != null and wings_texture != null:
		sprite.texture = wings_texture
		# Optional: make sprite bigger to emphasize power
		sprite.scale = original_scale * 1.3
	
	# Visual feedback - yellow tint
	modulate = Color(1.0, 1.0, 0.5)

func deactivate_wings():
	has_wings = false
	
	# Restore normal sprite
	if sprite != null and normal_texture != null:
		sprite.texture = normal_texture
		sprite.scale = original_scale
	
	# Reset color
	modulate = Color(1.0, 1.0, 1.0)
	print("Wings expired!")

func is_invincible() -> bool:
	return has_wings

# Easing function for smooth movement
func ease_out_cubic(t: float) -> float:
	return 1.0 - pow(1.0 - t, 3.0)
