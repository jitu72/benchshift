class_name BenchshiftSession
extends RefCounted

signal committed(command: Dictionary, revision: int)
signal rejected(reason: String)

var revision := 0
var build_revision := 0
var mode := "career"
var build := {
	"case":"case.dock32","board":"board.r4","cpu":"cpu.kite4",
	"ram":["ram.r4.8"],"gpu":"gpu.arclet_s","storage":["storage.pebble_m"],
	"psu":"psu.volt300","cooler":"cooler.breeze",
	"pasted":true,"dust":false,"panel_closed":true,
	"gpu_lead_connected":false,"mains":false,"power":"off"
	,"atx24_connected":true,"cooler_fan_connected":true
}
var history: Array[Dictionary] = []
var wallet := 0
var reputation := 0
var active_job := ""
var baseline_report: Dictionary = {}
var latest_report: Dictionary = {}
var completed_jobs: Dictionary = {}
var receipts: Array[Dictionary] = []
var settled_run_ids: Dictionary = {}

func execute(command: Dictionary) -> Dictionary:
	var expected := int(command.get("expected_revision", revision))
	if expected != revision:
		_reject("STALE_REVISION")
		return {"success":false,"reason":"STALE_REVISION"}
	var action := str(command.get("action",""))
	var candidate := build.duplicate(true)
	var reason := ""
	match action:
		"Connect":
			var wiring := WiringRules.preview(candidate, str(command.get("source","")), str(command.get("destination","")))
			if !wiring.success:
				reason = str(wiring.reason)
			elif str(command.get("source","")) == "psu.pcie1" and str(command.get("destination","")) == "gpu.pwr1":
				candidate.gpu_lead_connected = true
				if !candidate.has("connections"):
					candidate.connections = {}
				candidate.connections["PCIe8"] = {"source":"psu.pcie1","destination":"gpu.pwr1"}
		"Disconnect":
			if candidate.mains:
				reason = "MAINS_CONNECTED"
			elif command.get("destination","") == "gpu.pwr1":
				candidate.gpu_lead_connected = false
		"SetPower":
			candidate.mains = bool(command.get("mains", false))
			if candidate.mains:
				candidate.power = "on"
			else:
				candidate.power = "off"
		"TogglePanel":
			if candidate.mains:
				reason = "MAINS_CONNECTED"
			else:
				candidate.panel_closed = !candidate.panel_closed
		"Install":
			reason = _preview_install(candidate, command)
		"Remove":
			reason = _preview_remove(candidate, command)
		"RunTest":
			if candidate.mains:
				latest_report = _run_report(candidate, str(command.get("workload","Arena")))
				if baseline_report.is_empty():
					baseline_report = latest_report.duplicate(true)
			else:
				reason = "NO_MAINS"
		"SubmitJob":
			reason = _submit_job(candidate)
		"ReservePart":
			var uid := str(command.get("uid",""))
			if Catalog.get_def(uid).is_empty():
				reason = "UNKNOWN_PART"
			else:
				candidate["reserved"] = uid
		"ReturnPart":
			candidate.erase("reserved")
		"CleanExhaust":
			if candidate.mains:
				reason = "MAINS_CONNECTED"
			elif !candidate.panel_closed:
				candidate.dust = false
			else:
				reason = "PANEL_CLOSED"
		"Undo":
			if history.is_empty():
				reason = "HISTORY_EMPTY"
			else:
				candidate = history.pop_back().duplicate(true)
		"ResetJob":
			candidate = _fresh_build()
		_:
			reason = "UNKNOWN_ACTION"
	if reason != "":
		_reject(reason)
		return {"success":false,"reason":reason}
	history.append(build.duplicate(true))
	build = candidate
	revision += 1
	if action in ["Connect","Disconnect","SetPower","TogglePanel","RunTest","SubmitJob","ResetJob"]:
		if action in ["Connect","Disconnect","TogglePanel","ResetJob"]:
			build_revision += 1
			latest_report = {}
	committed.emit(command, revision)
	return {"success":true,"reason":"","revision":revision,"build_revision":build_revision}

func _reject(reason: String) -> void:
	rejected.emit(reason)

func _preview_install(candidate: Dictionary, command: Dictionary) -> String:
	var uid := str(command.get("uid",""))
	var host_uid := str(command.get("host_uid",""))
	var anchor_id := str(command.get("anchor_id",""))
	var preview := AssemblyRules.preview_install(candidate, uid, host_uid, anchor_id)
	if !preview.success:
		return str(preview.reason)
	if uid == "ram.r4.8" and candidate.ram.size() < 2:
		candidate.ram.append(uid)
		return ""
	if uid == "cooler.tower":
		candidate.cooler = uid
		candidate.pasted = bool(command.get("paste", true))
		return ""
	if uid == "gpu.arclet_l":
		var spare := int(Catalog.get_def(candidate.case).get("gpu_mm", 300)) - 310
		if spare < 0:
			return "FIT_LENGTH · Arclet L is %d mm too long for %s." % [abs(spare), Catalog.get_def(candidate.case).label]
		candidate.gpu = uid
		return ""
	if uid.begins_with("gpu."):
		candidate.gpu = uid
	elif uid.begins_with("ram."):
		candidate.ram.append(uid)
	else:
		return "UNKNOWN_PART"
	return ""

func _preview_remove(candidate: Dictionary, command: Dictionary) -> String:
	var uid := str(command.get("uid",""))
	var preview := AssemblyRules.preview_remove(candidate, uid)
	if !preview.success:
		return str(preview.reason)
	if uid.begins_with("ram.") and uid in candidate.ram:
		candidate.ram.erase(uid)
	elif uid == "cooler.breeze" or uid == "cooler.tower":
		candidate.cooler = ""
		candidate.pasted = false
	elif uid.begins_with("gpu."):
		candidate.gpu = ""
	else:
		return "REMOVAL_BLOCKED"
	return ""

func _run_report(candidate: Dictionary, workload: String) -> Dictionary:
	if !candidate.get("mains",false) or candidate.get("psu","") == "":
		return {"status":"fault","fault_codes":["SUPPLY"],"workload":workload,"build_revision":build_revision,"metrics":{}}
	if candidate.get("cpu","") == "" or candidate.get("atx24_connected",false) == false:
		return {"status":"fault","fault_codes":["CPU"],"workload":workload,"build_revision":build_revision,"metrics":{}}
	var memory_count: int = candidate.get("ram", []).size()
	if memory_count == 0:
		return {"status":"fault","fault_codes":["DRAM"],"workload":workload,"build_revision":build_revision,"metrics":{}}
	if candidate.get("cooler","") == "" or candidate.get("cooler_fan_connected",false) == false:
		return {"status":"fault","fault_codes":["COOLING"],"workload":workload,"build_revision":build_revision,"metrics":{}}
	if candidate.get("gpu_lead_connected", false) == false and candidate.gpu != "":
		return {"status":"fault","fault_codes":["VGA"],"workload":workload,"build_revision":build_revision,"metrics":{}}
	var report := MachineSim.run_ticks(candidate, workload, false)
	report["build_revision"] = build_revision
	return report

func _submit_job(candidate: Dictionary) -> String:
	if !candidate.panel_closed:
		return "PANEL_OPEN"
	var report := latest_report
	if report.get("status","") != "pass":
		return "NO_PASSING_REPORT"
	if int(report.get("build_revision",-1)) != build_revision:
		return "STALE_REPORT"
	if completed_jobs.has(active_job):
		return "ALREADY_SETTLED"
	var run_id := active_job + "-run"
	if settled_run_ids.has(run_id):
		return "ALREADY_SETTLED"
	var goal_error: String = CareerRules.evaluate(active_job, candidate, report)
	if goal_error != "":
		return goal_error
	completed_jobs[active_job] = true
	var job: Dictionary = CareerRules.JOBS.get(active_job, {})
	var fee := int(job.get("fee", 0))
	wallet += fee
	if int(job.get("cap", 0)) > 0:
		wallet += int(job.get("bonus", 0))
	reputation += 1
	settled_run_ids[run_id] = true
	receipts.append({
		"run_id":run_id,"job_id":active_job,"fee":fee,
		"wallet":wallet,"reputation":reputation,
		"baseline":baseline_report.duplicate(true),
		"final":latest_report.duplicate(true)
	})
	if receipts.size() > 50:
		receipts.pop_front()
	return ""


func _fresh_build() -> Dictionary:
	return {
		"case":"case.dock32","board":"board.r4","cpu":"cpu.kite4",
		"ram":["ram.r4.8"],"gpu":"gpu.arclet_s","storage":["storage.pebble_m"],
		"psu":"psu.volt300","cooler":"cooler.breeze",
		"pasted":true,"dust":false,"panel_closed":true,
		"gpu_lead_connected":false,"mains":false,"power":"off",
		"atx24_connected":true,"cooler_fan_connected":true
	}
