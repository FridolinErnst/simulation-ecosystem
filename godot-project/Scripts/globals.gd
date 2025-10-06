extends Node

var plane_x_size: float = 30
var is_day: bool = true
var day_length := 10.0
@export var night_length := 10.0 #this also makes rabbits stay alive longer or shorter
signal night_started
signal day_started
