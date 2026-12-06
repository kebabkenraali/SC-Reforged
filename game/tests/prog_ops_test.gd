## Runtime checks for the remaining decoded PROG opcodes.
extends SceneTree

var failures := 0

class Host:
	var state := {"acc": 0, "e": 0, "cond": 0}
	var prepared := []
	var globals := []
	var actions := []
	func vm_state(_key: int) -> Dictionary: return state
	func vm_owner_ready(_key: int) -> bool: return true
	func vm_prepare_action(key: int, op: int, arg: int, extra: int) -> void:
		prepared.append([key, op, arg, extra])
	func vm_global(op: int, arg: int) -> void: globals.append([op, arg])
	func vm_action(key: int, op: int, arg: int, extra: int) -> void:
		actions.append([key, op, arg, extra])
	func vm_action_done(_key: int) -> bool: return true


func _initialize() -> void:
	var VM = load("res://scripts/game/mission_vm.gd")
	var code := [
		[0xb3, 2], [0xb4, 3], [0xb5, 4],
		[0xc0, 5], [0xd0, 1], [0xbe, 4],
	]
	var h = Host.new()
	VM.run(code, 7, h)
	_check("B3-B5 call vm_prepare_action", h.prepared.size() == 3,
		str(h.prepared))
	_check("C0/D0/BE call vm_global", h.globals.size() == 3, str(h.globals))
	# C0/D0/BE are engine calls routed through vm_global, not action dispatches.
	_check("B3-B5 actions dispatched", h.actions.size() == 3, str(h.actions))
	print("prog_ops_test failures=", failures)
	quit(failures)


func _check(label: String, ok: bool, info: String) -> void:
	if not ok: failures += 1
	print("%s %s %s" % ["PASS" if ok else "FAIL", label, info])
