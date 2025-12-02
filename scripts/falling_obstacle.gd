extends Area2D

# Falling settings
@export var fall_speed: float = 200.0  # Speed of falling (increased for more impact)
@export var fall_delay: float = 1.5  # Delay before it starts falling (warning time)

var is_falling: bool = false
var fall_timer: float = 0.0
var camera: Camera2D = null
var original_color: Color

@export var cleanup_distance: float = 600.0

func _ready():
	# Connect collision signal
	body_entered.connect(_on_body_entered)
	
	# Find references
	camera = get_tree().get_first_node_in_group("camera")
	
	# Store original color and make it a warning color (blinking effect)
	if has_node("Sprite2D"):
		var sprite = get_node("Sprite2D")
		original_color = sprite.modulate
		sprite.modulate = Color(1.0, 0.8, 0.2)  # Yellow warning color
		
		# Start blinking animation to warn player
		start_warning_blink()
	
	# Start the fall timer
	fall_timer = fall_delay

func _process(delta):
	# Count down to fall
	if not is_falling:
		fall_timer -= delta
		if fall_timer <= 0.0:
			start_falling()
	
	# Fall downward
	if is_falling:
		position.y += fall_speed * delta
	
	# Clean up if too far below camera
	if camera != null:
		if position.y > camera.position.y + cleanup_distance:
			queue_free()

func start_warning_blink():
	# Create a blinking effect to warn the player
	var tween = create_tween()
	tween.set_loops()
	if has_node("Sprite2D"):
		var sprite = get_node("Sprite2D")
		tween.tween_property(sprite, "modulate:a", 0.3, 0.2)
		tween.tween_property(sprite, "modulate:a", 1.0, 0.2)

func start_falling():
	is_falling = true
	# Make it solid red and stop blinking
	if has_node("Sprite2D"):
		var sprite = get_node("Sprite2D")
		var tween = create_tween()
		sprite.modulate = Color(1.0, 0.2, 0.2, 1.0)  # Bright red when falling
	print("Falling obstacle dropping!")

func _on_body_entered(body):
	# Check if player hit the obstacle
	if body.is_in_group("player"):
		# Check if player is invincible (has wings)
		if body.has_method("is_invincible") and body.is_invincible():
			print("Player is invincible! Falling obstacle destroyed!")
			queue_free()
			return
		
		print("Player hit a falling obstacle! Game Over")
		var game_manager = get_tree().get_first_node_in_group("game_manager")
		if game_manager and game_manager.has_method("end_game"):
			game_manager.end_game()
