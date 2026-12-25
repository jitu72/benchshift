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

func _reference_build() -> Dictionary:
	return {
		"case":"case.dock32","board":"board.r4","cpu":"cpu.kite4",
		"ram":["ram.r4.8","ram.r4.8"],"gpu":"gpu.arclet_s",
		"storage":["storage.pebble_m"],"psu":"psu.volt300","cooler":"cooler.breeze",
		"pasted":true,"dust":false,"panel_closed":true,"gpu_lead_connected":true
	}
