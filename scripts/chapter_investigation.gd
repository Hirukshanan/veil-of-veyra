extends RefCounted

const KEY := "chapter_investigation"
const SHORE := "Q01"
const BELL := "Q02"
const CASE := "C01"
const ASH := "E01"
const ROPE := "E02"
const WARNING := "E03"
const FOOTING := "E04"
const EVIDENCE := {
	ASH: {"name": "Shore ash stone", "prompt": "Inspect ash stone", "text": "Black grit lies above the high-water line. The smear continues inland."},
	ROPE: {"name": "Severed rope", "prompt": "Examine severed rope", "text": "The rope has one clean diagonal cut. The loose fibers above it are dry."},
	WARNING: {"name": "Torn warning", "prompt": "Read torn warning", "text": "Warning first. Never hold the final note while the service line is open."},
	FOOTING: {"name": "Bell footing", "prompt": "Inspect bell footing", "text": "The post is sound. Bootprints turn inland together. No claw marks touch the rope."},
}
const QUESTS := {
	SHORE: {"title": "The Silent Shore", "requires": [], "evidence": [ASH], "case": "", "reward": "ch1.q01"},
	BELL: {"title": "The Severed Bell", "requires": [SHORE], "evidence": [ROPE, WARNING, FOOTING], "case": CASE, "reward": "ch1.q02"},
}
const CASES := {
	CASE: {
		"quest": BELL,
		"evidence": [ROPE, WARNING, FOOTING],
		"question": "Why did the warning bell fall silent?",
		"answer": "cut",
		"summary": "Someone cut the rope before the final note. The tracks lead inland.",
		"next": "Follow the ash inland toward Tideseal Ruins.",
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
}

static func empty() -> Dictionary:
	return {"observed": [], "completed": [], "supported": {}}

static func active(state: Dictionary, quest: String) -> bool:
	for prerequisite in QUESTS[quest].requires:
		if prerequisite not in state.completed:
			return false
	return true

static func meets_objectives(state: Dictionary, quest: String) -> bool:
	var entry: Dictionary = QUESTS[quest]
	for evidence in entry.evidence:
		if evidence not in state.observed:
			return false
	return entry.case.is_empty() or state.supported.has(entry.case)

static func reconcile(state: Dictionary) -> Array[String]:
	var closed: Array[String] = []
	for quest: String in QUESTS:
		if quest not in state.completed and active(state, quest) and meets_objectives(state, quest):
			state.completed.append(quest)
			closed.append(QUESTS[quest].reward)
	return closed

static func same_evidence(first: Array, second: Array) -> bool:
	if first.size() != second.size():
		return false
	for id in second:
		if id not in first:
			return false
	return true

static func compare(state: Dictionary, case_id: String, theory: String, clues: Array) -> String:
	if not CASES.has(case_id) or not active(state, CASES[case_id].quest):
		return "First inspect the ash stone near the shore."
	var entry: Dictionary = CASES[case_id]
	if state.supported.has(case_id):
		return ""
	for clue in clues:
		if clue not in state.observed or clue not in entry.evidence:
			return "Choose observations recorded for this case."
	if not entry.theories.has(theory):
		return "Choose a theory to test against the observations."
	if clues.is_empty():
		return "Select at least one observation to test that theory."
	for required in entry.evidence:
		if required not in state.observed:
			return "There is still physical evidence to check around the bell. Try a hint for the next place to look."
	if theory != entry.answer or not same_evidence(clues, entry.evidence):
		return entry.theories[theory].feedback
	state.supported[case_id] = {"theory": theory, "evidence": entry.evidence.duplicate()}
	return ""

static func valid(state: Variant) -> bool:
	if not state is Dictionary or not state.get("observed") is Array or not state.get("completed") is Array or not state.get("supported") is Dictionary:
		return false
	var seen := {}
	for id in state.observed:
		if not id is String or not EVIDENCE.has(id) or seen.has(id):
			return false
		seen[id] = true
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
			if clue not in state.observed:
				return false
	var derived: Dictionary = {"observed": state.observed, "completed": [], "supported": state.supported}
	reconcile(derived)
	return derived.completed == state.completed

