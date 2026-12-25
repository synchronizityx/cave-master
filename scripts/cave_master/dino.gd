class_name Dino
extends Node2D

## T-Rex chase. A real kill box catches Pauj; the roar plays on the start and the catch.

var speed: float = 128.0
var active: bool = false
var anim: AnimatedSprite2D
var kill_box: Area2D


func _ready() -> void:
	anim = AnimatedSprite2D.new()
	anim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	anim.sprite_frames = _frames()
	anim.scale = Vector2(0.42, 0.42)
	anim.flip_h = false
	anim.position = Vector2(0, -208.0 * 0.42 * 0.5)
	anim.play("run")
	add_child(anim)
	kill_box = Area2D.new()
	kill_box.collision_layer = 16
	kill_box.collision_mask = 2
	kill_box.monitorable = false
	kill_box.monitoring = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(76, 64)
	shape.shape = rect
	shape.position = Vector2(12, -34)
	kill_box.add_child(shape)
	kill_box.body_entered.connect(_on_catch)
	add_child(kill_box)


func roar() -> void:
	if anim and anim.sprite_frames.has_animation("roar"):
		anim.play("roar")
	AudioHub.play_roar()


func _frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.add_animation("run")
	frames.set_animation_speed("run", 9.0)
	frames.set_animation_loop("run", true)
	var run := load("res://assets/sprites/enemies/trex_run.png") as Texture2D
	if run:
		for i in 4:
			var atlas := AtlasTexture.new()
			atlas.atlas = run
			atlas.region = Rect2(i * 352, 0, 352, 208)
			atlas.filter_clip = true
			frames.add_frame("run", atlas)
	frames.add_animation("roar")
	frames.set_animation_loop("roar", false)
	var roar_tex := load("res://assets/sprites/enemies/trex_roar.png") as Texture2D
	if roar_tex:
		frames.add_frame("roar", roar_tex)
	return frames


func _physics_process(delta: float) -> void:
	if not active:
		return
	kill_box.monitoring = true
	position.x += speed * delta
	if anim and anim.animation == "roar" and not anim.is_playing():
		anim.play("run")


func _on_catch(body: Node) -> void:
	if not active or not (body is Pauj):
		return
	roar()
	(body as Pauj).kill()
