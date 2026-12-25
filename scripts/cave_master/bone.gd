class_name ThrownBone
extends Node2D

var velocity: Vector2 = Vector2.ZERO
var life: float = 1.35
var spin: float = 1.0

@onready var hitbox: Hitbox = $Hitbox
@onready var sprite: Sprite2D = $Sprite2D


func launch(dir: int, speed: float) -> void:
	velocity = Vector2(speed * float(dir), -50.0)
	spin = float(dir)
	hitbox.knock_sign = dir
	sprite.flip_h = dir < 0
	hitbox.struck.connect(queue_free)


func _physics_process(delta: float) -> void:
	velocity.y += 720.0 * delta
	position += velocity * delta
	rotation += 9.0 * spin * delta
	life -= delta
	if life <= 0.0 or global_position.y > 236.0 or global_position.x < -16.0 or global_position.x > 496.0:
		queue_free()
