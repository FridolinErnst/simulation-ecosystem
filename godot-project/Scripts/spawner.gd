extends Node3D

@export var rabbit_scene: PackedScene
@export var burrow_scene: PackedScene
@export var food_scene: PackedScene

@export var num_rabbits := 1
@export var num_burrows := 3
@export var num_food := 10
var plane_size :=  Globals.plane_x_size/2 -3   # half-extent of your ground

var burrow_spots := [
	Vector3(0, 0.5, 8),
	Vector3(5, 0.5, -9),
	Vector3(10, 0.5, -10),
	Vector3(0, 0.5, -10),
	Vector3(-8, 0.5, 0),
	Vector3(-2, 0.5, 1),
	Vector3(-5, 0.5, -8),
	Vector3(6, 0.5, 0),
	Vector3(-10, 0.5, -10),
	Vector3(11, 0.5, 2)
]

var food_spots := [
	Vector3(-11, 0.5, -10),
	Vector3(8, 0.5, 10),
	Vector3(9, 0.5, 11),
	Vector3(-10, 0.5, -11),
	Vector3(-3, 0.5, 10),
	Vector3(-1, 0.5, -7),
	Vector3(7, 0.5, -12),
	Vector3(12, 0.5, -6),
	Vector3(-9, 0.5, 6),
	Vector3(0, 0.5, 12)
]
"""
var food_spots := [
	Vector3(-11, 0.5, -6),
	Vector3(4, 0.5, 7),
	Vector3(9, 0.5, 11),
	Vector3(-6, 0.5, -11),
	Vector3(-3, 0.5, 10),
	Vector3(-1, 0.5, -7),
	Vector3(7, 0.5, -12),
	Vector3(12, 0.5, -6),
	Vector3(-9, 0.5, 6),
	Vector3(0, 0.5, 12)
]
"""


func _ready() -> void:
	spawn_burrows()
	spawn_food()
	spawn_rabbits()
	for b in get_tree().get_nodes_in_group("Burrow"):
		b.connect("spawn_child", _on_spawn_child)


func random_position() -> Vector3:
	return Vector3(
		randf_range(-plane_size, plane_size),
		0.5,
		randf_range(-plane_size, plane_size)
	)

func spawn_rabbits():
	for i in num_rabbits:
		var r = rabbit_scene.instantiate()
		r.global_position = random_position()
		add_child(r)

func spawn_burrows():
	for i in range(min(num_burrows, burrow_spots.size())):
		var b = burrow_scene.instantiate()
		b.global_position = burrow_spots[i]
		add_child(b)

func spawn_food():
	for i in range(min(num_food, food_spots.size())):
		var f = food_scene.instantiate()
		f.global_position = food_spots[i]
		add_child(f)

func _on_spawn_child(genes: RabbitGenes, pos: Vector3):
	print("new child")
	var r = rabbit_scene.instantiate()
	r.genes = genes
	r.global_position = pos
	add_child(r)
