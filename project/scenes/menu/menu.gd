extends Control

class_name Menu

@onready var button_1: TextureButton = $Background/MainContainer/BoardsContainer/Button1
@onready var button_2: TextureButton = $Background/MainContainer/BoardsContainer/Button2
@onready var button_3: TextureButton = $Background/MainContainer/BoardsContainer/Button3
@onready var button_4: TextureButton = $Background/MainContainer/BoardsContainer/Button4
@onready var version: Label = $Background/MainContainer/Version

const MAIN = preload("uid://cc6lk7vc8gjft")
const SETTINGS = preload("uid://cg0tbaji0dkio")

var board_buttons: Array[TextureButton] = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	board_buttons.append(button_1)
	board_buttons.append(button_2)
	board_buttons.append(button_3)
	board_buttons.append(button_4)
	GlobalSettings.load_config()
	board_buttons[GlobalSettings.number_of_boards-1].press()
	version.text = ProjectSettings.get_setting("application/config/version")

func _on_button_board_toggled(toggled_on: bool) -> void:
	for b in board_buttons:
		if b.button_pressed:
			b.self_modulate = Color(1,1,1,1)
			var i: int = board_buttons.find(b)
			GlobalSettings.number_of_boards = i+1
			GlobalSettings.save_config()
		else:
			b.self_modulate = Color(1,1,1,0.5)
		

func _on_play_pressed() -> void:
	var main: Main = MAIN.instantiate()
	get_tree().change_scene_to_node(main)
	
func _on_settings_pressed() -> void:
	var settings: Settings = SETTINGS.instantiate()
	get_tree().change_scene_to_node(settings)
	
func _notification(what):
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		get_tree().quit()
