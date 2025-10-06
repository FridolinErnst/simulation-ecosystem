extends StaticBody3D

var rabbits_inside: Array = []


signal spawn_child(child_genes: RabbitGenes, position: Vector3)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Globals.day_started.connect(start_day)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Globals.is_day:
		$CollisionShape3D.disabled = true
	else:
		$CollisionShape3D.disabled = false

func rabbit_exit(rabbit):
	rabbits_inside.erase(rabbit)

func start_day():
	print("inside start_day")
# Pair rabbits randomly
	rabbits_inside.shuffle()
	for i in range(0, rabbits_inside.size(), 2):
		if i + 1 >= rabbits_inside.size():
			break

		var r1 = rabbits_inside[i]
		var r2 = rabbits_inside[i+1]
		if r1.has_mated or r2.has_mated:
			continue

		r1.has_mated = true
		r2.has_mated = true
		var children_count = randi_range(2, 3)
		for j in children_count:
			var child_genes = mix_genes(r1.genes, r2.genes)
			emit_signal("spawn_child", child_genes, self.global_position)
	for rabbit in rabbits_inside:
		rabbit.visible = true
	rabbits_inside.clear()



func rabbit_enter(rabbit):
	if rabbit not in rabbits_inside:
		rabbits_inside.append(rabbit)


func mix_genes(g1: RabbitGenes, g2: RabbitGenes) -> RabbitGenes:
	var new_genes = RabbitGenes.new()
	var e = (g1.energy + g2.energy) / 2 + randi_range(-5, 5)
	var s = (g1.speed + g2.speed) / 2 + randi_range(-5, 5)
	var p = (g1.perception + g2.perception) / 2 + randi_range(-5, 5)
	var z = (g1.size + g2.size) / 2 + randi_range(-5, 5)

	# Clamp to avoid negatives
	e = max(1, e)
	s = max(1, s)
	p = max(1, p)
	z = max(1, z)

	# Normalize to 100
	var total = e + s + p + z
	new_genes.energy = int(round(e * 100.0 / total))
	new_genes.speed = int(round(s * 100.0 / total))
	new_genes.perception = int(round(p * 100.0 / total))
	new_genes.size = 100 - new_genes.energy - new_genes.speed - new_genes.perception

	new_genes.color = Color(
	clamp((g1.color.r + g2.color.r) / 2 + randf_range(-0.05, 0.05), 0, 1),
	clamp((g1.color.g + g2.color.g) / 2 + randf_range(-0.05, 0.05), 0, 1),
	clamp((g1.color.b + g2.color.b) / 2 + randf_range(-0.05, 0.05), 0, 1),1)
	return new_genes
