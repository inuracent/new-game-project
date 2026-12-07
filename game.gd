extends Node2D
@onready var button = %Button
@onready var label = %Label
var num = [1,2,3,4,5]
var rand = randi_range(5,1)
func _ready() -> void:
	button.pressed.connect(on_pressed)
	label.text = 'hello'
	
	
func on_pressed():
	print(num[rand])
	label.text='ball'
	button.position = Vector2(rand,rand)
