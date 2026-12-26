class_name FangPickup
extends Area2D

## Sparkling Fang coin with a short magnetic pull.

var amount: int = 1
var bob: float = 0.0
var taken: bool = false
var pop: Vector2 = Vector2.ZERO


func setup(fang_amount: int) -> void:
	amount = maxi(fang_amount, 1)
	if has_meta("pop"):
		pop = get_meta("pop")
	collision_layer = 512
	collision_mask = 2
	monitoring = false
	monitorable = false
	set_deferred("monitoring", true)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(12, 12)
	shape.shape = rect
	add_child(shape)
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	sprite.texture = load("res://assets/ui/inventory/currency_icon.png")
	sprite.scale = Vector2(0.22, 0.22)
	add_child(sprite)
	body_entered.connect(_on_body)


func _physics_process(delta: float) -> void:
	if taken:
		return
	bob += delta
	if pop != Vector2.ZERO:
		position += pop * delta
		pop.y += 220.0 * delta
		pop.x = move_toward(pop.x, 0.0, 80.0 * delta)
		if pop.y > 40.0:
			pop = Vector2.ZERO
	var sprite := get_node_or_null("Sprite2D") as Sprite2D
	if sprite:
		sprite.position.y = sin(bob * 8.0) * 2.4
		sprite.rotation = sin(bob * 6.0) * 0.18
		sprite.modulate = Color(1.35, 1.18, 0.55) if int(bob * 12.0) % 2 == 0 else Color.WHITE
	var player := get_tree().get_first_node_in_group("player") as Node2D
	var reach := 78.0
	var pack := PackHub.hub()
	if pack:
		reach = pack.fang_pull_radius()
	if player and global_position.distance_to(player.global_position) < reach:
		global_position = global_position.move_toward(player.global_position + Vector2(0, -12), 190.0 * delta)


func _on_body(body: Node) -> void:
	if taken or not (body is Pauj):
		return
	taken = true
	PackHub.hub().add_fangs(amount)
	AudioHub.play_fang()
	RunState.add_score(amount * 10)
	var stage := get_parent()
	if stage and stage.has_method("popup"):
		stage.popup(global_position, "+%d" % amount)
	queue_free()
