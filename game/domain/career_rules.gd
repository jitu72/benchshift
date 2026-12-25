class_name CareerRules
extends RefCounted

const JOBS: Dictionary = {
	"job01":{"label":"Silent Screen","fee":35,"cap":0,"bonus":0,"goal":"Arena >= 60"},
	"job02":{"label":"After Class","fee":55,"cap":30,"bonus":5,"goal":"16 GB RAM and Arena >= 60"},
	"job03":{"label":"Overnight Render","fee":85,"cap":50,"bonus":5,"goal":"Render >= 90 and peak temperature < 75"},
	"job04":{"label":"Missing Drive Link","fee":40,"cap":0,"bonus":0,"goal":"Boot and Arena >= 60"},
	"job05":{"label":"Quiet Compact Build","fee":95,"cap":360,"bonus":0,"goal":"16 GB, Render >= 60, peak CPU temperature < 60"},
	"job06":{"label":"Derated Supply","fee":110,"cap":75,"bonus":0,"goal":"Healthy supply and Arena >= 100"}
}

static func unlock_next(completed: Dictionary, reputation: int) -> String:
	if !completed.has("job01"):
		return "job01"
	if !completed.has("job02"):
		return "job02"
	if !completed.has("job03"):
		return "job03"
	if reputation >= 3:
		return "release"
	return ""

static func evaluate(job_id: String, build: Dictionary, report: Dictionary) -> String:
	if report.get("status","") != "pass":
		return "NO_PASSING_REPORT"
	var metrics: Dictionary = report.get("metrics", {})
	var score := int(metrics.get("score", 0))
	match job_id:
		"job01":
			if score < 60:
				return "GOALS_NOT_MET"
		"job02":
			var memory := 0
			for ram_id in build.get("ram", []):
				memory += int(Catalog.get_def(ram_id).get("capacity", 0))
			if memory < 16 or score < 60:
				return "GOALS_NOT_MET"
		"job03":
			if str(report.get("workload","")) != "Render":
				return "WRONG_WORKLOAD"
			if score < 90 or float(metrics.get("peak_temp", 100.0)) >= 75.0:
				return "GOALS_NOT_MET"
		"job04":
			if build.get("storage","") == [] or score < 60:
				return "GOALS_NOT_MET"
		"job05":
			var memory := 0
			for ram_id in build.get("ram", []):
				memory += int(Catalog.get_def(ram_id).get("capacity", 0))
			if memory < 16 or str(report.get("workload","")) != "Render":
				return "GOALS_NOT_MET"
			if score < 60 or float(metrics.get("peak_temp",100.0)) >= 60.0:
				return "GOALS_NOT_MET"
			if build.get("gpu","") != "":
				return "GOALS_NOT_MET"
		"job06":
			if build.get("psu","") != "psu.volt550":
				return "HEALTHY_SUPPLY_REQUIRED"
			if score < 100:
				return "GOALS_NOT_MET"
		_:
			return "UNKNOWN_JOB"
	return ""
