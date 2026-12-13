extends RefCounted

const KEY := "chapter_investigation"
const SHORE := "Q01"
const BELL := "Q02"
const BREACH := "Q03"
const ECHOES := "Q04"
const CAMP := "Q05"
const CACHE := "Q06"
const CASE := "C01"
const EVACUATION := "C02"
const ASH := "E01"
const ROPE := "E02"
const WARNING := "E03"
const FOOTING := "E04"
const SEAL_ASH := "E05"
const WATER_TALLY := "E06"
const FIRE := "E07"
const DEPARTURE := "E08"
const TREASURE := preload("res://scripts/chapter_treasure.gd")
const WESTERN_RISE := preload("res://scripts/western_rise_puzzle.gd")
const DISPATCH := WESTERN_RISE.DISPATCH_ID
const INDEX := TREASURE.EVIDENCE_ID
const LEGACY_CAMP_BEAT := 2
const EVIDENCE := {
	ASH: {"name": "Shore ash stone", "prompt": "Inspect ash stone", "text": "Black grit lies above the high-water line. The smear continues inland."},
	ROPE: {"name": "Severed rope", "prompt": "Examine severed rope", "text": "The rope has one clean diagonal cut. The loose fibers above it are dry."},
	WARNING: {"name": "Torn warning", "prompt": "Read torn warning", "text": "Warning first. Never hold the final note while the service line is open."},
	FOOTING: {"name": "Bell footing", "prompt": "Inspect bell footing", "text": "The post is sound. Bootprints turn inland together. No claw marks touch the rope."},
	SEAL_ASH: {"name": "Ash at the breach", "prompt": "Investigate broken seal", "text": "Ash crosses the fresh gap from below. The intact carved edge stays clear."},
	WATER_TALLY: {"name": "Camp water tally", "prompt": "Read camp water tally", "text": "The water tally lists three groups. Each group took a counted share."},
	FIRE: {"name": "Abandoned fire", "prompt": "Inspect abandoned camp", "text": "The fire is cold. The roots are warm. The camp gear was stacked before people left."},
	DEPARTURE: {"name": "Departure order", "prompt": "Read departure order", "text": "Neris's order. Carry the fevered first. Leave Tavin's route and the keeper key at the covered rack."},
	DISPATCH: {"name": "Warden dispatch", "prompt": "Read warden dispatch", "text": WESTERN_RISE.DISPATCH_TEXT},
	INDEX: {"name": "Outpost index", "prompt": "Read outpost index", "text": TREASURE.INDEX_TEXT},
}
const QUESTS := {
	SHORE: {"title": "The Silent Shore", "requires": [], "evidence": [ASH], "case": "", "reward": "ch1.q01"},
	BELL: {"title": "The Severed Bell", "requires": [SHORE], "evidence": [ROPE, WARNING, FOOTING], "case": CASE, "reward": "ch1.q02"},
	BREACH: {"title": "Ash on the Stone", "requires": [BELL], "evidence": [SEAL_ASH], "case": "", "reward": "ch1.q03"},
	ECHOES: {"title": "Echoes of the Lost", "requires": [BREACH], "evidence": [WATER_TALLY, FIRE], "case": "", "reward": "ch1.q04"},
	CAMP: {"title": "A Camp Without a Fight", "requires": [ECHOES], "evidence": [DEPARTURE, DISPATCH], "case": EVACUATION, "reward": "ch1.q05"},
	CACHE: {"title": "The Warden's Locked Cache", "requires": [CAMP], "evidence": [DISPATCH, INDEX], "case": "", "reward": "ch1.q06"},
}
const CASES := {
	CASE: {
		"quest": BELL,
		"evidence": [ROPE, WARNING, FOOTING],
		"question": "Why did the warning bell fall silent?",
		"answer": "cut",
		"summary": "Someone cut the rope before the final note. The tracks lead inland.",
		"next": "Follow the ash inland toward Tideseal Ruins.",
		"follow": "Follow the ash",
		"locked": "Inspect the ash stone to open this case. Earlier observations stay recorded.",
		"missing": "There is still physical evidence to check around the bell. Try a hint for the next place to look.",
		"theories": {
			"accident": {"title": "The bell failed in an accident", "feedback": "A damaged bell could fall silent, but the post is sound and the dry fibers end in a clean cut."},
			"beast": {"title": "A beast struck the bell", "feedback": "A beast could stop the bell, but the rope has no claw marks and the bootprints leave together."},
			"cut": {"title": "Someone cut the rope before the final note", "feedback": "Compare the blade cut, the warning about the final note and what the tracks tell you."},
		},
		"hints": [
			"Search the beach and the inlet just inland.",
			"Look around the bell post. Check the rope end, the pinned warning and the ground beside the footing.",
			"Compare the clean diagonal cut with the warning about the final note. Use the sound post and orderly bootprints to test the other theories.",
		],
	},
	EVACUATION: {
		"quest": CAMP,
		"evidence": [WATER_TALLY, FIRE, DEPARTURE, DISPATCH],
		"question": "Why did the Wardens leave their camp?",
		"answer": "evacuation",
		"summary": "Neris ordered the fevered carried first. The Wardens split into groups and left an index for those who followed.",
		"next": "Follow the woodland dispatch to the covered rack behind Waterfall Mountain. Look for paired cuts on the landward beam and take the key from the shelf.",
		"follow": "Follow the dispatch",
		"locked": "Finish Echoes of the Lost to open this case. Earlier observations stay recorded.",
		"missing": "Some camp or junction evidence is still missing. Try a hint for the next place to look.",
		"theories": {
			"attack": {"title": "An attack scattered the Wardens", "feedback": "The gear was stacked and the water divided into counted shares. That preparation points to an ordered departure."},
			"desertion": {"title": "The Wardens deserted the camp", "feedback": "Neris ordered the fevered carried first. The counted water and the route left at the rack show the groups were helping one another."},
			"evacuation": {"title": "The Wardens organized an evacuation", "feedback": "Link the water tally and cold fire with the departure order and the dispatch at the woodland junction."},
		},
		"hints": [
			"Follow the ash north of Tideseal Ruins to the cold fire. Approach the camp from the east.",
			"Read the water tally and departure board beside the fire. Follow the trail east to the dispatch at the woodland waymark.",
			"Compare the counted water, stacked gear, order to carry the fevered first and directions left at the junction.",
		],
	},
}

static func empty() -> Dictionary:
	return {"observed": [], "completed": [], "supported": {}}

static func active(state: Dictionary, quest: String) -> bool:
	for prerequisite in QUESTS[quest].requires:
		if prerequisite not in state.completed:
			return false
	return true

static func observed(state: Dictionary, id: String, world: Dictionary = {}) -> bool:
	match id:
		FIRE:
			# The existing camp interaction already inspected this physical fire.
			var opening: Variant = world.get("chapter_opening", 0)
			return FIRE in state.observed or (opening is int and opening >= 0 and opening <= 63 and (opening & LEGACY_CAMP_BEAT) != 0)
		DISPATCH:
			var dispatch: Variant = world.get(WESTERN_RISE.SAVE_KEY)
			return dispatch is Dictionary and dispatch.get(DISPATCH) == true
		INDEX:
			var cache: Variant = world.get(TREASURE.SAVE_KEY)
			return cache is Dictionary and cache.get(TREASURE.CACHE_ID) is int and cache.get(TREASURE.CACHE_ID) == TREASURE.Stage.INDEX_READ
		_:
			return id in state.observed

static func seal_inspected(world: Dictionary) -> bool:
	var guardians: Variant = world.get("guardian_quest")
	return guardians is Dictionary and guardians.get("investigated") == true

static func meets_objectives(state: Dictionary, quest: String, world: Dictionary = {}) -> bool:
	var entry: Dictionary = QUESTS[quest]
	if quest == BREACH and not seal_inspected(world):
		return false
	for evidence in entry.evidence:
		if not observed(state, evidence, world):
			return false
	return entry.case.is_empty() or state.supported.has(entry.case)

static func reconcile(state: Dictionary, world: Dictionary = {}) -> Array[String]:
	var closed: Array[String] = []
	for quest: String in QUESTS:
		if quest not in state.completed and active(state, quest) and meets_objectives(state, quest, world):
			state.completed.append(quest)
			closed.append(QUESTS[quest].reward)
	return closed

static func quest_for_reward(reward: String) -> String:
	for id: String in QUESTS:
		if QUESTS[id].reward == reward:
			return id
	return ""

static func same_evidence(first: Array, second: Array) -> bool:
	if first.size() != second.size():
		return false
	for id in second:
		if id not in first:
			return false
	return true

static func compare(state: Dictionary, case_id: String, theory: String, clues: Array, world: Dictionary = {}) -> String:
	if not CASES.has(case_id):
		return "Choose a case from the Journal."
	var entry: Dictionary = CASES[case_id]
	if not active(state, entry.quest):
		return entry.locked
	if state.supported.has(case_id):
		return ""
	for clue in clues:
		if clue not in entry.evidence or not observed(state, clue, world):
			return "Choose observations recorded for this case."
	if not entry.theories.has(theory):
		return "Choose a theory to test against the observations."
	if clues.is_empty():
		return "Select at least one observation to test that theory."
	for required in entry.evidence:
		if not observed(state, required, world):
			return entry.missing
	if theory != entry.answer or not same_evidence(clues, entry.evidence):
		return entry.theories[theory].feedback
	state.supported[case_id] = {"theory": theory, "evidence": entry.evidence.duplicate()}
	return ""

static func valid(state: Variant, world: Dictionary = {}) -> bool:
	if not state is Dictionary or not state.get("observed") is Array or not state.get("completed") is Array or not state.get("supported") is Dictionary:
		return false
	var seen := {}
	for id in state.observed:
		if not id is String or not EVIDENCE.has(id) or id in [DISPATCH, INDEX] or seen.has(id):
			return false
		seen[id] = true
	if SEAL_ASH in seen and not seal_inspected(world):
		return false
	for id in state.supported:
		if not CASES.has(id):
			return false
		var record: Variant = state.supported[id]
		var entry: Dictionary = CASES[id]
		if not record is Dictionary or record.get("theory") != entry.answer or not record.get("evidence") is Array:
			return false
		if not same_evidence(record.evidence, entry.evidence) or not active(state, entry.quest):
			return false
		for clue in entry.evidence:
			if not observed(state, clue, world):
				return false
	var derived: Dictionary = {"observed": state.observed, "completed": [], "supported": state.supported}
	reconcile(derived, world)
	return derived.completed == state.completed

