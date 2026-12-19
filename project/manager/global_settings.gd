extends Node

var number_of_boards: int = 1
var sample_rate: int = 44100
var buffer: int = 30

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
	sample_rate =  config_file.get_value("Settings", "sample_rate", 44100)
	buffer =  config_file.get_value("Settings", "buffer", 30)
	
	
func save_config() -> void:
	var filename: String = "user://main.cfg"
	var config_file: ConfigFile = ConfigFile.new()
	
	config_file.set_value("Settings", "number_of_boards", number_of_boards)
	config_file.set_value("Settings", "sample_rate", sample_rate)
	config_file.set_value("Settings", "buffer", buffer)
	config_file.save(filename)
