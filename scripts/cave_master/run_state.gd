class_name RunState
extends RefCounted

## Loadout that survives a level change and resets when a level restarts.

static var arrows: int = 0
static var lava: float = 0.0
static var club_in_hand: bool = true
static var level_index: int = 0


static func begin_level(index: int) -> void:
	level_index = index
	club_in_hand = true
	if index == 0:
		arrows = 0
		lava = 0.0
	else:
		arrows = maxi(arrows, 6)
		if index >= 2:
			lava = maxf(lava, 2.0)
