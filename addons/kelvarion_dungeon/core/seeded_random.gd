class_name KlvSeededRandom
extends RefCounted
## A small random generator that gives the same numbers for the same seed on every
## Godot version and platform. The dungeon generators use it so a saved seed always
## rebuilds the same dungeon.
##
##     var rng := KlvSeededRandom.new(1234)
##     rng.range_int(1, 6)        # a die roll, both ends included
##     rng.chance(0.25)           # true about one time in four

var state: int = 0


func _init(p_seed: int = 0) -> void:
	seed_with(p_seed)


func seed_with(p_seed: int) -> void:
	state = p_seed * 2654435761 + 1013904223


## A whole number from 0 to 2147483647.
func next_int() -> int:
	state += 0x1E3779B97F4A7C15
	var mixed: int = state
	mixed = (mixed ^ (mixed >> 30)) * 0x3F58476D1CE4E5B9
	mixed = (mixed ^ (mixed >> 27)) * 0x14D049BB133111EB
	mixed = mixed ^ (mixed >> 31)
	return (mixed >> 16) & 0x7FFFFFFF


## A number from 0.0 up to, but not including, 1.0.
func next_float() -> float:
	return float(next_int()) / 2147483648.0


## A whole number from low to high, both included.
func range_int(low: int, high: int) -> int:
	if high <= low:
		return low
	return low + next_int() % (high - low + 1)


func chance(probability: float) -> bool:
	return next_float() < probability
