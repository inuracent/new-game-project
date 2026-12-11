class_name Customer
extends Node2D

func animate_request_effect(request: Game.REQUESTS):
	pass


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

func _ready() -> void:
	_initial_pos = global_position
	_reset_position()


func _reset_position():
	global_position = Vector2(_initial_pos.x - _x_offset, _initial_pos.y)

#func animate_effect(effect: String):
	#var tween := create_tween()
	#
	#if effect == "fly":
		#%request.visible = false
		#%vbox.visible = false
		#var start_pos = %human.global_position
		#var target_pos = start_pos + Vector2(1500, -500)
		#tween.tween_property(%human, "global_position", target_pos, 3)
		#tween.tween_interval(1)
		#tween.tween_property(%human, "global_position", start_pos, 2)
		#await tween.finished
		#%horse.visible = false
		#%vbox.visible = true
	#elif effect == "strong":
		#var start_scale = %human.scale
		#%request.visible = false
		#%vbox.visible = false
		#tween.tween_property(%human, "scale", Vector2(10.0, 10.0), 0.5)
		#tween.tween_interval(1)
		#tween.tween_property(%human, "scale", start_scale, 0.5)
		#await tween.finished
		#%horse.visible = false
		#%vbox.visible = true
	#elif effect == "invisible":
		#%request.visible = false
		#%vbox.visible = false
		#tween.tween_property(%human, "modulate:a", 0.0, 2)
		#tween.tween_interval(1)
		#tween.tween_property(%human, "modulate:a", 1.0, 3)
		#await tween.finished
		#%horse.visible = false
		#%vbox.visible = true
	#elif effect == "horse":
		#%vbox.visible = false
		#%request.visible = false
		#var rush_pos = %horse.global_position
		#var run_pos = rush_pos + Vector2(-1720, 0)
		#%horse.visible = true
		#tween.set_parallel()
		#tween.tween_property(%horse, "global_position", run_pos, 7)
		#tween.tween_property(%human, "rotation_degrees", -90, 2).set_delay(1.5)
		#tween.tween_property(%human, "rotation_degrees", 0, 2).set_delay(6.0)
		#await tween.finished
		#%horse.global_position = rush_pos
		#%horse.visible = false
		#%vbox.visible = true
		#
