extends Node2D

## One screen of The Shallows. Reaching the glow is the win.
## Falling in the gap, or losing every hit point, restarts from R.

@onready var player: CavePlayer = $Player
@onready var status: Label = $HUD/Status
@onready var banner: Label = $HUD/Banner
@onready var glow: Sprite2D = $Exit/Sprite2D

var ended: bool = false


func _ready() -> void:
	player.health.changed.connect(_show_vitals)
	player.bones_changed.connect(_show_vitals_bones)
	player.died.connect(_on_died)
	$Pit.body_entered.connect(_on_pit)
	$Exit.body_entered.connect(_on_exit)
	_show_vitals(player.health.current, player.health.maximum)


func _process(_delta: float) -> void:
	var pulse := 0.72 + 0.28 * sin(float(Time.get_ticks_msec()) / 180.0)
	glow.modulate = Color(0.75 * pulse, 0.95 * pulse, pulse, 1.0)
	if Input.is_action_just_pressed("restart"):
		get_tree().reload_current_scene()


func _show_vitals(_current: int = 0, _maximum: int = 0) -> void:
	status.text = "HP %d     Bones %d" % [player.health.current, player.bones]


func _show_vitals_bones(_count: int) -> void:
	_show_vitals()


func _on_pit(body: Node) -> void:
	if body == player and not ended:
		player.kill()


func _on_exit(body: Node) -> void:
	if body == player and not ended and player.health.current > 0:
		_finish("A light that is not fire.")


func _on_died() -> void:
	_finish("The cave takes you.")


func _finish(message: String) -> void:
	if ended:
		return
	ended = true
	player.active = false
	banner.text = message + "\nR to try again"
	banner.visible = true
