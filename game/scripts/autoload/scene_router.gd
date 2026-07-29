extends Node

signal route_requested(route: String, payload: Dictionary)

func go(route: String, payload: Dictionary = {}) -> void:
	route_requested.emit(route, payload)
