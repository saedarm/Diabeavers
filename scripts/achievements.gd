class_name Achievements
## Trophies, saved to user://diabeavers.cfg under [trophies].

const LIST := {
	"round_10": ["Dam Veteran", "Reach round 10."],
	"round_20": ["Lodge Legend", "Reach round 20."],
	"round_30": ["Type 2 Till I Die", "Reach round 30."],
	"kills_1000": ["Otter Annihilator", "1,000 kills across all runs."],
	"grade_a": ["Teacher's Pet", "Get an A from Dr. Heron."],
	"walls_6": ["Master Builder", "Have 6 dam walls standing at once."],
	"rage_15": ["Anger Management", "15 kills in one Beaver Rage."],
	"electric": ["Shock Value", "Electrify a dam."],
	"bear": ["Sad Stuffed Beaver", "Get the sad stuffed beaver from the Mystery Lunchbox."],
	"four_perks": ["Diet Soda Sommelier", "Hold 4 Diet Perk-a-Colas at once."],
	"cure": ["Cured the River", "Finish the easter egg."],
	"no_insulin_10": ["Self-Insured", "Reach round 10 on Denied Coverage."],
	"tail_only_10": ["All Tail", "Reach round 10 on Tail Only."],
	"one_hit_5": ["Glass Half Full", "Reach round 5 on Glass Pancreas."],
}

const PATH := "user://diabeavers.cfg"


static func has(id: String) -> bool:
	var cfg := ConfigFile.new()
	cfg.load(PATH)
	return cfg.get_value("trophies", id, false)


## Returns true if this unlocked it just now.
static func unlock(id: String) -> bool:
	if not LIST.has(id) or has(id):
		return false
	var cfg := ConfigFile.new()
	cfg.load(PATH)
	cfg.set_value("trophies", id, true)
	cfg.save(PATH)
	return true


static func count() -> int:
	var n := 0
	for id in LIST:
		if has(id):
			n += 1
	return n
