extends Node

const EVIDENCE_CATEGORIES := {
	"signal": {
		"name": "Signal anomaly",
		"icon": "res://assets/placeholder/icons/evidence-signal.png",
		"methods": ["signal_meter", "recorder"],
		"color": Color("#5fd6ca"),
	},
	"audio": {
		"name": "Audio anomaly",
		"icon": "res://assets/placeholder/icons/evidence-audio.png",
		"methods": ["recorder", "signal_meter"],
		"color": Color("#e8a84c"),
	},
	"visual": {
		"name": "Visual displacement",
		"icon": "res://assets/placeholder/icons/evidence-visual.png",
		"methods": ["camera", "seal"],
		"color": Color("#c45b82"),
	},
	"environmental": {
		"name": "Environmental change",
		"icon": "res://assets/placeholder/icons/evidence-memory.png",
		"methods": ["camera", "signal_meter"],
		"color": Color("#b9d6d9"),
	},
	"organic": {
		"name": "Organic trace",
		"icon": "res://assets/placeholder/icons/evidence-organic.png",
		"methods": ["seal", "signal_meter"],
		"color": Color("#94b85a"),
	},
	"memory": {
		"name": "Memory repetition",
		"icon": "res://assets/placeholder/icons/evidence-memory.png",
		"methods": ["recorder", "camera"],
		"color": Color("#d8cfb2"),
	},
	"object": {
		"name": "Object displacement",
		"icon": "res://assets/placeholder/icons/evidence-object.png",
		"methods": ["camera", "seal"],
		"color": Color("#8f4e39"),
	},
	"resident": {
		"name": "Resident behavior",
		"icon": "res://assets/placeholder/icons/evidence-audio.png",
		"methods": ["recorder", "camera"],
		"color": Color("#dbb46d"),
	},
	"structural": {
		"name": "Structural reaction",
		"icon": "res://assets/placeholder/icons/evidence-signal.png",
		"methods": ["seal", "signal_meter"],
		"color": Color("#739d91"),
	},
}

const TOOLS := [
	{
		"id": "signal_meter",
		"name": "Signal Meter",
		"short_name": "METER",
		"description": "Maps electrical and transmission irregularities.",
		"pressure_cost": 7,
		"icon": "res://assets/placeholder/icons/tool-signal-meter.png",
	},
	{
		"id": "recorder",
		"name": "Resonance Recorder",
		"short_name": "RECORDER",
		"description": "Captures repetition, impossible voices, and frequency patterns.",
		"pressure_cost": 8,
		"icon": "res://assets/placeholder/icons/tool-recorder.png",
	},
	{
		"id": "camera",
		"name": "Flash Camera",
		"short_name": "CAMERA",
		"description": "Reveals displaced shadows, reflections, and brief traces.",
		"pressure_cost": 9,
		"icon": "res://assets/placeholder/icons/tool-camera.png",
	},
	{
		"id": "seal",
		"name": "Seal Kit",
		"short_name": "SEAL KIT",
		"description": "Tests physical anchors and performs containment.",
		"pressure_cost": 6,
		"icon": "res://assets/placeholder/icons/tool-seal.png",
	},
]

const ANOMALIES := [
	{
		"id": "echo",
		"name": "The Echo",
		"concept": "A human memory repeatedly reconstructs a broken event.",
		"signature": ["audio", "environmental", "memory"],
		"behaviors": ["Repeats a short sequence.", "Returns moved objects to an earlier arrangement."],
		"anchors": [
			{"id": "photograph", "name": "Faded photograph"},
			{"id": "radio", "name": "Damaged table radio"},
			{"id": "letter", "name": "Unfinished personal letter"},
			{"id": "chair", "name": "Burn-marked chair"},
		],
		"containment_id": "restore_sequence",
		"containment_label": "Restore the missing sequence",
		"icon": "res://assets/placeholder/icons/anomaly-echo.png",
		"evidence_copy": {
			"audio": "A four-second phrase repeats backwards, always ending on the same breath.",
			"environmental": "One pocket of air is silent and twelve degrees colder than the next tile.",
			"memory": "A disturbed object returns to the exact position shown in an old photograph.",
		},
		"pressure_events": {
			30: "The lights repeat the same three flickers.",
			60: "The room briefly appears as it did years earlier.",
			85: "A resident's last sentence plays from an empty room.",
		},
	},
	{
		"id": "borrower",
		"name": "The Borrower",
		"concept": "An entity copies identity without understanding emotional meaning.",
		"signature": ["audio", "visual", "object"],
		"behaviors": ["Repeats a phrase without context.", "Copies the last person it observed."],
		"anchors": [
			{"id": "mirror", "name": "Clouded mirror"},
			{"id": "telephone", "name": "Disconnected telephone"},
			{"id": "mannequin", "name": "Shop-window mannequin"},
			{"id": "message", "name": "Recorded greeting"},
		],
		"containment_id": "expose_contradiction",
		"containment_label": "Expose the copied contradiction",
		"icon": "res://assets/placeholder/icons/anomaly-borrower.png",
		"evidence_copy": {
			"audio": "June's voice answers from a sealed room, using a phrase she never says.",
			"visual": "The reflection turns half a second before the object in front of it.",
			"object": "A copied personal item is perfect except for one emotionally important detail.",
		},
		"pressure_events": {
			30: "Your last footstep repeats from the next room.",
			60: "A second shadow points toward you.",
			85: "Your own voice asks you to open the anchor.",
		},
	},
	{
		"id": "root_signal",
		"name": "The Root Signal",
		"concept": "A buried transmission turns organic growth into an antenna network.",
		"signature": ["signal", "organic", "structural"],
		"behaviors": ["Growth bends toward powered equipment.", "Nodes pulse in a repeatable order."],
		"anchors": [
			{"id": "cable", "name": "Buried transmission cable"},
			{"id": "generator", "name": "Field generator"},
			{"id": "pump", "name": "Corroded water pump"},
			{"id": "mast", "name": "Radio mast foundation"},
		],
		"containment_id": "disable_nodes",
		"containment_label": "Disable nodes in pulse order",
		"icon": "res://assets/placeholder/icons/anomaly-root-signal.png",
		"evidence_copy": {
			"signal": "Three sharp pulses travel underground in a repeating north-east-west order.",
			"organic": "Fresh tendrils have grown copper-colored fibers around powered cables.",
			"structural": "The floor vibrates only when the nearest growth node contracts.",
		},
		"pressure_events": {
			30: "Weeds lean toward your powered tool.",
			60: "A cable trench glows in a three-beat sequence.",
			85: "Roots knit across the nearest exit.",
		},
	},
]

const LOCATIONS := [
	{
		"id": "motel",
		"name": "Vellis Roadside Motel",
		"district": "Old Road",
		"resident_id": "june",
		"resident_name": "June Calder",
		"complications": ["Intermittent power", "A traveller refuses to leave", "Rainwater enters room six"],
		"briefings": [
			"Room six keeps calling the front desk after its telephone was removed.",
			"A guest checked in twice under the same name, twenty years apart.",
			"Furniture returns to its old position whenever June closes the office.",
		],
		"palette": ["#454b48", "#725047", "#d1c4a6", "#be5b48"],
	},
	{
		"id": "farm",
		"name": "Calder Pump Farm",
		"district": "North Fields",
		"resident_id": "mara",
		"resident_name": "Mara Vellis",
		"complications": ["Animals will not enter the barn", "The pump is flooding the lower yard", "A storm is approaching"],
		"briefings": [
			"The water pump broadcasts a voice whenever the field lights switch on.",
			"New growth follows buried cable instead of sunlight.",
			"Tools left in the barn return arranged around an empty chair.",
		],
		"palette": ["#64604a", "#8b573b", "#9aae61", "#d2bd83"],
	},
	{
		"id": "radio_station",
		"name": "Relay Hill Maintenance Station",
		"district": "Relay Hill",
		"resident_id": "tom",
		"resident_name": "Tom Arlen",
		"complications": ["Tower lights are offline", "A backup generator is unstable", "Dense fog is climbing the hill"],
		"briefings": [
			"The dead transmitter has begun answering Tom's repair calls.",
			"A maintenance shadow moves when the tower light is dark.",
			"Buried lines pulse though the station has been disconnected for years.",
		],
		"palette": ["#38484c", "#22292e", "#5fd6ca", "#a94d42"],
	},
]

const RESIDENTS := {
	"mara": {
		"id": "mara", "name": "Mara Vellis", "role": "Diner owner",
		"before": "Tell me what you know, not what you fear.",
		"after": "You came back with evidence. That matters here.",
	},
	"tom": {
		"id": "tom", "name": "Tom Arlen", "role": "Radio and machinery repairer",
		"before": "Old lines remember current better than people remember promises.",
		"after": "That pulse order is part of a bigger circuit. I know it.",
	},
	"june": {
		"id": "june", "name": "June Calder", "role": "Motel clerk",
		"before": "Travellers repeat themselves. Rooms usually don't.",
		"after": "The visitor log changed while you were inside.",
	},
}

const ARTIFACTS := [
	{"id": "reversed_tape", "name": "Reversed Tape", "description": "A loop that becomes silent when played backwards.", "icon": "res://assets/placeholder/icons/artifact-1.png"},
	{"id": "warm_coin", "name": "Warm Coin", "description": "Minted in no known year; always warm on one side.", "icon": "res://assets/placeholder/icons/artifact-2.png"},
	{"id": "false_key", "name": "False Key", "description": "Fits the motel office lock but turns the wrong direction.", "icon": "res://assets/placeholder/icons/artifact-3.png"},
	{"id": "copper_root", "name": "Copper Root", "description": "Plant tissue braided around a clean copper filament.", "icon": "res://assets/placeholder/icons/artifact-4.png"},
	{"id": "still_frame", "name": "Still Frame", "description": "A photograph whose reflected doorway is never empty.", "icon": "res://assets/placeholder/icons/artifact-5.png"},
	{"id": "relay_fuse", "name": "Relay Fuse", "description": "Blown before the station was connected to the grid.", "icon": "res://assets/placeholder/icons/artifact-6.png"},
]

func get_catalog() -> Dictionary:
	return {
		"evidence_categories": EVIDENCE_CATEGORIES.duplicate(true),
		"tools": TOOLS.duplicate(true),
		"anomalies": ANOMALIES.duplicate(true),
		"locations": LOCATIONS.duplicate(true),
		"residents": RESIDENTS.duplicate(true),
		"artifacts": ARTIFACTS.duplicate(true),
	}

func find_by_id(items: Array, id: String) -> Dictionary:
	for item: Dictionary in items:
		if item.get("id", "") == id:
			return item
	return {}

func get_tool(id: String) -> Dictionary:
	return find_by_id(TOOLS, id)

func get_anomaly(id: String) -> Dictionary:
	return find_by_id(ANOMALIES, id)

func get_location(id: String) -> Dictionary:
	return find_by_id(LOCATIONS, id)
