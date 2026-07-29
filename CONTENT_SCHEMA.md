# Content schema

## Anomaly

`id`, `name`, `concept`, `signature[]`, `behaviors[]`, `anchors[]`, `containment_id`, `containment_label`, `pressure_events{threshold:text}`, `evidence_copy{category:text}`.

## Tool

`id`, `name`, `short_name`, `description`, `pressure_cost`, `detects[]`, `icon_cell`.

## Location

`id`, `name`, `district`, `resident_id`, `palette`, `complications[]`, `anchor_tags[]`, `prop_tags[]`, `briefing_templates[]`.

## Generated case

`generation_version`, `seed`, `case_id`, `anomaly_id`, `location_id`, `resident_id`, `complication`, `zones[]`, `entrance_zone`, `anchor`, `evidence[]`, `decoys[]`, `containment_id`, `pressure_events`, `validation`, `retry_count`, `is_fallback`.

## Save

`schema_version`, `profile_id`, `headquarters`, `residents`, `town`, `journal`, `artifacts`, `equipment`, `completed_case_ids`, `active_case`, `settings`, `daily`, `radio_fragments`, `reputation`, `research_points`.
