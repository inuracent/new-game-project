class_name Game
extends Node2D

enum REQUESTS {
	STRONG = 0,
	INVISIBLE,
	FLY,
	HORSE,
	CTHULHU,
	SLEEP,
	ARMOUR,
	}

static var request_descriptions: Array[String] = [
	"I want the strength of 10 men.",
	"I want to sneak around.",
	"I want to touch the sky.",
	"I want to learn about history.",
	"I want to give cthulhu my body.",
	'I want to sleep NOW!',
	'I like turtle.'
]

static var request_replies: Array[String] = [
	'Now I can beat up Jimmy.',
	'Now I can steal from the cookie jar.',
	'Watch out superman i am coming for you.',
	'Oh so that how they rush in war.',
	'!$&#@)&$#){/?>,<:[+=;',
	'ZZZ',
	'YAY! I AM A TURTLE!',
]

static var request_recipes: Array[Array] = [ # Must be alphabetically sorted!
	["D", "D", "D"],
	["B", "B", "C"],
	["B", "B", "D"],
	["B", "C", "D"],
	["C", "C", "D"],
	["B", "C", "C"],
	["C", "D", "D"],
]

static var customers_per_day: Array[int] = [4,5,7,10,14,19,25,32]



@onready var _customer: Customer = %Customer
@onready var _pot: Pot = %Pot
@onready var _potion_sprite: PotionSprite = %PotionSprite
@onready var _explosion_sprite: AnimatedSprite2D = %ExplosionSprite
@onready var _speech_bubble: Sprite2D = %SpeechBubble
@onready var _calendar: Calendar = $Calendar

@onready var _request_label: Label = %RequestLabel
@onready var _info_label: Label = %InfoLabel
@onready var _day_overlay: ColorRect = %DayOverlay
@onready var _day_overlay_label: Label = %DayOverlayLabel

var _current_score: int = 0:
	set(new_value):
		_current_score = new_value
		_update_info_label()
var _current_request: REQUESTS = REQUESTS.STRONG
var _current_day: int = 0
var _customers_served: int = 0

func _ready():
	Audio.play_bgm("Bgm")
	
	for child in %Ingredients.get_children():
		if child is Ingredient:
			child.pressed.connect(_on_ingredient_pressed.bind(child))
	
	%ServeButton.pressed.connect(_on_serve_button_pressed)
	%ClearButton.pressed.connect(_on_clear_button_pressed)
	
	_potion_sprite.hide()
	_explosion_sprite.hide()
	_speech_bubble.hide()
	
	_next_customer()
	_update_info_label()


func _on_ingredient_pressed(ingredient: Ingredient):
	if _pot.is_full():
		print("Pot is full")
		return
	
	_pot.add(ingredient.get_id())


func _on_serve_button_pressed():
	Audio.play("ButtonClick")
	if not _pot.is_full():
		print("Pot needs 3 ingredients")
		return
	
	var pot_contents := _pot.get_contents()
	pot_contents.sort()
	_pot.clear()
	
	Audio.play("Explosion")
	_explosion_sprite.show()
	_explosion_sprite.play("explosion")
	
	if not request_recipes.has(pot_contents): # Recipe does not exist
		await _explosion_sprite.animation_finished
		_explosion_sprite.hide()
		return
	
	_potion_sprite.set_up(pot_contents == request_recipes[REQUESTS.HORSE])
	_potion_sprite.show()
	
	await _explosion_sprite.animation_finished
	_explosion_sprite.hide()
	
	await _potion_sprite.fly_to(_customer.global_position)
	
	if pot_contents == request_recipes[_current_request]: # Correct recipe
		Audio.play("LongSparkle")
		_current_score += 1
		_speech_bubble.show()
		_request_label.text = request_replies[_current_request]
	else:
		_speech_bubble.show()
		_request_label.text = "I gonna report your shop >:["
		_current_score -= 1
	
	await _customer.animate_request_effect(request_recipes.find(pot_contents) as REQUESTS)
	await _customer.exit()
	
	_speech_bubble.hide()
	
	_customers_served += 1
	_update_info_label()
	
	if _customers_served >= customers_per_day[_current_day]: # Go to next day
		_current_day = mini(customers_per_day.size() - 1, _current_day + 1)
		_customers_served = 0
		_day_overlay_label.text = "DAY " + str(_current_day + 1)
		_day_overlay.show()
		await get_tree().create_timer(1.0).timeout
		_day_overlay.hide()
	
	_next_customer()
	_update_info_label()


func _on_clear_button_pressed():
	Audio.play("ButtonClick")
	_pot.clear()


func _next_customer():
	_request_label.text = ""
	await _customer.enter()
	_current_request = REQUESTS.values().pick_random()
	_speech_bubble.show()
	_request_label.text = request_descriptions[_current_request]


func _update_info_label():
	_calendar.update_day(_current_day + 1)
	_info_label.text = "Served: " + str(_customers_served) + "/"
	_info_label.text += str(customers_per_day[_current_day])
	_info_label.text += "\nScore: " + str(_current_score)
