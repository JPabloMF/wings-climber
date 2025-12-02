extends Area2D
# Rock will destroy itself when it goes too far below the camera
@export var cleanup_distance: float = 600.0

var camera: Camera2D = null

func _ready():
	# Connect collision signal
	body_entered.connect(_on_body_entered)
	
	# Find the camera
	camera = get_tree().get_first_node_in_group("camera")

func _process(delta):
	# Clean up rock if it's too far below the camera
	if camera != null:
		if position.y > camera.position.y + cleanup_distance:
			queue_free()

func _on_body_entered(body):
	# Check if player hit the rock
	if body.is_in_group("player"):
		# Check if player is invincible (has wings)
		if body.has_method("is_invincible") and body.is_invincible():
			print("Player is invincible! Rock destroyed!")
			queue_free()  # Destroy the rock instead
			return
		
		print("Player hit a rock! Game Over")
		# Notify player or game manager about collision
		if body.has_method("hit_obstacle"):
			body.hit_obstacle()
		else:
			# Fallback: end game through game manager
			var game_manager = get_tree().get_first_node_in_group("game_manager")
			if game_manager and game_manager.has_method("end_game"):
				game_manager.end_game()
			else:
				await get_tree().create_timer(1.0).timeout
				get_tree().reload_current_scene()
