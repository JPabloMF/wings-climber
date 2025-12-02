extends Control

# UI References
@onready var score_label: Label = $ScoreLabel
@onready var high_score_label: Label = $HighScoreLabel
@onready var start_message: Label = $StartMessage
@onready var game_over_label: Label = $GameOverLabel
@onready var difficulty_label: Label = $DifficultyLabel

var game_manager: Node = null

func _ready():
	# Find game manager
	game_manager = get_tree().get_first_node_in_group("game_manager")
	
	if game_manager != null:
		game_manager.score_changed.connect(_on_score_changed)
		game_manager.game_started.connect(_on_game_started)
		game_manager.game_over.connect(_on_game_over)
		
		# Update high score display
		high_score_label.text = "High Score: " + str(game_manager.high_score)
	
	# Show start message
	game_over_label.visible = false
	start_message.visible = true
	
	# Hide difficulty label initially
	if difficulty_label:
		difficulty_label.visible = false

func _process(delta):
	# Update difficulty display
	if game_manager != null and difficulty_label != null:
		if game_manager.game_active:
			difficulty_label.visible = true
			difficulty_label.text = "Level: " + str(game_manager.difficulty_level + 1)
		else:
			difficulty_label.visible = false

func _input(event):
	# Start game on SPACE press
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("jump_up"):
		if start_message.visible and game_manager != null:
			game_manager.start_game()

func _on_score_changed(new_score: int):
	score_label.text = "Score: " + str(new_score)

func _on_game_started():
	start_message.visible = false
	score_label.text = "Score: 0"
	if difficulty_label:
		difficulty_label.visible = true
		difficulty_label.text = "Level: 1"

func _on_game_over(final_score: int):
	game_over_label.text = "Game Over!\nFinal Score: " + str(final_score)
	game_over_label.visible = true
	
	# Update high score if needed
	if game_manager != null:
		high_score_label.text = "High Score: " + str(game_manager.high_score)
