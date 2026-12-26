class_name AttractBot
extends Node

## Demo pilot. Clears every stage, beats the bosses, then types a silly high-score name.

const SCORE_NAMES: Array[String] = ["GPT", "BOB", "GRK", "MUZ", "AI ", "669", "420", "CPU", "NPC", "LOL", "AFK", "BOT", "RGN", "RGN"]
const GLYPHS := "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 "

var jump_hold: float = 0.0
var jump_gap: float = 0.0
var stuck_time: float = 0.0
var last_x: float = 0.0
var attack_pulse: float = 0.0
var score_name: String = "GPT"
var score_wait: float = 0.0
var score_hold: String = ""
var score_done: bool = false


func tick(pauj: Pauj, delta: float) -> void:
	_release_move()
	if pauj == null or not pauj.active or pauj.health.current <= 0:
		return
	if RunState.in_rift:
		var relic := _pickup_near(pauj)
		if relic:
			_steer(1 if relic.global_position.x >= pauj.global_position.x else -1)
		else:
			_steer(1)
		if _on_ride_floor(pauj) and _gap_ahead(pauj, 1):
			_jump()
		return
	if jump_gap > 0.0:
		jump_gap -= delta
		Input.action_release("jump")
		jump_hold = 0.0
	elif _on_ride_floor(pauj) and stuck_time > 0.2 and Input.is_action_pressed("jump"):
		Input.action_release("jump")
		jump_hold = 0.0
		jump_gap = 0.08
	elif jump_hold > 0.0:
		jump_hold -= delta
		Input.action_press("jump")
	elif Input.is_action_pressed("jump"):
		Input.action_release("jump")
	if attack_pulse > 0.0:
		attack_pulse -= delta
	var pos := pauj.global_position
	if absf(pos.x - last_x) < 1.2:
		stuck_time += delta
	else:
		stuck_time = 0.0
		last_x = pos.x
	var face := 1
	var foe := _nearest_threat(pauj)
	var boss := foe != null and (foe is ManEater or foe is IceGolem or foe is AbyssalBoss)
	if foe:
		var dist := absf(foe.global_position.x - pos.x)
		if boss and dist < 90.0:
			face = 1 if foe.global_position.x >= pos.x else -1
		elif foe.global_position.x >= pos.x and dist < 240.0:
			face = 1
	if _final_boss_show(pauj, foe, delta):
		return
	var plate := _nearby_plate(pauj)
	if pauj.get("mount") == null:
		var ride := _nearby_mount(pauj)
		if ride:
			face = 1 if ride.global_position.x >= pos.x else -1
			if ride.global_position.distance_to(pos) < 34.0:
				Input.action_press("interact")
	elif pauj.global_position.x > 1680.0:
		Input.action_press("interact")
	if plate:
		face = 1 if plate.global_position.x >= pos.x else -1
	elif _on_ride_floor(pauj) and _gap_ahead(pauj, 1):
		var back := _nearby_plate_behind(pauj)
		if back:
			face = -1
	_steer(face)
	if _should_duck(pauj, face):
		Input.action_press("duck")
	var dropping := _drop_ahead(pauj, face)
	var smash := _breakable_ahead(pauj, face)
	if smash:
		if attack_pulse <= 0.0:
			Input.action_press("attack")
			attack_pulse = 0.22
		if _on_ride_floor(pauj) and stuck_time > 1.4:
			_jump()
			stuck_time = 0.0
	elif plate == null and _on_ride_floor(pauj) and not dropping and _should_jump(pauj, face):
		_jump()
		if stuck_time > 0.28 and pauj.get("mount") == null:
			pauj.velocity.y = pauj.jump_velocity
			pauj.velocity.x = float(face) * pauj.sprint_speed
	elif plate == null and _on_ride_floor(pauj) and stuck_time > 0.7:
		_jump()
		if pauj.get("mount") == null:
			pauj.velocity.y = pauj.jump_velocity
			pauj.velocity.x = float(face) * pauj.sprint_speed
		Input.action_press("attack")
		attack_pulse = 0.22
		stuck_time = 0.0
	elif pauj.wall_cling:
		_jump()
		stuck_time = 0.0
	if _should_throw(pauj, face):
		Input.action_press("throw_arrow")
	elif _enemy_ahead(pauj, face) or smash or (foe != null and absf(foe.global_position.x - pos.x) < 56.0):
		if attack_pulse <= 0.0:
			Input.action_press("attack")
			attack_pulse = 0.18 if Mode316.enabled else 0.24
	if RunState.breath != "" and RunState.breath_charge > 0.4 and foe != null and absf(foe.global_position.x - pos.x) < 80.0:
		Input.action_press("lava")
	if RunState.breath == "ice" and RunState.breath_charge > 0.4 and _gap_ahead(pauj, face):
		Input.action_press("lava")
	if foe != null and not _on_ride_floor(pauj) and foe.global_position.y > pos.y + 8.0 and absf(foe.global_position.x - pos.x) < 28.0:
		Input.action_press("duck")
		Input.action_press("attack")
	var prize := _pickup_near(pauj)
	if prize and prize.global_position.x >= pos.x - 6.0 and (foe == null or absf(foe.global_position.x - pos.x) > 80.0):
		if not (_on_ride_floor(pauj) and _gap_ahead(pauj, 1)):
			_steer(1)
	if not RunState.club_in_hand:
		Input.action_press("attack")
		attack_pulse = 0.18
		_steer(1)
	if foe != null and absf(foe.global_position.x - pos.x) < 120.0:
		Input.action_press("sprint")
	if foe != null and absf(foe.global_position.x - pos.x) < 64.0 and attack_pulse <= 0.0:
		Input.action_press("attack")
		attack_pulse = 0.18
	if plate == null and not (boss and foe != null and absf(foe.global_position.x - pos.x) < 90.0):
		_steer(1)


func begin_score() -> void:
	score_name = SCORE_NAMES[randi() % SCORE_NAMES.size()]
	score_wait = 0.45
	score_hold = ""
	score_done = false
	_release_score()


func tick_score(current: String, slot: int, delta: float) -> void:
	_release_score()
	if score_done:
		Input.action_press("attack")
		return
	score_wait -= delta
	if score_wait > 0.0:
		return
	if slot < 0:
		return
	var want := score_name.substr(slot, 1)
	var have := current.substr(slot, 1)
	if have != want:
		Input.action_press("jump")
		score_hold = "jump"
		score_wait = 0.16
		return
	if slot < 2:
		Input.action_press("move_right")
		score_hold = "move_right"
		score_wait = 0.22
		return
	Input.action_press("attack")
	score_hold = "attack"
	score_wait = 0.3
	score_done = true


func score_finished() -> bool:
	return score_done


func stop() -> void:
	_release_move()
	_release_score()
	Input.action_release("jump")
	jump_hold = 0.0
	stuck_time = 0.0
	score_done = false


func _steer(face: int) -> void:
	if face >= 0:
		Input.action_release("move_left")
		Input.action_press("move_right")
	else:
		Input.action_release("move_right")
		Input.action_press("move_left")


func _jump() -> void:
	if jump_gap > 0.0:
		return
	Input.action_press("jump")
	jump_hold = 0.58


func _release_move() -> void:
	for action in ["move_left", "move_right", "duck", "sprint", "attack", "throw_club", "throw_arrow", "lava", "interact"]:
		Input.action_release(action)


func _release_score() -> void:
	for action in ["move_left", "move_right", "jump", "duck", "attack"]:
		Input.action_release(action)
	score_hold = ""


func _should_jump(pauj: Pauj, face: int) -> bool:
	if not _on_ride_floor(pauj) and pauj.velocity.y > 20.0 and pauj.jumps_left > 0:
		return _gap_ahead(pauj, face) or _wall_ahead(pauj, face)
	if not _on_ride_floor(pauj):
		return false
	if _breakable_ahead(pauj, face):
		return false
	return _gap_ahead(pauj, face) or _wall_ahead(pauj, face) or _low_block_ahead(pauj, face) or _hazard_ahead(pauj, face)


func _on_ride_floor(pauj: Pauj) -> bool:
	var ride: Variant = pauj.get("mount")
	if ride is CharacterBody2D and is_instance_valid(ride):
		return (ride as CharacterBody2D).is_on_floor()
	return pauj.is_on_floor()


func _should_duck(pauj: Pauj, face: int) -> bool:
	if not _on_ride_floor(pauj):
		return false
	var space := pauj.get_world_2d().direct_space_state
	var from := pauj.global_position + Vector2(10 * face, -30)
	var to := from + Vector2(22 * face, 0)
	var high := space.intersect_ray(PhysicsRayQueryParameters2D.create(from, to, 1))
	var low_from := pauj.global_position + Vector2(10 * face, -12)
	var low_to := low_from + Vector2(22 * face, 0)
	var low := space.intersect_ray(PhysicsRayQueryParameters2D.create(low_from, low_to, 1))
	return not high.is_empty() and low.is_empty()


func _gap_ahead(pauj: Pauj, face: int) -> bool:
	var space := pauj.get_world_2d().direct_space_state
	var from := pauj.global_position + Vector2(16 * face, -2)
	var to := from + Vector2(0, 46)
	return space.intersect_ray(PhysicsRayQueryParameters2D.create(from, to, 1)).is_empty()


func _drop_ahead(pauj: Pauj, face: int) -> bool:
	if not _on_ride_floor(pauj) or not _gap_ahead(pauj, face):
		return false
	var space := pauj.get_world_2d().direct_space_state
	var from := pauj.global_position + Vector2(36 * face, 8)
	var reach := 88.0 if pauj.on_ice else 130.0
	var to := from + Vector2(0, reach)
	var hit := space.intersect_ray(PhysicsRayQueryParameters2D.create(from, to, 1))
	if hit.is_empty():
		return false
	var land_y := float(hit.position.y)
	return land_y > pauj.global_position.y + 18.0


func _wall_ahead(pauj: Pauj, face: int) -> bool:
	return _solid_ahead(pauj, face, -22.0, 72.0)


func _low_block_ahead(pauj: Pauj, face: int) -> bool:
	return _solid_ahead(pauj, face, -10.0, 64.0) or _solid_ahead(pauj, face, -16.0, 80.0)


func _solid_ahead(pauj: Pauj, face: int, height: float, reach: float) -> bool:
	var space := pauj.get_world_2d().direct_space_state
	var from := pauj.global_position + Vector2(10 * face, height)
	var to := from + Vector2(reach * float(face), 0)
	return not space.intersect_ray(PhysicsRayQueryParameters2D.create(from, to, 1)).is_empty()


func _hazard_ahead(pauj: Pauj, face: int) -> bool:
	for node in pauj.get_tree().get_nodes_in_group("hazard"):
		if node is Node2D and _ahead(pauj, node as Node2D, face, 34.0, 28.0):
			return true
	for node in pauj.get_parent().get_children():
		if node is Hazard and _ahead(pauj, node as Node2D, face, 36.0, 30.0):
			return true
	return false


func _enemy_ahead(pauj: Pauj, face: int) -> bool:
	for node in pauj.get_tree().get_nodes_in_group("enemy"):
		if node is Node2D and _ahead(pauj, node as Node2D, face, 52.0, 40.0):
			return true
	return false


func _smash_ahead(pauj: Pauj, face: int) -> bool:
	return _breakable_ahead(pauj, face) or _blocked_smash_ahead(pauj, face)


func _breakable_ahead(pauj: Pauj, face: int) -> bool:
	var kind := "obsidian" if RunState.weapon == "obsidian" else ("axe" if RunState.weapon == "axe" else "club")
	for node in pauj.get_tree().get_nodes_in_group("smashable"):
		if not (node is Smashable) or (node as Smashable).broken:
			continue
		var smash := node as Smashable
		if smash.accepts.has(kind) and _ahead(pauj, smash, face, 36.0, 32.0):
			return true
	return false


func _blocked_smash_ahead(pauj: Pauj, face: int) -> bool:
	for node in pauj.get_tree().get_nodes_in_group("smashable"):
		if node is Smashable and not (node as Smashable).broken and _ahead(pauj, node as Node2D, face, 34.0, 30.0):
			return true
	return false


func _should_throw(pauj: Pauj, face: int) -> bool:
	if RunState.spears <= 0 and RunState.arrows <= 0:
		return false
	for node in pauj.get_tree().get_nodes_in_group("smashable"):
		if not (node is Smashable) or (node as Smashable).broken:
			continue
		var smash := node as Smashable
		if smash.accepts.has("club") or smash.accepts.has("axe") or smash.accepts.has("obsidian"):
			continue
		if _ahead(pauj, smash, face, 70.0, 40.0):
			return true
	return false


func _nearby_plate_behind(pauj: Pauj) -> WorldProp:
	var plate := _nearby_plate(pauj)
	if plate and plate.global_position.x < pauj.global_position.x - 8.0:
		return plate
	return null


func _nearby_mount(pauj: Pauj) -> Node2D:
	var stage := pauj.get_parent()
	if stage == null:
		return null
	var best: Node2D = null
	var best_d := 220.0
	for child in stage.get_children():
		if child is Node2D and child.has_method("nearby") and child.has_method("board"):
			var mount := child as Node2D
			if mount.get("rider") != null:
				continue
			var d := mount.global_position.distance_to(pauj.global_position)
			if d < best_d:
				best_d = d
				best = mount
	return best


func _nearby_plate(pauj: Pauj) -> WorldProp:
	var best: WorldProp = null
	var best_d := 260.0
	for node in pauj.get_parent().get_children():
		if not (node is WorldProp):
			continue
		var plate := node as WorldProp
		if plate.kind != "plate" or plate.spent:
			continue
		var dist := absf(plate.global_position.x - pauj.global_position.x)
		if dist < best_d and absf(plate.global_position.y - pauj.global_position.y) < 48.0:
			best_d = dist
			best = plate
	return best


func _final_boss_show(pauj: Pauj, foe: Node2D, _delta: float) -> bool:
	if foe == null or not (foe is AbyssalBoss or foe is ManEater or foe is IceGolem):
		return false
	var pos := pauj.global_position
	var dist := foe.global_position.x - pos.x
	var gap := absf(dist)
	var toward := "move_right" if dist > 0.0 else "move_left"
	var away := "move_left" if dist > 0.0 else "move_right"
	var rushing := foe is Critter and (foe as Critter).contact != null and (foe as Critter).contact.monitoring
	if _shot_near(pauj) or (rushing and gap < 70.0):
		_steer(-1 if dist > 0.0 else 1)
		if _on_ride_floor(pauj):
			_jump()
		if gap < 52.0 and attack_pulse <= 0.0:
			Input.action_press("attack")
			attack_pulse = 0.18
		return true
	_steer(1 if dist > 0.0 else -1)
	if gap < 58.0 and attack_pulse <= 0.0:
		Input.action_press("attack")
		attack_pulse = 0.18
	elif gap > 78.0 and (RunState.spears > 0 or RunState.arrows > 0):
		Input.action_press("throw_arrow")
	if gap < 84.0 and _on_ride_floor(pauj) and (rushing or randi() % 22 == 0):
		_jump()
	return true


func _shot_near(pauj: Pauj) -> bool:
	for node in pauj.get_tree().get_nodes_in_group("enemy_shot"):
		if node is Node2D and (node as Node2D).global_position.distance_to(pauj.global_position) < 54.0:
			return true
	return false


func _nearest_threat(pauj: Pauj) -> Node2D:
	var best: Node2D = null
	var best_d := 9999.0
	for node in pauj.get_tree().get_nodes_in_group("enemy"):
		if not (node is Node2D):
			continue
		var foe := node as Node2D
		var dist := absf(foe.global_position.x - pauj.global_position.x)
		var boss := node is ManEater or node is IceGolem or node is AbyssalBoss
		if boss:
			dist *= 0.35
		if dist < best_d:
			best_d = dist
			best = foe
	return best


func _lost_club(pauj: Pauj) -> Node2D:
	var best: Node2D = null
	var best_d := 9999.0
	for node in pauj.get_parent().get_children():
		if node is Flyer and ((node as Flyer).kind == "club" or (node as Flyer).kind == "axe"):
			var dist := pauj.global_position.distance_to((node as Node2D).global_position)
			if dist < best_d:
				best_d = dist
				best = node as Node2D
	return best


func _pickup_near(pauj: Pauj) -> Node2D:
	var best: Node2D = null
	var best_d := 90.0
	for node in pauj.get_parent().get_children():
		if node is Pickup or node is FangPickup or node is RiftRelic:
			var other := node as Node2D
			if other.global_position.y < pauj.global_position.y - 40.0:
				continue
			var dist := pauj.global_position.distance_to(other.global_position)
			if dist < best_d:
				best_d = dist
				best = other
	return best


func _ahead(pauj: Pauj, other: Node2D, face: int, reach: float, height: float) -> bool:
	var dx := (other.global_position.x - pauj.global_position.x) * float(face)
	var dy := absf(other.global_position.y - pauj.global_position.y)
	return dx > -8.0 and dx < reach and dy < height
