class_name Puns
## Every joke in one place. Jokes are about Gary's situation, never about people with diabetes.

const ROUND_TITLES := [
	"Dam It All", "Gnaw or Never", "Otter Chaos", "Insulin to Injury", "Beaver Fever",
	"Carb Your Enthusiasm", "Sugar, We're Going Down", "Wood You Kindly", "The Lancet Strikes Back",
	"Lodge Complaint", "Type 2 Fast, Type 2 Furious", "Glucose Encounters", "The Tooth Hurts",
	"Hold the Dam Line", "A Rodent Awakening", "Bark Side of the Moon", "Teeth for Two",
	"Dam Good Day to Die", "Fasting and Furious", "Leaf Me Alone", "Chews Wisely",
	"Night of the Living Dam", "Dawn of the Dam", "28 Dams Later", "Shaun of the Dam",
	"Pancreas Interruptus", "Log Day's Journey Into Night", "No Country for Old Beavers",
]

const GAME_OVER := [
	"Gary's pancreas has filed for divorce.",
	"Here lies Gary. He chewed responsibly. Mostly.",
	"Cause of death: otters. Contributing factor: birch.",
	"Dr. Heron is not surprised.",
	"Gary has been dammed.",
	"Gary is now a rug in Fisherman Dale's cabin.",
	"Gary's A1C was the least of his problems.",
	"Wood you like to try again?",
]

const KILL_CALLOUTS := [
	"Otter-ly destroyed!", "Gnawed it!", "Dam straight!", "Tooth be told!",
	"Bad otter-tude!", "Sweet!", "Glucose-ing streak!", "Lodge-ic!",
]

const HURT_LINES := ["Insult to insulin!", "Ow, my everything.", "That's gonna spike."]

const PERK_JINGLES := {
	"quick_glucagon": "Quick Glucagon: for when you need a pick-me-up. Literally.",
	"juggerlog": "Juggerlog: thick hide, thicker tail.",
	"speed_insulin": "Speed Insulin: reload faster than your pancreas gives up.",
	"double_prick": "Double Prick: twice the finger sticks.",
	"stamin_dam": "Stamin-Dam: built for the long waddle.",
	"metformin_mojito": "Metformin Mojito: steady as a dam.",
	"chompy_cola": "Chompy Cola: for teeth that mean business.",
	"beaver_kick": "Beaver Kick: three weapons, no pockets. Don't ask.",
	"electric_eel": "Electric Eel-ixir: shockingly refreshing.",
}

const PERK_LIMIT := "Your pancreas can only handle 4 diet sodas."
const NO_POWER := "No power. The Diet Perk-a-Cola machine hums sadly."
const POWER_ON := "Clinic power ON. Everything is fluorescent now."
const BOX_BEAR := "A sad stuffed beaver! The Mystery Lunchbox waddles off to another room."

const POWERUP_NAMES := {
	"max_insulin": "MAX INSULIN",
	"insta_chill": "INSTA-CHILL",
	"double_dose": "DOUBLE DOSE",
	"sugar_rush": "SUGAR RUSH",
	"carpenter": "DAM GOOD CARPENTER",
	"generic_sale": "GENERIC BRAND SALE",
	"copay_refund": "COPAY REFUND",
	"chomp_machine": "CHOMP MACHINE",
	"free_sample": "FREE SAMPLE",
}
const POWERUP_LINES := {
	"max_insulin": "All weapons refilled.",
	"insta_chill": "Everything dies in one hit.",
	"double_dose": "Double points.",
	"sugar_rush": "Everything explodes. Your sugar spikes.",
	"carpenter": "Every dam rebuilt.",
	"generic_sale": "Mystery Lunchbox costs 10 points.",
	"copay_refund": "Your insurance finally paid up.",
	"chomp_machine": "Thirty seconds of unlimited teeth.",
	"free_sample": "A free Diet Perk-a-Cola. Don't tell your pancreas.",
}

const RAGE_ON := "BEAVER RAGE! Everything you slap stays slapped."
const SAFE_ROOM_ON := "The Lodge is sealed. Thirty seconds of peace. Probably."
const SAFE_ROOM_OFF := "They're through the walls. The Lodge is open again."
const TOO_LOW := "Too low to do that. Eat something first."
const UPGRADE_LINES := {
	"Mud-pack": "Mud-packed. Twice the logs, twice the smell.",
	"Spike": "Spiked. Chew on that.",
	"Electrify": "Electrified. Zombies get a little zap with every bite.",
}
const LORE := "The sugar mill upstream leaked something into the river.\nEverything in it came back wrong."
const HEADSHOT := ["Headshot!", "Brain freeze!", "Right in the noggin!"]
const TRAP_ON := "THE SUGAR GRINDER is running. Stay out of it."

## Onboarding tips, each shown once per run if tips are on.
const TIPS := {
	"dam": "Zombies chew through the dams. Hold E at one to chew logs back in (+10 each).",
	"sugar": "Moving burns blood sugar. Snack on a tree (hold E) or drink juice (X).",
	"low": "Sugar's low! Glucose tab (Z) or juice (X), quick.",
	"high": "Sugar's high! Your aim sways. A fast pen (Q) brings it down.",
	"doors": "Spend points on doors to open new rooms. More rooms, more stuff.",
	"power": "Diet Perk-a-Colas need power. The switch is in Dr. Heron's Office.",
	"box": "The Mystery Lunchbox gives a random weapon. Sometimes a wonder weapon.",
	"logs": "Chewing a tree down gives you logs. Hold G to build a dam wall anywhere (3 logs).",
	"powers": "Jump and tail slap for a TAIL SLAM. T throws a log. Powers burn blood sugar.",
	"rage": "Beaver Rage is full! Press H (Back on a controller).",
	"upgrade": "A full dam can be upgraded: press E at it. Mud, then spikes, then electric.",
}


static func pick(list: Array) -> String:
	return list[randi() % list.size()]


static func round_title(round_num: int) -> String:
	return ROUND_TITLES[(round_num - 1) % ROUND_TITLES.size()]


const QUEST := {
	"strip": "A test strip. It's... sticky. (%d/3)",
	"strips_done": "Three test strips. Dr. Heron's microscope could read these.",
	"microscope_no_power": "The microscope needs the clinic power on.",
	"microscope": "Dr. Heron: The sugar mill's syrup vat is leaking into the river. That's what's raising the dead. Shut the valve.",
	"valve_hint": "Hold E at the syrup valve in the Sugar Mill.",
	"valve_done": "The valve is shut. Something in the pond is very, very sweet. And angry.",
	"golem": "THE GLUCOSE GOLEM",
	"cured": "THE RIVER IS CURED.\nGary's pancreas has returned from vacation.",
}
## Pause-menu notes, cryptic on purpose.
const QUEST_NOTES := [
	"Something sticky is scattered around the rooms. (%d/3)",
	"Dr. Heron keeps a microscope in his office.",
	"Follow the syrup. The mill has a valve.",
	"Kill whatever came out of the pond.",
	"The river is cured. The zombies didn't get the memo.",
]
const GARY_BARKS := {
	"rage": ["Beaver rage!", "I am so mad about my diagnosis!"],
	"low": ["I need juice.", "Sugar's low, sugar's low."],
	"high": ["I feel amazing and terrible.", "Too much birch."],
	"down": ["I'm going down!", "Tell my pancreas I'm sorry."],
	"door": ["New room. More problems.", "Let's go."],
}
