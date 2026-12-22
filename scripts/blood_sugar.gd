class_name BloodSugar
extends RefCounted
## Gary's blood sugar plus the day's stats Dr. Heron grades. Pure logic, tested headless.

enum Band { FAINTED, LOW, IN_RANGE, HIGH }

const HISTORY_STEP := 2.0
const TARGET := 150.0

var value: float = Tuning.SUGAR_START
var steady_mult := 1.0  # Metformin Mojito sets this below 1
var hold_time := 0.0
var seconds_in_range := 0.0
var seconds_total := 0.0
var history: Array[float] = []
var worst_value: float = Tuning.SUGAR_START

var _history_timer := 0.0


func chew(tree_is_birch: bool, delta: float) -> void:
	var rate := Tuning.CHEW_RATE_BIRCH if tree_is_birch else Tuning.CHEW_RATE_WILLOW
	_add(rate * delta, false)


func burn(rate_per_second: float, delta: float) -> void:
	_add(-rate_per_second * delta, false)


func burn_amount(amount: float) -> void:
	_add(-amount, false)


## Medicine and food: not damped by the long-acting pen.
func raise(amount: float) -> void:
	_add(amount, true)


func drop(amount: float) -> void:
	_add(-amount, true)


func hold(seconds: float) -> void:
	hold_time = maxf(hold_time, seconds)


func tick(delta: float) -> void:
	hold_time = maxf(hold_time - delta, 0.0)
	seconds_total += delta
	if band() == Band.IN_RANGE:
		seconds_in_range += delta
	if absf(value - TARGET) > absf(worst_value - TARGET):
		worst_value = value
	_history_timer -= delta
	if _history_timer <= 0.0:
		_history_timer = HISTORY_STEP
		history.append(value)


func reset_day_stats() -> void:
	seconds_in_range = 0.0
	seconds_total = 0.0
	history.clear()
	worst_value = value
	_history_timer = 0.0


func in_range_pct() -> float:
	if seconds_total <= 0.0:
		return 100.0
	return seconds_in_range / seconds_total * 100.0


func grade() -> String:
	var pct := in_range_pct()
	for g in Tuning.GRADES:
		if pct >= g[1]:
			return g[0]
	return "F"


func band() -> Band:
	if value <= Tuning.SUGAR_FAINT:
		return Band.FAINTED
	if value < Tuning.SUGAR_LOW:
		return Band.LOW
	if value > Tuning.SUGAR_HIGH:
		return Band.HIGH
	return Band.IN_RANGE


func band_name() -> String:
	match band():
		Band.FAINTED:
			return "FAINTED"
		Band.LOW:
			return "LOW"
		Band.HIGH:
			return "HIGH"
	return "IN RANGE"


func speed_mult() -> float:
	match band():
		Band.LOW:
			return Tuning.LOW_SUGAR_SPEED_MULT
		Band.HIGH:
			return Tuning.HIGH_SUGAR_SPEED_MULT
	return 1.0


func high_amount() -> float:
	return clampf((value - Tuning.SUGAR_HIGH) / 150.0, 0.0, 1.0)


func low_amount() -> float:
	return clampf((Tuning.SUGAR_LOW - value) / (Tuning.SUGAR_LOW - Tuning.SUGAR_FAINT), 0.0, 1.0)


func _add(amount: float, forced: bool) -> void:
	if not forced:
		amount *= steady_mult
		if hold_time > 0.0:
			amount *= Tuning.HOLD_DAMPING
	value = clampf(value + amount, Tuning.SUGAR_MIN, Tuning.SUGAR_MAX)
