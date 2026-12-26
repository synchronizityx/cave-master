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
	"knotted_wooden_club": {"name": "Knotted Club", "cat": "weapon", "icon": "icon_knotted_wooden_club.png", "stack": 1, "sell": 8, "use": "equip_club", "tip": "Heavier wooden club."},
	"root_stock_club": {"name": "Root Club", "cat": "weapon", "icon": "icon_root_stock_club.png", "stack": 1, "sell": 7, "use": "equip_club", "tip": "Gnarled root stock."},
	"stone_headed_maul": {"name": "Stone Maul", "cat": "weapon", "icon": "icon_stone_headed_maul.png", "stack": 1, "sell": 16, "use": "equip_club", "tip": "Slow maul. Breaks crates."},
	"hand_axe_head": {"name": "Axe Head", "cat": "material", "icon": "icon_hand_axe_head.png", "stack": 99, "sell": 5, "use": "", "tip": "Haft this into an axe."},
	"flint_hand_axe": {"name": "Flint Hand Axe", "cat": "weapon", "icon": "icon_flint_hand_axe.png", "stack": 1, "sell": 14, "use": "equip_axe", "tip": "Light chopping axe."},
	"hatchet": {"name": "Hatchet", "cat": "weapon", "icon": "icon_hatchet.png", "stack": 1, "sell": 15, "use": "equip_axe", "tip": "Trail hatchet."},
	"double_bitted_stone_axe": {"name": "Double Axe", "cat": "weapon", "icon": "icon_double_bitted_stone_axe.png", "stack": 1, "sell": 32, "use": "equip_axe", "tip": "Two cutting faces."},
	"jade_celt_axe": {"name": "Jade Celt", "cat": "weapon", "icon": "icon_jade_celt_axe.png", "stack": 1, "sell": 34, "use": "equip_axe", "tip": "Polished jade axe."},
	"throwing_axe": {"name": "Throwing Axe", "cat": "ammo", "icon": "icon_throwing_axe.png", "stack": 99, "sell": 4, "use": "throw_axe", "tip": "Spinning thrown axe."},
	"flint_spear": {"name": "Flint Spear", "cat": "ammo", "icon": "icon_flint_spear.png", "stack": 99, "sell": 4, "use": "spear", "tip": "Flint-tipped spear."},
	"obsidian_spear": {"name": "Obsidian Spear", "cat": "ammo", "icon": "icon_obsidian_spear.png", "stack": 99, "sell": 6, "use": "spear", "tip": "Glass-edged spear."},
	"fire_hardened_spear": {"name": "Fire Spear", "cat": "ammo", "icon": "icon_fire_hardened_spear.png", "stack": 99, "sell": 5, "use": "spear", "tip": "Hardened in coals."},
	"spear_tip": {"name": "Spear Tip", "cat": "material", "icon": "icon_spear_tip.png", "stack": 99, "sell": 2, "use": "", "tip": "Haft with a shaft."},
	"obsidian_knife": {"name": "Obsidian Knife", "cat": "ammo", "icon": "icon_obsidian_knife.png", "stack": 99, "sell": 4, "use": "knife", "tip": "Thrown glass knife."},
	"volcanic_glass_dagger": {"name": "Glass Dagger", "cat": "weapon", "icon": "icon_volcanic_glass_dagger.png", "stack": 1, "sell": 18, "use": "equip_club", "tip": "Close glass blade."},
	"flint_throwing_knife": {"name": "Flint Knife", "cat": "ammo", "icon": "icon_flint_throwing_knife.png", "stack": 99, "sell": 3, "use": "knife", "tip": "Thrown flint knife."},
	"bone_throwing_knife": {"name": "Bone Knife", "cat": "ammo", "icon": "icon_bone_throwing_knife.png", "stack": 99, "sell": 3, "use": "knife", "tip": "Thrown bone knife."},
	"sling_stones": {"name": "Sling Stones", "cat": "ammo", "icon": "icon_sling_stones.png", "stack": 99, "sell": 1, "use": "sling", "tip": "River stones for the sling."},
	"quiver": {"name": "Quiver", "cat": "ammo", "icon": "icon_quiver.png", "stack": 1, "sell": 10, "use": "arrows", "tip": "Holds extra arrows."},
	"simple_torch": {"name": "Simple Torch", "cat": "material", "icon": "icon_simple_torch.png", "stack": 99, "sell": 3, "use": "torch", "tip": "Light and burn vines."},
	"ancient_fire_pitch": {"name": "Fire Pitch", "cat": "relic", "icon": "icon_ancient_fire_pitch.png", "stack": 99, "sell": 11, "use": "breath_fire", "tip": "Sticky fire resin."},
	"ancient_sanctum_sigil": {"name": "Sanctum Sigil", "cat": "relic", "icon": "icon_ancient_sanctum_sigil.png", "stack": 99, "sell": 18, "use": "shield", "tip": "Abyssal ward."},
	"fire_opal_pendant": {"name": "Fire Opal", "cat": "relic", "icon": "icon_fire_opal_pendant.png", "stack": 99, "sell": 16, "use": "breath_fire", "tip": "Warm opal charm."},
	"lava_carved_amulet": {"name": "Lava Amulet", "cat": "relic", "icon": "icon_lava_carved_amulet.png", "stack": 99, "sell": 15, "use": "shield", "tip": "Magma-cut charm."},
	"frozen_shaman_skull": {"name": "Shaman Skull", "cat": "relic", "icon": "icon_frozen_shaman_skull.png", "stack": 99, "sell": 17, "use": "breath_ice", "tip": "Cold shaman relic."},
	"frosted_bone_mask": {"name": "Bone Mask", "cat": "relic", "icon": "icon_frosted_bone_mask.png", "stack": 99, "sell": 14, "use": "breath_ice", "tip": "Frosted hunting mask."},
	"riverstone_amulet": {"name": "Riverstone", "cat": "relic", "icon": "icon_riverstone_amulet.png", "stack": 99, "sell": 13, "use": "breath_water", "tip": "Smooth river charm."},
	"river_spirit_talisman": {"name": "River Spirit", "cat": "relic", "icon": "icon_river_spirit_talisman.png", "stack": 99, "sell": 16, "use": "breath_water", "tip": "Water spirit token."},
	"serpentine_amulet": {"name": "Serpentine", "cat": "relic", "icon": "icon_serpentine_amulet.png", "stack": 99, "sell": 15, "use": "breath_poison", "tip": "Snake-carved charm."},
	"storm_carved_amulet": {"name": "Storm Amulet", "cat": "relic", "icon": "icon_storm_carved_amulet.png", "stack": 99, "sell": 16, "use": "feather", "tip": "Wind-cut charm."},
	"poisoned_dart_tip": {"name": "Dart Tip", "cat": "ammo", "icon": "icon_poisoned_dart_tip.png", "stack": 99, "sell": 3, "use": "knife", "tip": "Poisoned dart."},
	"berry_jam": {"name": "Berry Jam", "cat": "food", "icon": "icon_berry_jam.png", "stack": 99, "sell": 6, "use": "heal_one", "tip": "Sweet cave jam."},
	"purified_water": {"name": "Purified Water", "cat": "food", "icon": "icon_purified_water.png", "stack": 99, "sell": 5, "use": "heal_one", "tip": "Clean drinking water."},
	"water_gourd": {"name": "Water Gourd", "cat": "food", "icon": "icon_water_gourd.png", "stack": 99, "sell": 6, "use": "heal_two", "tip": "Gourd of clean water."},
	"cave_painting_shard": {"name": "Painting Shard", "cat": "treasure", "icon": "icon_cave_painting_shard.png", "stack": 99, "sell": 18, "use": "", "tip": "Broken cave painting."},
	"clay_pot_shard": {"name": "Pot Shard", "cat": "treasure", "icon": "icon_clay_pot_shard.png", "stack": 99, "sell": 8, "use": "", "tip": "Old clay fragment."},
	"obsidian_totem": {"name": "Obsidian Totem", "cat": "treasure", "icon": "icon_obsidian_totem.png", "stack": 99, "sell": 28, "use": "", "tip": "Dark carved totem."},
	"mammoth_ivory_talisman": {"name": "Ivory Talisman", "cat": "treasure", "icon": "icon_mammoth_ivory_talisman.png", "stack": 99, "sell": 26, "use": "", "tip": "Mammoth ivory charm."},
	"fossilized_spine_charm": {"name": "Spine Charm", "cat": "treasure", "icon": "icon_fossilized_spine_charm.png", "stack": 99, "sell": 19, "use": "", "tip": "Fossil spine bead."},
	"tribal_shrunken_head": {"name": "Tribal Head", "cat": "treasure", "icon": "icon_tribal_shrunken_head.png", "stack": 99, "sell": 24, "use": "", "tip": "Ceremonial trophy."},
	"prehistoric_bone_whistle": {"name": "Bone Whistle", "cat": "treasure", "icon": "icon_prehistoric_bone_whistle.png", "stack": 99, "sell": 14, "use": "feather", "tip": "Calls a burst of speed."},
	"mount_whistle_ptero": {"name": "Ptero Whistle", "cat": "relic", "icon": "res://assets/sprites/mounts/mount_whistle_icons_whistle_pterodactyl.png", "stack": 1, "sell": 24, "use": "mount_ptero", "tip": "Calls the pterodactyl air mount."},
	"mount_whistle_trike": {"name": "Trike Whistle", "cat": "relic", "icon": "res://assets/sprites/mounts/mount_whistle_icons_whistle_triceratops.png", "stack": 1, "sell": 26, "use": "mount_trike", "tip": "Calls the triceratops land mount."},
	"mount_whistle_ostrich": {"name": "Ostri Whistle", "cat": "relic", "icon": "res://assets/sprites/mounts/mount_whistle_icons_whistle_ostrich.png", "stack": 1, "sell": 22, "use": "mount_ostrich", "tip": "Calls the golden ostrich speed mount."},
	"elemental_amber_key": {"name": "Amber Key", "cat": "treasure", "icon": "icon_elemental_amber_key.png", "stack": 1, "sell": 20, "use": "reveal", "tip": "Opens hidden seams."},
	"ancestral_skull_relic": {"name": "Skull Relic", "cat": "treasure", "icon": "icon_ancestral_skull_relic.png", "stack": 99, "sell": 30, "use": "", "tip": "Ancestral skull."},
	"primitive_amber_bead": {"name": "Amber Bead", "cat": "treasure", "icon": "icon_primitive_amber_bead.png", "stack": 99, "sell": 9, "use": "", "tip": "Warm amber bead."},
	"stone_arrowheads": {"name": "Stone Heads", "cat": "ammo", "icon": "icon_stone_arrowheads.png", "stack": 99, "sell": 2, "use": "arrows", "tip": "Adds flint arrows."},
	"obsidian_arrowheads": {"name": "Obsidian Heads", "cat": "ammo", "icon": "icon_obsidian_arrowheads.png", "stack": 99, "sell": 3, "use": "arrows", "tip": "Sharp glass heads."},
	"flint_arrowhead_set": {"name": "Flint Set", "cat": "ammo", "icon": "icon_flint_arrowhead_set.png", "stack": 99, "sell": 4, "use": "arrows", "tip": "Bundle of flint heads."},
	"obsidian_arrowhead_set": {"name": "Obsidian Set", "cat": "ammo", "icon": "icon_obsidian_arrowhead_set.png", "stack": 99, "sell": 5, "use": "arrows", "tip": "Bundle of glass heads."},
	"bone_arrowhead": {"name": "Bone Head", "cat": "ammo", "icon": "icon_bone_arrowhead.png", "stack": 99, "sell": 2, "use": "arrows", "tip": "Carved bone point."},
	"flint_scraper": {"name": "Flint Scraper", "cat": "material", "icon": "icon_flint_scraper.png", "stack": 99, "sell": 3, "use": "", "tip": "Hide scraper."},
	"flint_scraper_blade": {"name": "Scraper Blade", "cat": "material", "icon": "icon_flint_scraper_blade.png", "stack": 99, "sell": 3, "use": "", "tip": "Spare scraper edge."},
	"feather_fletchings": {"name": "Fletchings", "cat": "material", "icon": "icon_feather_fletchings.png", "stack": 99, "sell": 2, "use": "", "tip": "Arrow feathers."},
	"bone_needle": {"name": "Bone Needle", "cat": "material", "icon": "icon_bone_needle.png", "stack": 99, "sell": 2, "use": "", "tip": "Sewing needle."},
	"hide_bundle": {"name": "Hide Bundle", "cat": "material", "icon": "icon_hide_bundle.png", "stack": 99, "sell": 4, "use": "", "tip": "Cured hides."},
	"leather_strips": {"name": "Leather Strips", "cat": "material", "icon": "icon_leather_strips.png", "stack": 99, "sell": 3, "use": "", "tip": "Binding strips."},
	"obsidian_shard": {"name": "Obsidian Shard", "cat": "material", "icon": "icon_obsidian_shard.png", "stack": 99, "sell": 4, "use": "", "tip": "Glass flake."},
	"resin": {"name": "Resin", "cat": "material", "icon": "icon_resin.png", "stack": 99, "sell": 3, "use": "", "tip": "Sticky pine resin."},
	"stone_age_clay_bead": {"name": "Clay Bead", "cat": "material", "icon": "icon_stone_age_clay_bead.png", "stack": 99, "sell": 2, "use": "", "tip": "Fired clay bead."},
	"small_chest": {"name": "Small Chest", "cat": "treasure", "icon": "icon_small_chest.png", "stack": 1, "sell": 12, "use": "", "tip": "Empty travel chest."},
	"medium_storage_chest": {"name": "Storage Chest", "cat": "treasure", "icon": "icon_medium_storage_chest.png", "stack": 1, "sell": 18, "use": "", "tip": "Sturdy storage chest."},
	"large_expedition_pack": {"name": "Expedition Pack", "cat": "treasure", "icon": "icon_large_expedition_pack.png", "stack": 1, "sell": 22, "use": "", "tip": "Trail pack."},
	"herb_pouch": {"name": "Herb Pouch", "cat": "food", "icon": "icon_herb_pouch.png", "stack": 99, "sell": 7, "use": "heal_one", "tip": "Dried herbs."},
	"golden_scarab": {"name": "Golden Scarab", "cat": "relic", "icon": "icon_golden_cave_idol.png", "stack": 1, "sell": 40, "use": "scarab", "tip": "Desert-sun aura. Doubles Fangs."},
	"ronin_scroll": {"name": "Ronin Scroll", "cat": "relic", "icon": "icon_ancient_sanctum_sigil.png", "stack": 1, "sell": 40, "use": "ronin", "tip": "Wide iaido slashes and crits."},
	"overclock_cell": {"name": "Overclock Cell", "cat": "relic", "icon": "icon_storm_carved_amulet.png", "stack": 1, "sell": 40, "use": "overclock", "tip": "Jump, sprint, and breath surge."},
	"humming_silicon": {"name": "Humming Silicon", "cat": "relic", "icon": "icon_gemstone.png", "stack": 1, "sell": 40, "use": "silicon", "tip": "Reveals secrets. Deflects shots."},
	"save_disk_1999": {"name": "1999 Save Disk", "cat": "relic", "icon": "icon_small_chest.png", "stack": 1, "sell": 40, "use": "floppy", "tip": "Full heal and richer score."},
	"arrow_cache": {"name": "Arrow Cache", "cat": "ammo", "icon": "icon_quiver.png", "stack": 99, "sell": 4, "use": "arrows", "tip": "Crate of arrowheads."},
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
	{"id": "wild_berries", "cost": 6, "tab": "restock"},
	{"id": "cooked_haunch", "cost": 12, "tab": "restock"},
	{"id": "healing_salve", "cost": 14, "tab": "restock"},
	{"id": "bone_tipped_spear", "cost": 5, "count": 3, "tab": "restock"},
	{"id": "flint_arrowhead_set", "cost": 8, "tab": "restock"},
	{"id": "primitive_axe", "cost": 18, "tab": "gear"},
	{"id": "stone_battle_axe", "cost": 28, "tab": "gear"},
	{"id": "spiked_bone_club", "cost": 32, "tab": "gear"},
	{"id": "lava_shrunken_head", "cost": 12, "tab": "gear"},
	{"id": "ice_shrunken_head", "cost": 12, "tab": "gear"},
	{"id": "poison_shrunken_head", "cost": 12, "tab": "gear"},
	{"id": "water_shrunken_head", "cost": 12, "tab": "gear"},
	{"id": "volcanic_amber_shard", "cost": 16, "tab": "charms"},
	{"id": "shamans_feather_charm", "cost": 16, "tab": "charms"},
	{"id": "extra_heart", "cost": 28, "tab": "charms", "upgrade": "heart"},
	{"id": "fang_magnet", "cost": 18, "tab": "charms", "upgrade": "magnet"},
	{"id": "second_wind", "cost": 36, "tab": "charms", "upgrade": "wind"},
	{"id": "psychic_push", "cost": 22, "tab": "charms", "upgrade": "psychic_push"},
	{"id": "psychic_glide", "cost": 24, "tab": "charms", "upgrade": "psychic_glide"},
	{"id": "psychic_pull", "cost": 24, "tab": "charms", "upgrade": "psychic_pull"},
	{"id": "mount_whistle_ptero", "cost": 26, "tab": "mounts"},
	{"id": "mount_whistle_trike", "cost": 28, "tab": "mounts"},
	{"id": "mount_whistle_ostrich", "cost": 22, "tab": "mounts"},
]
const SHOP_TABS := ["restock", "gear", "charms", "mounts"]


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
	RunState.bonus_hearts = 0
	RunState.fang_magnet = false
	RunState.second_wind = false
	changed.emit()


func info(item_id: String) -> Dictionary:
	if CATALOG.has(item_id):
		return CATALOG[item_id]
	return {"name": item_id, "cat": "material", "icon": "icon_small_chest.png", "stack": 99, "sell": 1, "use": "", "tip": ""}


func icon_path(item_id: String) -> String:
	var icon := str(info(item_id).get("icon", "icon_small_chest.png"))
	if icon.begins_with("res://"):
		return icon
	return ICON + icon


func add_fangs(amount: int) -> void:
	if amount == 0:
		return
	if amount > 0:
		amount = int(round(float(amount) * RunState.fang_mult))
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
				_auto_equip(item_id)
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
				_auto_equip(item_id)
				changed.emit()
				return true
	_auto_equip(item_id)
	changed.emit()
	return left < amount


func _auto_equip(item_id: String) -> void:
	var use := str(info(item_id).get("use", ""))
	var rank := {"club": 1, "axe": 2, "obsidian": 3}
	var have := int(rank.get(RunState.weapon, 1))
	if use == "equip_obsidian" and have < 3:
		_apply_use(use)
	elif use == "equip_axe" and have < 2:
		_apply_use(use)
	elif use == "equip_club" and RunState.weapon == "":
		_apply_use(use)
	elif str(info(item_id).get("cat", "")) == "relic" and use in ["shield", "feather", "scarab", "ronin", "overclock", "silicon", "reveal"]:
		_apply_use(use)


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
		AudioHub.play_equip()
	if int(info(item_id).get("stack", 1)) > 1 or use.begins_with("heal") or use.begins_with("breath") or use in ["shield", "feather", "spear", "arrows", "knife", "sling", "throw_axe", "torch"]:
		_consume(index, 1)
	toast.emit("USE  " + str(info(item_id).get("name", item_id)))
	changed.emit()


func sell_slot(index: int, shop_open: bool = false) -> void:
	if not (near_campfire or shop_open) or index < 0 or index >= SLOTS or slots[index].id == "":
		return
	var item_id: String = slots[index].id
	var value := int(info(item_id).get("sell", 1))
	add_fangs(value)
	_consume(index, 1)
	toast.emit("SOLD  +%d" % value)


func shop_offers(tab: String) -> Array:
	var rows: Array = []
	for offer in SHOP:
		if str(offer.get("tab", "restock")) == tab:
			rows.append(offer)
	return rows


func offer_cost(offer: Dictionary) -> int:
	if str(offer.get("upgrade", "")) == "heart" and RunState.bonus_hearts >= 1:
		return 56
	return int(offer.get("cost", 0))


func offer_name(offer: Dictionary) -> String:
	match str(offer.get("upgrade", "")):
		"heart":
			return "Extra Heart"
		"magnet":
			return "Fang Magnet"
		"wind":
			return "Second Wind Totem"
		"psychic_push":
			return "Psychic Push"
		"psychic_glide":
			return "Psychic Glide"
		"psychic_pull":
			return "Psychic Pull"
		_:
			return str(info(str(offer.id)).get("name", offer.id))


func offer_icon(offer: Dictionary) -> String:
	match str(offer.get("upgrade", "")):
		"heart":
			return "res://assets/sprites/fx/hud_heart_full.png"
		"magnet":
			return icon_path("bone_charm")
		"wind":
			return icon_path("obsidian_totem")
		"psychic_push":
			return "res://assets/sprites/mounts/psychic_icons_psychic_push.png"
		"psychic_glide":
			return "res://assets/sprites/mounts/psychic_icons_psychic_glide.png"
		"psychic_pull":
			return "res://assets/sprites/mounts/psychic_icons_psychic_pull.png"
		_:
			return icon_path(str(offer.id))


func offer_block(offer: Dictionary) -> String:
	var upgrade := str(offer.get("upgrade", ""))
	if upgrade == "heart" and RunState.bonus_hearts >= 2:
		return "OWNED"
	if upgrade == "magnet" and RunState.fang_magnet:
		return "OWNED"
	if upgrade == "wind" and RunState.second_wind:
		return "OWNED"
	if upgrade == "psychic_push" and Mode316.psychic_push:
		return "OWNED"
	if upgrade == "psychic_glide" and Mode316.psychic_glide:
		return "OWNED"
	if upgrade == "psychic_pull" and Mode316.psychic_pull:
		return "OWNED"
	if fangs < offer_cost(offer):
		return "NEED FANGS"
	if upgrade == "":
		var count := int(offer.get("count", 1))
		if not can_take(str(offer.id), count):
			return "PACK FULL"
	return ""


func buy_offer(offer: Dictionary) -> bool:
	var block := offer_block(offer)
	if block != "":
		toast.emit(block)
		return false
	var cost := offer_cost(offer)
	var upgrade := str(offer.get("upgrade", ""))
	if upgrade != "":
		add_fangs(-cost)
		_grant_upgrade(upgrade)
		toast.emit("BOUGHT  " + offer_name(offer))
		return true
	var item_id := str(offer.id)
	var count := int(offer.get("count", 1))
	if not can_take(item_id, count) or not add_item(item_id, count):
		toast.emit("PACK FULL")
		return false
	add_fangs(-cost)
	_apply_pickup(str(_world_of(item_id)), count)
	if item_id == "flint_arrowhead_set":
		RunState.arrows += 4
	toast.emit("BOUGHT  " + offer_name(offer))
	return true


func buy(item_id: String, cost: int, count: int = 1) -> bool:
	return buy_offer({"id": item_id, "cost": cost, "count": count, "tab": "restock"})


func can_take(item_id: String, amount: int) -> bool:
	if item_id == "" or amount <= 0:
		return false
	var cap := int(info(item_id).get("stack", 1))
	var left := amount
	var empty := 0
	for slot in slots:
		if slot.id == item_id:
			left -= mini(cap - int(slot.count), left)
		elif slot.id == "":
			empty += 1
	left -= empty * cap
	return left <= 0


func apply_bonus_hearts(fill_new: bool = true) -> void:
	var player := get_tree().get_first_node_in_group("player") as Pauj
	if player == null or player.health == null:
		return
	var max_hp := 5 + RunState.bonus_hearts
	var previous := player.health.maximum
	player.health.maximum = max_hp
	player.max_health = max_hp
	if fill_new and max_hp > previous:
		player.health.heal(max_hp - previous)
	else:
		player.health.current = mini(player.health.current, max_hp)
		player.health.changed.emit(player.health.current, player.health.maximum)


func heal_count() -> int:
	var total := 0
	for slot in slots:
		if str(info(str(slot.id)).get("use", "")).begins_with("heal"):
			total += int(slot.count)
	return total


func quick_heal() -> bool:
	var player := get_tree().get_first_node_in_group("player") as Pauj
	if player == null or player.health == null:
		return false
	if player.health.current >= player.health.maximum:
		toast.emit("FULL HEALTH")
		return false
	var best := -1
	var best_rank := -1
	for i in SLOTS:
		var use := str(info(str(slots[i].id)).get("use", ""))
		var rank := 0
		if use == "heal_full":
			rank = 3
		elif use == "heal_two":
			rank = 2
		elif use == "heal_one":
			rank = 1
		if rank > best_rank:
			best_rank = rank
			best = i
	if best < 0:
		toast.emit("NO FOOD")
		return false
	use_slot(best)
	return true


func fang_pull_radius() -> float:
	return 128.0 if RunState.fang_magnet else 78.0


func _grant_upgrade(upgrade: String) -> void:
	match upgrade:
		"heart":
			RunState.bonus_hearts = mini(RunState.bonus_hearts + 1, 2)
			apply_bonus_hearts(true)
		"magnet":
			RunState.fang_magnet = true
		"wind":
			RunState.second_wind = true
		"psychic_push":
			Mode316.psychic_push = true
			Gauntlet.save()
		"psychic_glide":
			Mode316.psychic_glide = true
			Gauntlet.save()
		"psychic_pull":
			Mode316.psychic_pull = true
			Gauntlet.save()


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
		"arrows":
			RunState.arrows += 4
		"knife":
			if player:
				player.throw_special("knife")
			else:
				RunState.arrows += 2
		"sling":
			if player:
				player.throw_special("sling")
			else:
				RunState.arrows += 2
		"throw_axe":
			if player:
				player.throw_special("axe")
			else:
				RunState.arrows += 2
		"torch":
			RunState.breath = "fire"
			RunState.breath_charge = maxf(RunState.breath_charge, 3.0)
		"reveal":
			RunState.reveal_secrets = true
		"scarab":
			RunState.shield = 12.0
			RunState.fang_mult = 2.0
		"ronin":
			RunState.ronin = 18.0
		"overclock":
			RunState.overclock = 16.0
			RunState.feather = maxf(RunState.feather, 16.0)
		"silicon":
			RunState.silicon = 3
			RunState.reveal_secrets = true
		"floppy":
			RunState.score_mult = 1.25
			if player:
				player.health.heal(player.health.maximum)
		"mount_ptero":
			load("res://scripts/cave_master/mount.gd").call_kind(player, "pterodactyl")
		"mount_trike":
			load("res://scripts/cave_master/mount.gd").call_kind(player, "triceratops")
		"mount_ostrich":
			load("res://scripts/cave_master/mount.gd").call_kind(player, "ostrich")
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
