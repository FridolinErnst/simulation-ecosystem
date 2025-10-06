extends StaticBody3D

var max_amount := 51.0
var current_amount := 50.0
var replenish_rate := 5
var consumers: Array = []   # rabbits currently eating

func _process(delta):

	# Replenish food over time
	if current_amount < max_amount:
		current_amount = min(max_amount, current_amount + replenish_rate * delta)

	# If being eaten, reduce food
	if consumers.size() > 0:
		for rabbit in consumers:
			if not is_instance_valid(rabbit):
				consumers.erase(rabbit)
				continue
			if rabbit:
				var eat_rate = 1.2 * rabbit.genes.size * 0.5  # bigger rabbits eat faster
				current_amount -= eat_rate * delta
				rabbit.restore_energy(eat_rate * delta)

	if not Globals.is_day:
		$CollisionShape3D.disabled = true
		for c in consumers:
			print("removing rabbit: ", c)
			stop_consuming(c)

	if current_amount <= 0:
		$CollisionShape3D.disabled = true
		for c in consumers:
			stop_consuming(c)
			print("removing rabbit: ", c)

		hide()

	if current_amount > 50:
		show()

	if Globals.is_day and visible == true:
		$CollisionShape3D.disabled = false


func start_consuming(rabbit):
	if rabbit not in consumers:
		consumers.append(rabbit)
		print("rabbit now consuming: ", rabbit)
		rabbit.rabbit_died.connect(_on_rabbit_died)

func stop_consuming(rabbit):
	if rabbit in consumers:
		consumers.erase(rabbit)
	if rabbit.rabbit_died.is_connected(_on_rabbit_died):
		rabbit.rabbit_died.disconnect(_on_rabbit_died)


func _on_rabbit_died(rabbit):
	stop_consuming(rabbit)
