class_name RiftRelic
extends Area2D

## Era relic sitting on the rift floor. One pickup, one lasting power.

var relic_id: String = ""
var taken: bool = false


func setup(id: String, texture_path: String) -> void:
	relic_id = id
	collision_layer = 512
	collision_mask = 2
	monitoring = true
	monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(18, 18)
	shape.shape = rect
	shape.position = Vector2(0, -10)
	add_child(shape)
	var art := Sprite2D.new()
	art.texture = load(texture_path)
	if art.texture:
		var tex := art.texture.get_size()
		if tex.x > 0.0:
			art.scale = Vector2(22.0 / tex.x, 22.0 / tex.y)
	art.position = Vector2(0, -12)
	add_child(art)
	body_entered.connect(_on_body)


func _process(delta: float) -> void:
	var art := get_child(1) as Sprite2D
	if art:
		art.position.y = -12.0 + sin(Time.get_ticks_msec() * 0.006) * 2.0


func _on_body(body: Node) -> void:
	if taken or not (body is Pauj):
		return
	taken = true
	_grant()
	AudioHub.play_pickup("totem")
	var stage := get_parent()
	if stage and stage.get_parent() and stage.get_parent().has_method("popup"):
		stage.get_parent().popup(global_position, relic_id.to_upper())
	queue_free()


func _grant() -> void:
	var pack := PackHub.hub()
	var player := get_tree().get_first_node_in_group("player") as Pauj
	match relic_id:
		"scarab":
			RunState.shield = maxf(RunState.shield, 12.0)
			RunState.fang_mult = 2.0
			if pack:
				pack.add_item("golden_scarab", 1)
		"ronin":
			RunState.ronin = 18.0
			if pack:
				pack.add_item("ronin_scroll", 1)
		"overclock":
			RunState.overclock = 16.0
			RunState.feather = maxf(RunState.feather, 16.0)
			if pack:
				pack.add_item("overclock_cell", 1)
		"silicon":
			RunState.silicon = 3
			RunState.reveal_secrets = true
			if pack:
				pack.add_item("humming_silicon", 1)
		"floppy":
			RunState.score_mult = 1.25
			if player:
				player.health.heal(player.health.maximum)
				if player.health.maximum < 6:
					player.max_health = 6
					player.health.setup(6)
					player.health.heal(6)
			if pack:
				pack.add_item("save_disk_1999", 1)
	RunState.add_score(250)
