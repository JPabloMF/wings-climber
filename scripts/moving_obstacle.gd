extends Area2D

# Movement settings
@export var move_speed: float = 100.0  # Speed of horizontal movement
@export var move_range: float = 400.0  # How far it moves left/right

var start_x: float = 0.0
var direction: int = 1  # 1 = right, -1 = left
var camera: Camera2D = null

@export var cleanup_distance: float = 600.0

func _ready():
	# Connect collision signal
	body_entered.connect(_on_body_entered)
	
	# Find the camera
	camera = get_tree().get_first_node_in_group("camera")
	
	# Store starting position
	start_x = position.x
	
	# Randomize starting direction
	direction = 1 if randf() > 0.5 else -1

func _process(delta):
	# Move horizontally
	position.x += move_speed * direction * delta
	
	# Reverse direction if reached the range limit
	if abs(position.x - start_x) >= move_range:
		direction *= -1
	
	# Clean up if too far below camera
	if camera != null:
		if position.y > camera.position.y + cleanup_distance:
			queue_free()

func _on_body_entered(body):
	# Check if player hit the obstacle
	if body.is_in_group("player"):
		# Check if player is invincible (has wings)
		if body.has_method("is_invincible") and body.is_invincible():
			print("Player is invincible! Moving obstacle destroyed!")
			queue_free()
			return
		
		print("Player hit a moving obstacle! Game Over")
		var game_manager = get_tree().get_first_node_in_group("game_manager")
		if game_manager and game_manager.has_method("end_game"):
			game_manager.end_game()
