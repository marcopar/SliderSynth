extends Control

class_name Menu

@onready var button_1: TextureButton = $Background/MainContainer/BoardsContainer/Button1
@onready var button_2: TextureButton = $Background/MainContainer/BoardsContainer/Button2
@onready var button_3: TextureButton = $Background/MainContainer/BoardsContainer/Button3
@onready var button_4: TextureButton = $Background/MainContainer/BoardsContainer/Button4

const MAIN = preload("uid://cc6lk7vc8gjft")

var number_of_boards: int = 1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	load_config()
	toggle_button(number_of_boards)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func toggle_button(button: int) -> void:
	match(button):
			1:
				button_1.press()
			2:
				button_2.press()
			3:
				button_3.press()
			4:
				button_4.press()
			_:
				button_1.press()

func _on_button_1_toggled(toggled_on: bool) -> void:
	if toggled_on:
		button_1.self_modulate = Color(1,1,1,1)
	else:
		button_1.self_modulate = Color(1,1,1,0.5)
	number_of_boards = 1
	save_config()

func _on_button_2_toggled(toggled_on: bool) -> void:
	if toggled_on:
		button_2.self_modulate = Color(1,1,1,1)
	else:
		button_2.self_modulate = Color(1,1,1,0.5)
	number_of_boards = 2
	save_config()

func _on_button_3_toggled(toggled_on: bool) -> void:
	if toggled_on:
		button_3.self_modulate = Color(1,1,1,1)
	else:
		button_3.self_modulate = Color(1,1,1,0.5)
	number_of_boards = 3
	save_config()

func _on_button_4_toggled(toggled_on: bool) -> void:
	if toggled_on:
		button_4.self_modulate = Color(1,1,1,1)
	else:
		button_4.self_modulate = Color(1,1,1,0.5)
	number_of_boards = 4
	save_config()
		
func load_config() -> void:
	var filename: String = "user://main.cfg"
	var config_file: ConfigFile = ConfigFile.new()	
	var error: Error = config_file.load(filename)
	
	if error != OK:
		print("Settings file error, creating default config %s" % filename)
		config_file.save(filename)
		error = config_file.load(filename)
		if error != OK:
			print("Settings file error %s" % filename)
			return
		
	number_of_boards =  config_file.get_value("Settings", "number_of_boards", 1)
	
	
func save_config() -> void:
	var filename: String = "user://main.cfg"
	var config_file: ConfigFile = ConfigFile.new()
	
	config_file.set_value("Settings", "number_of_boards", number_of_boards)
	config_file.save(filename)


func _on_texture_button_pressed() -> void:
	var main: Main = MAIN.instantiate()
	main.number_of_boards = number_of_boards
	get_tree().change_scene_to_node(main)
	
