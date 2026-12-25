class_name Critter
extends GameActor

## Shared enemy shell. Level 1 snakes, bats, plants, and the man-eater build on this.

var contact: Hitbox
var dead: bool = false


func build_critter(texture_path: String, body: Vector2, hp: int, touch_damage: int) -> void:
	max_health = hp
	collision_layer = 4
	collision_mask = 1
	var sprite_node := Sprite2D.new()
	sprite_node.name = "Sprite2D"
	sprite_node.texture = load(texture_path)
	sprite_node.position = Vector2(0, -body.y * 0.5)
	add_child(sprite_node)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = body
	shape.shape = rect
	shape.position = Vector2(0, -body.y * 0.5)
	add_child(shape)
	var health_node := Health.new()
	health_node.name = "Health"
	add_child(health_node)
	var hurt := Hurtbox.new()
	hurt.name = "Hurtbox"
	hurt.collision_layer = 64
	hurt.collision_mask = 0
	hurt.monitoring = false
	hurt.monitorable = true
	hurt.invulnerable_time = 0.25
	var hurt_shape := CollisionShape2D.new()
	var hurt_rect := RectangleShape2D.new()
	hurt_rect.size = body
	hurt_shape.shape = hurt_rect
	hurt_shape.position = Vector2(0, -body.y * 0.5)
	hurt.add_child(hurt_shape)
	add_child(hurt)
	contact = Hitbox.new()
	contact.name = "Contact"
	contact.kind = "enemy"
	contact.damage = touch_damage
	contact.collision_layer = 16
	contact.collision_mask = 32
	contact.monitorable = false
	var contact_shape := CollisionShape2D.new()
	var contact_rect := RectangleShape2D.new()
	contact_rect.size = body
	contact_shape.shape = contact_rect
	contact_shape.position = Vector2(0, -body.y * 0.5)
	contact.add_child(contact_shape)
	add_child(contact)


func _ready() -> void:
	super()
	health.depleted.connect(_die)


func _die() -> void:
	dead = true
	queue_free()
