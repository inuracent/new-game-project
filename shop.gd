extends Control
var score = 0
var mix = []
var current_request = ""
var effects = ["fly", "strong", "invisible","horse"]
var request = {
	# the key is the data that is BEFORE of the colon:
	#value is the data that is AFTER the colon:
	"strong":"i want to carry tank",
	"invisible": "i want go sneaky around" ,
	"fly": "i want to touch the sky",
	"horse":"i want to learn
	chinese history"
	
}
var recipes = {
	"1,1": "fly",
	"1,2": "invisible",
	"1,3": "strong",
	"2,3": "horse",
}

func _ready():
	for button in $vbox/items.get_children():
		
		button.pressed.connect(_on_ingredient_pressed.bind(button.get_index() + 1))
	$vbox/clear.pressed.connect(_on_clear_pressed)
	$vbox/brew.pressed.connect(_on_brew_pressed)
	pick_new_request()
	update_label()
	
func pick_new_request():
	current_request = request.values().pick_random()
	%request.text = current_request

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

	var made = "unknown"
	if recipes.has(key):
		made = recipes[key]
	print(made, current_request)
	if made == request.find_key(current_request):
		%result.text = "Correct! You made " + made
		score += 1
		%score.text = str(score)
	else:
		%result.text = "Wrong! You made: " + made
		score -= 1
		%score.text =str(score)
	animate_effect(made)

	mix.clear()
	update_label()
	pick_new_request()

func update_label():
	$vbox/pot.text = "Pot: " + str(mix)
func animate_effect(effect: String):
	var tween := create_tween()
	
	if effect == "fly":
		%request.visible = false
		%vbox.visible = false
		var start_pos = %human.global_position
		var target_pos = start_pos + Vector2(1500, -500)
		tween.tween_property(%human, "global_position", target_pos, 3)
		tween.tween_interval(1)
		tween.tween_property(%human, "global_position", start_pos, 2)
		await tween.finished
		%horse.visible = false
		%vbox.visible = true
	elif effect == "strong":
		var start_scale = %human.scale
		%request.visible = false
		%vbox.visible = false
		tween.tween_property(%human, "scale", Vector2(10.0, 10.0), 0.5)
		tween.tween_interval(1)
		tween.tween_property(%human, "scale", start_scale, 0.5)
		await tween.finished
		%horse.visible = false
		%vbox.visible = true
	elif effect == "invisible":
		%request.visible = false
		%vbox.visible = false
		tween.tween_property(%human, "modulate:a", 0.0, 2)
		tween.tween_interval(1)
		tween.tween_property(%human, "modulate:a", 1.0, 3)
		await tween.finished
		%horse.visible = false
		%vbox.visible = true
	elif effect == "horse":
		%vbox.visible = false
		%request.visible = false
		var rush_pos = %horse.global_position
		var run_pos = rush_pos + Vector2(-1720, 0)
		%horse.visible = true
		tween.set_parallel()
		tween.tween_property(%horse, "global_position", run_pos, 7)
		tween.tween_property(%human, "rotation_degrees", -90, 2).set_delay(1.5)
		tween.tween_property(%human, "rotation_degrees", 0, 2).set_delay(6.0)
		await tween.finished
		%horse.global_position = rush_pos
		%horse.visible = false
		%vbox.visible = true
		
