class_name Customer
extends Node2D

func animate_request_effect(request: Game.REQUESTS):
	var tween := create_tween()
	
	if request == Game.REQUESTS.STRONG:
		var initial_scale := _customer_sprite.scale
		tween.tween_property(_customer_sprite, "scale", initial_scale * 2.0, 2.0)
		tween.tween_property(_customer_sprite, "scale", initial_scale, 2.0)
		await tween.finished
	
	elif request == Game.REQUESTS.INVISIBLE:
		tween.tween_property(_customer_sprite, "modulate:a", 0.0, 2.0)
		tween.tween_property(_customer_sprite, "modulate:a", 1.0, 2.0).set_delay(1.5)
		await tween.finished
	
	elif request == Game.REQUESTS.FLY:
		var fly_pos := _initial_pos + Vector2(0.0, -500.0)
		tween.tween_property(_customer_sprite, "global_position", fly_pos, 2.0)
		tween.tween_property(_customer_sprite, "global_position", _initial_pos, 3.0)
		await tween.finished
	
	elif request == Game.REQUESTS.HORSE:
		_horse_sprite.show()
		var horse_initial_pos := _horse_sprite.global_position
		tween.set_parallel()
		tween.tween_property(_horse_sprite, "global_position", horse_initial_pos + Vector2(-1720, 0), 5.5)
		tween.tween_property(_customer_sprite, "rotation_degrees", -90.0, 2.0).set_delay(1.0)
		tween.tween_property(_customer_sprite, "rotation_degrees", 0.0, 2.0).set_delay(3.5)
		await tween.finished
		
		_horse_sprite.hide()
		_horse_sprite.global_position = horse_initial_pos
	
	elif request == Game.REQUESTS.CTHULHU:
		await _play_animation("Tentacles", true)
		_play_animation("TentaclesIdle", false)
	
	elif request == Game.REQUESTS.SLEEP:
		_play_animation("SleepZzz", false)
		await _play_animation("Sleep", false)
	
	elif request == Game.REQUESTS.ARMOUR:
		await _play_animation("Armour", false)


func exit():
	var tween := create_tween()
	tween.tween_property(
		self, "global_position",
		Vector2(_initial_pos.x + _x_offset, _initial_pos.y),
		1.0)
	
	await tween.finished
	_reset()


func enter():
	var tween := create_tween()
	tween.tween_property(self, "global_position", _initial_pos, 1.0)
	await tween.finished



const _x_offset: float = 800.0
var _initial_pos: Vector2 = Vector2.ZERO
var _animations: Array[AnimatedSprite2D] = []

@onready var _customer_sprite: Sprite2D = %CustomerSprite
@onready var _horse_sprite: Sprite2D = %HorseSprite
@onready var _animations_parent: Node2D = %AnimationsParent

func _ready() -> void:
	_initial_pos = global_position
	
	for child in _animations_parent.get_children():
		if child is AnimatedSprite2D:
			_animations.append(child)
	
	_reset()


func _reset():
	global_position = Vector2(_initial_pos.x - _x_offset, _initial_pos.y)
	
	_customer_sprite.show()
	_horse_sprite.hide()
	
	for animation in _animations:
		animation.stop()
		animation.hide()


func _play_animation(anim_name: String, hide_after: bool):
	_customer_sprite.hide()
	var anim: AnimatedSprite2D = _animations_parent.get_node(anim_name)
	anim.show()
	anim.play("default")
	await anim.animation_finished
	
	if hide_after:
		anim.hide()
