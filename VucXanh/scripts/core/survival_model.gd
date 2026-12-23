class_name SurvivalModel
extends RefCounted

## Pure simulation rules for Vitals, Hunger, Thirst, Tank O2 vs Surface Breath Hold, and Low-Water Guidance.

var health: float = GameConfig.MAX_HEALTH
var hunger: float = 88.0
var thirst: float = 84.0
var tank_air_seconds: float = GameConfig.TANK_AIR_BASE_SECONDS
var max_tank_air_seconds: float = GameConfig.TANK_AIR_BASE_SECONDS
var breath_hold_seconds: float = GameConfig.BREATH_HOLD_MAX_SECONDS
var depth_meters: float = 0.0
var max_depth_meters: float = 0.0
var simulation_time_seconds: float = 0.0
var submerged: bool = false
var low_water_guide_active: bool = false
var stamina := GameConfig.MAX_STAMINA
var sprint_exhausted := false
var stamina_buff_seconds := 0.0


func is_well_fed() -> bool:
	return hunger >= GameConfig.WELL_FED_THRESHOLD and thirst >= GameConfig.WELL_FED_THRESHOLD


func can_sprint() -> bool:
	return stamina > 0.0 and not sprint_exhausted


func step_stamina(dt: float, sprint_held: bool, fast_active: bool) -> void:
	if fast_active:
		var drain := GameConfig.SPRINT_STAMINA_PER_SEC
		if stamina_buff_seconds > 0.0:
			drain *= GameConfig.SMOKED_FISH_STAMINA_MULTIPLIER
		stamina = maxf(0.0, stamina - drain * dt)
		if stamina <= 0.0:
			sprint_exhausted = true
	elif not sprint_held:
		var rate := GameConfig.STAMINA_REGEN_PER_SEC
		if is_well_fed():
			rate *= GameConfig.WELL_FED_STAMINA_MULTIPLIER
		stamina = minf(GameConfig.MAX_STAMINA, stamina + rate * dt)
		if stamina >= GameConfig.SPRINT_RECOVERY_THRESHOLD:
			sprint_exhausted = false
	stamina_buff_seconds = maxf(0.0, stamina_buff_seconds - dt)


func get_total_o2_seconds() -> float:
	return tank_air_seconds + breath_hold_seconds


func get_max_total_o2_seconds() -> float:
	return max_tank_air_seconds + GameConfig.BREATH_HOLD_MAX_SECONDS


func step(dt: float, p_submerged: bool, p_depth_m: float, bag_drink_count: int, air_multiplier: float = 1.0, on_land: bool = true) -> void:
	if dt <= 0.0:
		return
	simulation_time_seconds += dt
	submerged = p_submerged
	depth_meters = maxf(0.0, p_depth_m) if submerged else 0.0
	if depth_meters > max_depth_meters:
		max_depth_meters = depth_meters

	# Hunger & Thirst gradual coastal depletion
	hunger = maxf(0.0, hunger - GameConfig.HUNGER_DRAIN_PER_SEC * dt)
	thirst = maxf(0.0, thirst - GameConfig.THIRST_DRAIN_PER_SEC * dt)

	if hunger <= 0.0:
		health = maxf(0.0, health - GameConfig.STARVATION_HP_LOSS_PER_SEC * dt)
	if thirst <= 0.0:
		health = maxf(0.0, health - GameConfig.DEHYDRATION_HP_LOSS_PER_SEC * dt)

	# Air separation:
	# - Surfacing restores BREATH HOLD ONLY (lungs), NOT the pressurized air tank!
	# - Pressurized air tank refills ONLY at an Air Pump station.
	if submerged:
		var use_rate := air_use_per_second_at_depth(depth_meters) * dt * air_multiplier
		if tank_air_seconds > 0.0:
			var from_tank := minf(tank_air_seconds, use_rate)
			tank_air_seconds -= from_tank
			use_rate -= from_tank
		if use_rate > 0.0:
			breath_hold_seconds = maxf(0.0, breath_hold_seconds - use_rate)
		if breath_hold_seconds <= 0.0 and tank_air_seconds <= 0.0:
			health = maxf(0.0, health - 5.5 * dt)
	else:
		breath_hold_seconds = minf(GameConfig.BREATH_HOLD_MAX_SECONDS, breath_hold_seconds + GameConfig.BREATH_REFILL_RATE_MPS * dt)
		if on_land and is_well_fed():
			health = minf(GameConfig.MAX_HEALTH, health + GameConfig.WELL_FED_HP_PER_SEC * dt)

	low_water_guide_active = (thirst < 32.0 and bag_drink_count == 0)


func receive_vent_air(seconds: float) -> bool:
	var air_missing := max_tank_air_seconds - tank_air_seconds
	if air_missing < 8.0:
		return false
	tank_air_seconds += minf(air_missing, seconds)
	return true


func refill_air_tank() -> void:
	tank_air_seconds = max_tank_air_seconds
	breath_hold_seconds = GameConfig.BREATH_HOLD_MAX_SECONDS


static func air_use_per_second_at_depth(depth_m: float) -> float:
	return 1.0 + maxf(0.0, depth_m) * 0.045


func set_tank_capacity(cap_s: float, newly_crafted: bool = false) -> void:
	if newly_crafted:
		var ratio := tank_air_seconds / maxf(1.0, max_tank_air_seconds)
		tank_air_seconds = maxf(tank_air_seconds, cap_s * maxf(ratio, 0.75))
	max_tank_air_seconds = cap_s
	tank_air_seconds = clampf(tank_air_seconds, 0.0, cap_s)


func serialize() -> Dictionary:
	return {
		"health": health,
		"stamina": stamina,
		"sprint_exhausted": sprint_exhausted,
		"stamina_buff_seconds": stamina_buff_seconds,
		"hunger": hunger,
		"thirst": thirst,
		"tank_air_seconds": tank_air_seconds,
		"max_tank_air_seconds": max_tank_air_seconds,
		"breath_hold_seconds": breath_hold_seconds,
		"max_depth_meters": max_depth_meters,
		"simulation_time_seconds": simulation_time_seconds,
	}


func deserialize(d: Dictionary) -> void:
	health = float(d.get("health", GameConfig.MAX_HEALTH))
	stamina = clampf(float(d.get("stamina", GameConfig.MAX_STAMINA)), 0.0, GameConfig.MAX_STAMINA)
	sprint_exhausted = stamina <= 0.0 or (stamina < GameConfig.SPRINT_RECOVERY_THRESHOLD and bool(d.get("sprint_exhausted", false)))
	stamina_buff_seconds = clampf(float(d.get("stamina_buff_seconds", 0.0)), 0.0, GameConfig.SMOKED_FISH_BUFF_SECONDS)
	hunger = float(d.get("hunger", 88.0))
	thirst = float(d.get("thirst", 84.0))
	max_tank_air_seconds = float(d.get("max_tank_air_seconds", GameConfig.TANK_AIR_BASE_SECONDS))
	tank_air_seconds = clampf(float(d.get("tank_air_seconds", max_tank_air_seconds)), 0.0, max_tank_air_seconds)
	breath_hold_seconds = clampf(float(d.get("breath_hold_seconds", GameConfig.BREATH_HOLD_MAX_SECONDS)), 0.0, GameConfig.BREATH_HOLD_MAX_SECONDS)
	max_depth_meters = float(d.get("max_depth_meters", 0.0))
	simulation_time_seconds = float(d.get("simulation_time_seconds", 0.0))
