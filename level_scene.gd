extends Node

@onready var potion_container: HBoxContainer = %PotionContainer
@onready var selected_label: Label = %SelectedLabel
@onready var pot: Pot = %Pot
@onready var submit_button: Button = %SubmitButton
@onready var clear_button: Button = %ClearButton

var selected_potion: Potion = null

func _ready() -> void:
	for potion in potion_container.get_children():
		if potion is Potion:
			potion.pressed.connect(_on_potion_pressed.bind(potion))
	
	pot.pressed.connect(_on_pot_pressed)
	submit_button.pressed.connect(_on_submit_pressed)
	clear_button.pressed.connect(pot.clear_pot)

func _on_potion_pressed(potion: Potion):
	selected_label.text = potion.potion_name
	selected_potion = potion

func _on_pot_pressed():
	if selected_potion == null:
		selected_label.text = "Select a potion first"
		return
	
	pot.add_potion(selected_potion)

func _on_submit_pressed():
	pass
