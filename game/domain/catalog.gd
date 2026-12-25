class_name Catalog
extends RefCounted

const DEFINITIONS: Dictionary = {
	"case.dock32": {"id":"case.dock32","category":"case","label":"Dock 32","price":50,"gpu_mm":300,"cooler_mm":155},
	"case.dock36": {"id":"case.dock36","category":"case","label":"Dock 36","price":75,"gpu_mm":340,"cooler_mm":165},
	"board.r4": {"id":"board.r4","category":"board","label":"Bay R4","price":70,"socket":"S1","memory":"R4","display":true},
	"board.r5": {"id":"board.r5","category":"board","label":"Bay R5","price":90,"socket":"S1","memory":"R5","display":true},
	"cpu.kite4": {"id":"cpu.kite4","category":"cpu","label":"Kite 4","price":90,"socket":"S1","watts":65,"cpu_score":60,"display":true},
	"cpu.kite8": {"id":"cpu.kite8","category":"cpu","label":"Kite 8","price":155,"socket":"S1","watts":105,"cpu_score":95,"display":false},
	"ram.r4.8": {"id":"ram.r4.8","category":"ram","label":"Reed 8","price":25,"generation":"R4","capacity":8,"watts":3},
	"ram.r5.16": {"id":"ram.r5.16","category":"ram","label":"Reed 16","price":45,"generation":"R5","capacity":16,"watts":3},
	"gpu.arclet_s": {"id":"gpu.arclet_s","category":"gpu","label":"Arclet S","price":120,"length":210,"watts":100,"gpu_score":70,"leads":1},
	"gpu.arclet_l": {"id":"gpu.arclet_l","category":"gpu","label":"Arclet L","price":220,"length":310,"watts":200,"gpu_score":115,"leads":2},
	"storage.pebble_m": {"id":"storage.pebble_m","category":"storage","label":"Pebble M","price":40,"kind":"M2","watts":5},
	"storage.pebble_s": {"id":"storage.pebble_s","category":"storage","label":"Pebble S","price":55,"kind":"SATA","watts":5},
	"psu.volt300": {"id":"psu.volt300","category":"psu","label":"Volt 300","price":45,"watts":300},
	"psu.volt550": {"id":"psu.volt550","category":"psu","label":"Volt 550","price":75,"watts":550},
	"cooler.breeze": {"id":"cooler.breeze","category":"cooler","label":"Breeze","price":20,"height":90,"rating":75},
	"cooler.tower": {"id":"cooler.tower","category":"cooler","label":"Tower","price":45,"height":150,"rating":140}
}

static func get_def(id: String) -> Dictionary:
	return DEFINITIONS.get(id, {})
