## Viipale 1 (SCCD integration): boot/dispatch decision is pure and testable.
## Maps startup inputs to actions without touching scene nodes.
extends SceneTree

var failures := 0


func _initialize() -> void:
	await process_frame
	var Main = load("res://scripts/main.gd")
	# SCCD -g / direct flight
	_check("auto flight", Main.resolve_boot_action("flight", false, false) == "flight")
	# SCCD -gt / tactical direct
	_check("tactical starts campaign_new_tactical", Main.resolve_boot_action("", true, false) == "campaign_new_tactical")
	_check("tactical headless still tactical", Main.resolve_boot_action("", true, true) == "campaign_new_tactical")
	# campaign
	_check("campaign new", Main.resolve_boot_action("campaign", false, false) == "campaign_new")
	_check("continue campaign", Main.resolve_boot_action("continue", false, false) == "campaign_continue")
	# menu / default
	_check("no auto shows menu", Main.resolve_boot_action("", false, false) == "menu")
	_check("headless default flies", Main.resolve_boot_action("", false, true) == "flight_default")
	# auto overrides tactical
	_check("explicit auto wins over tactical", Main.resolve_boot_action("viewer", true, false) == "viewer")
	print("boot_dispatch_test failures=", failures)
	quit(failures)


func _check(label: String, ok: bool) -> void:
	if not ok:
		failures += 1
	print("%s %s" % ["PASS" if ok else "FAIL", label])
