extends Control

class_name BoardSettings

@onready var border_color_rect: ColorRect = $BorderColorRect
@onready var sine_button: Button = $MarginContainer/MarginContainer/VBoxContainer/HBoxContainerWaveforms/SineButton
@onready var square_button: Button = $MarginContainer/MarginContainer/VBoxContainer/HBoxContainerWaveforms/SquareButton
@onready var triangle_button: Button = $MarginContainer/MarginContainer/VBoxContainer/HBoxContainerWaveforms/TriangleButton
@onready var sawtooth_button: Button = $MarginContainer/MarginContainer/VBoxContainer/HBoxContainerWaveforms/SawtoothButton
@onready var reverse_sawtooth_button: Button = $MarginContainer/MarginContainer/VBoxContainer/HBoxContainerWaveforms/ReverseSawtoothButton
@onready var first_octave: SliderControl = $MarginContainer/MarginContainer/VBoxContainer/GridContainer/FirstOctave
@onready var number_of_octaves: SliderControl = $MarginContainer/MarginContainer/VBoxContainer/GridContainer/NumberOfOctaves
@onready var attack: SliderControl = $MarginContainer/MarginContainer/VBoxContainer/GridContainer/Attack
@onready var decay: SliderControl = $MarginContainer/MarginContainer/VBoxContainer/GridContainer/Decay
@onready var sustain: SliderControl = $MarginContainer/MarginContainer/VBoxContainer/GridContainer/Sustain
@onready var release: SliderControl = $MarginContainer/MarginContainer/VBoxContainer/GridContainer/Release
@onready var echo_wet: SliderControl = $MarginContainer/MarginContainer/VBoxContainer/GridContainer/EchoWet
@onready var echo_delay: SliderControl = $MarginContainer/MarginContainer/VBoxContainer/GridContainer/EchoDelay
@onready var echo_feedback: SliderControl = $MarginContainer/MarginContainer/VBoxContainer/GridContainer/EchoFeedback
@onready var reverb_wet: SliderControl = $MarginContainer/MarginContainer/VBoxContainer/GridContainer/ReverbWet
@onready var reverb_room_size: SliderControl = $MarginContainer/MarginContainer/VBoxContainer/GridContainer/ReverbRoomSize
@onready var reverb_damping_level: SliderControl = $MarginContainer/MarginContainer/VBoxContainer/GridContainer/ReverbDampingLevel
@onready var test_board: Board = $MarginContainer/MarginContainer/VBoxContainer/TestBoard
@onready var noise_button: Button = $MarginContainer/MarginContainer/VBoxContainer/HBoxContainerWaveforms/NoiseButton




@export
var main_board: Board:
	set(new_board):
		main_board = new_board
	get:
		return main_board

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	border_color_rect.color = main_board.border_color
	test_board.label.text = "TEST AREA"
	set_settings_values(main_board)
	set_board_values(test_board)

func set_board_values(board: Board) -> void:
	if sine_button.button_pressed:
		board.waveform = SynthVoice.Waveform.SINE
	if square_button.button_pressed:
		board.waveform = SynthVoice.Waveform.SQUARE
	if triangle_button.button_pressed:
		board.waveform = SynthVoice.Waveform.TRIANGLE
	if sawtooth_button.button_pressed:
		board.waveform = SynthVoice.Waveform.SAWTOOTH
	if reverse_sawtooth_button.button_pressed:
		board.waveform = SynthVoice.Waveform.REVERSE_SAWTOOTH
	if noise_button.button_pressed:
		board.waveform = SynthVoice.Waveform.NOISE
			
	board.first_octave = int(first_octave.slider.value)
	board.number_of_octaves = int(number_of_octaves.slider.value)
	board.attack = attack.slider.value
	board.decay = decay.slider.value
	board.sustain = sustain.slider.value
	board.release = release.slider.value
	board.echo_wet = echo_wet.slider.value
	board.echo_delay = echo_delay.slider.value
	board.echo_feedback = echo_feedback.slider.value
	board.reverb_wet = reverb_wet.slider.value
	board.reverb_room_size = reverb_room_size.slider.value
	board.reverb_damping = reverb_damping_level.slider.value
	board.build_voices()
	board.build_effects()
	board.save_config()

func set_settings_values(board: Board) -> void:
	match(board.waveform):
		SynthVoice.Waveform.SINE:
			sine_button.press()
			pass
		SynthVoice.Waveform.SQUARE:
			square_button.press()
			pass
		SynthVoice.Waveform.TRIANGLE:
			triangle_button.press()
			pass
		SynthVoice.Waveform.SAWTOOTH:
			sawtooth_button.press()
			pass
		SynthVoice.Waveform.REVERSE_SAWTOOTH:
			reverse_sawtooth_button.press()
			pass
		SynthVoice.Waveform.NOISE:
			noise_button.press()
			pass
	first_octave.slider.value = board.first_octave
	number_of_octaves.slider.max_value = 11 - board.first_octave
	number_of_octaves.slider.value = min(board.number_of_octaves, number_of_octaves.slider.max_value)
	attack.slider.value = board.attack
	decay.slider.value = board.decay
	sustain.slider.value = board.sustain
	release.slider.value = board.release
	echo_wet.slider.value = board.echo_wet
	echo_delay.slider.value = board.echo_delay
	echo_feedback.slider.value = board.echo_feedback
	reverb_wet.slider.value = board.reverb_wet
	reverb_room_size.slider.value = board.reverb_room_size
	reverb_damping_level.slider.value = board.reverb_damping

func _on_close_button_pressed() -> void:
	set_board_values(main_board)
	queue_free()


func _on_first_octave_slider_value_changed(value: float) -> void:
	number_of_octaves.slider.max_value = 11 - first_octave.slider.value
	number_of_octaves.slider.value = min(number_of_octaves.slider.value, number_of_octaves.slider.max_value)


func _on_apply_button_pressed() -> void:
	set_board_values(test_board)


func _on_settings_changed(toggled_on: bool) -> void:
	set_board_values(test_board)


func _on_slider_value_changed(value: float) -> void:
	set_board_values(test_board)
