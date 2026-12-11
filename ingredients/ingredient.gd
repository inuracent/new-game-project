class_name Ingredient
extends Button

enum INGRED_ID {B = 0, C, D}

static var ingred_names: Array[String] = [
	"Butterfly Core",
	"Cthulhu Tentacle",
	"Dragon Scale",
]

@export var ingred_id: INGRED_ID

func get_id() -> String:
	return INGRED_ID.keys()[ingred_id]




@onready var _ingredient_sprite: IngredientSprite = %IngredientSprite
@onready var _ingred_label: Label = %IngredLabel

func _ready() -> void:
	_update()
	
	pressed.connect(_on_pressed)


func _on_pressed():
	if ingred_id == INGRED_ID.B:
		Audio.play("Sparkle")
	elif ingred_id == INGRED_ID.C:
		Audio.play("Splat")
	elif ingred_id == INGRED_ID.D:
		Audio.play("GlassBeads")


func _update():
	_ingredient_sprite.show_ingredient(get_id())
	_ingred_label.text = ingred_names[ingred_id]
