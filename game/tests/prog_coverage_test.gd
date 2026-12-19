## PROG opcode coverage: every opcode in the player's mission data must have
## a handler in mission_vm.gd (core match, vm_global branch, action dispatch,
## or the decoded special cases 0x09 extra-arg marker / 0xa6 route data).
## An opcode outside these sets is silently ignored by the VM - this test
## makes that a failure instead. Run via Aja_Testit.ps1 or directly:
##   Godot --headless --path game --script res://tests/prog_coverage_test.gd
##   [-- --dir=C:/path/to/install]
extends SceneTree

var failures := 0

const PROG_CORE := [0x00, 0x01, 0x02, 0x03, 0x04, 0x08, 0x0f, 0x10, 0x11, 0x12,
	0x13, 0x14, 0x15, 0x20, 0x21, 0x22, 0x23, 0x24, 0x25, 0x26, 0x27, 0x28, 0x29,
	0x2a, 0x2b, 0x2c, 0x2d, 0x2e, 0x2f, 0x30, 0x31, 0x40, 0x41, 0x42, 0x43, 0x44,
	0x45, 0x46, 0x47, 0x48, 0x49, 0x4a, 0x4b, 0x4c, 0x4d, 0x4e, 0x4f, 0x50, 0x51,
	0x52, 0x53, 0x54, 0x55, 0x56, 0x80, 0x81, 0x82, 0x90, 0x91, 0x92, 0x93, 0x95,
	0x96, 0x97, 0x98, 0xa0]
const PROG_GLOBAL := [0x94, 0x99, 0xc0, 0xd0, 0xb6, 0xb7, 0xb8, 0xb9, 0xbe]
const PROG_SPECIAL := [0x09, 0xa6, 0x35, 0x38]


class Host:
	var state := {"acc": 0, "e": 0, "cond": 0}
	var actions := []

	func vm_state(_key: int) -> Dictionary:
		return state

	func vm_owner_ready(_key: int) -> bool:
		return true

	func vm_action(key: int, op: int, arg: int, extra: int) -> void:
		actions.append([key, op, arg, extra])

	func vm_action_done(_key: int) -> bool:
		return true


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	for a in OS.get_cmdline_user_args() + OS.get_cmdline_args():
		if String(a).begins_with("--dir="):
			sc.mount(String(a).substr(6))
	if not sc.is_mounted():
		sc.auto_mount()
	_check("data mounted", sc.is_mounted(), "")
	if not sc.is_mounted():
		print("prog_coverage_test failures=", failures)
		quit(failures)
		return
	var VM = load("res://scripts/game/mission_vm.gd")
	var handled := {}
	for op in PROG_CORE + PROG_GLOBAL + PROG_SPECIAL + VM.ACTIONS:
		handled[int(op)] = true
	var seen := {}
	var files := 0
	var instr := 0
	# Union: playable list (77) plus every loose MISSIONS/*.IFF (113 total).
	var names := {}
	for entry in sc.missions():
		names[entry.file] = true
	for f in sc.list("MISSIONS/", ".IFF"):
		names[f] = true
	for file in names.keys():
		var m = sc.mission(file)
		if m == null:
			continue
		files += 1
		for b in m.blocks:
			for ins in b:
				seen[int(ins[0])] = true
				instr += 1
	var unknown := []
	for op in seen.keys():
		if not handled.has(int(op)):
			unknown.append(int(op))
	unknown.sort()
	_check("every PROG opcode in data is handled by mission_vm.gd",
		unknown.is_empty(), "files=%d instr=%d unknown=%s" % [files, instr, str(unknown)])
	# 0xa6 is route data only: the VM must not dispatch it as an action.
	var h = Host.new()
	VM.run([[0xa6, 7], [0x10, 5]], 3, h)
	_check("0xa6 is a no-op in the VM (no action dispatched)", h.actions.is_empty(), str(h.actions))
	_check("execution continues after 0xa6", int(h.state.get("acc", -1)) == 5, str(h.state))
	# 0x15: ACC = ACC * (arg+1) / 32768, truncating toward zero (handler
	# 0x54c57: imul by arg+1, idiv 0x8000). 6000*6/32768 = 1.09 -> 1.
	var h2 = Host.new()
	h2.state["acc"] = 6000
	VM.run([[0x15, 5]], 4, h2)
	_check("0x15 scales ACC fixed-point", int(h2.state.get("acc", -1)) == 1, str(h2.state.get("acc")))
	h2.state["acc"] = -6000
	h2.state["pc"] = 0
	h2.state["completed"] = false
	VM.run([[0x15, 5]], 4, h2)
	_check("0x15 truncates toward zero for negatives", int(h2.state.get("acc", 0)) == -1, str(h2.state.get("acc")))
	# 0x35/0x38: jump-table no-op exit shared with 0xa6 (BASIC.IFF only).
	var h3 = Host.new()
	VM.run([[0x35, 2], [0x38, 0x4c], [0x10, 9]], 5, h3)
	_check("0x35/0x38 are no-ops", h3.actions.is_empty() and int(h3.state.get("acc", -1)) == 9, str(h3.state.get("acc")))
	# b3/b4/b5 reach the host action dispatcher like the other actions
	# (their STRIKE.EXE handlers resolve entity/SPOT targets there).
	var h4 = Host.new()
	VM.run([[0xb3, 2], [0xb4, 1], [0xb5, 3]], 6, h4)
	var ops := []
	for a in h4.actions:
		ops.append(int(a[1]))
	_check("b3/b4/b5 dispatched to host vm_action", ops == [0xb3, 0xb4, 0xb5], str(ops))
	print("prog_coverage_test failures=", failures)
	quit(failures)


func _check(label: String, ok: bool, info: String) -> void:
	if not ok:
		failures += 1
	print("%s %s %s" % ["PASS" if ok else "FAIL", label, info])
