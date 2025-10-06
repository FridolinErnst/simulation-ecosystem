extends Node3D

@export var basic_night_lifetime : float = Globals.night_length/2.5

@export var genes: RabbitGenes
var energy: float
var target_food: Node = null
var target_burrow: Node = null
var eating := false
var sleeping := false
var wandering := false
var has_mated := false
var night_endurance
var time_outside :float = 0
# wandering timers
var wander_dir: Vector3
var wander_time: float = 0.0
var idle_time: float = 0.0
var speed_scale : float = 0.1
#Signals
signal rabbit_died(rabbit)
signal request_children(parents: Array, burrow: Node)

func _ready():
	if genes == null:
		genes = RabbitGenes.new()
		genes.randomize_points()
	add_to_group("Rabbit")

	energy = genes.energy
	#material
	var mat = StandardMaterial3D.new()
	mat.albedo_color = genes.color
	$MeshInstance3D.material_override = mat

	# Apply perception radius
	$PerceptionArea/CollisionShape3D.shape.radius = genes.perception/4
	# Connect perception signals
	$PerceptionArea.body_entered.connect(_on_PerceptionArea_body_entered)
	$PerceptionArea.body_exited.connect(_on_PerceptionArea_body_exited)
	night_endurance = clampf(basic_night_lifetime + genes.size * 0.15, 0, Globals.night_length-1.5)

func _process(delta):
	#print("its day rabbits: ", Globals.is_day)
	if eating and not sleeping:
		return

	# If sleeping, do nothing at night
	if sleeping and not Globals.is_day:
		return

	# Energy drain only when awake
	energy -= 2 *delta + 0.000001 *(genes.speed+ genes.size + genes.perception)
	if energy <= 0:
		print("energy <= 0 rabbit died")
		die()
		return

	if Globals.is_day:
		process_day(delta)
		sleeping = false
		has_mated = false
		time_outside = 0
		#visible = true
	else:
		process_night(delta)

func die() -> void:
	emit_signal("rabbit_died", self)  # tell listeners before removal
	set_process(false)                # stop _process running
	queue_free()


# -------------------------
# Day behavior
func process_day(delta):
	if target_food:
		move_towards(target_food.global_position, delta)
	else:
		wander(delta)

# -------------------------
# Night behavior
func process_night(delta):
	time_outside += delta
	if time_outside > night_endurance:
		print("rabbit died due to night")
		die()
	if target_burrow:
		move_towards(target_burrow.global_position, delta)
	else:
		wander(delta) # Optional: wander until burrow detected

# -------------------------
# Movement
func move_towards(target: Vector3, delta):
	var dir = (target - global_position)
	dir.y = 0 # stay on ground
	dir = dir.normalized()
	var next_pos = global_position + dir * genes.speed * speed_scale * delta
	var bounds = Globals.plane_x_size/2.0 -2
	# clamp to plane bounds (prevent falling off edge)
	next_pos.x = clamp(next_pos.x, -bounds, bounds)
	next_pos.z = clamp(next_pos.z, -bounds, bounds)
	global_position = next_pos

	if global_position.distance_to(target) < 1.0:
		if Globals.is_day and target_food:
			start_eating()
		elif not Globals.is_day and target_burrow:
			# enter burrow
			sleeping = true
			eating = false         # can't eat while sleeping
			print("Rabbit went to sleep in burrow")
			target_burrow.rabbit_enter(self)
			#visible = false
# -------------------------
# Wandering
var wander_target: Vector3 = Vector3.ZERO
var idle_timer: float = 0.0

func wander(delta):
	# If idle, count down
	if idle_timer > 0:
		idle_timer -= delta
		return

	# If no target, pick a new random one
	if wander_target == Vector3.ZERO or global_position.distance_to(wander_target) < 0.5:
		# Pick random nearby point
		var offset = Vector3(randf_range(-3, 3), 0, randf_range(-3, 3))
		wander_target = global_position + offset

		# Clamp to plane so they don’t walk off
		wander_target.x = clamp(wander_target.x, -Globals.plane_x_size/2+2, Globals.plane_x_size/2-2)
		wander_target.z = clamp(wander_target.z, -Globals.plane_x_size/2+2, Globals.plane_x_size/2-2)

		# Random idle pause after reaching
		idle_timer = randf_range(0.1, 0.1)
		return

	# Move towards target
	var dir = (wander_target - global_position).normalized()
	global_position += dir * genes.speed * delta * speed_scale
# -------------------------
# Eating
func start_eating():
	if target_food:
		eating = true
		target_food.start_consuming(self)

func restore_energy(amount):
	energy = min(genes.energy, energy + amount)
# -------------------------
# Perception signalsw
func _on_PerceptionArea_body_entered(body):
	if body.is_in_group("Food") and Globals.is_day:
		if target_food == null:
			target_food = body
	elif body.is_in_group("Burrow") and not Globals.is_day:
		if target_burrow == null:
			target_burrow = body

func _on_PerceptionArea_body_exited(body):
	if body == target_food:
		target_food = null
		eating = false
	if body == target_burrow:
		target_burrow = null
