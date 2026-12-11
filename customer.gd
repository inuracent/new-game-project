class_name Customer
extends Node2D

func animate_request_effect(request: Game.REQUESTS):
	var tween := create_tween()
	
	if request == Game.REQUESTS.STRONG:
		var initial_scale := _customer_sprite.scale
		tween.tween_property(_customer_sprite, "scale", initial_scale * 2.0, 1.0)
		tween.tween_interval(1.0)
		tween.tween_property(_customer_sprite, "scale", initial_scale, 1.0)
		await tween.finished
	
	elif request == Game.REQUESTS.INVISIBLE:
		tween.tween_property(_customer_sprite, "modulate:a", 0.0, 1.0)
		tween.tween_interval(1.0)
		tween.tween_property(_customer_sprite, "modulate:a", 1.0, 1.0)
		await tween.finished
	
	elif request == Game.REQUESTS.FLY:
		var fly_pos := _initial_pos + Vector2(0.0, -200.0)
		tween.tween_property(_customer_sprite, "global_position", fly_pos, 1.0)
		tween.tween_interval(1.0)
		tween.tween_property(_customer_sprite, "global_position", _initial_pos, 1.0)
		await tween.finished
	
	elif request == Game.REQUESTS.HORSE:
		_horse_sprite.show()
		var horse_initial_pos := _horse_sprite.global_position
		tween.set_parallel()
		tween.tween_property(_horse_sprite, "global_position", horse_initial_pos + Vector2(-1720, 0), 7.0)
		tween.tween_property(_customer_sprite, "rotation_degrees", -90.0, 2.0).set_delay(1.5)
		tween.tween_property(_customer_sprite, "rotation_degrees", 0.0, 2.0).set_delay(6.0)
		await tween.finished
		
		_horse_sprite.hide()
		_horse_sprite.global_position = horse_initial_pos


func exit():
	var tween := create_tween()
	tween.tween_property(
		self, "global_position",
		Vector2(_initial_pos.x + _x_offset, _initial_pos.y),
		1.0)
	
	await tween.finished
	_reset_position()


func enter():
	var tween := create_tween()
	tween.tween_property(self, "global_position", _initial_pos, 1.0)
	await tween.finished



const _x_offset: float = 800.0
var _initial_pos: Vector2 = Vector2.ZERO

@onready var _customer_sprite: Sprite2D = %CustomerSprite
@onready var _horse_sprite: Sprite2D = %HorseSprite

func _ready() -> void:
	_initial_pos = global_position
	_reset_position()
	_horse_sprite.hide()


func _reset_position():
	global_position = Vector2(_initial_pos.x - _x_offset, _initial_pos.y)
