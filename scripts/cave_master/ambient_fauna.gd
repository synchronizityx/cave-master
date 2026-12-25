class_name AmbientFauna
extends Node2D

## Harmless biome critters. They wander and never deal damage.

var kind: String = "small_raptor_compie"
var home: Vector2 = Vector2.ZERO
var clock: float = 0.0
var drift: float = 18.0
var sprite: Sprite2D


func setup(fauna_kind: String, floor_at: Vector2) -> void:
	kind = fauna_kind
	position = floor_at
	home = floor_at
	sprite = Sprite2D.new()
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var path := "res://assets/sprites/fauna/%s.png" % kind
	if ResourceLoader.exists(path):
		sprite.texture = load(path)
	var draw := _draw_size()
	if sprite.texture:
		var tex := sprite.texture.get_size()
		if tex.x > 0.0 and tex.y > 0.0:
			sprite.scale = Vector2(draw.x / tex.x, draw.y / tex.y)
		sprite.position = Vector2(0, -draw.y * 0.5)
	add_child(sprite)
	z_index = -2 if kind != "spectral_serpent" else 1
	if kind == "spectral_serpent" or kind == "toxic_larva":
		drift = 26.0


func _draw_size() -> Vector2:
	match kind:
		"giant_snail_shell":
			return Vector2(22, 18)
		"cave_caterpillar":
			return Vector2(22, 16)
		"acid_worker_ant":
			return Vector2(20, 10)
		"spectral_serpent":
			return Vector2(26, 22)
		"toxic_larva":
			return Vector2(22, 14)
		_:
			return Vector2(24, 12)


func _process(delta: float) -> void:
	clock += delta
	var bob := 6.0 if kind == "spectral_serpent" else 1.5
	position.x = home.x + sin(clock * 0.7 + home.x * 0.01) * drift
	position.y = home.y + sin(clock * 1.6) * bob
	if sprite:
		sprite.flip_h = cos(clock * 0.7 + home.x * 0.01) < 0.0
