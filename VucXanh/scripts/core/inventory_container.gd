class_name InventoryContainer
extends RefCounted

## Weight-limited Bag or unlimited-weight Storage Chest with conservation-safe stack, split, and transfer helpers.

var max_slots: int = 14
var max_weight_kg: float = 20.0
var ignore_weight: bool = false
var slots: Array[Dictionary] = []


func _init(p_slots: int = 14, p_weight_kg: float = 20.0, p_ignore_weight: bool = false) -> void:
	max_slots = p_slots
	max_weight_kg = p_weight_kg
	ignore_weight = p_ignore_weight
	slots.clear()
	for _i in max_slots:
		slots.append({})


func get_total_weight_kg() -> float:
	var total := 0.0
	for s in slots:
		if not s.is_empty():
			var w := float(GameConfig.ITEMS.get(String(s["item_id"]), {}).get("weight_kg", 0.5))
			total += w * float(int(s["qty"]))
	return snappedf(total, 0.01)


func count_item(item_id: String) -> int:
	var n := 0
	for s in slots:
		if not s.is_empty() and String(s["item_id"]) == item_id:
			n += int(s["qty"])
	return n


func is_empty_all() -> bool:
	for s in slots:
		if not s.is_empty() and int(s["qty"]) > 0:
			return false
	return true


func can_add_item(item_id: String, qty: int) -> Dictionary:
	if qty <= 0 or not GameConfig.ITEMS.has(item_id):
		return {"ok": false, "reason": "Vật phẩm không hợp lệ."}
	var item_spec: Dictionary = GameConfig.ITEMS[item_id]
	var w_each := float(item_spec.get("weight_kg", 0.5))
	if not ignore_weight and get_total_weight_kg() + w_each * float(qty) > max_weight_kg + 0.001:
		return {"ok": false, "reason": "Túi quá nặng (%.1f/%.1f kg)!" % [get_total_weight_kg(), max_weight_kg]}
	var max_stack := int(item_spec.get("max_stack", 10))
	var rem := qty
	for s in slots:
		if not s.is_empty() and String(s["item_id"]) == item_id:
			rem -= maxi(0, max_stack - int(s["qty"]))
		elif s.is_empty():
			rem -= max_stack
		if rem <= 0:
			return {"ok": true, "reason": ""}
	return {"ok": false, "reason": "Túi không còn ô trống!"}


func add_item(item_id: String, qty: int) -> Dictionary:
	var chk := can_add_item(item_id, qty)
	if not bool(chk["ok"]):
		return chk
	var max_stack := int(GameConfig.ITEMS[item_id].get("max_stack", 10))
	var rem := qty
	for i in slots.size():
		if rem <= 0:
			break
		if not slots[i].is_empty() and String(slots[i]["item_id"]) == item_id:
			var space := maxi(0, max_stack - int(slots[i]["qty"]))
			var put := mini(space, rem)
			if put > 0:
				slots[i]["qty"] = int(slots[i]["qty"]) + put
				rem -= put
	for i in slots.size():
		if rem <= 0:
			break
		if slots[i].is_empty():
			var put := mini(max_stack, rem)
			slots[i] = {"item_id": item_id, "qty": put}
			rem -= put
	return {"ok": true, "reason": ""}


func remove_item(item_id: String, qty: int) -> bool:
	if qty <= 0:
		return true
	if count_item(item_id) < qty:
		return false
	var rem := qty
	for i in range(slots.size() - 1, -1, -1):
		if rem <= 0:
			break
		if not slots[i].is_empty() and String(slots[i]["item_id"]) == item_id:
			var have := int(slots[i]["qty"])
			var take := mini(have, rem)
			have -= take
			rem -= take
			if have <= 0:
				slots[i] = {}
			else:
				slots[i]["qty"] = have
	return true


func remove_at(slot_idx: int, qty: int = 1) -> bool:
	if qty <= 0 or slot_idx < 0 or slot_idx >= slots.size() or slots[slot_idx].is_empty():
		return false
	var have := int(slots[slot_idx]["qty"])
	if have < qty:
		return false
	have -= qty
	if have <= 0:
		slots[slot_idx] = {}
	else:
		slots[slot_idx]["qty"] = have
	return true


func split_slot(slot_idx: int) -> bool:
	if slot_idx < 0 or slot_idx >= slots.size() or slots[slot_idx].is_empty():
		return false
	var have := int(slots[slot_idx]["qty"])
	if have < 2:
		return false
	var empty_i := -1
	for i in slots.size():
		if slots[i].is_empty():
			empty_i = i
			break
	if empty_i < 0:
		return false
	var half := have / 2
	slots[slot_idx]["qty"] = have - half
	slots[empty_i] = {"item_id": String(slots[slot_idx]["item_id"]), "qty": half}
	return true


static func transfer_slot(from_box: InventoryContainer, slot_idx: int, to_box: InventoryContainer, qty: int = -1) -> Dictionary:
	if slot_idx < 0 or slot_idx >= from_box.slots.size() or from_box.slots[slot_idx].is_empty():
		return {"ok": false, "reason": "Ô trống."}
	var item_id := String(from_box.slots[slot_idx]["item_id"])
	var have := int(from_box.slots[slot_idx]["qty"])
	var move_q := have if qty < 0 else mini(have, qty)
	if move_q <= 0:
		return {"ok": false, "reason": "Số lượng không hợp lệ."}
	var chk := to_box.can_add_item(item_id, move_q)
	if not bool(chk["ok"]):
		return chk
	from_box.remove_at(slot_idx, move_q)
	to_box.add_item(item_id, move_q)
	return {"ok": true, "reason": "Đã chuyển %dx %s." % [move_q, String(GameConfig.ITEMS[item_id]["name"])]}


static func count_combined(item_id: String, bag: InventoryContainer, chest: InventoryContainer) -> int:
	var n := bag.count_item(item_id) if bag != null else 0
	if chest != null:
		n += chest.count_item(item_id)
	return n


static func consume_combined(costs: Dictionary, bag: InventoryContainer, chest: InventoryContainer) -> bool:
	# Verify all ingredients first so partial deduction is impossible
	for k in costs.keys():
		if count_combined(String(k), bag, chest) < int(costs[k]):
			return false
	for k in costs.keys():
		var item_id := String(k)
		var need := int(costs[k])
		var from_bag := mini(need, bag.count_item(item_id))
		if from_bag > 0:
			bag.remove_item(item_id, from_bag)
			need -= from_bag
		if need > 0 and chest != null:
			chest.remove_item(item_id, need)
	return true


func to_array() -> Array:
	var out: Array = []
	for s in slots:
		out.append(s.duplicate() if not s.is_empty() else {})
	return out


func from_array(arr: Array) -> void:
	slots.clear()
	for i in max_slots:
		if i < arr.size() and arr[i] is Dictionary and not (arr[i] as Dictionary).is_empty():
			var d: Dictionary = arr[i]
			var iid := String(d.get("item_id", ""))
			var q := int(d.get("qty", 0))
			if GameConfig.ITEMS.has(iid) and q > 0:
				slots.append({"item_id": iid, "qty": q})
				continue
		slots.append({})


func copy() -> InventoryContainer:
	var result := InventoryContainer.new(max_slots, max_weight_kg, ignore_weight)
	result.from_array(to_array())
	return result


func expand_to(capacity: int) -> void:
	while slots.size() < capacity:
		slots.append({})
	max_slots = slots.size()
