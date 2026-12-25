class_name WiringRules
extends RefCounted

const PAIRS: Dictionary = {
	"EPS8":{"source":"psu.eps","destination":"board.eps","family":"EPS8"},
	"ATX24":{"source":"psu.atx24","destination":"board.atx24","family":"ATX24"},
	"PCIe8":{"source":"psu.pcie1","destination":"gpu.pwr1","family":"PCIe8"},
	"CPU_FAN":{"source":"cooler.fan","destination":"board.cpu_fan","family":"CPU_FAN"},
	"SWITCH":{"source":"case.power_sw","destination":"board.f_panel","family":"POWER_SW"},
	"SATA_DATA":{"source":"board.sata_data","destination":"storage.data","family":"SATA_DATA"},
	"SATA_PWR":{"source":"psu.sata_pwr","destination":"storage.pwr","family":"SATA_PWR"}
}

static func preview(build: Dictionary, source: String, destination: String) -> Dictionary:
	if build.get("mains", false):
		return {"success":false,"reason":"MAINS_CONNECTED","related":["mains"]}
	if build.get("panel_closed", true):
		return {"success":false,"reason":"PANEL_CLOSED","related":["panel"]}
	for family in PAIRS:
		var pair: Dictionary = PAIRS[family]
		if source == pair.source and destination == pair.destination:
			if build.get("connections", {}).has(family):
				return {"success":false,"reason":"PORT_OCCUPIED","related":[family]}
			return {"success":true,"reason":"","related":[family]}
	return {"success":false,"reason":"WRONG_LEAD","related":[source,destination]}
