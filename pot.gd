class_name Pot
extends Button

var max_potions: int = 3
var potions: Array[Potion] = []

func add_potion(potion: Potion):
	if potions.size() == max_potions:
		print("Pot is full")
		return
	
	potions.append(potion)
	_update_text()

func clear_pot():
	potions = []
	_update_text()

func _update_text():
	text = "Pot\n"
	
	for potion in potions:
		text += potion.potion_name + "\n"
