class_name GameConfig
extends RefCounted

## Centralized gameplay, survival, crafting, and building constants (explicit units).

const BUILD_GRID_SIZE_METERS := 2.4
const FOUNDATION_DECK_Y_OFFSET_METERS := 0.72
const WALL_HEIGHT_METERS := 2.20
const MAX_BAG_WEIGHT_KG_BASE := 20.0
const MAX_BAG_WEIGHT_KG_UPGRADED := 32.0
const CHEST_SLOT_COUNT := 18
const LARGE_CHEST_SLOT_COUNT := 36
const RAFT_SLOT_COUNT := 8
const WORLD_EDGE := 525.0
const NORTHEAST_ISLAND := Vector2(357.0, -285.0)
const SOUTH_ISLAND := Vector2(-80.0, 444.0)
const NORTHERN_SKERRY := Vector2(112.0, -63.0)
const SOUTHERN_SKERRY := Vector2(21.0, 145.0)
const WESTERN_FOREST := Vector2(-58.0, 6.0)
const OUTER_REEF := Vector2(95.0, 26.0)
const OFFSHORE_WRECK := Vector3(131.0, -33.0, 23.0)
const DEEP_CAVE := Vector3(169.0, -48.0, 45.0)
const DAY_SECONDS := 960.0
const CRAFT_REACH := 4.8
const TOOL_SLOTS := {6: "stone_axe", 7: "stone_pick", 8: "fish_spear", 9: "dive_knife"}
const GEAR_NAMES := {
	"stone_axe": "Rìu đá", "iron_axe": "Rìu sắt", "stone_pick": "Cuốc đá",
	"alloy_pick": "Cuốc hợp kim", "fish_spear": "Lao cá", "reef_spear": "Lao săn gia cố", "dive_knife": "Dao lặn"
}
const BAG_SLOT_COUNT := 14

# Survival & Pacing (targeted for 2-3 hour exploration + shelter within 15-25 min)
const MAX_HEALTH := 100.0
const MAX_STAMINA := 100.0
const SPRINT_STAMINA_PER_SEC := 18.0
const STAMINA_REGEN_PER_SEC := 26.0
const SPRINT_RECOVERY_THRESHOLD := 25.0
const FAST_SWIM_AIR_MULTIPLIER := 1.3
const WELL_FED_THRESHOLD := 70.0
const WELL_FED_STAMINA_MULTIPLIER := 1.15
const WELL_FED_SWIM_MULTIPLIER := 1.06
const WELL_FED_HP_PER_SEC := 1.5
const SMOKED_FISH_BUFF_SECONDS := 180.0
const SMOKED_FISH_STAMINA_MULTIPLIER := 0.85
const HOME_WATERS_RADIUS := 65.0
const MAX_HUNGER := 100.0
const MAX_THIRST := 100.0
const HUNGER_DRAIN_PER_SEC := 0.032
const THIRST_DRAIN_PER_SEC := 0.048
const STARVATION_HP_LOSS_PER_SEC := 1.4
const DEHYDRATION_HP_LOSS_PER_SEC := 1.8
const BREATH_HOLD_MAX_SECONDS := 28.0    # Surface lungs reserve (distinct from Air Tank!)
const TANK_AIR_BASE_SECONDS := 120.0
const TANK_AIR_MK2_SECONDS := 220.0
const BREATH_REFILL_RATE_MPS := 18.0
const COLLECTOR_BOTTLE_INTERVAL_SECONDS := 55.0
const COLLECTOR_MAX_BOTTLES := 3
const AUTOSAVE_INTERVAL_SECONDS := 90.0
const DEPTH_WARN_METERS := 36.0  # warn before the pressure gate
const DEPTH_GATE_METERS := 42.0  # hard gate without deep_suit (Dot 7)
const HOME_VENT_POS := Vector2(36.2, -1.4)  # bubble column near hero wreck

const WATER_SURFACE_Y := 0.0
const FRESHWATER_SPRING_POS := Vector3(-20.5, 1.3, -9.5)
const SIGNAL_TOWER_POS := Vector3(-23.5, 2.3, 1.5)
const RESCUE_BOAT_POS := Vector3(23.5, -4.4, -4.5)
const HERO_WRECK_POS := Vector3(46.8, -7.4, 2.0)

const ITEMS := {
	"raw_boar": {"name": "Thịt lợn rừng sống", "weight_kg": 1.05, "max_stack": 8, "kind": "raw", "icon": "icon_raw_boar"},
	"roasted_boar": {"name": "Thịt lợn rừng nướng", "weight_kg": 0.84, "max_stack": 8, "kind": "food", "hunger": 46.0, "icon": "icon_roasted_boar"},
	"raw_venison": {"name": "Thịt hươu sống", "weight_kg": 0.92, "max_stack": 8, "kind": "raw", "icon": "icon_raw_venison"},
	"roasted_venison": {"name": "Thịt hươu nướng", "weight_kg": 0.74, "max_stack": 8, "kind": "food", "hunger": 52.0, "icon": "icon_roasted_venison"},
	"raw_squid": {"name": "Mực tươi", "weight_kg": 0.52, "max_stack": 8, "kind": "raw", "icon": "icon_raw_squid"},
	"roasted_squid": {"name": "Mực ống nướng", "weight_kg": 0.42, "max_stack": 8, "kind": "food", "hunger": 30.0, "icon": "icon_roasted_squid"},
	"raw_octopus": {"name": "Bạch tuộc tươi", "weight_kg": 0.65, "max_stack": 8, "kind": "raw", "icon": "icon_raw_octopus"},
	"roasted_octopus": {"name": "Bạch tuộc nướng", "weight_kg": 0.52, "max_stack": 8, "kind": "food", "hunger": 38.0, "icon": "icon_roasted_octopus"},
	"raw_shark": {"name": "Thịt cá mập sống", "weight_kg": 1.15, "max_stack": 8, "kind": "raw", "icon": "icon_raw_shark"},
	"roasted_shark": {"name": "Cá mập nướng", "weight_kg": 0.92, "max_stack": 8, "kind": "food", "hunger": 57.0, "icon": "icon_roasted_shark"},
	"coral_salve": {"name": "Gel sơ cứu san hô", "weight_kg": 0.35, "max_stack": 6, "kind": "medicine", "health": 45.0, "icon": "icon_coral"},
	"smoked_fish": {"name": "Cá hun khói đi biển", "weight_kg": 0.60, "max_stack": 6, "kind": "food", "hunger": 55.0, "stamina_buff": SMOKED_FISH_BUFF_SECONDS, "icon": "icon_cooked_fish"},
	"hardwood": {"name": "Gỗ cứng", "weight_kg": 0.7, "max_stack": 12, "kind": "resource", "icon": "icon_wood"},
	"resin": {"name": "Nhựa cây", "weight_kg": 0.3, "max_stack": 10, "kind": "resource", "icon": "icon_coral"},
	"flint": {"name": "Đá lửa", "weight_kg": 0.4, "max_stack": 10, "kind": "resource", "icon": "icon_stone"},
	"iron_scrap": {"name": "Sắt tái chế", "weight_kg": 0.9, "max_stack": 10, "kind": "resource", "icon": "icon_copper"},
	"titanium": {"name": "Quặng Titan", "weight_kg": 1.2, "max_stack": 8, "kind": "resource", "icon": "icon_quartz"},
	"deep_crystal": {"name": "Tinh thể sâu", "weight_kg": 0.8, "max_stack": 8, "kind": "resource", "icon": "icon_quartz"},
	"battery": {"name": "Pin kín nước", "weight_kg": 0.6, "max_stack": 8, "kind": "resource", "icon": "icon_module"},
	"components": {"name": "Linh kiện tàu", "weight_kg": 0.8, "max_stack": 8, "kind": "resource", "icon": "icon_module"},
	"nav_buoy": {"name": "Phao dẫn đường", "weight_kg": 0.5, "max_stack": 8, "kind": "resource", "icon": "icon_rubber"},
	"roast_coconut": {"name": "Dừa nướng", "weight_kg": 0.7, "max_stack": 6, "kind": "food", "hunger": 24.0, "icon": "icon_coconut"},
	"driftwood": {"name": "Gỗ trôi", "weight_kg": 0.8, "max_stack": 12, "kind": "resource", "icon": "icon_wood"},
	"stone": {"name": "Đá cuội", "weight_kg": 1.2, "max_stack": 10, "kind": "resource", "icon": "icon_stone"},
	"plant_fiber": {"name": "Sợi dừa", "weight_kg": 0.25, "max_stack": 20, "kind": "resource", "icon": "icon_fiber"},
	"coconut": {"name": "Dừa tươi", "weight_kg": 0.9, "max_stack": 6, "kind": "drink", "thirst": 24.0, "hunger": 14.0, "icon": "icon_coconut"},
	"raw_fish": {"name": "Cá tươi", "weight_kg": 0.6, "max_stack": 8, "kind": "raw", "icon": "icon_raw_fish"},
	"cooked_fish": {"name": "Cá nướng", "weight_kg": 0.5, "max_stack": 8, "kind": "food", "hunger": 38.0, "icon": "icon_cooked_fish"},
	"clean_water": {"name": "Nước sạch", "weight_kg": 0.5, "max_stack": 8, "kind": "drink", "thirst": 42.0, "icon": "icon_water"},
	"copper_scrap": {"name": "Mảnh đồng", "weight_kg": 1.0, "max_stack": 10, "kind": "resource", "icon": "icon_copper"},
	"rubber": {"name": "Cao su", "weight_kg": 0.6, "max_stack": 10, "kind": "resource", "icon": "icon_rubber"},
	"quartz_crystal": {"name": "Thạch anh", "weight_kg": 0.8, "max_stack": 10, "kind": "resource", "icon": "icon_quartz"},
	"coral_sample": {"name": "San hô đỏ", "weight_kg": 0.7, "max_stack": 8, "kind": "resource", "icon": "icon_coral"},
	"cutter_module": {"name": "Mô-đun cắt", "weight_kg": 1.4, "max_stack": 1, "kind": "key", "quest_protected": true, "icon": "icon_module"},
	"signal_core": {"name": "Lõi tín hiệu", "weight_kg": 2.0, "max_stack": 1, "kind": "key", "quest_protected": true, "icon": "icon_core"},
}

const BUILD_ORDER := [
	"foundation", "floor", "wall", "doorway", "roof", "stairs",
	"chest", "campfire", "workbench", "water_collector", "air_pump", "research", "fish_trap", "large_chest", "beacon_lantern", "hammock"
]

const BUILD_PIECES := {
	"beacon_lantern": {"name": "Đèn lồng hải đăng", "category": "station", "cost": {"driftwood": 2, "flint": 2, "resin": 1, "quartz_crystal": 1}},
	"hammock": {"name": "Võng nghỉ", "category": "station", "cost": {"driftwood": 3, "plant_fiber": 4}},
	"research": {"name": "Bàn nghiên cứu", "category": "station", "cost": {"driftwood": 4, "copper_scrap": 1, "quartz_crystal": 1}},
	"fish_trap": {"name": "Bẫy cá", "category": "station", "cost": {"driftwood": 2, "plant_fiber": 3}},
	"large_chest": {"name": "Kho đồ lớn", "category": "station", "cost": {"hardwood": 3, "iron_scrap": 2}},
	"foundation": {"name": "Nền gỗ", "category": "structure", "cost": {"driftwood": 3, "stone": 1}},
	"floor": {"name": "Sàn gỗ", "category": "structure", "cost": {"driftwood": 2}},
	"wall": {"name": "Tường gỗ", "category": "structure", "cost": {"driftwood": 2, "plant_fiber": 1}},
	"doorway": {"name": "Khung cửa", "category": "structure", "cost": {"driftwood": 2, "plant_fiber": 1}},
	"roof": {"name": "Mái bạt", "category": "structure", "cost": {"driftwood": 2, "plant_fiber": 2}},
	"stairs": {"name": "Cầu thang", "category": "structure", "cost": {"driftwood": 3}},
	"chest": {"name": "Rương đồ", "category": "station", "cost": {"driftwood": 4, "plant_fiber": 2}},
	"campfire": {"name": "Bếp lửa", "category": "station", "cost": {"driftwood": 3, "stone": 3}},
	"workbench": {"name": "Bàn chế tạo", "category": "station", "cost": {"driftwood": 4, "stone": 2, "copper_scrap": 2}},
	"water_collector": {"name": "Bồn hứng nước", "category": "station", "cost": {"driftwood": 3, "plant_fiber": 2, "rubber": 1}},
	"air_pump": {"name": "Trạm bơm khí tay", "category": "station", "cost": {"driftwood": 3, "stone": 2, "rubber": 1}},
}

const RECIPES := {
	"roast_boar": {"name": "Thịt lợn rừng nướng", "station": "campfire", "kind": "item", "out_id": "roasted_boar", "out_qty": 1, "ingredients": {"raw_boar": 1, "driftwood": 1}, "icon": "icon_roasted_boar", "tier": 1, "benefit": "Nướng chín tại bếp. Hồi 46 điểm đói."},
	"roast_venison": {"name": "Thịt hươu nướng", "station": "campfire", "kind": "item", "out_id": "roasted_venison", "out_qty": 1, "ingredients": {"raw_venison": 1, "driftwood": 1}, "icon": "icon_roasted_venison", "tier": 2, "benefit": "Nướng chín tại bếp. Hồi 52 điểm đói."},
	"roast_squid": {"name": "Mực ống nướng", "station": "campfire", "kind": "item", "out_id": "roasted_squid", "out_qty": 1, "ingredients": {"raw_squid": 1, "driftwood": 1}, "icon": "icon_roasted_squid", "tier": 1, "benefit": "Nướng chín tại bếp. Hồi 30 điểm đói."},
	"roast_octopus": {"name": "Bạch tuộc nướng", "station": "campfire", "kind": "item", "out_id": "roasted_octopus", "out_qty": 1, "ingredients": {"raw_octopus": 1, "driftwood": 1}, "icon": "icon_roasted_octopus", "tier": 2, "benefit": "Nướng chín tại bếp. Hồi 38 điểm đói."},
	"roast_shark": {"name": "Cá mập nướng", "station": "campfire", "kind": "item", "out_id": "roasted_shark", "out_qty": 1, "ingredients": {"raw_shark": 1, "driftwood": 1}, "icon": "icon_roasted_shark", "tier": 3, "benefit": "Nướng chín tại bếp. Hồi 57 điểm đói."},
	"craft_reef_spear": {"name": "Lao săn gia cố", "station": "workbench", "kind": "gear", "gear_id": "reef_spear", "ingredients": {"hardwood": 1, "iron_scrap": 2, "plant_fiber": 1}, "requires_gear": "fish_spear", "icon": "icon_spear", "tier": 3, "benefit": "Tự thay lao cũ ở ô [9]. Dùng để săn cá mập rạn."},
	"coral_salve": {"name": "Gel sơ cứu san hô", "station": "campfire", "alternate_station": "research", "kind": "item", "out_id": "coral_salve", "out_qty": 1, "ingredients": {"coral_sample": 2, "resin": 1}, "icon": "icon_coral", "tier": 2, "benefit": "Hồi 45 máu trên cạn hoặc dưới nước. Dùng nhanh bằng [H]."},
	"smoked_fish": {"name": "Cá hun khói đi biển", "station": "campfire", "kind": "item", "out_id": "smoked_fish", "out_qty": 1, "ingredients": {"raw_fish": 2, "hardwood": 1, "resin": 1}, "icon": "icon_cooked_fish", "tier": 3, "benefit": "Hồi 55 đói và giảm 15% tiêu hao thể lực trong 3 phút."},
	"craft_stone_axe": {"name": "Rìu đá", "station": "bag", "kind": "gear", "gear_id": "stone_axe", "ingredients": {"driftwood": 1, "stone": 1}, "icon": "icon_axe", "tier": 1, "benefit": "Trang bị [7]. Chặt gỗ và bụi cọ, lấy sợi dừa."},
	"craft_stone_pick": {"name": "Cuốc đá", "station": "bag", "kind": "gear", "gear_id": "stone_pick", "ingredients": {"driftwood": 1, "stone": 1}, "icon": "icon_pick", "tier": 1, "benefit": "Trang bị [8]. Khai thác đá, đồng và thạch anh."},
	"craft_fish_spear": {"name": "Lao bắt cá", "station": "workbench", "kind": "gear", "gear_id": "fish_spear", "ingredients": {"driftwood": 2, "flint": 1, "plant_fiber": 1}, "icon": "icon_spear", "tier": 2, "benefit": "Trang bị [9]. Săn thú rừng, mực và cá trong tầm 3,7 m."},
	"craft_dive_knife": {"name": "Dao lặn", "station": "workbench", "kind": "gear", "gear_id": "dive_knife", "ingredients": {"flint": 1, "copper_scrap": 1, "plant_fiber": 1}, "icon": "icon_knife", "tier": 2, "benefit": "Trang bị [0]. Cắt rong, san hô và xua cá săn mồi."},
	"craft_raft": {"name": "Bè buồm", "station": "workbench", "kind": "gear", "gear_id": "sail_raft", "ingredients": {"driftwood": 5, "plant_fiber": 3, "rubber": 1}, "icon": "icon_wood", "tier": 2, "benefit": "Hạ bè ở cầu tàu. Gỗ trôi: chặt Thân gỗ dạt ở rừng phía Tây bằng Rìu [7]. [E] lên/lái hoặc xuống bè, [K] mở khoang đồ khi lái."},
	"craft_iron_axe": {"name": "Rìu sắt", "station": "workbench", "kind": "gear", "gear_id": "iron_axe", "ingredients": {"hardwood": 2, "iron_scrap": 2, "resin": 1}, "icon": "icon_axe", "tier": 3, "requires_gear": "stone_axe", "benefit": "Tự thay rìu đá ở ô [7]. Gõ mạnh hơn và khai thác gỗ già."},
	"craft_alloy_pick": {"name": "Cuốc hợp kim", "station": "workbench", "kind": "gear", "gear_id": "alloy_pick", "ingredients": {"hardwood": 2, "iron_scrap": 2, "quartz_crystal": 1}, "icon": "icon_pick", "tier": 3, "requires_gear": "stone_pick", "benefit": "Tự thay cuốc đá ở ô [8]. Khai thác quặng Titan."},
	"craft_thermal_cutter": {"name": "Máy cắt nhiệt", "station": "workbench", "kind": "gear", "gear_id": "thermal_cutter", "ingredients": {"iron_scrap": 2, "copper_scrap": 2, "quartz_crystal": 1}, "icon": "icon_cutter", "tier": 3, "requires_gear": "dive_cutter", "benefit": "Nâng máy cắt [5] để mở được khoang tàu hàng ngoài rạn."},
	"craft_deep_suit": {"name": "Đồ chịu áp suất sâu", "station": "research", "kind": "gear", "gear_id": "deep_suit", "ingredients": {"components": 2, "battery": 1, "rubber": 2}, "icon": "icon_o2", "tier": 4, "blueprint": "pressure_blueprint", "benefit": "Mở vùng sâu quá 42 m (Hang Ngầm ~55 m). Chưa có đồ này, áp suất sẽ chặn và đẩy bạn trồi lên ở 42 m."},
	"craft_buoy": {"name": "Phao dẫn đường ×2", "station": "bag", "kind": "item", "out_id": "nav_buoy", "out_qty": 2, "ingredients": {"rubber": 1, "plant_fiber": 1}, "icon": "icon_rubber", "tier": 4, "benefit": "[G] đặt phao tại chỗ. Xem phao trên bản đồ [M]."},
	"roast_coconut": {"name": "Dừa nướng", "station": "campfire", "kind": "item", "out_id": "roast_coconut", "out_qty": 1, "ingredients": {"coconut": 1, "driftwood": 1}, "icon": "icon_coconut", "tier": 1, "benefit": "Một phần thức ăn dùng nút [3]."},
	"craft_trim_ballast": {"name": "Đai lặn ổn định", "station": "research", "kind": "gear", "gear_id": "trim_ballast", "ingredients": {"titanium": 2, "resin": 1, "deep_crystal": 1}, "icon": "icon_fins", "tier": 4, "benefit": "Giảm 15% mức tiêu thụ khí khi lặn."},
	"cook_fish": {
		"name": "Cá nướng", "station": "campfire", "kind": "item", "out_id": "cooked_fish", "out_qty": 1,
		"ingredients": {"raw_fish": 1, "driftwood": 1}, "icon": "icon_cooked_fish",
	},
	"boil_coconut": {
		"name": "Lọc nước dừa", "station": "campfire", "kind": "item", "out_id": "clean_water", "out_qty": 1,
		"ingredients": {"coconut": 1}, "icon": "icon_water",
	},
	"craft_dive_cutter": {
		"name": "Máy cắt cầm tay", "station": "workbench", "kind": "gear", "gear_id": "dive_cutter",
		"ingredients": {"cutter_module": 1, "copper_scrap": 2, "quartz_crystal": 1}, "icon": "icon_cutter",
	},
	"craft_tank_mk2": {
		"name": "Bình khí lớn (+O2)", "station": "workbench", "kind": "gear", "gear_id": "tank_o2_mk2", "tier": 3, "blueprint": "observatory_blueprint",
		"ingredients": {"copper_scrap": 3, "rubber": 2}, "icon": "icon_o2",
	},
	"craft_dive_fins": {
		"name": "Chân vịt lặn nhanh", "station": "workbench", "kind": "gear", "gear_id": "dive_fins", "tier": 2, "blueprint": "observatory_blueprint",
		"ingredients": {"rubber": 2, "plant_fiber": 3}, "icon": "icon_fins",
	},
	"craft_cargo_pack": {
		"name": "Balo mở rộng hiếm (+12 kg)", "station": "workbench", "kind": "gear", "gear_id": "cargo_pack", "tier": 3, "blueprint": "observatory_blueprint",
		"ingredients": {"plant_fiber": 6, "rubber": 2, "hardwood": 2}, "icon": "icon_bag",
		"benefit": "Vật phẩm hiếm: chỉ chế được sau khi đọc bản vẽ trên Đảo Đá Nam, cần gỗ già từ Đảo Đông Bắc. Túi 20 kg -> 32 kg. Túi đầy tạm thời thì cất vào Rương đồ ở chòi [E] hoặc khoang bè [K].",
	},
	"craft_torch_mk2": {
		"name": "Đèn lặn sáng mạnh", "station": "workbench", "kind": "gear", "gear_id": "dive_torch_mk2",
		"ingredients": {"copper_scrap": 2, "quartz_crystal": 2}, "icon": "icon_torch",
	},
}
