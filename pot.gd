class_name Pot
extends Node2D

const pot_capacity: int = 3 # 3 ingredients per pot

func clear():
	_pot_contents = []
	_update()


func add(ingred_id: String):
	if is_full():
		push_error("Pot is full")
		return
	_pot_contents.append(ingred_id)
	_update()


func is_full() -> bool:
	return _pot_contents.size() >= pot_capacity


func get_contents() -> Array[String]:
	return _pot_contents.duplicate()



var _pot_contents: Array[String] = [] # Stores ingred_id, e.g. ["D", "D", "D"] 
var _ingredient_sprites: Array[IngredientSprite] = []

func _ready() -> void:
	for child in %IngredientSprites.get_children():
		if child is IngredientSprite:
			_ingredient_sprites.append(child)
	
	clear()


func _update():
	for i in pot_capacity:
		if i < _pot_contents.size():
			_ingredient_sprites[i].show_ingredient(_pot_contents[i])
		else:
			_ingredient_sprites[i].hide_ingredient()
