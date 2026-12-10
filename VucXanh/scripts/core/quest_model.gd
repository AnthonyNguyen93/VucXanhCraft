class_name QuestModel
extends RefCounted

## Progression tracker guiding:
## 1. Starter Camp (Shelter structure + Chest + Campfire)
## 2. First Salvage Dive (Shallow Rescue Boat -> Cutter Module + salvage)
## 3. Home Workshop & Air Pump (Workbench + Manual Air Pump + Craft Dive Cutter)
## 4. Deep Wreck Salvage (Cut locked hatch on Hero Shipwreck -> Signal Core)
## 5. Restore Island Signal Tower -> Freeplay!

var stage_id: String = "build_camp"
var signal_repaired: bool = false
var wreck_hatch_cut: bool = false


func compute_objective(
	placed_pieces: Array,
	bag: InventoryContainer,
	chest: InventoryContainer,
	unlocked_gear: Dictionary
) -> Dictionary:
	var has_shelter_part := false
	var has_chest := false
	var has_campfire := false
	var has_workbench := false
	var has_air_pump := false

	for p in placed_pieces:
		var pid := ""
		if p is Dictionary:
			pid = String(p.get("piece_id", ""))
		elif p != null and p.has_method("get_piece_id"):
			pid = p.get_piece_id()
		if pid in ["foundation", "floor", "wall", "doorway", "roof"]:
			has_shelter_part = true
		elif pid in ["chest", "large_chest"]:
			has_chest = true
		elif pid == "campfire":
			has_campfire = true
		elif pid == "workbench":
			has_workbench = true
		elif pid == "air_pump":
			has_air_pump = true

	var has_module := InventoryContainer.count_combined("cutter_module", bag, chest) > 0
	var has_cutter := unlocked_gear.has("dive_cutter")
	var has_core := InventoryContainer.count_combined("signal_core", bag, chest) > 0

	if signal_repaired:
		stage_id = "freeplay"
		return {"id": "freeplay", "text": "Trạm tín hiệu đã hoạt động. Chơi tự do: săn cá mập, khai thác Titan, mở rộng căn cứ và khám phá 2 đảo nhỏ.", "done": true}
	if has_core:
		stage_id = "repair_tower"
		return {"id": "repair_tower", "text": "Chèo bè về đảo chính, mang Lõi tín hiệu (để trong túi) lên trạm trên đồi phía Tây [E].", "target": "Trạm tín hiệu", "destination": Vector2(GameConfig.SIGNAL_TOWER_POS.x, GameConfig.SIGNAL_TOWER_POS.z), "done": false}
	if wreck_hatch_cut:
		stage_id = "claim_core"
		return {"id": "claim_core", "text": "Bơi vào khoang tàu đắm thu hồi Lõi tín hiệu [E].", "target": "Tàu đắm ven bờ", "destination": Vector2(GameConfig.HERO_WRECK_POS.x, GameConfig.HERO_WRECK_POS.z), "done": false}
	if has_cutter:
		stage_id = "cut_wreck_hatch"
		return {"id": "cut_wreck_hatch", "text": "Qua vòm đá, dùng Máy cắt [5] mở khoang tàu.", "target": "Tàu đắm ven bờ", "destination": Vector2(GameConfig.HERO_WRECK_POS.x, GameConfig.HERO_WRECK_POS.z), "done": false}
	if has_module:
		if not has_workbench or not has_air_pump:
			stage_id = "build_workshop"
			var next_station := "workbench" if not has_workbench else "air_pump"
			return {"id": stage_id, "text": _build_step(next_station, bag, chest), "done": false}
		stage_id = "craft_cutter"
		var cutter_hint := "Mở Bàn chế tạo [E] để ghép Máy cắt cầm tay."
		var copper_left := 2 - InventoryContainer.count_combined("copper_scrap", bag, chest)
		if InventoryContainer.count_combined("quartz_crystal", bag, chest) == 0:
			cutter_hint = "Tìm Thạch anh quanh vòm đá để chế Máy cắt. Thạch anh nằm trên mặt đất, nhặt bằng [E], không cần cuốc."
		elif copper_left > 0:
			cutter_hint = "Chế Máy cắt còn thiếu %d Mảnh đồng — lấy ở xuồng cứu hộ hoặc mạch đồng quanh vòm đá." % copper_left
		return {"id": stage_id, "text": cutter_hint, "target": "Vòm đá", "destination": Vector2(31.0, 1.5), "done": false}
	if not has_shelter_part or not has_chest or not has_campfire:
		stage_id = "build_camp"
		var next_piece := "foundation"
		if has_shelter_part:
			next_piece = "chest" if not has_chest else "campfire"
		var camp_hint := _build_step(next_piece, bag, chest)
		if not has_shelter_part:
			camp_hint += "\nDừa [3/4] · Suối Tây Bắc [E]"
		return {"id": stage_id, "text": camp_hint, "done": false}
	stage_id = "salvage_rescue_boat"
	return {"id": stage_id, "text": "Từ cầu tàu, lặn tới xuồng cứu hộ (~4 m). Lấy mô-đun cắt, đồng và cao su.", "target": "Xuồng cứu hộ", "destination": Vector2(GameConfig.RESCUE_BOAT_POS.x, GameConfig.RESCUE_BOAT_POS.z), "done": false}


func _build_step(piece_id: String, bag: InventoryContainer, chest: InventoryContainer) -> String:
	var piece: Dictionary = GameConfig.BUILD_PIECES[piece_id]
	var costs: Dictionary = piece["cost"]
	var missing: Array[String] = []
	for item_id in costs:
		var need := int(costs[item_id]) - InventoryContainer.count_combined(String(item_id), bag, chest)
		if need > 0:
			missing.append("%d %s" % [need, String(GameConfig.ITEMS[item_id]["name"]).to_lower()])
	var hint := "Dựng %s [B]." % String(piece["name"]).to_lower()
	if not missing.is_empty():
		hint += " Thiếu %s." % ", ".join(missing)
	return hint
