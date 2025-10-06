extends Resource
class_name RabbitGenes

@export var energy: int = 30
@export var speed: int = 20
@export var perception: int = 20
@export var size: int = 30
@export var color: Color = Color.WHITE

func randomize_points(points: int = 100):
	var e = randf_range(1, 100)
	var s = randf_range(1, 100)
	var p = randf_range(1, 100)
	var z = randf_range(1, 100)

	var total = e + s + p + z
	energy = int(round(e * points / total))
	speed = int(round(s * points / total))
	perception = int(round(p * points / total))
	size = points - (energy + speed + perception)

	# assign color based on dominant traits
	color = pick_color()

func pick_color() -> Color:
	var trait_map = {
		"energy": energy,
		"speed": speed,
		"perception": perception,
		"size": size
	}

	# Sort by value
	var sorted = trait_map.keys()
	sorted.sort_custom(func(a, b): return trait_map[a] > trait_map[b])

	var first = sorted[0]
	var second = sorted[1]

	var color_map = {
		"energy": Color.YELLOW,
		"speed": Color.RED,
		"perception": Color.BLUE,
		"size": Color(0.6, 0.3, 0.1) # brown
	}

	# Mix top two trait colors
	var c1 = color_map[first]
	var c2 = color_map[second]

	return Color(
		clamp((c1.r + c2.r) / 2, 0, 1),
		clamp((c1.g + c2.g) / 2, 0, 1),
		clamp((c1.b + c2.b) / 2, 0, 1),
		1
	)
