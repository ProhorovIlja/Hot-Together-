extends SceneTree
const Ledger = preload("res://ledger.gd")
var failures := 0

func check(condition: bool, description: String) -> void:
	if not condition:
		failures += 1
		push_error(description)

func _initialize() -> void:
	var p = Ledger.new()
	p.settle(1000)
	check(not p.complete(1,1000),"No skipping")
	check(p.complete(0,1000),"First mission")
	check(p.cash == 2500 and p.income() == 600,"Reward and rate")
	check(not p.complete(0,1000),"Duplicate rejected")
	check(p.settle(87400) == 600,"One day earnings")
	check(p.settle(87400) == 0,"No duplicate payment")
	check(p.settle(500) == 0,"Clock rollback")
	check(p.complete(1,87400),"Second mission")
	check(p.income() == 3000,"Cumulative rate")
	var q = Ledger.new()
	check(q.restore(JSON.parse_string(JSON.stringify(p.snapshot()))),"JSON roundtrip")
	check(q.cash == p.cash and q.completed == p.completed,"Preserve state")
	check(not q.restore({"version":1}),"Reject malformed")
	quit(0 if failures == 0 else 1)
