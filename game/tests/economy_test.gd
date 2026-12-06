## Verifies the loadout/economy chain: catalog order -> campaign stock ->
## deferred report commit -> the aircraft actually carrying chosen stores.
extends SceneTree

var failures := 0


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	var Campaign = load("res://scripts/game/campaign.gd")
	var campaign = Campaign.new()
	campaign.cash = 5000
	for i in campaign.weapons.size():
		campaign.weapons[i] = 0

	# Catalog: the order moves weapons into the stock and reserves the money.
	var order: Dictionary = campaign.catalog_open()
	var rec := -1
	for i in campaign.CATALOG.size():
		if not campaign.CATALOG[i][2].is_empty():
			rec = i
			break
	_check(rec >= 0, "a catalog record gives weapons")
	var before: Array = campaign.weapons.duplicate()
	var bought: bool = campaign.catalog_buy(order, rec)
	_check(bought, "catalog_buy succeeds with cash available")
	_check(order.spent > 0 and order.avail - order.spent < order.avail, "order reserves money")
	for k in campaign.CATALOG[rec][2]:
		_check(campaign.weapons[k] > before[k], "catalog adds stock at index %d" % k)

	# Base screen: selecting a loadout must not debit stock before a report.
	var BaseScreen = load("res://scripts/ui/base_screen.gd")
	var base = BaseScreen.new()
	base.campaign = campaign
	root.add_child(base)
	for i in campaign.weapons.size():
		campaign.weapons[i] = 0
	var starter_inventory: Dictionary = base._build_inventory()
	_check(campaign.fresh_campaign and int(starter_inventory.get("AMRAAM", 0)) > 0,
		"fresh campaign receives the default-loadout fallback")
	var amraam_stock_index: int = campaign.WEAPONS.find("AMRAAM")
	campaign.weapons[amraam_stock_index] = 1
	var limited_inventory: Dictionary = base._build_inventory()
	_check(int(limited_inventory.get("AMRAAM", 0)) == 1,
		"fresh campaign preserves positive stock below the starter fallback")
	campaign.weapons[amraam_stock_index] = 0
	campaign.fresh_campaign = false
	var depleted_inventory: Dictionary = base._build_inventory()
	var inventory_empty := true
	for count in depleted_inventory.values():
		if int(count) != 0:
			inventory_empty = false
	_check(inventory_empty, "existing campaign uses depleted recorded stock without replenishment")
	var chosen := {"AMRAAM": 2, "MK82": 2}
	var ammo_idx: int = campaign.WEAPONS.find("AMRAAM")
	var bomb_idx: int = campaign.WEAPONS.find("MK82")
	campaign.weapons[ammo_idx] = 10
	campaign.weapons[bomb_idx] = 10
	base._loadout_screen = Control.new()
	base.add_child(base._loadout_screen)
	base._on_loadout_fly_requested(chosen)
	_check(campaign.weapons[ammo_idx] == 10 and campaign.weapons[bomb_idx] == 10,
		"loadout selection keeps stock until flight report")
	base.queue_free()

	# Flight scene: the pending loadout reaches the aircraft and is consumed.
	var flight = load("res://scripts/game/flight_scene.gd").new()
	flight.mission_file = "MISSIONS/MISN-1A.IFF"
	flight.campaign_mode = true
	flight.campaign = campaign
	campaign._pending_loadout = {"AMRAAM": 4}
	root.add_child(flight)
	await process_frame
	await physics_frame
	_check(flight.player != null and int(flight.player.missiles.get("AMRAAM", 0)) == 4,
		"flight carries the selected AMRAAM count")
	_check(campaign._pending_loadout == null, "flight consumes the pending loadout")
	_check(campaign.weapons[ammo_idx] == 10 and campaign.weapons[bomb_idx] == 10,
		"in-progress flight does not debit campaign stock")
	var report_result: int = campaign.apply_report({"ok": true, "regs": {0: 1},
		"weapons": {"AMRAAM": 8, "MK82": 8}})
	_check(report_result == 1 and campaign.weapons[ammo_idx] == 8 and campaign.weapons[bomb_idx] == 8,
		"completed report commits remaining stores")
	flight.queue_free()
	await process_frame

	print("economy_test failures=%d" % failures)
	quit(failures)


func _check(ok: bool, what: String) -> void:
	if not ok:
		failures += 1
		print("FAIL: ", what)
