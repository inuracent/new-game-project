class_name Calendar
extends Node2D

@onready var _x_parent: Node2D = %XParent

func update_day(day: int):
	for label in _x_parent.get_children():
		label.hide()
	
	for i in range(day):
		_x_parent.get_child(i).show() 
