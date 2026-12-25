class_name MachineSim
extends RefCounted

const SIM_VERSION := "1"

static func full_load(build: Dictionary) -> int:
	var watts := 25
	if build.get("cpu","") != "":
		var cpu := Catalog.get_def(build.cpu)
		watts += int(cpu.get("watts", 0))
	if build.get("gpu","") != "":
		var gpu := Catalog.get_def(build.gpu)
		watts += int(gpu.get("watts", 0))
	for ram_id in build.get("ram", []):
		watts += int(Catalog.get_def(ram_id).get("watts", 0))
	for drive_id in build.get("storage", []):
		watts += int(Catalog.get_def(drive_id).get("watts", 0))
	if build.get("cooler","") != "":
		watts += 2
	return watts

static func arena_score(build: Dictionary) -> int:
	var cpu_def := Catalog.get_def(build.get("cpu",""))
	var gpu_def := Catalog.get_def(build.get("gpu",""))
	var gb := 0
	for ram_id in build.get("ram", []):
		gb += int(Catalog.get_def(ram_id).get("capacity", 0))
	var factor := minf(float(gb) / 16.0, 1.0)
	var gpu_score := int(gpu_def.get("gpu_score", 0))
	var cpu_score := int(cpu_def.get("cpu_score", 0))
	if build.get("gpu","") == "" and bool(cpu_def.get("display", false)):
		gpu_score = 20
	var adjusted_cpu := cpu_score
	if build.get("gpu","") != "":
		adjusted_cpu = cpu_score
	return floori((0.4 * float(adjusted_cpu) + 0.6 * float(gpu_score)) * factor)

static func render_score(build: Dictionary) -> int:
	var cpu_def := Catalog.get_def(build.get("cpu",""))
	var gb := 0
	for ram_id in build.get("ram", []):
		gb += int(Catalog.get_def(ram_id).get("capacity", 0))
	var factor := minf(float(gb) / 16.0, 1.0)
	return floori(float(cpu_def.get("cpu_score", 0)) * factor)

static func peak_temperature(build: Dictionary, workload: String) -> float:
	var cpu_def := Catalog.get_def(build.get("cpu",""))
	var cooler_def := Catalog.get_def(build.get("cooler",""))
	var cpu_watts := int(cpu_def.get("watts", 0))
	if workload == "Arena":
		cpu_watts = int(cpu_watts)
	var target := 25.0
	if cooler_def:
		target = 25.0 + 45.0 * float(cpu_watts) / float(cooler_def.get("rating", 75))
	if !build.get("pasted", false):
		target += 20.0
	if build.get("dust", false):
		target += 8.0
	if build.get("panel_closed", true):
		target -= 0.0
	else:
		target -= 3.0
	var temp := 30.0
	for i in range(20):
		temp += 0.25 * (target - temp)
		temp = snapped(temp, 0.01)
	return temp

static func run_ticks(build: Dictionary, workload: String, fast_forward: bool = false) -> Dictionary:
	var draw := full_load(build)
	var psu := Catalog.get_def(build.get("psu",""))
	if draw > int(psu.get("watts",0)):
		return {
			"status":"fault","fault_codes":["SUPPLY"],"workload":workload,
			"trace":[],"metrics":{"draw":draw,"peak_temp":30.0,"score":0,"throttle":false}
		}
	if build.get("gpu","") != "" and !build.get("gpu_lead_connected",false):
		return {
			"status":"fault","fault_codes":["VGA"],"workload":workload,
			"trace":[],"metrics":{"draw":draw,"peak_temp":30.0,"score":0,"throttle":false}
		}
	var cpu_def: Dictionary = Catalog.get_def(build.get("cpu",""))
	var cooler_def: Dictionary = Catalog.get_def(build.get("cooler",""))
	var cpu_watts := int(cpu_def.get("watts",0))
	var target := 25.0 + 45.0 * float(cpu_watts) / float(cooler_def.get("rating",75))
	if !build.get("pasted",false):
		target += 20.0
	if build.get("dust",false):
		target += 8.0
	if !build.get("panel_closed",true):
		target -= 3.0
	var temp := 30.0
	var trace: Array[Dictionary] = []
	for tick in range(20):
		temp += 0.25 * (target - temp)
		temp = snapped(temp,0.01)
		var score := arena_score(build) if workload == "Arena" else render_score(build)
		trace.append({"tick":tick + 1,"temp":temp,"draw":draw,"score":score})
	var throttle := temp >= 85.0
	var peak := temp
	var final_score := arena_score(build) if workload == "Arena" else render_score(build)
	if throttle:
		final_score = floori(float(final_score) * 0.70)
	return {
		"status":"pass","fault_codes":[],"workload":workload,"trace":trace,
		"metrics":{"draw":draw,"peak_temp":peak,"score":final_score,"throttle":throttle}
	}
