class_name Weapon
extends RefCounted
## One weapon Gary is carrying: ammo state plus its data. Pure logic, tested headless.

## kind: hitscan, explosive (splash at hit point), ray (hitscan + splash), thunder (cone blast)
const DATA := {
	"lancet": {"name": "The Lancet", "pap": "The Finger Prick of Doom", "kind": "hitscan",
		"dmg": 34.0, "mag": 8, "reserve": 64, "rate": 0.25, "reload": 1.4, "pellets": 1, "spread": 0.0,
		"cost": 0, "box": false},
	"sugar_glider": {"name": "Sugar Glider", "pap": "Sugar Crash Glider", "kind": "hitscan",
		"dmg": 26.0, "mag": 30, "reserve": 180, "rate": 0.08, "reload": 2.0, "pellets": 1, "spread": 0.02,
		"cost": 1000, "box": true},
	"insulinator": {"name": "The Insulinator", "pap": "The Insulin Terminator", "kind": "hitscan",
		"dmg": 28.0, "mag": 6, "reserve": 42, "rate": 0.8, "reload": 2.6, "pellets": 7, "spread": 0.08,
		"cost": 1200, "box": true},
	"a1c_47": {"name": "A1C-47", "pap": "A1C-47: Fasting Edition", "kind": "hitscan",
		"dmg": 45.0, "mag": 30, "reserve": 210, "rate": 0.11, "reload": 2.2, "pellets": 1, "spread": 0.015,
		"cost": 1500, "box": true},
	"type2_tommy": {"name": "Type 2 Tommy", "pap": "Type 2 Tommy: Tubular", "kind": "hitscan",
		"dmg": 40.0, "mag": 60, "reserve": 300, "rate": 0.07, "reload": 3.5, "pellets": 1, "spread": 0.03,
		"cost": 1800, "box": true},
	"dam_buster": {"name": "Dam Buster", "pap": "Dam It All", "kind": "explosive",
		"dmg": 300.0, "mag": 2, "reserve": 12, "rate": 1.0, "reload": 3.0, "pellets": 1, "spread": 0.0,
		"cost": 0, "box": true, "radius": 3.5},
	"pancreas_ray": {"name": "Pancreas Ray", "pap": "Pancreas Ray: Beta Cell Edition", "kind": "ray",
		"dmg": 500.0, "mag": 20, "reserve": 160, "rate": 0.3, "reload": 2.5, "pellets": 1, "spread": 0.0,
		"cost": 0, "box": true, "radius": 2.0, "wonder": true},
	"thunder_dam": {"name": "Thunder Dam", "pap": "Thunder Dam: Flood Warning", "kind": "thunder",
		"dmg": 99999.0, "mag": 2, "reserve": 12, "rate": 1.2, "reload": 3.0, "pellets": 1, "spread": 0.0,
		"cost": 0, "box": true, "radius": 9.0, "wonder": true},
	"chomp_machine": {"name": "Chomp Machine", "pap": "Chomp Machine", "kind": "hitscan",
		"dmg": 200.0, "mag": 999, "reserve": 0, "rate": 0.05, "reload": 0.1, "pellets": 1, "spread": 0.02,
		"cost": 0, "box": false},
}
## Per-weapon feel: recoil kick (radians), placeholder gun length (m), sound.
const FEEL := {
	"lancet": [0.025, 0.3], "sugar_glider": [0.012, 0.45], "insulinator": [0.08, 0.7],
	"a1c_47": [0.018, 0.65], "type2_tommy": [0.015, 0.75], "dam_buster": [0.1, 0.8],
	"pancreas_ray": [0.02, 0.4], "thunder_dam": [0.12, 0.6], "chomp_machine": [0.01, 0.8],
}
const PAP_DAMAGE := 2.5
const PAP_MAG := 1.5
const PAP_RESERVE := 2.0

var id: String
var mag := 0
var reserve := 0
var upgraded := false


func _init(weapon_id: String) -> void:
	id = weapon_id
	refill()


func data() -> Dictionary:
	return DATA[id]


func display_name() -> String:
	return data()["pap"] if upgraded else data()["name"]


func max_mag() -> int:
	return int(data()["mag"] * (PAP_MAG if upgraded else 1.0))


func max_reserve() -> int:
	return int(data()["reserve"] * (PAP_RESERVE if upgraded else 1.0))


func damage() -> float:
	return data()["dmg"] * (PAP_DAMAGE if upgraded else 1.0)


## Uses one round. Returns false if the mag is empty.
func fire() -> bool:
	if mag <= 0:
		return false
	mag -= 1
	return true


func can_reload() -> bool:
	return mag < max_mag() and reserve > 0


func reload() -> void:
	var take := mini(max_mag() - mag, reserve)
	mag += take
	reserve -= take


func refill() -> void:
	mag = max_mag()
	reserve = max_reserve()


func upgrade() -> void:
	upgraded = true
	refill()


## Weapons the Mystery Lunchbox can give, minus ones you already carry.
static func box_pool(owned: Array) -> Array:
	var pool := []
	for wid in DATA:
		if DATA[wid]["box"] and not owned.has(wid):
			pool.append(wid)
			if not DATA[wid].get("wonder", false):
				pool.append(wid)  # regular weapons twice as likely as wonder weapons
	return pool
