extends Node

func play(
	sound_name: String,
	cooldown_ms: float = 0.0,
	pitch_variation: float = 0.0,
	delay: float = 0.0,
	from = 0.0) -> Variant:
	
	if sound_name == "":
		return null
	
	if delay > 0.0:
		await get_tree().create_timer(delay, false).timeout
	
	var sound_key = sound_name
	var sound: AudioStreamPlayer
	
	if sounds.has(sound_key):
		sound = sounds[sound_key]
	else:
		push_warning("AudioManager: Sound '" + sound_name + "' not found!")
		return null
	
	if _was_played_recently(sound_key, cooldown_ms):
		return null
	
	sound.pitch_scale = base_pitches[sound_key]
	if pitch_variation > 0.0:
		sound.pitch_scale += randf_range(-pitch_variation, pitch_variation)
	
	sound.stop()
	sound.play(from)
	last_played_times[sound_key] = Time.get_ticks_msec()
	# Callers can await completion without leaving fire-and-forget calls suspended.
	return sound.finished

func stop(sound_name: String) -> void:
	if sound_name == "":
		return
	if not sounds.has(sound_name):
		push_warning("AudioManager: Sound '" + sound_name + "' not found!")
		return
	
	var sound: AudioStreamPlayer = sounds[sound_name]
	if sound.playing:
		sound.stop()

func play_bgm(
	bgm_name: String,
	fade_in_duration: float = 5.0,
	fade_out_duration: float = 0.4,
	random: bool = true):

	if bgm_name == "":
		return
	if not all_bgms.has(bgm_name):
		push_warning("AudioManager: BGM '" + bgm_name + "' not found!")
		return

	var bgm: AudioStreamPlayer

	if random:
		if pending_bgm.has(bgm_name):
			bgm = pending_bgm[bgm_name]
			pending_bgm.erase(bgm_name)
		else:
			bgm = _get_random_bgm(bgm_name)
	else:
		bgm = all_bgms[bgm_name][0]
	
	_fade_in_bgm(bgm, fade_in_duration, fade_out_duration)



var sounds: Dictionary = {} ## Stores { "sound_name": AudioStreamPlayer node }
var base_pitches: Dictionary = {} ## Stores { "sound_name": pitch in inspector }
var last_played_times: Dictionary = {} ## Stores { "sound_name": timestamp_in_msec }

var bgms_bag: Dictionary[String, Array] = {} ## Stores { "SomeBGM" : [BGM1, BGM2...] }
var all_bgms: Dictionary[String, Array] = {} ## Used to refill bgms_bag once it is empty
var base_volumes: Dictionary = {} ## Stores { "SomeBGM/BGMX": volume in inspector }
var current_bgm: AudioStreamPlayer
var bgm_fade_tween: Tween
var pending_bgm: Dictionary[String, AudioStreamPlayer] = {}

func _ready() -> void:
	for child in get_children():
		if child is AudioStreamPlayer:
			var sound_key: String = child.name
			sounds[sound_key] = child
			base_pitches[sound_key] = child.pitch_scale
		
		if child.is_in_group("bgm"):
			var bgm_name: String = child.name
			all_bgms[bgm_name] = child.get_children()
			bgms_bag[bgm_name] = child.get_children()
			for bgm: AudioStreamPlayer in child.get_children():
				base_volumes[str(bgm.get_path())] = bgm.volume_db
				bgm.finished.connect(_on_bgm_finished.bind(bgm_name))

func _was_played_recently(sound_key: String, window_ms: float) -> bool:
	if window_ms <= 0.0:
		return false
	
	if not last_played_times.has(sound_key):
		return false
	
	var elapsed = Time.get_ticks_msec() - last_played_times[sound_key]
	return elapsed < window_ms

func _on_bgm_finished(bgm_name: String):
	_fade_in_bgm(_get_random_bgm(bgm_name), 4.0, 0.0)

func _get_random_bgm(
	bgm_name: String) -> AudioStreamPlayer:
	
	if bgms_bag[bgm_name].is_empty():
		bgms_bag[bgm_name] = all_bgms[bgm_name].duplicate()
		bgms_bag[bgm_name].shuffle()
	
	if current_bgm != null and bgms_bag[bgm_name].back() == current_bgm:
		return bgms_bag[bgm_name].pop_front()
	
	return bgms_bag[bgm_name].pop_back()

func _fade_in_bgm(
	next_bgm: AudioStreamPlayer,
	fade_in_duration: float,
	fade_out_duration: float):
	
	if bgm_fade_tween and bgm_fade_tween.is_running():
		bgm_fade_tween.kill()

	if is_instance_valid(current_bgm) and current_bgm.playing:
		var start_linear: float = db_to_linear(current_bgm.volume_db)
		bgm_fade_tween = create_tween()

		bgm_fade_tween.tween_method(
			func(vol: float): current_bgm.volume_db = linear_to_db(vol),
			start_linear, 0.0, fade_out_duration
		)
		
		await bgm_fade_tween.finished
		current_bgm.stop()

	current_bgm = next_bgm
	if is_instance_valid(current_bgm):
		var target_linear: float = db_to_linear(base_volumes[str(current_bgm.get_path())])
		current_bgm.volume_db = -80.0
		current_bgm.play()

		bgm_fade_tween = create_tween()
		bgm_fade_tween.tween_method(
			func(vol: float): current_bgm.volume_db = linear_to_db(vol),
			0.0, target_linear, fade_in_duration
		)

func _cross_fade_bgm(
	next_bgm: AudioStreamPlayer,
	fade_in_duration: float,
	fade_out_duration: float):

	if bgm_fade_tween and bgm_fade_tween.is_running():
		bgm_fade_tween.kill()

	bgm_fade_tween = create_tween().set_parallel(true)

	var previous_bgm: AudioStreamPlayer = current_bgm
	if is_instance_valid(previous_bgm) and previous_bgm.playing:
		var start_linear: float = db_to_linear(previous_bgm.volume_db)
		bgm_fade_tween.tween_method(
			func(vol: float): previous_bgm.volume_db = linear_to_db(vol),
			start_linear, 0.0, fade_out_duration
		)

	current_bgm = next_bgm
	if is_instance_valid(next_bgm):
		var target_linear: float = db_to_linear(base_volumes[str(next_bgm.get_path())])
		next_bgm.volume_db = -80.0
		next_bgm.play()

		bgm_fade_tween.tween_method(
			func(vol: float): next_bgm.volume_db = linear_to_db(vol),
			0.0, target_linear, fade_in_duration
		)

	await bgm_fade_tween.finished
	if is_instance_valid(previous_bgm):
		previous_bgm.stop()
