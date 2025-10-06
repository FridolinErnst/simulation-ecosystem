extends Node

signal day_ended   # 🔥 for logging
signal simulation_finished

var time_passed := 0.0
var cycle_count : int = 1
@export var max_cycles := 2   # run for N cycles, then stop


func _process(delta):
	time_passed += delta
	if Globals.is_day and time_passed > Globals.day_length:
		switch_to_night()
	elif not Globals.is_day and time_passed > Globals.night_length:
		switch_to_day()


func switch_to_day():
	Globals.is_day = true
	time_passed = 0
	cycle_count += 1
	Globals.emit_signal("day_started")
	print("🌞 Day begins (cycle %d)" % cycle_count)
	# When a new day begins, record the previous night’s survivors
	emit_signal("day_ended", cycle_count)
	if cycle_count >= max_cycles:
		emit_signal("simulation_finished")


func switch_to_night():
	Globals.is_day = false
	time_passed = 0
	print("Night begins")
	Globals.emit_signal("night_started")
