class_name Health
extends Node

## Hit points shared by the caveman, the rats, and later Invasion X actors.

signal changed(current: int, maximum: int)
signal depleted

@export var maximum: int = 3
var current: int = 0


func _ready() -> void:
	setup(maximum)


func setup(value: int) -> void:
	maximum = maxi(value, 1)
	current = maximum
	changed.emit(current, maximum)


func heal(amount: int) -> void:
	if amount <= 0 or current <= 0:
		return
	current = mini(current + amount, maximum)
	changed.emit(current, maximum)


func damage(amount: int) -> void:
	if amount <= 0 or current <= 0:
		return
	current = maxi(current - amount, 0)
	changed.emit(current, maximum)
	if current == 0:
		depleted.emit()
