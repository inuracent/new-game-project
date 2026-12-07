extends Control

var mix = []
var current_request = ""

var effects = ["fly", "strong", "invisible"]

var recipes = {
	"1,3": "fly",
	"2,4": "strong",
	"1,2,4": "invisible"
}

func _ready():
	for button in $vbox/items.get_children():
		button.pressed.connect(_on_ingredient_pressed.bind(button.get_index() + 1))
	$vbox/clear.pressed.connect(_on_clear_pressed)
	$vbox/brew.pressed.connect(_on_brew_pressed)
	pick_new_request()
	update_label()

func pick_new_request():
	current_request = effects.pick_random()
	$vbox/request.text = "Customer wants: " + current_request

func _on_ingredient_pressed(number):
	if mix.size() >= 3:
		return
	mix.append(number)
	update_label()

func _on_clear_pressed():
	mix.clear()
	update_label()

func _on_brew_pressed():
	mix.sort()
	var parts = []
	for n in mix:
		parts.append(str(n))
	var key = ",".join(parts)

	var made = "dud"
	if recipes.has(key):
		made = recipes[key]

	if made == current_request:
		$vbox/result.text = "Correct! You made " + made
	else:
		$vbox/result.text = "Wrong! You made: " + made

	mix.clear()
	update_label()
	pick_new_request()

func update_label():
	$vbox/pot.text = "Pot: " + str(mix)
