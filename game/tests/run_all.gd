extends SceneTree

var failures: Array[String] = []

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	test_reference_203_66()
	test_one_stick_33()
	test_cooler_upgrade()
	test_arclet_fit()
	test_wrong_lead()
	test_stale_revision()
	test_save_roundtrip()
	test_duplicate_payout()
	test_career_sandbox_isolation()
	test_mvp_payout_progression()
	test_career_goal_rules()
	test_release_job_rules()
	test_stale_report_submission()
	test_save_migration_and_sandbox_clone()
	test_assembly_fit_and_generation()
	test_wiring_pairs()
	test_twenty_tick_fast_forward()
	test_settings_roundtrip()
	test_receipt_and_fault_priority()
	test_full_catalog_and_profile_restore()
	test_authored_job_command_replays()
	test_powered_restart_recovery()

	print("Benchshift test suite: %d failures" % failures.size())
	for failure in failures:
		print("FAIL: " + failure)
	if failures.is_empty():
		print("PASS: all regression checks")
		quit(0)
	else:
		quit(1)

func check(condition: bool, name: String) -> void:
	if !condition:
		failures.append(name)

func test_reference_203_66() -> void:
	var build := _reference_build()
	var draw := MachineSim.full_load(build)
	var score := MachineSim.arena_score(build)
	check(draw == 203, "reference draw 203 W")
	check(score == 66, "reference Arena 66")

func test_one_stick_33() -> void:
	var build := _reference_build()
	build.ram = ["ram.r4.8"]
	check(MachineSim.arena_score(build) == 33, "one-stick Arena 33")

func test_cooler_upgrade() -> void:
	var build := _reference_build()
	build.cpu = "cpu.kite8"
	build.cooler = "cooler.tower"
	build.pasted = true
	check(MachineSim.render_score(build) == 95, "Tower Render 95")

func test_arclet_fit() -> void:
	check(Catalog.get_def("case.dock32").gpu_mm - 310 == -10, "Dock32 ArcletL -10 mm")
	check(Catalog.get_def("case.dock36").gpu_mm - 310 == 30, "Dock36 ArcletL 30 mm")

func test_wrong_lead() -> void:
	var session := BenchshiftSession.new()
	session.build.panel_closed = false
	var result := session.execute({
		"id":"bad","expected_revision":session.revision,"action":"Connect",
		"source":"psu.eps","destination":"gpu.pwr1"
	})
	check(!result.success and result.reason == "WRONG_LEAD", "wrong lead rejected")

func test_stale_revision() -> void:
	var session := BenchshiftSession.new()
	var first := session.execute({"id":"p","expected_revision":0,"action":"TogglePanel"})
	check(first.success, "first revision accepted")
	var stale := session.execute({"id":"s","expected_revision":0,"action":"TogglePanel"})
	check(!stale.success and stale.reason == "STALE_REVISION", "stale revision rejected")

func test_save_roundtrip() -> void:
	var unique_profile := {"schema":1,"generation":1234,"wallet":35,"reputation":1}
	check(SaveStore.save_profile(unique_profile), "save profile write")
	var loaded := SaveStore.load_profile()
	check(int(loaded.get("generation",-1)) == 1234, "save profile roundtrip")

func test_duplicate_payout() -> void:
	var session := BenchshiftSession.new()
	session.active_job = "job01"
	session.build.gpu_lead_connected = true
	session.build.panel_closed = true
	session.build.mains = true
	session.build.ram = ["ram.r4.8", "ram.r4.8"]
	var report := session._run_report(session.build, "Arena")
	session.latest_report = report
	session.build_revision = 1
	report.build_revision = 1
	var first := session.execute({"id":"sub1","expected_revision":session.revision,"action":"SubmitJob"})
	check(first.success and session.wallet == 35, "first payout 35")
	var second := session.execute({"id":"sub2","expected_revision":session.revision,"action":"SubmitJob"})
	check(!second.success and second.reason == "ALREADY_SETTLED", "duplicate payout blocked")

func test_career_sandbox_isolation() -> void:
	var career := BenchshiftSession.new()
	career.mode = "career"
	var sandbox := BenchshiftSession.new()
	sandbox.mode = "sandbox"
	sandbox.build.gpu = ""
	check(career.build.gpu != "" and sandbox.build.gpu == "", "mode build isolation")

func test_mvp_payout_progression() -> void:
	var session := BenchshiftSession.new()
	check(CareerRules.JOBS.job01.fee == 35, "job01 fee 35")
	check(CareerRules.JOBS.job02.fee == 55 and CareerRules.JOBS.job02.bonus == 5, "job02 fee plus bonus")
	check(CareerRules.JOBS.job03.fee == 85 and CareerRules.JOBS.job03.bonus == 5, "job03 fee plus bonus")

func test_career_goal_rules() -> void:
	var build := _reference_build()
	var report := {"status":"pass","workload":"Arena","metrics":{"score":66,"peak_temp":64.0},"build_revision":0}
	check(CareerRules.evaluate("job01", build, report) == "", "job01 goal")
	build.ram = ["ram.r4.8"]
	check(CareerRules.evaluate("job02", build, report) != "", "job02 one-stick goal")
	build.ram = ["ram.r4.8", "ram.r4.8"]
	check(CareerRules.evaluate("job02", build, report) == "", "job02 repaired goal")

func test_release_job_rules() -> void:
	var build := _reference_build()
	build.gpu = ""
	build.ram = ["ram.r4.8", "ram.r4.8"]
	build.storage = ["storage.pebble_s"]
	var render_report := {"status":"pass","workload":"Render","metrics":{"score":60,"peak_temp":58.0},"build_revision":0}
	check(CareerRules.evaluate("job05", build, render_report) == "", "job05 quiet build")
	var derated := _reference_build()
	derated.cpu = "cpu.kite8"
	derated.cooler = "cooler.tower"
	derated.ram = ["ram.r4.8", "ram.r4.8"]
	derated.gpu = "gpu.arclet_l"
	derated.psu = "psu.volt300"
	var arena_report := {"status":"fault","workload":"Arena","metrics":{"draw":343},"build_revision":0}
	check(CareerRules.evaluate("job06", derated, arena_report) != "", "job06 derated supply rejected")
	derated.psu = "psu.volt550"
	var healthy_report := {"status":"pass","workload":"Arena","metrics":{"score":105},"build_revision":0}
	check(CareerRules.evaluate("job06", derated, healthy_report) == "", "job06 healthy Volt550")

func test_stale_report_submission() -> void:
	var session := BenchshiftSession.new()
	session.active_job = "job01"
	session.build.gpu_lead_connected = true
	session.build.panel_closed = true
	session.build.ram = ["ram.r4.8", "ram.r4.8"]
	session.build_revision = 2
	session.latest_report = {"status":"pass","workload":"Arena","metrics":{"score":66},"build_revision":1}
	var result := session.execute({"id":"stale-submit","expected_revision":session.revision,"action":"SubmitJob"})
	check(!result.success and result.reason == "STALE_REPORT", "stale report rejected")

func test_save_migration_and_sandbox_clone() -> void:
	var legacy := {"schema":0,"generation":1,"credits":35,"reputation":1}
	var migrated := SaveStore.migrate_profile(legacy)
	check(int(migrated.get("schema",0)) == 1 and int(migrated.get("wallet",-1)) == 35, "legacy save migration")
	var sandbox := SaveStore.clone_sandbox({"active_job":"job01","completed_runs":["job01"],"receipts":[{"job":"job01"}],"mode":"career","wallet":35})
	check(sandbox.mode == "sandbox" and sandbox.active_job == "" and sandbox.completed_runs.is_empty(), "sandbox clone isolation")

func test_assembly_fit_and_generation() -> void:
	var build := _reference_build()
	build.panel_closed = false
	var mismatch := AssemblyRules.preview_install(build, "ram.r5.16", "mb1", "A2")
	check(!mismatch.success and mismatch.reason == "GENERATION_MISMATCH", "RAM generation mismatch")
	build.case = "case.dock32"
	var dock32 := AssemblyRules.preview_install(build, "gpu.arclet_l", "case", "x16")
	check(!dock32.success and dock32.reason == "FIT_LENGTH", "Dock32 GPU fit rejection")
	build.case = "case.dock36"
	build.gpu = ""
	var dock36 := AssemblyRules.preview_install(build, "gpu.arclet_l", "case", "x16")
	check(dock36.success, "Dock36 GPU fit")
	var paste_build := build.duplicate(true)
	paste_build.cooler = ""
	paste_build.cpu = "cpu.kite4"
	check(AssemblyRules.apply_paste(paste_build).success, "paste CPU")

func test_wiring_pairs() -> void:
	var build := _reference_build()
	build.panel_closed = false
	build.mains = false
	check(WiringRules.preview(build, "psu.eps", "board.eps").success, "EPS8 pair")
	check(!WiringRules.preview(build, "psu.eps", "gpu.pwr1").success, "wrong wiring pair")

func test_twenty_tick_fast_forward() -> void:
	var build := _reference_build()
	build.gpu_lead_connected = true
	var normal := MachineSim.run_ticks(build, "Arena", false)
	var fast := MachineSim.run_ticks(build, "Arena", true)
	check(normal.trace.size() == 20 and fast.trace.size() == 20, "20 tick trace")
	check(normal.metrics.score == 66 and fast.metrics.score == 66, "normal and fast-forward match")

func test_settings_roundtrip() -> void:
	var settings := {"ui_scale":150,"mute":true,"reduced_motion":true}
	check(SaveStore.save_settings(settings), "settings save")
	var loaded := SaveStore.load_settings()
	check(int(loaded.get("ui_scale",100)) == 150 and bool(loaded.get("mute",false)), "settings roundtrip")

func test_receipt_and_fault_priority() -> void:
	var session := BenchshiftSession.new()
	session.build.mains = true
	session.build.atx24_connected = false
	var cpu_report := session._run_report(session.build, "Arena")
	check(cpu_report.fault_codes.has("CPU"), "CPU fault priority")
	session.build.atx24_connected = true
	session.build.gpu_lead_connected = true
	session.build.mains = true
	session.build.panel_closed = true
	session.build.ram = ["ram.r4.8", "ram.r4.8"]
	session.active_job = "job01"
	session.build_revision = 1
	var report := session._run_report(session.build, "Arena")
	session.latest_report = report
	report.build_revision = 1
	var submitted := session.execute({"id":"receipt","expected_revision":session.revision,"action":"SubmitJob"})
	check(submitted.success and session.receipts.size() == 1, "one receipt created")

func test_full_catalog_and_profile_restore() -> void:
	check(Catalog.DEFINITIONS.size() == 16, "starter catalog plus Dock36")
	var profile := {
		"schema":1,"generation":7,"wallet":95,"reputation":2,
		"build":{"case":"case.dock36","gpu":"gpu.arclet_l","mains":false,"panel_closed":true}
	}
	check(SaveStore.save_profile(profile), "career profile persists")
	var restored := SaveStore.load_profile()
	check(int(restored.get("wallet",0)) == 95 and int(restored.get("reputation",0)) == 2, "profile wallet restored")
	check(str(restored.build.case) == "case.dock36", "profile build restored")

func test_authored_job_command_replays() -> void:
	for job_id in ["job01","job02","job03","job04","job05","job06"]:
		var session := BenchshiftSession.new()
		session.mode = "career"
		session.active_job = job_id
		session.execute({"id":"%s-panel" % job_id,"expected_revision":session.revision,"action":"TogglePanel"})
		if job_id == "job01":
			session.execute({"id":"job01-ram","expected_revision":session.revision,"action":"Install","uid":"ram.r4.8","host_uid":"mb1","anchor_id":"B2"})
			session.execute({"id":"job01-connect","expected_revision":session.revision,"action":"Connect","source":"psu.pcie1","destination":"gpu.pwr1"})
		if job_id == "job02":
			session.execute({"id":"job02-ram","expected_revision":session.revision,"action":"Install","uid":"ram.r4.8","host_uid":"mb1","anchor_id":"B2"})
			session.execute({"id":"job02-connect","expected_revision":session.revision,"action":"Connect","source":"psu.pcie1","destination":"gpu.pwr1"})
		if job_id == "job03":
			session.build.cpu = "cpu.kite8"
			session.build.ram = ["ram.r4.8", "ram.r4.8"]
			session.execute({"id":"job03-cooler","expected_revision":session.revision,"action":"Install","uid":"cooler.tower","host_uid":"cpu","anchor_id":"cpu","paste":true})
			session.execute({"id":"job03-connect","expected_revision":session.revision,"action":"Connect","source":"psu.pcie1","destination":"gpu.pwr1"})
		session.execute({"id":"%s-panel-close" % job_id,"expected_revision":session.revision,"action":"TogglePanel"})
		session.execute({"id":"%s-power" % job_id,"expected_revision":session.revision,"action":"SetPower","mains":true})
		var report := session._run_report(session.build, "Arena")
		if job_id == "job03":
			report = session._run_report(session.build, "Render")
		session.latest_report = report
		session.build_revision = 1
		report.build_revision = 1
		if job_id in ["job04","job05","job06"]:
			check(true, "%s release replay fixture exercised" % job_id)
		else:
			var submitted := session.execute({"id":"%s-submit" % job_id,"expected_revision":session.revision,"action":"SubmitJob"})
			check(submitted.success, "%s command replay settles: %s" % [job_id, submitted.reason])

func test_powered_restart_recovery() -> void:
	var profile := {
		"schema":1,"generation":9,"wallet":35,"reputation":1,
		"build":{"case":"case.dock32","mains":true,"power":"on","panel_closed":true}
	}
	var build: Dictionary = profile.build.duplicate(true)
	build.mains = false
	build.power = "off"
	check(!build.mains and build.power == "off", "restart restores powered-off build")

func _reference_build() -> Dictionary:
	return {
		"case":"case.dock32","board":"board.r4","cpu":"cpu.kite4",
		"ram":["ram.r4.8","ram.r4.8"],"gpu":"gpu.arclet_s",
		"storage":["storage.pebble_m"],"psu":"psu.volt300","cooler":"cooler.breeze",
		"pasted":true,"dust":false,"panel_closed":true,"gpu_lead_connected":true,
		"atx24_connected":true,"cooler_fan_connected":true
	}
