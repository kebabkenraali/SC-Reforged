extends SceneTree

func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted(): sc.auto_mount()
	var Campaign = load("res://scripts/game/campaign.gd")
	var Art = load("res://scripts/core/art.gd")
	Art.set_active("tactical")
	var c = Campaign.new()
	c.tactical = true
	c.stage = 0
	c.screen = 13
	var BaseScreen = load("res://scripts/ui/base_screen.gd")
	var b = BaseScreen.new()
	b.campaign = c
	root.get_viewport().add_child(b)
	for i in 6:
		await process_frame
	var img: Image = root.get_viewport().get_texture().get_image()
	var path := ProjectSettings.globalize_path("res://../shots/tactical_office_fixed.png")
	img.save_png(path)
	print("saved ", path)
	quit(0)
