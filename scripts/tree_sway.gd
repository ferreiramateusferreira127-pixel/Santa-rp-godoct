extends Node3D

## Balanço leve de copa de árvore em torno da base (o nó deve ficar na raiz do tronco).

@export var amplitude_degrees := 0.9
@export var speed := 0.75
var _phase := 0.0

func _ready() -> void:
	_phase = global_position.x * 0.37 + global_position.z * 0.21

func _process(delta: float) -> void:
	var t := Time.get_ticks_msec() * 0.001 * speed + _phase
	rotation.x = deg_to_rad(amplitude_degrees) * sin(t)
	rotation.z = deg_to_rad(amplitude_degrees * 0.6) * sin(t * 1.31 + 1.7)
