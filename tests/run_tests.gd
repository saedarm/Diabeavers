extends SceneTree
## Headless tests: godot --headless --path . -s tests/run_tests.gd

var _failures := 0


func _init() -> void:
	_test_sugar_basics()
	_test_long_pen_and_metformin()
	_test_grades()
	_test_supplies()
	_test_weapon_ammo_and_pap()
	_test_box_pool()
	_test_points_and_powerups()
	_test_perk_rules()
	_test_round_rules()
	_test_settings_and_data()
	_test_dams()
	_test_modes_trophies_quest()
	if _failures == 0:
		print("ALL TESTS PASSED")
		quit(0)
	else:
		print("%d TEST(S) FAILED" % _failures)
		quit(1)


func _check(cond: bool, what: String) -> void:
	if cond:
		print("  ok   ", what)
	else:
		print("  FAIL ", what)
		_failures += 1


func _test_sugar_basics() -> void:
	var s := BloodSugar.new()
	_check(s.band() == BloodSugar.Band.IN_RANGE, "starts in range")
	var birch := BloodSugar.new()
	var willow := BloodSugar.new()
	birch.chew(true, 1.0)
	willow.chew(false, 1.0)
	_check(birch.value > willow.value, "birch raises sugar more than willow")
	s.value = 300.0
	s.drop(Tuning.FAST_PEN_DROP)
	_check(is_equal_approx(s.value, 300.0 - Tuning.FAST_PEN_DROP), "fast pen drops by FAST_PEN_DROP")
	s.value = Tuning.SUGAR_FAINT
	_check(s.band() == BloodSugar.Band.FAINTED, "faint at threshold")
	s.burn(1000.0, 1.0)
	_check(is_equal_approx(s.value, Tuning.SUGAR_MIN), "clamps at minimum")


func _test_long_pen_and_metformin() -> void:
	var s := BloodSugar.new()
	s.hold(Tuning.LONG_PEN_TIME)
	s.chew(true, 1.0)
	_check(is_equal_approx(s.value, Tuning.SUGAR_START + Tuning.CHEW_RATE_BIRCH * Tuning.HOLD_DAMPING), "long pen damps chewing")
	var before := s.value
	s.raise(10.0)
	_check(is_equal_approx(s.value, before + 10.0), "long pen doesn't damp food")
	var m := BloodSugar.new()
	m.steady_mult = Tuning.METFORMIN_DAMPING
	m.chew(true, 1.0)
	_check(is_equal_approx(m.value, Tuning.SUGAR_START + Tuning.CHEW_RATE_BIRCH * Tuning.METFORMIN_DAMPING), "metformin halves chewing")


func _test_grades() -> void:
	var s := BloodSugar.new()
	s.tick(10.0)
	_check(s.grade() == "A", "all in range is an A")
	s.value = 300.0
	s.tick(30.0)
	_check(s.grade() == "F", "mostly high is an F")
	_check(is_equal_approx(s.worst_value, 300.0), "tracks worst value")
	s.reset_day_stats()
	_check(s.history.is_empty() and s.seconds_total == 0.0, "reset clears the stats")
	_check(Tuning.DOCTOR_BONUS["A"] > Tuning.DOCTOR_BONUS["C"], "A pays more than C")


func _test_supplies() -> void:
	var k := Supplies.new()
	var pens := k.count("fast_pen")
	_check(k.take("fast_pen") and k.count("fast_pen") == pens - 1, "take uses one")
	k.counts["long_pen"] = 0
	_check(not k.take("long_pen"), "can't take what you don't have")
	_check(k.steal_one() == "juice_box", "raccoons go for juice first")
	var empty := Supplies.new()
	for item in empty.counts:
		empty.counts[item] = 0
	_check(empty.steal_one() == "", "nothing to steal from an empty kit")


func _test_weapon_ammo_and_pap() -> void:
	var w := Weapon.new("lancet")
	_check(w.mag == 8 and w.reserve == 64, "lancet starts full")
	for i in 8:
		w.fire()
	_check(not w.fire(), "empty mag won't fire")
	_check(w.can_reload(), "can reload with reserve")
	w.reload()
	_check(w.mag == 8 and w.reserve == 56, "reload moves reserve into the mag")
	var base := w.damage()
	w.upgrade()
	_check(w.upgraded and w.damage() > base, "Pump-a-Punch raises damage")
	_check(w.max_mag() > 8 and w.mag == w.max_mag(), "Pump-a-Punch raises and refills the mag")
	_check(w.display_name() == "The Finger Prick of Doom", "Pump-a-Punch renames it")


func _test_box_pool() -> void:
	var pool := Weapon.box_pool(["a1c_47"])
	_check(not pool.has("a1c_47"), "box won't give a weapon you carry")
	_check(not pool.has("lancet"), "box never gives the starting pistol")
	_check(pool.count("sugar_glider") > pool.count("pancreas_ray"), "wonder weapons are rarer")


func _test_points_and_powerups() -> void:
	var r := Run.new()
	_check(r.points == Tuning.START_POINTS, "starts with START_POINTS")
	_check(not r.spend(r.points + 1), "can't overspend")
	r.earn(10)
	_check(r.points == Tuning.START_POINTS + 10, "earn adds points")
	r.start_powerup("double_dose")
	_check(r.earn(10) == 20, "double dose doubles points")
	r.time += Tuning.POWERUP_TIME + 1.0
	_check(not r.active("double_dose"), "power-ups expire")


func _test_perk_rules() -> void:
	var r := Run.new()
	_check(r.perk_blocker("juggerlog") == Puns.NO_POWER, "powered perks need power")
	_check(r.perk_blocker("quick_glucagon") == "", "quick glucagon works without power")
	r.power_on = true
	for p in ["juggerlog", "speed_insulin", "double_prick", "stamin_dam"]:
		r.add_perk(p)
	_check(r.perk_blocker("chompy_cola") == Puns.PERK_LIMIT, "four diet sodas max")
	var q := Run.new()
	q.add_perk("quick_glucagon")
	_check(q.revives == 1, "quick glucagon gives a revive")


func _test_round_rules() -> void:
	_check(Run.enemy_hp(2) > Run.enemy_hp(1), "enemies get tougher")
	_check(Run.enemy_hp(15) > Run.enemy_hp(9), "and keep getting tougher after 9")
	_check(Run.enemy_count(5) > Run.enemy_count(1), "more enemies each round")
	_check(Run.enemy_speed(30) <= 5.5, "speed caps")
	_check(Run.is_moose_round(7) and not Run.is_moose_round(6), "round 7 is a moose round")
	_check(Run.pick_kind(7, 0.9) == "moose", "moose rounds are all moose")
	_check(Run.pick_kind(1, 0.0) == "zombeaver" and Run.pick_kind(1, 0.9) == "zombeaver", "round 1 is only zombeavers")
	_check(Run.pick_kind(4, 0.5) == "otter", "zombie otters join from round 2")
	_check(Run.speed_tier(1, 0.0) < 1.0, "round 1 zombies walk")
	_check(Run.speed_tier(12, 0.0) > 1.0, "late rounds have sprinters")
	_check(Run.pick_kind(6, 0.05) == "dale", "Dale shows up from round 6")
	_check(Run.doctor_after(5) and not Run.doctor_after(4), "Dr. Heron after round 5")
	_check(Run.has_boss(10), "boss on round 10")


func _test_settings_and_data() -> void:
	for key in Settings.DEFAULTS:
		_check(Settings.value(key) != null, "setting %s has a value" % key)
	_check(not Weapon.box_pool([]).has("chomp_machine"), "box never gives the Chomp Machine")
	for perk in Tuning.PERKS:
		_check(Tuning.PERK_COLORS.has(perk) and Puns.PERK_JINGLES.has(perk), "%s has a color and a jingle" % perk)
	for p in Tuning.POWERUPS:
		_check(Puns.POWERUP_NAMES.has(p) and Puns.POWERUP_LINES.has(p), "%s has a name and a line" % p)
	for kind in Tuning.ENEMIES:
		_check(Enemy.HEAD_Y.has(kind), "%s has a head height" % kind)
	for area in Tuning.DOOR_COSTS:
		_check(Map.AREA_NAMES.has(area), "%s has a name" % area)


func _test_dams() -> void:
	var b := Barricade.new()
	_check(b.max_logs() == Tuning.BARRICADE_LOGS, "plain dam holds BARRICADE_LOGS")
	_check(b.next_upgrade()["name"] == "Mud-pack", "first upgrade is mud")
	b.level = 1
	_check(b.max_logs() == Tuning.BARRICADE_LOGS * 2, "mud doubles the logs")
	b.level = Tuning.BARRICADE_UPGRADES.size()
	_check(b.next_upgrade().is_empty(), "no upgrade after electric")
	b.sealed = true
	b.logs = 3
	_check(not b.chew_out() and b.logs == 3, "sealed dams can't be chewed")
	b.free()
	_check(Tuning.DAM_WALL_LOGS <= Tuning.MAX_LOGS, "you can carry enough logs for a wall")
	_check(Tuning.SAFE_ROOM_LOGS <= Tuning.MAX_LOGS, "you can carry enough logs for the safe room")


func _test_modes_trophies_quest() -> void:
	_check(Tuning.MODES.has("normal") and Tuning.MODES.size() >= 5, "challenge modes exist")
	_check(Tuning.MODES.has(Settings.DEFAULTS["mode"]), "default mode is a real mode")
	var r := Run.new()
	r.mode = "one_hit"
	_check(r.perk_blocker("quick_glucagon") != "", "Glass Pancreas blocks Quick Glucagon")
	_check(Achievements.LIST.size() >= 10, "there are trophies to earn")
	for id in ["round_10", "cure", "no_insulin_10", "tail_only_10", "one_hit_5"]:
		_check(Achievements.LIST.has(id), "trophy %s exists" % id)
	_check(Puns.QUEST_NOTES.size() == 5, "a quest note for every step")
	_check(Tuning.QUEST_STRIPS.size() == 3, "three test strips")
	_check(Tuning.ENEMIES.has("golem") and Enemy.HEAD_Y.has("golem"), "the Glucose Golem is defined")
