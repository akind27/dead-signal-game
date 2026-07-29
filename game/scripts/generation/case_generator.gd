class_name DeadSignalCaseGenerator
extends RefCounted

const GENERATION_VERSION := 1
const MAX_RETRIES := 3
const GRID_WIDTH := 4
const GRID_HEIGHT := 3
const MIN_ZONES := 6
const MAX_ZONES := 9

var catalog: Dictionary

func _init(content_catalog: Dictionary) -> void:
	catalog = content_catalog.duplicate(true)

func generate(case_seed: int, selected_tools: Array = []) -> Dictionary:
	var failures: Array[Dictionary] = []
	for retry: int in range(MAX_RETRIES):
		var sub_seed := case_seed + retry * 104729
		var candidate := _build_case(case_seed, sub_seed)
		candidate["retry_count"] = retry
		candidate["is_fallback"] = false
		var validation := validate_case(candidate, selected_tools)
		candidate["validation"] = validation
		if validation.valid:
			return candidate
		failures.append({"seed": sub_seed, "errors": validation.errors})

	var fallback := _safe_fallback(case_seed)
	fallback["retry_count"] = MAX_RETRIES
	fallback["is_fallback"] = true
	fallback["generation_failures"] = failures
	fallback["validation"] = validate_case(fallback, selected_tools)
	return fallback

func validate_case(case_data: Dictionary, selected_tools: Array = []) -> Dictionary:
	var errors: Array[String] = []
	var zones: Array = case_data.get("zones", [])
	var edges: Array = case_data.get("edges", [])
	if zones.size() < MIN_ZONES or zones.size() > MAX_ZONES:
		errors.append("zone count outside %d-%d" % [MIN_ZONES, MAX_ZONES])

	var coord_keys: Dictionary = {}
	for zone: Dictionary in zones:
		var key := "%d:%d" % [int(zone.get("x", -1)), int(zone.get("y", -1))]
		if coord_keys.has(key):
			errors.append("duplicate zone coordinate %s" % key)
		coord_keys[key] = true
		if int(zone.get("x", -1)) < 0 or int(zone.get("x", -1)) >= GRID_WIDTH:
			errors.append("zone outside horizontal bounds")
		if int(zone.get("y", -1)) < 0 or int(zone.get("y", -1)) >= GRID_HEIGHT:
			errors.append("zone outside vertical bounds")

	var entrance := int(case_data.get("entrance_zone", -1))
	var reachable := _reachable_zones(entrance, edges)
	if reachable.size() != zones.size():
		errors.append("location graph is disconnected")

	var anchor: Dictionary = case_data.get("anchor", {})
	if not reachable.has(int(anchor.get("zone", -1))):
		errors.append("anchor zone is unreachable")

	var mandatory_categories: Array[String] = []
	for evidence: Dictionary in case_data.get("evidence", []):
		if not reachable.has(int(evidence.get("zone", -1))):
			errors.append("mandatory evidence is unreachable")
		mandatory_categories.append(str(evidence.get("category", "")))

	var anomaly := _find(catalog.anomalies, str(case_data.get("anomaly_id", "")))
	if anomaly.is_empty():
		errors.append("unknown anomaly")
	else:
		var expected: Array = anomaly.signature.duplicate()
		expected.sort()
		var actual: Array = mandatory_categories.duplicate()
		actual.sort()
		if actual != expected:
			errors.append("evidence signature contradicts selected anomaly")
		if str(case_data.get("containment_id", "")) != str(anomaly.containment_id):
			errors.append("containment protocol does not match anomaly")

	var matching_anomalies := 0
	var actual_signature: Array = mandatory_categories.duplicate()
	actual_signature.sort()
	for definition: Dictionary in catalog.anomalies:
		var signature: Array = definition.signature.duplicate()
		signature.sort()
		if signature == actual_signature:
			matching_anomalies += 1
	if matching_anomalies != 1:
		errors.append("case truth is not uniquely supported")

	var all_tool_ids: Array[String] = []
	for tool: Dictionary in catalog.tools:
		all_tool_ids.append(tool.id)
	var loadouts: Array = _three_tool_loadouts(all_tool_ids)
	if not selected_tools.is_empty():
		loadouts = [selected_tools]
	for loadout: Array in loadouts:
		var detectable := 0
		for evidence: Dictionary in case_data.get("evidence", []):
			for method: String in evidence.get("methods", []):
				if loadout.has(method):
					detectable += 1
					break
		if detectable < 2:
			errors.append("loadout %s cannot obtain enough evidence" % str(loadout))

	var estimated_actions: int = zones.size() + case_data.get("evidence", []).size() * 2 + 4
	if estimated_actions > int(case_data.get("action_budget", 30)):
		errors.append("estimated action count exceeds budget")

	return {
		"valid": errors.is_empty(),
		"errors": errors,
		"reachable_zones": reachable.size(),
		"estimated_actions": estimated_actions,
		"unique_solution": matching_anomalies == 1,
	}

func digest(case_data: Dictionary) -> String:
	var stable := case_data.duplicate(true)
	stable.erase("validation")
	return JSON.stringify(stable).sha256_text()

func _build_case(base_seed: int, sub_seed: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = sub_seed
	var anomaly: Dictionary = catalog.anomalies[rng.randi_range(0, catalog.anomalies.size() - 1)]
	var location: Dictionary = catalog.locations[rng.randi_range(0, catalog.locations.size() - 1)]
	var anchor: Dictionary = anomaly.anchors[rng.randi_range(0, anomaly.anchors.size() - 1)].duplicate(true)
	var graph := _build_graph(rng, rng.randi_range(MIN_ZONES, MAX_ZONES))
	var zones: Array = graph.zones
	var entrance_zone := 0
	var anchor_zone := _farthest_zone(zones, entrance_zone)
	anchor["zone"] = anchor_zone

	var evidence_zones: Array[int] = []
	for zone_index: int in range(zones.size()):
		if zone_index != entrance_zone and zone_index != anchor_zone:
			evidence_zones.append(zone_index)
	_shuffle(evidence_zones, rng)

	var evidence: Array[Dictionary] = []
	for index: int in range(anomaly.signature.size()):
		var category_id: String = anomaly.signature[index]
		var category: Dictionary = catalog.evidence_categories[category_id]
		var zone_id := evidence_zones[index % evidence_zones.size()]
		evidence.append({
			"id": "%s-%d" % [category_id, index],
			"category": category_id,
			"category_name": category.name,
			"zone": zone_id,
			"methods": category.methods.duplicate(),
			"text": anomaly.evidence_copy[category_id],
			"is_decoy": false,
		})
		zones[zone_id]["role"] = "evidence"

	zones[entrance_zone]["role"] = "entrance"
	zones[anchor_zone]["role"] = "anchor"
	var decoy_category := _choose_decoy_category(anomaly.signature, rng)
	var decoy_zone := rng.randi_range(0, zones.size() - 1)
	var decoy_definition: Dictionary = catalog.evidence_categories[decoy_category]
	var decoys := [{
		"id": "decoy-%s" % decoy_category,
		"category": decoy_category,
		"category_name": decoy_definition.name,
		"zone": decoy_zone,
		"methods": decoy_definition.methods.duplicate(),
		"text": "A plausible trace, but its timing does not repeat with the main event.",
		"is_decoy": true,
	}]

	var complication: String = location.complications[rng.randi_range(0, location.complications.size() - 1)]
	var briefing: String = location.briefings[rng.randi_range(0, location.briefings.size() - 1)]
	return {
		"generation_version": GENERATION_VERSION,
		"seed": base_seed,
		"sub_seed": sub_seed,
		"case_id": "%s-%08X" % [location.id, base_seed & 0xFFFFFFFF],
		"anomaly_id": anomaly.id,
		"anomaly_name": anomaly.name,
		"location_id": location.id,
		"location_name": location.name,
		"district": location.district,
		"resident_id": location.resident_id,
		"resident_name": location.resident_name,
		"briefing": briefing,
		"complication": complication,
		"complexity": "MODERATE" if zones.size() <= 7 else "ELEVATED",
		"zones": zones,
		"edges": graph.edges,
		"entrance_zone": entrance_zone,
		"anchor": anchor,
		"evidence": evidence,
		"decoys": decoys,
		"containment_id": anomaly.containment_id,
		"containment_label": anomaly.containment_label,
		"pressure_events": anomaly.pressure_events.duplicate(true),
		"action_budget": 30,
		"artifact_index": rng.randi_range(0, catalog.artifacts.size() - 1),
	}

func _build_graph(rng: RandomNumberGenerator, desired_count: int) -> Dictionary:
	var coords: Array[Vector2i] = [Vector2i(0, 1)]
	var attempts := 0
	var directions := [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT]
	while coords.size() < desired_count and attempts < 160:
		attempts += 1
		var origin: Vector2i = coords[rng.randi_range(0, coords.size() - 1)]
		var candidate: Vector2i = origin + directions[rng.randi_range(0, directions.size() - 1)]
		if candidate.x < 0 or candidate.x >= GRID_WIDTH or candidate.y < 0 or candidate.y >= GRID_HEIGHT:
			continue
		if coords.has(candidate):
			continue
		coords.append(candidate)

	if coords.size() < desired_count:
		for y: int in range(GRID_HEIGHT):
			for x: int in range(GRID_WIDTH):
				var candidate := Vector2i(x, y)
				if coords.size() >= desired_count:
					break
				if coords.has(candidate):
					continue
				for existing: Vector2i in coords:
					if abs(existing.x - candidate.x) + abs(existing.y - candidate.y) == 1:
						coords.append(candidate)
						break

	var zones: Array[Dictionary] = []
	for index: int in range(coords.size()):
		var coord := coords[index]
		zones.append({
			"id": index,
			"x": coord.x,
			"y": coord.y,
			"role": "story" if index % 3 == 0 else "navigation",
			"module_variant": rng.randi_range(0, 7),
		})

	var edges: Array[Array] = []
	for i: int in range(coords.size()):
		for j: int in range(i + 1, coords.size()):
			if abs(coords[i].x - coords[j].x) + abs(coords[i].y - coords[j].y) == 1:
				edges.append([i, j])
	return {"zones": zones, "edges": edges}

func _farthest_zone(zones: Array, start_index: int) -> int:
	var start: Dictionary = zones[start_index]
	var farthest := start_index
	var best_distance := -1
	for zone: Dictionary in zones:
		var distance: int = abs(int(zone.x) - int(start.x)) + abs(int(zone.y) - int(start.y))
		if distance > best_distance:
			best_distance = distance
			farthest = int(zone.id)
	return farthest

func _reachable_zones(start: int, edges: Array) -> Array[int]:
	if start < 0:
		return []
	var visited: Array[int] = [start]
	var queue: Array[int] = [start]
	while not queue.is_empty():
		var current: int = queue.pop_front()
		for edge: Array in edges:
			if edge.size() != 2:
				continue
			var neighbor := -1
			if int(edge[0]) == current:
				neighbor = int(edge[1])
			elif int(edge[1]) == current:
				neighbor = int(edge[0])
			if neighbor >= 0 and not visited.has(neighbor):
				visited.append(neighbor)
				queue.append(neighbor)
	return visited

func _choose_decoy_category(signature: Array, rng: RandomNumberGenerator) -> String:
	var candidates: Array[String] = []
	for category_id: String in catalog.evidence_categories:
		if not signature.has(category_id):
			candidates.append(category_id)
	candidates.sort()
	return candidates[rng.randi_range(0, candidates.size() - 1)]

func _three_tool_loadouts(tool_ids: Array[String]) -> Array:
	var loadouts: Array = []
	for omitted: String in tool_ids:
		var loadout: Array[String] = []
		for tool_id: String in tool_ids:
			if tool_id != omitted:
				loadout.append(tool_id)
		loadouts.append(loadout)
	return loadouts

func _shuffle(items: Array, rng: RandomNumberGenerator) -> void:
	for i: int in range(items.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var temp: Variant = items[i]
		items[i] = items[j]
		items[j] = temp

func _find(items: Array, id: String) -> Dictionary:
	for item: Dictionary in items:
		if str(item.get("id", "")) == id:
			return item
	return {}

func _safe_fallback(base_seed: int) -> Dictionary:
	var fallback := _build_case(base_seed, 4815162342)
	fallback["case_id"] = "fallback-%08X" % (base_seed & 0xFFFFFFFF)
	fallback["location_id"] = "radio_station"
	fallback["location_name"] = "Relay Hill Maintenance Station"
	fallback["district"] = "Relay Hill"
	fallback["resident_id"] = "tom"
	fallback["resident_name"] = "Tom Arlen"
	return fallback
