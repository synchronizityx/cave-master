class_name Plant
extends Critter

var snap: float = 0.0


func _ready() -> void:
	build_critter("res://assets/placeholders/plant.png", Vector2(18, 24), 3, 1)
	super()


func _physics_process(delta: float) -> void:
	if dead:
		return
	snap -= delta
	var open := snap < 0.35
	contact.monitoring = open
	sprite.modulate = Color(1, 0.7, 0.7) if open else Color.WHITE
	if snap <= 0.0:
		snap = 1.3
