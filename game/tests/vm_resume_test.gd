## A busy owner action resumes at the same instruction instead of replaying
## completed actions at the beginning of its block.
extends SceneTree

const MissionVM = preload("res://scripts/game/mission_vm.gd")

var failures := 0


func _initialize() -> void:
	var host = TestHost.new()
	var route = [[0xa1, 1], [0xa5, 2], [0xab, 0], [0xa2, 2], [0x09, 1], [0xab, 1], [0x00, 0]]

	MissionVM.run(route, 0, host, true)
	_check("route starts with takeoff", host.action.op == 0xa1)
	host.complete_action()
	MissionVM.run(route, 0, host, true)
	_check("completed takeoff advances to A5", host.action.op == 0xa5)
	host.complete_action()
	MissionVM.run(route, 0, host, true)
	_check("completed A5 advances to landing", host.action.op == 0xa2)
	_check("A5 radio call ran once", host.messages == [[0, 0]])
	host.complete_action()
	MissionVM.run(route, 0, host, true)
	_check("completed landing returns from the block", host.actions.size() == 3 and host.action.op == 0xa2)
	_check("landing extra argument is preserved", host.action.extra == 1)
	_check("post-landing radio call ran once", host.messages == [[0, 0], [0, 1]])
	MissionVM.run(route, 0, host, true)
	_check("completed route block does not replay takeoff", host.actions.size() == 3 and host.action.op == 0xa2)
	_check("completed route block does not replay radio calls", host.messages == [[0, 0], [0, 1]])

	print("vm_resume_test failures=%d" % failures)
	quit(failures)


func _check(name: String, ok: bool) -> void:
	print("%s %s" % ["PASS" if ok else "FAIL", name])
	if not ok:
		failures += 1


class TestHost:
	var states := {}
	var action := {}
	var actions: Array = []
	var messages: Array = []
	var done := false

	func vm_state(key: int) -> Dictionary:
		if not states.has(key):
			states[key] = {"acc": 0, "e": 0, "cond": 0}
		return states[key]

	func vm_state_for_program(key: int, program_id: int) -> Dictionary:
		var state_key := "%d:%d" % [key, program_id]
		if not states.has(state_key):
			states[state_key] = {"acc": 0, "e": 0, "cond": 0}
		return states[state_key]

	func vm_owner_ready(_key: int) -> bool:
		return true

	func vm_action(_key: int, op: int, arg: int, extra := -1) -> void:
		if action.is_empty() or action.op != op or action.arg != arg:
			action = {"op": op, "arg": arg, "extra": extra}
			done = false
			actions.append([op, arg, extra])

	func vm_action_done(_key: int) -> bool:
		return done

	func vm_message(key: int, arg: int) -> void:
		messages.append([key, arg])

	func complete_action() -> void:
		done = true