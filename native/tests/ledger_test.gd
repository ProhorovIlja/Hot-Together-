extends SceneTree
const D=preload("res://decimal.gd")
const Ledger=preload("res://ledger.gd")
var failures:=0
func check(condition:bool,description:String) -> void:
	if not condition:
		failures+=1
		push_error(description)

func _initialize() -> void:
	check(D.add("999999999999999999999","1")=="1000000000000000000000","exact addition")
	check(D.mul_small("999999999999999999999",600)=="599999999999999999999400","exact multiplication")
	check(D.div_small("86400000000000000000001",86400000)==["1000000000000000",1],"exact division")
	var p=Ledger.new()
	p.settle(1000)
	check(not p.complete(1,1000),"no skipping")
	check(p.complete(0,1000),"first paired mission")
	check(p.cash=="2600" and p.income()==900,"opening reward and cumulative rate")
	check(p.settle(86401000)=="900","elapsed income")
	check(p.settle(86401000)=="0","duplicate rejected")
	check(p.settle(500)=="0","rollback")
	check(not p.complete(0,86401000),"no duplicate reward")
	var q=Ledger.new()
	check(q.restore(JSON.parse_string(JSON.stringify(p.snapshot()))),"shared save roundtrip")
	check(q.cash==p.cash and q.completed==1,"preserved state")
	check(not q.restore({"version":5}),"reject invalid")
	quit(0 if failures==0 else 1)
