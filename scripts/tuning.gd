class_name Tuning
## Every number worth tweaking lives here.

# ---------------------------------------------------------------- rounds
const ROUND_BREAK := 8.0          # seconds between rounds
const MAX_ALIVE := 28
const DOCTOR_EVERY := 5           # Dr. Heron after rounds 5, 10, 15...
const MOOSE_ROUND_EVERY := 7      # rounds 7, 14, 21 are moose rounds
const BOSS_EVERY := 10            # crew boss joins rounds 10, 20...
const POWERUP_CHANCE := 0.03
const RISER_CHANCE := 0.4         # share of zombies that climb out of the ground inside opened rooms
const CRAWLER_CHANCE := 0.3       # explosive hits that don't kill can take a zombie's legs
const HEADSHOT_MULT := 2.0
const POINTS_HEADSHOT_KILL := 100
const GROAN_MIN := 3.0
const GROAN_MAX := 8.0
const MAX_POWERUPS_PER_ROUND := 4

# Enemy types: hp and speed multiply the round's base; dmg is hits taken.
const ENEMIES := {
	"zombeaver": {"hp": 1.0, "speed": 1.0, "dmg": 1, "points": 60},
	"otter": {"hp": 0.7, "speed": 1.25, "dmg": 1, "points": 60},
	"raccoon": {"hp": 0.6, "speed": 1.6, "dmg": 0, "points": 80},
	"dale": {"hp": 3.0, "speed": 0.7, "dmg": 2, "points": 150},
	"moose": {"hp": 2.5, "speed": 1.4, "dmg": 1, "points": 100},
	"crew": {"hp": 25.0, "speed": 0.6, "dmg": 3, "points": 1500},
	"golem": {"hp": 60.0, "speed": 0.8, "dmg": 3, "points": 5000},
}

# ---------------------------------------------------------------- points
const START_POINTS := 500
const POINTS_HIT := 10
const POINTS_MELEE_KILL := 130
const POINTS_REBUILD := 10
const POINTS_SUGAR_RUSH := 400
const POINTS_CARPENTER := 200
const DOCTOR_BONUS := {"A": 1500, "B": 1000, "C": 500, "D": 250, "F": 0}

# ---------------------------------------------------------------- buyables
const DOOR_COSTS := {"lodge": 750, "pharmacy": 1000, "office": 1250, "boathouse": 1000, "mill": 1500}
const BIG_TOOTH_COST := 3000
const BIG_TOOTH_MULT := 3.0
const TRAP_COST := 1000
const TRAP_TIME := 20.0
const TRAP_COOLDOWN := 45.0
const EEL_RADIUS := 3.5
const EEL_DAMAGE := 400.0
const BOX_COST := 950
const FIRE_SALE_COST := 10
const PAP_COST := 5000
const MAX_PERKS := 4
const PERKS := {
	"quick_glucagon": {"name": "Quick Glucagon", "cost": 500, "tag": "QG", "needs_power": false,
		"desc": "Get back up once when you go down"},
	"juggerlog": {"name": "Juggerlog", "cost": 2500, "tag": "JUG", "needs_power": true,
		"desc": "Take 5 hits instead of 3"},
	"speed_insulin": {"name": "Speed Insulin", "cost": 3000, "tag": "SPD", "needs_power": true,
		"desc": "Reload twice as fast"},
	"double_prick": {"name": "Double Prick", "cost": 2000, "tag": "DBL", "needs_power": true,
		"desc": "Shoot faster, hit harder"},
	"stamin_dam": {"name": "Stamin-Dam", "cost": 2000, "tag": "STM", "needs_power": true,
		"desc": "Waddle 25% faster"},
	"metformin_mojito": {"name": "Metformin Mojito", "cost": 1500, "tag": "MET", "needs_power": true,
		"desc": "Blood sugar moves half as much"},
	"chompy_cola": {"name": "Chompy Cola", "cost": 1500, "tag": "CHP", "needs_power": true,
		"desc": "Chew twice as fast, tail slap twice as hard"},
	"beaver_kick": {"name": "Beaver Kick", "cost": 4000, "tag": "KCK", "needs_power": true,
		"desc": "Carry a third weapon"},
	"electric_eel": {"name": "Electric Eel-ixir", "cost": 2000, "tag": "EEL", "needs_power": true,
		"desc": "Reloading zaps everything near you"},
}
const PERK_COLORS := {
	"quick_glucagon": Color(1.0, 0.55, 0.1), "juggerlog": Color(0.85, 0.1, 0.1),
	"speed_insulin": Color(0.2, 0.8, 0.3), "double_prick": Color(0.95, 0.85, 0.1),
	"stamin_dam": Color(0.9, 0.7, 0.2), "metformin_mojito": Color(0.5, 1.0, 0.75),
	"chompy_cola": Color(0.6, 0.2, 0.8), "beaver_kick": Color(0.5, 0.3, 0.15),
	"electric_eel": Color(0.2, 0.7, 1.0),
}
const PHARMACY := {"fast_pen": 250, "long_pen": 500, "glucose_tab": 150, "juice_box": 200}

# ---------------------------------------------------------------- power-ups
const POWERUP_TIME := 20.0
const POWERUP_DESPAWN := 25.0
const POWERUPS := ["max_insulin", "insta_chill", "double_dose", "sugar_rush", "carpenter", "generic_sale",
	"copay_refund", "chomp_machine"]
const CHOMP_TIME := 30.0

# ---------------------------------------------------------------- Gary
const BASE_HITS := 3
const JUGG_HITS := 5
const HIT_REGEN_DELAY := 5.0
const REVIVE_TIME := 3.0
const WALK_SPEED := 4.5
const SPRINT_MULT := 1.5
const STAMIN_MULT := 1.25
const DASH_SPEED := 16.0
const DASH_TIME := 0.25
const JUMP_VELOCITY := 4.5
const MOUSE_SENSITIVITY := 0.003
const RECOIL_SCALE := 1.0
const STICK_LOOK_SPEED := 3.2     # radians per second at full right-stick tilt
const STICK_AIM_ASSIST := 0.35    # how much aiming down sights pulls toward the nearest enemy on a controller
const REACH := 2.2
const MELEE_RANGE := 2.2
const MELEE_DAMAGE := 150.0
const MELEE_COOLDOWN := 0.6
const REBUILD_TIME := 1.0         # seconds per log
const ENEMY_HIT_COOLDOWN := 0.9
const ENEMY_DIRECT_RANGE := 3.5   # inside this, zombies stop pathing and go straight for Gary
const ENEMY_LUNGE_MULT := 1.3     # speed boost in the last 3 m
const ENEMY_SPACING := 1.1        # zombies push apart inside this distance
const ENEMY_STUCK_TIME := 4.0     # seconds without moving before a zombie re-rises near Gary
const SPAWN_INTERVAL_START := 1.6
const SPAWN_INTERVAL_PER_ROUND := 0.1
const SPAWN_INTERVAL_MIN := 0.25
const DIFFICULTY := {
	"easy": {"name": "Mild (Diet)", "hp": 0.75, "speed": 0.85, "spawn": 1.3},
	"normal": {"name": "Regular", "hp": 1.0, "speed": 1.0, "spawn": 1.0},
	"hard": {"name": "Full Sugar", "hp": 1.25, "speed": 1.12, "spawn": 0.75},
}

# ---------------------------------------------------------------- blood sugar (mg/dL-ish)
const SUGAR_START := 110.0
const SUGAR_MIN := 20.0
const SUGAR_MAX := 450.0
const SUGAR_FAINT := 40.0
const SUGAR_LOW := 70.0
const SUGAR_HIGH := 250.0
const CHEW_RATE_BIRCH := 9.0
const CHEW_RATE_WILLOW := 3.0
const CHEW_REBUILD := 2.5         # sugar per second while chewing logs into the dam
const BURN_IDLE := 0.4
const BURN_MOVING := 1.0
const BURN_SPRINT := 2.5
const BURN_MELEE := 4.0
const STRESS_HIT := 8.0           # getting hit raises sugar
const SUGAR_RUSH_SPIKE := 40.0
const HOLD_DAMPING := 0.25
const METFORMIN_DAMPING := 0.5
const LOW_SUGAR_SPEED_MULT := 0.6
const HIGH_SUGAR_SPEED_MULT := 1.35
const HIGH_SUGAR_AIM_SWAY := 0.06

# Supplies
const FAST_PEN_DROP := 70.0
const LONG_PEN_TIME := 30.0
const GLUCOSE_TAB_RAISE := 40.0
const JUICE_RAISE := 90.0
const START_SUPPLIES := {"fast_pen": 2, "long_pen": 1, "glucose_tab": 2, "juice_box": 1}

# Dr. Heron grades: minimum % time in range.
const GRADES := [["A", 80.0], ["B", 65.0], ["C", 50.0], ["D", 35.0], ["F", 0.0]]

# Barricades
const BARRICADE_LOGS := 5
const ENEMY_LOG_CHEW_TIME := 1.5
# Upgrades, in order: mud-packed (double logs), spiked (hurts chewers), electric (zaps, needs power)
const BARRICADE_UPGRADES := [
	{"name": "Mud-pack", "logs": 2, "points": 250},
	{"name": "Spike", "logs": 3, "points": 500},
	{"name": "Electrify", "logs": 0, "points": 1000},
]
const SPIKE_DAMAGE := 60.0        # per log a zombie chews out of a spiked dam
const ELECTRIC_DAMAGE := 150.0    # every ELECTRIC_TICK to each zombie at an electric dam
const ELECTRIC_TICK := 2.0

# Logs and building
const MAX_LOGS := 6
const DAM_WALL_LOGS := 3
const DAM_WALL_HP := 300.0
const MAX_DAM_WALLS := 6
const DAM_WALL_CHEW_DPS := 25.0
const LOGS_PER_TREE := 2

# Lodge safe room
const SAFE_ROOM_COST := 1500
const SAFE_ROOM_LOGS := 4
const SAFE_ROOM_TIME := 30.0
const SAFE_ROOM_COOLDOWN_ROUNDS := 3

# Beaver powers (each burns blood sugar; none work under SUGAR_LOW)
const SLAM_SUGAR := 25.0
const SLAM_RADIUS := 4.0
const SLAM_DAMAGE := 150.0        # plus SLAM_DAMAGE_PER_ROUND x round
const SLAM_DAMAGE_PER_ROUND := 40.0
const TOSS_SUGAR := 10.0
const TOSS_SPEED := 18.0
const TOSS_RANGE := 25.0
const TOSS_DAMAGE := 250.0        # plus TOSS_DAMAGE_PER_ROUND x round
const TOSS_DAMAGE_PER_ROUND := 50.0
const RAGE_PER_KILL := 4.0
const RAGE_PER_STYLE_KILL := 8.0  # headshot or tail slap kills
const RAGE_TIME := 12.0
const RAGE_SUGAR_PER_SEC := 3.0
const RAGE_SCALE := 1.6
const RAGE_SPEED := 1.25

# Trees (snacks and logs)
const CHEW_TIME_BIRCH := 3.0
const CHEW_TIME_WILLOW := 5.0

# Challenge modes (title screen). Best round is saved per mode.
const MODES := {
	"normal": {"name": "Normal", "desc": "The way Dr. Heron intended."},
	"no_insulin": {"name": "Denied Coverage", "desc": "Your insurance denied all insulin. No pens."},
	"tail_only": {"name": "Tail Only", "desc": "No guns. Tail slaps do double damage."},
	"sugar_rush": {"name": "Sugar Rush", "desc": "Sugar moves twice as fast. Powers cost half. Rage fills twice as fast."},
	"one_hit": {"name": "Glass Pancreas", "desc": "One hit and you're down. No Quick Glucagon."},
}
const TAIL_ONLY_MELEE_MULT := 2.0

# Easter egg: Cure the River
const QUEST_STRIPS := [Vector3(8, 0.6, -30), Vector3(-28, 0.6, 1), Vector3(31, 0.6, -31)]
const QUEST_VALVE_TIME := 12.0
const QUEST_REWARD_POINTS := 5000

# Voice lines (text-to-speech unless assets/voice/<key>.ogg exists)
const VOICE_COOLDOWN := 4.0
