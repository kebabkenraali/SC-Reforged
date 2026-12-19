## Structured briefing: every field comes from the mission data (no
## placeholder text) and both buttons resolve the flow (continue to the
## loadout / back to the base).
extends SceneTree

# load() at run time: these scripts reference the SCData autoload, which is
# not registered yet during a const preload.
var failures := 0


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	var Briefing = load("res://scripts/ui/briefing_screen.gd")
	var Campaign = load("res://scripts/game/campaign.gd")
	var campaign = Campaign.new()
	campaign.wingman = "PRIMETIME"
	var mission = sc.mission("MISSIONS/MISN-1A.IFF")
	_check("mission parses", mission != null)
	var data: Dictionary = Briefing.build(mission, campaign)
	_check("title from mission data", String(data.title) != "")
	_check("terrain area from WRLD", String(data.area) != "")
	_check("NAV route present", data.nav.size() >= 1)
	var labels_ok := true
	for wp in data.nav:
		if String(wp.label) == "":
			labels_ok = false
	_check("every NAV point has a label", labels_ok)
	_check("later NAV legs have a distance", data.nav.size() < 2 or float(data.nav[1].leg_nm) > 0.0)
	_check("opposition listed from PART data", data.enemies.size() > 0)
	_check("friendly forces exclude the player", not data.friendlies.any(func(r): return String(r).contains("F-16DES")))
	_check("wingman from campaign state", data.wingman == "PRIMETIME")
	_check("mission messages from MSGS", data.messages.size() > 0)
	_check("NAV points carry world positions for the map",
		data.nav.all(func(wp): return wp.has("pos")))
	_check("contract shows cash context", int(data.get("cash", -999)) == int(campaign.cash))
	_check("contract shows payment note", String(data.get("payment_note", "")) != "")

	# UI flow: the route map is built from the same data and the buttons
	# resolve the awaited result.
	for want in [true, false]:
		var b = Briefing.new()
		b.setup(campaign, "MISSIONS/MISN-1A.IFF")
		root.add_child(b)
		if want:
			_check("briefing shows the NAV route map",
				b.map_view != null and b.map_view.points.size() == data.nav.size())
		var got := [null]
		b.closed.connect(func(go): got[0] = go)
		var target := "To weapon loadout" if want else "Back to base"
		for btn in b.find_children("*", "Button", true, false):
			if btn.text == target:
				btn.pressed.emit()
		await process_frame
		_check("%s -> closed(%s)" % [target, want], got[0] == want)
		b.queue_free()
		await process_frame
	print("briefing_screen_test failures=%d" % failures)
	quit(failures)


func _check(name: String, ok: bool) -> void:
	print("%s %s" % ["PASS" if ok else "FAIL", name])
	if not ok:
		failures += 1
