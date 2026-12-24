## One reusable note, obtained through MiniSynth's builtin/custom voice factories.
class_name SynthVoice
extends RefCounted

enum Waveform { SINE, TRIANGLE, SQUARE, SAWTOOTH, REVERSE_SAWTOOTH, CUSTOM, NOISE }
enum _Stage { OFF, ATTACK, DECAY, SUSTAIN, RELEASE }

const _TABLE_SIZE := 2048
const _NOISE_RENDER_LIMIT := 12
const _NOISE_STEPS_PER_DB := 8
const _NOISE_COLOR_STEPS := 2 * _NOISE_RENDER_LIMIT * _NOISE_STEPS_PER_DB
const _NOISE_SECTIONS := 4
static var _tables: Array[PackedFloat32Array] = []
static var _noise_banks: Dictionary[float, PackedVector3Array] = {}

var waveform: Waveform = Waveform.SINE:
	set(value):
		if not _valid_handle("waveform"):
			return
		if value < Waveform.SINE or value > Waveform.NOISE:
			push_error("SynthVoice.waveform: unknown waveform.")
			return
		if value == Waveform.CUSTOM and _custom_table.is_empty():
			push_error("SynthVoice.waveform: CUSTOM requires create_custom_voice().")
			return
		if value == waveform:
			return
		if (value == Waveform.NOISE or waveform == Waveform.NOISE) and is_active():
			push_error("SynthVoice.waveform: switching between NOISE and pitch requires an idle voice.")
			return
		if value == Waveform.NOISE:
			if _noise_random == null:
				_noise_random = RandomNumberGenerator.new()
				_noise_random.randomize()
				_noise_bank = _noise_bank_for(_sample_rate)
			_phase /= _table.size()
			_table = PackedFloat32Array()
			waveform = value
			return
		var next_table := _custom_table if value == Waveform.CUSTOM else _tables[value]
		if waveform == Waveform.NOISE:
			_phase *= next_table.size()
		else:
			_phase = _phase / _table.size() * next_table.size()
		_table = next_table
		_phase_scale = 1.0 / _custom_reference_hz if value == Waveform.CUSTOM else _TABLE_SIZE / _sample_rate
		waveform = value
var attack_seconds: float = 0.01:
	set(value):
		if _valid_time(value, "attack_seconds"):
			attack_seconds = value
var decay_seconds: float = 0.1:
	set(value):
		if _valid_time(value, "decay_seconds"):
			decay_seconds = value
var sustain_level: float = 0.7:
	set(value):
		if _valid_handle("sustain_level") and _valid_level(value, "SynthVoice.sustain_level"):
			sustain_level = value
var release_seconds: float = 0.15:
	set(value):
		if _valid_time(value, "release_seconds"):
			release_seconds = value
var volume: float:
	get:
		return _volume
	set(value):
		if _valid_handle("volume") and _valid_level(value, "SynthVoice.volume"):
			_volume = value
			_sweep_changes_volume = false
			if not _sweep_changes_oscillator:
				_sweep_remaining = 0

var _sample_rate: float
var _phase_scale: float
var _table := PackedFloat32Array()
var _custom_table := PackedFloat32Array()
var _custom_reference_hz := 440.0
var _attached := true
var _phase := 0.0
var _frequency := 0.0
var _noise_color_db_per_octave := 0.0
var _noise_random: RandomNumberGenerator
var _noise_bank := PackedVector3Array()
var _noise_state := Vector4.ZERO
var _volume := 0.25
var _sweep_remaining := 0
var _sweep_changes_oscillator := false
var _sweep_oscillator_step := 0.0
var _sweep_oscillator_target := 0.0
var _sweep_changes_volume := false
var _sweep_volume_step := 0.0
var _sweep_volume_target := 0.0
var _stage: _Stage = _Stage.OFF
var _level := 0.0
var _ramp_remaining := 0
var _ramp_step := 0.0
var _ramp_target := 0.0


func _init(sample_rate: float) -> void:
	_bake_tables()
	_sample_rate = sample_rate
	_phase_scale = _TABLE_SIZE / sample_rate
	_table = _tables[Waveform.SINE]


## Retriggers attack without resetting phase or noise history. NOISE takes dB/octave instead of Hz.
func note_on(frequency_hz: float) -> bool:
	if not _valid_oscillator_value(frequency_hz, "note_on"):
		return false
	_set_oscillator_value(_oscillator_target(frequency_hz))
	_sweep_remaining = 0
	_start_ramp(_Stage.ATTACK, 1.0, attack_seconds)
	return true


## Releases from the current level, holding pitch or noise color. Repeated calls do not restart release.
func note_off() -> bool:
	if not _valid_handle("note_off"):
		return false
	if _stage != _Stage.OFF and _stage != _Stage.RELEASE:
		_sweep_remaining = 0
		_start_ramp(_Stage.RELEASE, 0.0, release_seconds)
	return true


## Glides a held note to the target pitch (or NOISE color in dB/octave) and gain.
## Zero seconds applies the targets immediately. Returns false on rejection.
func sweep_to(frequency_hz: float, target_volume: float, duration_seconds: float) -> bool:
	if not _valid_oscillator_value(frequency_hz, "sweep_to") \
			or not _valid_level(target_volume, "SynthVoice.sweep_to (target_volume)") \
			or not _valid_time(duration_seconds, "sweep_to"):
		return false
	if _stage == _Stage.OFF or _stage == _Stage.RELEASE:
		push_error("SynthVoice.sweep_to: a held note is required.")
		return false
	var target := _oscillator_target(frequency_hz)
	var current := _noise_color_db_per_octave if waveform == Waveform.NOISE else _frequency
	_sweep_changes_oscillator = target != current
	_sweep_changes_volume = target_volume != _volume
	if not _sweep_changes_oscillator and not _sweep_changes_volume:
		_sweep_remaining = 0
		return true
	_sweep_remaining = roundi(duration_seconds * _sample_rate)
	if _sweep_remaining == 0:
		_set_oscillator_value(target)
		_volume = target_volume
		return true
	if _sweep_changes_oscillator:
		_sweep_oscillator_target = target
		_sweep_oscillator_step = (target - current) / _sweep_remaining
	if _sweep_changes_volume:
		_sweep_volume_target = target_volume
		_sweep_volume_step = (target_volume - _volume) / _sweep_remaining
	return true


## True while held or releasing, even at zero volume. Describes generated, not queued audio.
func is_active() -> bool:
	return _stage != _Stage.OFF


static func _bake_tables() -> void:
	if not _tables.is_empty():
		return
	for shape in range(Waveform.REVERSE_SAWTOOTH + 1):
		var table := PackedFloat32Array()
		table.resize(_TABLE_SIZE)
		for i in range(_TABLE_SIZE):
			var phase := float(i) / _TABLE_SIZE
			match shape:
				Waveform.SINE:
					table[i] = sin(TAU * phase)
				Waveform.TRIANGLE:
					table[i] = 1.0 - 4.0 * absf(phase - 0.5)
				Waveform.SQUARE:
					table[i] = 1.0 if i < _TABLE_SIZE / 2 else -1.0
				Waveform.SAWTOOTH:
					table[i] = 2.0 * phase - 1.0
				Waveform.REVERSE_SAWTOOTH:
					table[i] = 1.0 - 2.0 * phase
		_tables.append(table)


func _mix_into(buffer: PackedFloat32Array) -> void:
	var noise := waveform == Waveform.NOISE
	var oscillator := _noise_color_db_per_octave if noise else _frequency
	var table := _table
	var table_size := table.size()
	for i in range(buffer.size()):
		if _stage == _Stage.OFF:
			break
		if _ramp_remaining > 0:
			_level += _ramp_step
			_ramp_remaining -= 1
			if _ramp_remaining == 0:
				_level = _ramp_target
				_finish_ramp()
		elif _stage == _Stage.SUSTAIN:
			_level = sustain_level
		if noise:
			buffer[i] += _noise_sample(oscillator) * _level * _volume
		else:
			buffer[i] += table[int(_phase)] * _level * _volume
			_phase += oscillator * _phase_scale
			if _phase >= table_size:
				_phase = fmod(_phase, table_size)
		if _sweep_remaining > 0:
			_sweep_remaining -= 1
			var finished := _sweep_remaining == 0
			if _sweep_changes_oscillator:
				oscillator = _sweep_oscillator_target if finished else oscillator + _sweep_oscillator_step
			if _sweep_changes_volume:
				_volume = _sweep_volume_target if finished else _volume + _sweep_volume_step
	if noise:
		_noise_color_db_per_octave = oscillator
	else:
		_frequency = oscillator


static func _noise_bank_for(sample_rate: float) -> PackedVector3Array:
	if _noise_banks.has(sample_rate):
		return _noise_banks[sample_rate]
	var bank := PackedVector3Array()
	bank.resize((_NOISE_COLOR_STEPS + 1) * _NOISE_SECTIONS)
	var low := tan(PI * minf(40.0 / sample_rate, 0.04))
	# Start the upper shelf early to offset the bilinear transform's treble steepening.
	var high := tan(PI * 0.30)
	var spacing := pow(high / low, 1.0 / _NOISE_SECTIONS)
	# Interleaved poles and zeros approximate a fractional power between the two corners.
	for step in range(_NOISE_COLOR_STEPS + 1):
		var slope := float(step) / _NOISE_STEPS_PER_DB - _NOISE_RENDER_LIMIT
		var order := slope / 6.0
		var spread := pow(spacing, order * 0.5)
		var dc_ratio := 1.0 / (spread * spread)
		var high_gain := 1.0
		if order < 0.0:
			# Allow up to 8x bass gain without boosting the rest of the spectrum.
			high_gain = pow(8.0, minf(-order, 1.0) / _NOISE_SECTIONS) / dc_ratio
		var pole := low * sqrt(spacing) * spread
		for section in range(_NOISE_SECTIONS):
			bank[step * _NOISE_SECTIONS + section] = Vector3(
				pole / (1.0 + pole), high_gain, high_gain * (dc_ratio - 1.0)
			)
			pole *= spacing
	_noise_banks[sample_rate] = bank
	return bank


func _noise_sample(color: float) -> float:
	var sample := _noise_random.randf() - 0.5
	var position := clampf((color + _NOISE_RENDER_LIMIT) * _NOISE_STEPS_PER_DB, 0.0, _NOISE_COLOR_STEPS)
	var lower := mini(int(position), _NOISE_COLOR_STEPS - 1)
	var blend := position - lower
	var offset := lower * _NOISE_SECTIONS
	for section in range(_NOISE_SECTIONS):
		var weights := _noise_bank[offset + section].lerp(
			_noise_bank[offset + _NOISE_SECTIONS + section], blend
		)
		# Use a trapezoidal low-pass plus a dry path. At white the state still runs,
		# but only the dry sample contributes, so no reset is needed when crossing zero.
		var state := _noise_state[section]
		var delta := weights.x * (sample - state)
		var low := state + delta
		_noise_state[section] = low + delta
		sample = weights.y * sample + weights.z * low
	return sample


func _oscillator_target(value: float) -> float:
	return clampf(value, -_NOISE_RENDER_LIMIT, _NOISE_RENDER_LIMIT) if waveform == Waveform.NOISE else value


func _set_oscillator_value(value: float) -> void:
	if waveform == Waveform.NOISE:
		_noise_color_db_per_octave = value
	else:
		_frequency = value


func _install_custom(table: PackedFloat32Array, reference_hz: float) -> void:
	_custom_table = table
	_custom_reference_hz = reference_hz
	waveform = Waveform.CUSTOM


func _start_ramp(stage: _Stage, target: float, seconds: float) -> void:
	_stage = stage
	_ramp_target = target
	_ramp_remaining = roundi(seconds * _sample_rate)
	if _ramp_remaining == 0:
		_level = target
		_finish_ramp()
	else:
		_ramp_step = (target - _level) / _ramp_remaining


func _finish_ramp() -> void:
	match _stage:
		_Stage.ATTACK:
			_start_ramp(_Stage.DECAY, sustain_level, decay_seconds)
		_Stage.DECAY:
			_stage = _Stage.SUSTAIN
		_Stage.RELEASE:
			_stage = _Stage.OFF


func _detach() -> void:
	_attached = false
	_stage = _Stage.OFF
	_level = 0.0
	_sweep_remaining = 0
	_table = PackedFloat32Array()
	_custom_table = PackedFloat32Array()
	_noise_bank = PackedVector3Array()
	_noise_random = null


func _valid_handle(member: String) -> bool:
	if not _attached:
		push_error("SynthVoice.%s: this voice is no longer registered with a synth." % member)
		return false
	return true


func _valid_oscillator_value(value: float, member: String) -> bool:
	if not _valid_handle(member):
		return false
	if waveform == Waveform.NOISE:
		if not is_finite(value):
			push_error("SynthVoice.%s: NOISE color must be finite." % member)
			return false
	elif not is_finite(value) or value <= 0.0 or value >= _sample_rate * 0.5:
		push_error("SynthVoice.%s: frequency must be finite, positive, and below Nyquist." % member)
		return false
	return true


func _valid_time(value: float, label: String) -> bool:
	if not _valid_handle(label):
		return false
	if not is_finite(value) or value < 0.0 or value * _sample_rate >= float(0x7fffffffffffffff):
		push_error("SynthVoice.%s: expected finite, nonnegative seconds fitting a sample count." % label)
		return false
	return true


static func _valid_level(value: float, property_name: String) -> bool:
	if not is_finite(value) or value < 0.0 or value > 1.0:
		push_error("%s: expected a finite level from 0 to 1." % property_name)
		return false
	return true
