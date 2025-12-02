extends Area2D
# Power-up settings
@export var rotation_speed: float = 2.0  # Visual spinning effect

func _ready():
	# Connect collision signal
	body_entered.connect(_on_body_entered)

func _process(delta):
	# Rotate the power-up for visual appeal
	rotation += rotation_speed * delta

func _on_body_entered(body):
	# Check if player collected it
	if body.is_in_group("player") and body.has_method("activate_wings"):
		body.activate_wings()
		# Remove the power-up
		queue_free()
