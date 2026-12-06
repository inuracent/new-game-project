class_name Potion
extends Button

@export var potion_name: String = ""

func _ready() -> void:
	text = potion_name
