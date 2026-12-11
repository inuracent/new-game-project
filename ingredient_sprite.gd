class_name IngredientSprite
extends Node2D

func show_ingredient(ingred_id: String):
	hide_ingredient()
	
	if not Ingredient.INGRED_ID.keys().has(ingred_id):
		push_warning("Ingredient not recognised")
		return
	
	get_child(Ingredient.INGRED_ID.keys().find(ingred_id)).show()


func hide_ingredient():
	for child in get_children():
		child.hide()



func _ready() -> void:
	hide_ingredient()
	show_ingredient("B")
