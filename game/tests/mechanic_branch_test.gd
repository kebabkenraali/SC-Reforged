## GAMEFLOW effect 24: mechanic's praise / scold branch.
extends SceneTree

var failures := 0

class Host:
	var conversations := []
	var music := []
	func play_music(n: int) -> void: music.append(n)
	func play_conversation(n: int) -> Dictionary:
		conversations.append(n)
		return {"accepted": true}
	func show_office_screen(_kind: String) -> void: pass


func _initialize() -> void:
	await process_frame
	var Campaign = load("res://scripts/game/campaign.gd")
	Campaign.save_path = "user://mechanic_branch_test.json"
	for case in [{"lost": 1, "want": 0xfc}, {"lost": 2, "want": 0xfd}, {"lost": 3, "want": 0xfd}]:
		var c = Campaign.new()
		var h = Host.new()
		c.host = h
		c.planes_lost_last = int(case.lost)
		c.mechanic_field = 2 if int(case.lost) >= 2 else 1
		await c.run([[0x24, 0]])
		_check("lost=%d -> conv %02x" % [case.lost, int(case.want)],
			h.conversations.size() == 1 and h.conversations[0] == int(case.want),
			str(h.conversations))
		_check("lost=%d plays music 8" % case.lost, h.music.has(8), str(h.music))
	print("mechanic_branch_test failures=", failures)
	quit(failures)


func _check(label: String, ok: bool, info: String) -> void:
	if not ok: failures += 1
	print("%s %s %s" % ["PASS" if ok else "FAIL", label, info])
