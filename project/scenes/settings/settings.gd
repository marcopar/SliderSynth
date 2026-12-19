extends Control

class_name Settings

@onready var sr_11025: Button = $"Background/MainContainer/VBoxContainer/HBoxContainer/sr11025"
@onready var sr_22050: Button = $"Background/MainContainer/VBoxContainer/HBoxContainer/sr22050"
@onready var sr_44100: Button = $"Background/MainContainer/VBoxContainer/HBoxContainer/sr44100"
@onready var sr_48000: Button = $Background/MainContainer/VBoxContainer/HBoxContainer/sr48000

@onready var b_10: Button = $Background/MainContainer/VBoxContainer/HBoxContainer2/b10
@onready var b_20: Button = $Background/MainContainer/VBoxContainer/HBoxContainer2/b20
@onready var b_30: Button = $Background/MainContainer/VBoxContainer/HBoxContainer2/b30
@onready var b_40: Button = $Background/MainContainer/VBoxContainer/HBoxContainer2/b40
@onready var b_50: Button = $Background/MainContainer/VBoxContainer/HBoxContainer2/b50
@onready var b_60: Button = $Background/MainContainer/VBoxContainer/HBoxContainer2/b60
@onready var b_70: Button = $Background/MainContainer/VBoxContainer/HBoxContainer2/b70
@onready var b_80: Button = $Background/MainContainer/VBoxContainer/HBoxContainer2/b80
@onready var b_90: Button = $Background/MainContainer/VBoxContainer/HBoxContainer2/b90
@onready var b_100: Button = $Background/MainContainer/VBoxContainer/HBoxContainer2/b100


var sample_rate_buttons: Array[Button]
var sample_rates: Array[int] = [11025, 22050, 44100, 48000]
var buffer_buttons: Array[Button]
var buffers: Array[int] = [10, 20, 30, 40, 50, 60, 70, 80, 90, 100]


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	sample_rate_buttons.append(sr_11025)
	sample_rate_buttons.append(sr_22050)
	sample_rate_buttons.append(sr_44100)
	sample_rate_buttons.append(sr_48000)
	var i: int = sample_rates.find(GlobalSettings.sample_rate)
	var b: Button = sample_rate_buttons[i]
	b.press()
	
	buffer_buttons.append(b_10)
	buffer_buttons.append(b_20)
	buffer_buttons.append(b_30)
	buffer_buttons.append(b_40)
	buffer_buttons.append(b_50)
	buffer_buttons.append(b_60)
	buffer_buttons.append(b_70)
	buffer_buttons.append(b_80)
	buffer_buttons.append(b_90)
	buffer_buttons.append(b_100)
	i = buffers.find(GlobalSettings.buffer)
	b = buffer_buttons[i]
	b.press()
	

func _on_samplerate_toggled(toggled_on: bool) -> void:
	for sr in sample_rate_buttons:
		if sr.button_pressed:
			sr.self_modulate = Color(1,1,1,1)
			var i: int = sample_rate_buttons.find(sr)
			GlobalSettings.sample_rate = sample_rates[i]
			GlobalSettings.save_config()
		else:
			sr.self_modulate = Color(1,1,1,0.5)


func _on_buffer_toggled(toggled_on: bool) -> void:
	for b in buffer_buttons:
		if b.button_pressed:
			b.self_modulate = Color(1,1,1,1)
			var i: int = buffer_buttons.find(b)
			GlobalSettings.buffer = buffers[i]
			GlobalSettings.save_config()
		else:
			b.self_modulate = Color(1,1,1,0.5)


func _on_close_pressed() -> void:
	get_tree().change_scene_to_file.call_deferred("res://scenes/menu/menu.tscn")
