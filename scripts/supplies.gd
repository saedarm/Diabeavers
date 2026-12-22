class_name Supplies
extends RefCounted
## Gary's diabetes kit. Pure logic, tested headless.

const NAMES := {
	"fast_pen": "Fast-acting pen",
	"long_pen": "Long-acting pen",
	"glucose_tab": "Glucose tabs",
	"juice_box": "Juice box",
}
## What raccoons go for first.
const STEAL_ORDER := ["juice_box", "glucose_tab", "fast_pen", "long_pen"]

var counts := {}


func _init() -> void:
	counts = Tuning.START_SUPPLIES.duplicate()


func count(item: String) -> int:
	return counts.get(item, 0)


## Uses one if you have it. Returns true if it was used.
func take(item: String) -> bool:
	if count(item) <= 0:
		return false
	counts[item] -= 1
	return true


func add(item: String, n := 1) -> void:
	counts[item] = count(item) + n


## Raccoon theft. Returns the item taken, or "" if Gary has nothing.
func steal_one() -> String:
	for item in STEAL_ORDER:
		if take(item):
			return item
	return ""
