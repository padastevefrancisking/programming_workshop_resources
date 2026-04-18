extends Node2D

@export var character : CharacterBody2D
@export var state_switch_label : Label
@export var door_notification_label : Label
@export var main_menu_button : Button
@export var quit_button : Button

var state_switch_count := 0
var game_stats : GameStats

var DATA_PERSISTENCE_PATH := "user://game_stats.tres"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Loading game stats
	if FileAccess.file_exists(DATA_PERSISTENCE_PATH):
		var r = ResourceLoader.load(DATA_PERSISTENCE_PATH)
		game_stats = r as GameStats
	else:
		game_stats = GameStats.new()
		
	state_switch_label.text = "State Switches: %d" % state_switch_count


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and not get_tree().is_paused():
		main_menu_button.visible = true
		quit_button.visible = true
		get_tree().set_pause(true)
		
	elif event.is_action_pressed("pause") and get_tree().is_paused():
		main_menu_button.visible = false
		quit_button.visible = false
		get_tree().set_pause(false)


func _on_character_state_switched(weight: int) -> void:
	game_stats.state_switch_count += weight
	state_switch_label.text = "State Switches: %d" % game_stats.state_switch_count


func _on_door_body_entered(body: Node2D) -> void:
	var char_body = body as CharacterBody2D
	if char_body == character:
		door_notification_label.visible = true


func _on_door_body_exited(body: Node2D) -> void:
	var char_body = body as CharacterBody2D
	if char_body == character:
		door_notification_label.visible = false


func _on_main_menu_pressed() -> void:
	get_tree().set_pause(false)
	get_tree().change_scene_to_file("res://Scenes/MainMenu.tscn")


func _on_quit_pressed() -> void:
	get_tree().quit()
	
func _exit_tree() -> void:
	ResourceSaver.save(game_stats, DATA_PERSISTENCE_PATH)
