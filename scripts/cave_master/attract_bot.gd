class_name AttractBot
extends Node

## Demo pilot. Walks the stages, jumps gaps, fights, and clears gates.

var jump_hold: float = 0.0
var stuck_time: float = 0.0
var last_x: float = 0.0
var attack_pulse: float = 0.0


func tick(pauj: Pauj, delta: float) -> void:
	_release_move()
	if pauj == null or not pauj.active or pauj.health.current <= 0:
		return
	if jump_hold > 0.0:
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
	var boss := _nearest_boss(pauj)
	if boss and absf(boss.global_position.x - pos.x) < 220.0:
		face = 1 if boss.global_position.x >= pos.x else -1
	Input.action_press("move_right" if face > 0 else "move_left")
	if _should_duck(pauj, face):
		Input.action_press("duck")
	if _should_jump(pauj, face) or stuck_time > 0.45:
		_jump()
		if stuck_time > 0.45:
			Input.action_press("attack")
			attack_pulse = 0.22
		stuck_time = 0.0
	if _should_throw(pauj, face):
		Input.action_press("throw_arrow")
	elif _enemy_ahead(pauj, face) or _smash_ahead(pauj, face) or (boss != null and absf(boss.global_position.x - pos.x) < 42.0):
		if attack_pulse <= 0.0:
			Input.action_press("attack")
			attack_pulse = 0.28
	if RunState.breath != "" and RunState.breath_charge > 0.4 and boss != null and absf(boss.global_position.x - pos.x) < 70.0:
		Input.action_press("lava")


func stop() -> void:
	_release_move()
	Input.action_release("jump")
	jump_hold = 0.0
	stuck_time = 0.0


func _jump() -> void:
	Input.action_press("jump")
	jump_hold = 0.46


func _release_move() -> void:
	for action in ["move_left", "move_right", "duck", "sprint", "attack", "throw_club", "throw_arrow", "lava"]:
		Input.action_release(action)


func _should_jump(pauj: Pauj, face: int) -> bool:
	if not pauj.is_on_floor() and pauj.velocity.y > 40.0 and RunState.feather > 0.0:
		return _gap_ahead(pauj, face)
	if not pauj.is_on_floor():
		return false
	return _gap_ahead(pauj, face) or _wall_ahead(pauj, face) or _low_block_ahead(pauj, face) or _hazard_ahead(pauj, face)


func _should_duck(pauj: Pauj, face: int) -> bool:
	if not pauj.is_on_floor():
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
	var from := pauj.global_position + Vector2(28 * face, -2)
	var to := from + Vector2(0, 46)
	return space.intersect_ray(PhysicsRayQueryParameters2D.create(from, to, 1)).is_empty()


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
		if node is Node2D and _ahead(pauj, node as Node2D, face, 40.0, 36.0):
			return true
	return false


func _smash_ahead(pauj: Pauj, face: int) -> bool:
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


func _nearest_boss(pauj: Pauj) -> Node2D:
	var best: Node2D = null
	var best_d := 9999.0
	for node in pauj.get_parent().get_children():
		if node is ManEater or node is IceGolem or node is AbyssalBoss:
			var foe := node as Node2D
			var dist := absf(foe.global_position.x - pauj.global_position.x)
			if dist < best_d:
				best_d = dist
				best = foe
	return best


func _ahead(pauj: Pauj, other: Node2D, face: int, reach: float, height: float) -> bool:
	var dx := (other.global_position.x - pauj.global_position.x) * float(face)
	var dy := absf(other.global_position.y - pauj.global_position.y)
	return dx > -8.0 and dx < reach and dy < height
