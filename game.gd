class_name Game
extends Node2D

enum REQUESTS {
	STRONG = 0,
	INVISIBLE,
	FLY,
	HORSE}

static var request_descriptions: Array[String] = [
	"I want the strength of 10 men.",
	"I want to sneak around.",
	"I want to touch the sky.",
	"I want to learn about history."
]

static var request_recipes: Array[Array] = [ # Must be alphabetically sorted!
	["D", "D", "D"],
	["B", "B", "C"],
	["B", "B", "D"],
	["B", "C", "D"],
]
static var days: Array[int] = [
	4,5,7,10,14,19,25,32
]


@onready var _customer: Customer = %Customer
@onready var _pot: Pot = %Pot
@onready var _explosion_sprite: AnimatedSprite2D = %ExplosionSprite
@onready var _request_label: Label = %RequestLabel
@onready var _info_label: Label = %InfoLabel

var _current_score: int = 0:
	set(new_value):
		_current_score = new_value
		_update_info_label()
var _current_request: REQUESTS = REQUESTS.STRONG

func _ready():
	for child in %Ingredients.get_children():
		if child is Ingredient:
			child.pressed.connect(_on_ingredient_pressed.bind(child))
	
	%ServeButton.pressed.connect(_on_serve_button_pressed)
	%ClearButton.pressed.connect(_pot.clear)
	
	_explosion_sprite.hide()
	
	_next_customer()


func _on_ingredient_pressed(ingredient: Ingredient):
	if _pot.is_full():
		print("Pot is full")
		return
	
	_pot.add(ingredient.get_id())


func _on_serve_button_pressed():
	if not _pot.is_full():
		print("Pot needs 3 ingredients")
		return
	
	var pot_contents := _pot.get_contents()
	pot_contents.sort()
	_pot.clear()
	
	if not request_recipes.has(pot_contents): # Recipe does not exist
		_explosion_sprite.show()
		_explosion_sprite.play("explosion")
		await _explosion_sprite.animation_finished
		_explosion_sprite.hide()
		return
	
	if pot_contents == request_recipes[_current_request]: # Correct recipe
		_current_score += 1
	
	await _customer.animate_request_effect(request_recipes.find(pot_contents) as REQUESTS)
	await _customer.exit()
	_next_customer()


func _next_customer():
	_request_label.text = ""
	await _customer.enter()
	_current_request = REQUESTS.values().pick_random()
	_request_label.text = request_descriptions[_current_request]


func _update_info_label():
	_info_label.text = "Day \n" + str(days[0])
	_info_label.text += str(_current_score)+"/" + str(days[0])
	
