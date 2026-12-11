extends Control

@onready var credits: Control = %Credits

func _ready() -> void:
	%play.pressed.connect(queue_free)
	%play.pressed.connect(Audio.play.bind("ButtonClick"))
	%credit.pressed.connect(credits.show)
	%credit.pressed.connect(Audio.play.bind("ButtonClick"))
	%Button.pressed.connect(credits.hide)
	%Button.pressed.connect(Audio.play.bind("ButtonClick"))
