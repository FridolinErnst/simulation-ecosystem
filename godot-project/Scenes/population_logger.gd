extends Node

var population_history: Array = []   # [{count: X, avg: {...}}, ...]

func _ready():
	# Connect to day-night cycle
	var day_night = get_tree().root.get_node("World/DayNNight")
	day_night.day_ended.connect(_on_day_ended)
	day_night.simulation_finished.connect(_on_simulation_finished)

	# Record cycle 1 at start
	_log_population(1)


func _log_population(cycle: int):
	var rabbits = get_tree().get_nodes_in_group("Rabbit")
	var count = rabbits.size()

	# compute average stats
	var avg_energy := 0.0
	var avg_speed := 0.0
	var avg_perception := 0.0
	var avg_size := 0.0
	if count > 0:
		for r in rabbits:
			avg_energy += r.genes.energy
			avg_speed += r.genes.speed
			avg_perception += r.genes.perception
			avg_size += r.genes.size
		avg_energy /= count
		avg_speed /= count
		avg_perception /= count
		avg_size /= count

	# store both population count and averages
	var entry = {
		"cycle": cycle,
		"count": count,
		"avg_stats": {
			"energy": avg_energy,
			"speed": avg_speed,
			"perception": avg_perception,
			"size": avg_size
		}
	}
	population_history.append(entry)

	print("Cycle %d: %d rabbits alive | Avg stats: %s" % [cycle, count, str(entry["avg_stats"])])


func _on_day_ended(cycle: int):
	_log_population(cycle)


func _on_simulation_finished():
	print("Simulation finished. Data:", population_history)
	# Save to file for later graphing
	var f = FileAccess.open("user://population.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(population_history, "\t"))  # pretty print with tabs
	f.close()
