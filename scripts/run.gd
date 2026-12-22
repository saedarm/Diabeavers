class_name Run
extends RefCounted
## One playthrough: points, round, perks, power-up timers, stats, and the saved
## best scores and settings. Pure logic (except the save file), tested headless.

const SAVE_PATH := "user://diabeavers.cfg"

var points := Tuning.START_POINTS
var round_num := 0
var kills := 0
var headshots := 0
var time := 0.0
var perks: Array[String] = []
var revives := 0
var power_on := false
var mode := "normal"
var quest_step := 0       # 0 strips, 1 microscope, 2 valve, 3 golem, 4 cured
var quest_strips := 0
var powerup_until := {}  # name -> run time it ends


func earn(amount: int) -> int:
	var actual := amount * (2 if active("double_dose") else 1)
	points += actual
	return actual


func spend(amount: int) -> bool:
	if points < amount:
		return false
	points -= amount
	return true


func has(perk: String) -> bool:
	return perks.has(perk)


## "" if allowed, otherwise the reason.
func perk_blocker(perk: String) -> String:
	if perk == "quick_glucagon" and mode == "one_hit":
		return "Glass Pancreas: no Quick Glucagon for you."
	if has(perk):
		return "You already drank that."
	if perks.size() >= Tuning.MAX_PERKS:
		return Puns.PERK_LIMIT
	if Tuning.PERKS[perk]["needs_power"] and not power_on:
		return Puns.NO_POWER
	return ""


func add_perk(perk: String) -> void:
	perks.append(perk)
	if perk == "quick_glucagon":
		revives += 1


func lose_perk(perk: String) -> void:
	perks.erase(perk)


func start_powerup(name: String) -> void:
	powerup_until[name] = time + (Tuning.CHOMP_TIME if name == "chomp_machine" else Tuning.POWERUP_TIME)


func active(name: String) -> bool:
	return powerup_until.get(name, -1.0) > time


func time_left(name: String) -> float:
	return maxf(powerup_until.get(name, 0.0) - time, 0.0)


# ---------------------------------------------------------------- rounds

static func enemy_hp(r: int) -> float:
	if r < 10:
		return 100.0 + 60.0 * (r - 1)
	return 640.0 * pow(1.1, r - 9)


static func enemy_count(r: int) -> int:
	if is_moose_round(r):
		return 4 + r / 2
	return mini(int(6 + r * 3.5), 120)


static func enemy_speed(r: int) -> float:
	return minf(2.2 + 0.25 * (r - 1), 5.0)


static func is_moose_round(r: int) -> bool:
	return r > 0 and r % Tuning.MOOSE_ROUND_EVERY == 0


static func has_boss(r: int) -> bool:
	return r > 0 and r % Tuning.BOSS_EVERY == 0


static func doctor_after(r: int) -> bool:
	return r > 0 and r % Tuning.DOCTOR_EVERY == 0


## Picks an enemy kind for a normal round from a 0..1 roll.
static func pick_kind(r: int, roll: float) -> String:
	if is_moose_round(r):
		return "moose"
	if r >= 6 and roll < 0.12:
		return "dale"
	if r >= 3 and roll < 0.32:
		return "raccoon"
	if r >= 2 and roll < 0.55:
		return "otter"
	return "zombeaver"


## Walk speed multiplier for one zombie: walkers early, sprinters later.
static func speed_tier(r: int, roll: float) -> float:
	var sprint_chance := clampf((r - 4) * 0.1, 0.0, 0.6)
	var run_chance := clampf((r - 1) * 0.15, 0.0, 0.9)
	if roll < sprint_chance:
		return 1.35
	if roll < run_chance:
		return 1.0
	return 0.7


# ---------------------------------------------------------------- save file

static func load_save() -> ConfigFile:
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	return cfg


static func best_round(for_mode := "normal") -> int:
	return load_save().get_value("best", "round" if for_mode == "normal" else "round_" + for_mode, 0)


static func lifetime_kills() -> int:
	return load_save().get_value("stats", "kills", 0)


static func skip_cutscenes() -> bool:
	return not Settings.value("cutscenes")


## Saves the run if it beat the best. Returns true on a new best round.
func save_result() -> bool:
	var cfg := load_save()
	var key := "round" if mode == "normal" else "round_" + mode
	var best: int = cfg.get_value("best", key, 0)
	cfg.set_value("stats", "runs", int(cfg.get_value("stats", "runs", 0)) + 1)
	cfg.set_value("stats", "kills", int(cfg.get_value("stats", "kills", 0)) + kills)
	var new_best := round_num > best
	if new_best:
		cfg.set_value("best", key, round_num)
	cfg.save(SAVE_PATH)
	return new_best
