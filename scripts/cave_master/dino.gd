class_name Dino
extends Node2D

## Chase pressure for Level 0. It stays on the path and catches a walking Pauj.

var speed: float = 128.0
var active: bool = false
var sprite: Sprite2D


func _ready() -> void:
	sprite = Sprite2D.new()
	sprite.texture = load("res://assets/placeholders/dino.png")
	sprite.position = Vector2(-20, -20)
	sprite.flip_h = true
	add_child(sprite)


func _physics_process(delta: float) -> void:
	if not active:
		return
	position.x += speed * delta
	var player := get_tree().get_first_node_in_group("player") as Pauj
	if player == null or not player.active:
		return
	if absf(player.global_position.x - global_position.x) < 28.0 and player.global_position.y > global_position.y - 36.0:
		player.kill()
