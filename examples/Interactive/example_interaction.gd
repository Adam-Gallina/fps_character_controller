extends InteractionBase

@export var Colors : Array[Color]
var i = 0

@onready var mesh : MeshInstance3D = $MeshInstance3D

func _ready() -> void:
    mesh.material_override.albedo_color = Colors[i]

func interact():
    i += 1
    if i >= Colors.size(): i = 0

    mesh.material_override.albedo_color = Colors[i]