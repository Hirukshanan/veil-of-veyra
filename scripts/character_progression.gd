extends RefCounted

const KEY := "character_progression"
const INVESTIGATION := preload("res://scripts/chapter_investigation.gd")
const THRESHOLDS := [0, 100, 250, 450, 700, 1000, 1350, 1750, 2200, 2700]
const WOLVES := {0: "ch1.wolf.0", 1: "ch1.wolf.1", 3: "ch1.wolf.3", 4: "ch1.wolf.4"}
const WARG := "ch1.q08"
const FOX := "ch1.q10"
const BOAR := "ch1.q12"
const LANTERN := "ch1.q16"
const GROVE := "ch1.q19"
const BEAR := "ch1.q22"
const AWAKENING := "ch1.q23"
const WATCH := "ch1.s04"
const MOONLEAF := "ch1.s05"

# Remaining ch1.qNN and ch1.sNN IDs are reserved for their approved content.
const XP := {
	"ch1.q01": 30, "ch1.q02": 90, "ch1.q03": 55, "ch1.q04": 60, "ch1.q05": 70, "ch1.q06": 45,
	"ch1.wolf.0": 20, "ch1.wolf.1": 20, "ch1.wolf.3": 20, "ch1.wolf.4": 20,
	WARG: 130, FOX: 130, BOAR: 130, LANTERN: 55, GROVE: 65,
	BEAR: 300, AWAKENING: 175, WATCH: 70, MOONLEAF: 55,
}

static func empty() -> Dictionary:
	return {"xp": 0, "claims": []}

static func level_for(xp: int) -> int:
	var level := 1
	while level < THRESHOLDS.size() and xp >= THRESHOLDS[level]:
		level += 1
	return level

static func level_fraction(xp: int) -> float:
	var level := level_for(xp)
	if level == THRESHOLDS.size():
		return 1.0
	return inverse_lerp(THRESHOLDS[level - 1], THRESHOLDS[level], xp)

static func journal_text(xp: int) -> String:
	var level := level_for(xp)
	if level == THRESHOLDS.size():
		return "Aru · Level %d · %d XP" % [level, xp]
	return "Aru · Level %d · %d / %d XP · %d to next level" % [level, xp, THRESHOLDS[level], THRESHOLDS[level] - xp]

static func add_claim(ledger: Dictionary, id: String) -> void:
	if not XP.has(id) or id in ledger.claims:
		return
	ledger.claims.append(id)
	ledger.xp += XP[id]

static func has_milestone(world: Dictionary, id: String) -> bool:
	var quest := INVESTIGATION.quest_for_reward(id)
	if not quest.is_empty():
		return quest in world[INVESTIGATION.KEY].completed
	match id:
		WARG:
			return 2 in world.cleared and 0 in world.seal_fragments and world.has("guardian_quest")
		FOX:
			return world.get("guardian_quest", {}).get("fox_defeated", false)
		BOAR:
			return world.get("boar_defeated", false)
		LANTERN:
			return world.lantern
		GROVE:
			return world.get("ancient_grove_investigated", false)
		BEAR:
			return world.get("cursed_bear_defeated", false)
		AWAKENING:
			return world.get("lantern_awakening", false)
		WATCH:
			return world.bounty_reward
		MOONLEAF:
			return world.grove_reward
		_:
			return WOLVES.find_key(id) in world.cleared

static func valid(world: Dictionary) -> bool:
	var ledger: Variant = world.get(KEY)
	if not ledger is Dictionary or not ledger.get("xp") is int or not ledger.get("claims") is Array:
		return false
	if ledger.xp < 0 or ledger.xp > THRESHOLDS.back() or ledger.claims.size() > XP.size():
		return false
	var seen := {}
	var total := 0
	for id in ledger.claims:
		if not id is String or not XP.has(id) or seen.has(id) or not has_milestone(world, id):
			return false
		seen[id] = true
		total += XP[id]
	return total == ledger.xp

static func migrate(world: Dictionary, version: int, completed: bool) -> Dictionary:
	var ledger := empty()
	if version == 1:
		return ledger
	# v1 completion synthesized exactly these six clear IDs and a lit Lantern.
	# Later resaves could retain that signature. Finishing Ancient Grove requires
	# a still-open Chapter I, so a recorded Grove clear distinguishes that route.
	var possible_v1_resave: bool = completed and world.lantern and world.cleared.size() == 6 \
		and not world.get("ancient_grove_investigated", false)
	for id in XP:
		# No historical save records independent provenance for spawn index 2.
		if id == WARG or not INVESTIGATION.quest_for_reward(id).is_empty() or (version == 2 and id == MOONLEAF):
			continue
		if possible_v1_resave and (id == LANTERN or WOLVES.values().has(id)):
			continue
		if has_milestone(world, id):
			add_claim(ledger, id)
	return ledger
