class_name PotionSprite
extends Sprite2D

func randomise_color():
	modulate = Color(randf(), randf(), randf())


func fly_to(target_pos: Vector2):
	var tween := create_tween()
	tween.tween_property(self, "global_position", target_pos, 0.5)
	tween.tween_property(self, "modulate:a", 0.0, 0.2)
	await tween.finished


func reset():
	global_position = _initial_pos
	modulate.a = 1.0
	modulate = Color.WHITE



var _initial_pos: Vector2 = Vector2.ZERO

func _ready() -> void:
	_initial_pos = global_position
