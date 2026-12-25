class_name PackHub
extends Node

## Persistent Fangs, 38-slot pack, hotbar, and campfire trade.

static func hub() -> PackHub:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return null
	return tree.root.get_node_or_null("Pack") as PackHub


signal changed
signal fangs_gained(amount: int)
signal toast(text: String)

const PACK := 32
const HOTBAR := 6
const SLOTS := 38
const STACK := 99
const ICON := "res://assets/ui/inventory/"

var fangs: int = 0
var slots: Array[Dictionary] = []
var selected: int = 0
var near_campfire: bool = false

const CATALOG := {
	"crude_club": {"name": "Crude Club", "cat": "weapon", "icon": "icon_crude_club.png", "stack": 1, "sell": 4, "use": "equip_club", "tip": "Starting club. Swing or throw."},
	"primitive_axe": {"name": "Stone Axe", "cat": "weapon", "icon": "icon_primitive_axe.png", "stack": 1, "sell": 18, "use": "equip_axe", "tip": "Heavier swing. Breaks cracked walls."},
	"stone_battle_axe": {"name": "Battle Axe", "cat": "weapon", "icon": "icon_stone_battle_axe.png", "stack": 1, "sell": 28, "use": "equip_axe", "tip": "Campfire upgrade. Same axe arts, harder hits."},
	"spiked_bone_club": {"name": "Obsidian Club", "cat": "weapon", "icon": "icon_spiked_bone_club.png", "stack": 1, "sell": 36, "use": "equip_obsidian", "tip": "Obsidian smash. Opens secret walls."},
	"bone_tipped_spear": {"name": "Bone Spear", "cat": "ammo", "icon": "icon_bone_tipped_spear.png", "stack": 99, "sell": 3, "use": "spear", "tip": "Throwing spear. Cuts vines."},
	"lava_shrunken_head": {"name": "Fire Breath", "cat": "relic", "icon": "icon_lava_shrunken_head.png", "stack": 99, "sell": 12, "use": "breath_fire", "tip": "Equip fire breath charges."},
	"ice_shrunken_head": {"name": "Ice Breath", "cat": "relic", "icon": "icon_ice_shrunken_head.png", "stack": 99, "sell": 12, "use": "breath_ice", "tip": "Equip ice breath charges."},
	"poison_shrunken_head": {"name": "Poison Breath", "cat": "relic", "icon": "icon_poison_shrunken_head.png", "stack": 99, "sell": 12, "use": "breath_poison", "tip": "Equip poison breath charges."},
	"water_shrunken_head": {"name": "Water Breath", "cat": "relic", "icon": "icon_water_shrunken_head.png", "stack": 99, "sell": 12, "use": "breath_water", "tip": "Equip water breath charges."},
	"cooked_haunch": {"name": "Cooked Haunch", "cat": "food", "icon": "icon_cooked_haunch.png", "stack": 99, "sell": 8, "use": "heal_full", "tip": "Full heal."},
	"wild_berries": {"name": "Wild Berries", "cat": "food", "icon": "icon_wild_berries.png", "stack": 99, "sell": 3, "use": "heal_one", "tip": "Restore 1 health."},
	"healing_salve": {"name": "Healing Salve", "cat": "food", "icon": "icon_healing_salve.png", "stack": 99, "sell": 10, "use": "heal_two", "tip": "Restore 2 health."},
	"stamina_stew": {"name": "Stamina Stew", "cat": "food", "icon": "icon_stamina_stew.png", "stack": 99, "sell": 9, "use": "heal_full", "tip": "Full heal and a short sprint kick."},
	"raw_haunch": {"name": "Raw Haunch", "cat": "food", "icon": "icon_raw_haunch.png", "stack": 99, "sell": 4, "use": "heal_one", "tip": "Cook with a firestarter kit."},
	"medicinal_roots": {"name": "Medicinal Roots", "cat": "material", "icon": "icon_medicinal_roots.png", "stack": 99, "sell": 4, "use": "", "tip": "Combine with berries for salve."},
	"firestarter_kit": {"name": "Firestarter Kit", "cat": "material", "icon": "icon_firestarter_kit.png", "stack": 99, "sell": 6, "use": "", "tip": "Combine with raw haunch to cook."},
	"flint_arrowheads": {"name": "Flint Heads", "cat": "material", "icon": "icon_flint_arrowheads.png", "stack": 99, "sell": 2, "use": "", "tip": "Combine with shafts for spears."},
	"arrow_shafts": {"name": "Arrow Shafts", "cat": "material", "icon": "icon_arrow_shafts.png", "stack": 99, "sell": 2, "use": "", "tip": "Combine with flint heads for spears."},
	"volcanic_amber_shard": {"name": "Amber Totem", "cat": "relic", "icon": "icon_volcanic_amber_shard.png", "stack": 99, "sell": 14, "use": "shield", "tip": "Short damage shield."},
	"shamans_feather_charm": {"name": "Raptor Feather", "cat": "relic", "icon": "icon_shamans_feather_charm.png", "stack": 99, "sell": 14, "use": "feather", "tip": "Double jump and speed."},
	"bone_charm": {"name": "Bone Charm", "cat": "treasure", "icon": "icon_bone_charm.png", "stack": 99, "sell": 10, "use": "", "tip": "Lucky charm. Sells well."},
	"golden_cave_idol": {"name": "Golden Idol", "cat": "treasure", "icon": "icon_golden_cave_idol.png", "stack": 99, "sell": 40, "use": "", "tip": "Rare cave idol."},
	"fossilized_trilobite": {"name": "Trilobite", "cat": "treasure", "icon": "icon_fossilized_trilobite.png", "stack": 99, "sell": 22, "use": "", "tip": "Fossil. Sell at campfire."},
	"fossilized_ammonite": {"name": "Ammonite", "cat": "treasure", "icon": "icon_fossilized_ammonite.png", "stack": 99, "sell": 20, "use": "", "tip": "Fossil. Sell at campfire."},
	"gemstone": {"name": "Gemstone", "cat": "treasure", "icon": "icon_gemstone.png", "stack": 99, "sell": 30, "use": "", "tip": "Bright cave gem."},
	"ancient_bone": {"name": "Ancient Bone", "cat": "treasure", "icon": "icon_ancient_bone.png", "stack": 99, "sell": 12, "use": "", "tip": "Old bone relic."},
}

const WORLD := {
	"club": "crude_club",
	"axe": "primitive_axe",
	"spear": "bone_tipped_spear",
	"obsidian": "spiked_bone_club",
	"fire": "lava_shrunken_head",
	"lava": "lava_shrunken_head",
	"ice": "ice_shrunken_head",
	"poison": "poison_shrunken_head",
	"water": "water_shrunken_head",
	"steak": "cooked_haunch",
	"meat": "cooked_haunch",
	"berries": "wild_berries",
	"totem": "volcanic_amber_shard",
	"feather": "shamans_feather_charm",
	"charm": "bone_charm",
}

const SHOP := [
	{"id": "wild_berries", "cost": 8},
	{"id": "cooked_haunch", "cost": 20},
	{"id": "healing_salve", "cost": 25},
	{"id": "bone_tipped_spear", "cost": 6, "count": 3},
	{"id": "lava_shrunken_head", "cost": 16},
	{"id": "ice_shrunken_head", "cost": 16},
	{"id": "poison_shrunken_head", "cost": 16},
	{"id": "water_shrunken_head", "cost": 16},
	{"id": "primitive_axe", "cost": 40},
	{"id": "stone_battle_axe", "cost": 70},
	{"id": "spiked_bone_club", "cost": 90},
	{"id": "volcanic_amber_shard", "cost": 28},
	{"id": "shamans_feather_charm", "cost": 28},
]


func _ready() -> void:
	reset_run()


func reset_run() -> void:
	fangs = 0
	slots.clear()
	for _i in SLOTS:
		slots.append({"id": "", "count": 0})
	add_item("crude_club", 1)
	selected = 0
	near_campfire = false
	changed.emit()


func info(item_id: String) -> Dictionary:
	if CATALOG.has(item_id):
		return CATALOG[item_id]
	return {"name": item_id, "cat": "material", "icon": "icon_small_chest.png", "stack": 99, "sell": 1, "use": "", "tip": ""}


func icon_path(item_id: String) -> String:
	return ICON + str(info(item_id).get("icon", "icon_small_chest.png"))


func add_fangs(amount: int) -> void:
	if amount == 0:
		return
	fangs = maxi(fangs + amount, 0)
	if amount > 0:
		fangs_gained.emit(amount)
	changed.emit()


func add_world(kind: String, amount: int = 1) -> String:
	var item_id := str(WORLD.get(kind, kind))
	add_item(item_id, amount)
	if kind == "charm":
		add_fangs(10 * amount)
	_apply_pickup(kind, amount)
	toast.emit(str(info(item_id).get("name", item_id)))
	return item_id


func add_item(item_id: String, amount: int = 1) -> bool:
	if item_id == "" or amount <= 0:
		return false
	var cap := int(info(item_id).get("stack", 1))
	var left := amount
	for i in SLOTS:
		if slots[i].id == item_id and slots[i].count < cap:
			var room: int = cap - int(slots[i].count)
			var put := mini(room, left)
			slots[i].count += put
			left -= put
			if left <= 0:
				changed.emit()
				return true
	var prefer_hot := str(info(item_id).get("cat", "")) in ["weapon", "food", "relic", "ammo"]
	var order: Array[int] = []
	if prefer_hot:
		for i in range(PACK, SLOTS):
			order.append(i)
	for i in PACK:
		order.append(i)
	if not prefer_hot:
		for i in range(PACK, SLOTS):
			order.append(i)
	for i in order:
		if slots[i].id == "":
			var put := mini(cap, left)
			slots[i] = {"id": item_id, "count": put}
			left -= put
			if left <= 0:
				changed.emit()
				return true
	changed.emit()
	return left < amount


func use_slot(index: int) -> void:
	if index < 0 or index >= SLOTS or slots[index].id == "":
		return
	var item_id: String = slots[index].id
	var use := str(info(item_id).get("use", ""))
	if use == "":
		return
	_apply_use(use)
	if use.begins_with("heal"):
		AudioHub.play_sfx("food_eat_heal.ogg", -1.0, 0.98, 1.02)
	elif use.begins_with("equip"):
		AudioHub.play_sfx("weapon_equip.ogg", -2.0, 0.98, 1.02)
	if int(info(item_id).get("stack", 1)) > 1 or use.begins_with("heal") or use.begins_with("breath") or use in ["shield", "feather", "spear"]:
		_consume(index, 1)
	toast.emit("USE  " + str(info(item_id).get("name", item_id)))
	changed.emit()


func sell_slot(index: int) -> void:
	if not near_campfire or index < 0 or index >= SLOTS or slots[index].id == "":
		return
	var item_id: String = slots[index].id
	var value := int(info(item_id).get("sell", 1))
	add_fangs(value)
	_consume(index, 1)
	toast.emit("SOLD  +%d" % value)


func buy(item_id: String, cost: int, count: int = 1) -> void:
	if fangs < cost:
		toast.emit("NEED FANGS")
		return
	if not add_item(item_id, count):
		toast.emit("PACK FULL")
		return
	add_fangs(-cost)
	_apply_pickup(str(_world_of(item_id)), count)
	toast.emit("BOUGHT  " + str(info(item_id).get("name", item_id)))


func swap_slots(a: int, b: int) -> void:
	if a == b or a < 0 or b < 0 or a >= SLOTS or b >= SLOTS:
		return
	var tmp: Dictionary = slots[a]
	slots[a] = slots[b]
	slots[b] = tmp
	AudioHub.play_sfx("inv_drop_swap.ogg", -3.0, 0.98, 1.02)
	changed.emit()


func auto_sort() -> void:
	var held: Array[Dictionary] = []
	for slot in slots:
		if slot.id != "":
			held.append(slot.duplicate())
	held.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return _rank(str(a.id)) < _rank(str(b.id))
	)
	for i in SLOTS:
		slots[i] = {"id": "", "count": 0}
	for item in held:
		add_item(str(item.id), int(item.count))
	changed.emit()


func combine_slot(index: int) -> void:
	if index < 0 or index >= SLOTS:
		return
	var recipes := [
		["wild_berries", "medicinal_roots", "healing_salve"],
		["raw_haunch", "firestarter_kit", "cooked_haunch"],
		["flint_arrowheads", "arrow_shafts", "bone_tipped_spear"],
	]
	var have: String = slots[index].id
	for recipe in recipes:
		if have != recipe[0] and have != recipe[1]:
			continue
		var other: String = recipe[1] if have == recipe[0] else recipe[0]
		if _count(other) <= 0:
			continue
		_remove_id(have, 1)
		_remove_id(other, 1)
		add_item(recipe[2], 3 if recipe[2] == "bone_tipped_spear" else 1)
		toast.emit("COMBINE  " + str(info(recipe[2]).name))
		AudioHub.play_sfx("inv_combine.ogg", -1.0, 1.0, 1.0)
		return
	toast.emit("NO RECIPE")


func discard_slot(index: int) -> void:
	if index < 0 or index >= SLOTS:
		return
	slots[index] = {"id": "", "count": 0}
	changed.emit()


func _apply_pickup(kind: String, amount: int) -> void:
	match kind:
		"spear":
			RunState.spears += amount
		"axe":
			RunState.weapon = "axe"
		"obsidian":
			RunState.weapon = "obsidian"
		"fire", "lava":
			RunState.breath = "fire"
			RunState.breath_charge = maxf(RunState.breath_charge, 6.0)
		"ice", "poison", "water":
			RunState.breath = kind
			RunState.breath_charge = maxf(RunState.breath_charge, 6.0)
		"charm":
			RunState.charms += amount
		"totem":
			RunState.shield = 7.0
		"feather":
			RunState.feather = 9.0


func _apply_use(use: String) -> void:
	var player := get_tree().get_first_node_in_group("player") as Pauj
	match use:
		"equip_club":
			RunState.weapon = "club"
		"equip_axe":
			RunState.weapon = "axe"
		"equip_obsidian":
			RunState.weapon = "obsidian"
		"spear":
			RunState.spears += 1
		"breath_fire":
			RunState.breath = "fire"
			RunState.breath_charge = maxf(RunState.breath_charge, 6.0)
		"breath_ice":
			RunState.breath = "ice"
			RunState.breath_charge = maxf(RunState.breath_charge, 6.0)
		"breath_poison":
			RunState.breath = "poison"
			RunState.breath_charge = maxf(RunState.breath_charge, 6.0)
		"breath_water":
			RunState.breath = "water"
			RunState.breath_charge = maxf(RunState.breath_charge, 6.0)
		"heal_full":
			if player:
				player.health.heal(player.health.maximum)
		"heal_one":
			if player:
				player.health.heal(1)
		"heal_two":
			if player:
				player.health.heal(2)
		"shield":
			RunState.shield = 7.0
		"feather":
			RunState.feather = 9.0
	if player:
		player.refresh_weapon()


func _consume(index: int, amount: int) -> void:
	slots[index].count -= amount
	if slots[index].count <= 0:
		slots[index] = {"id": "", "count": 0}


func _count(item_id: String) -> int:
	var total := 0
	for slot in slots:
		if slot.id == item_id:
			total += int(slot.count)
	return total


func _remove_id(item_id: String, amount: int) -> void:
	var left := amount
	for i in SLOTS:
		if slots[i].id != item_id:
			continue
		var take := mini(int(slots[i].count), left)
		_consume(i, take)
		left -= take
		if left <= 0:
			return


func _rank(item_id: String) -> int:
	match str(info(item_id).get("cat", "")):
		"weapon":
			return 0
		"relic":
			return 1
		"food":
			return 2
		"treasure":
			return 3
		"ammo":
			return 4
		_:
			return 5


func _world_of(item_id: String) -> String:
	for key in WORLD.keys():
		if WORLD[key] == item_id:
			return str(key)
	return item_id
