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

	check(D.subtract("1000000000000000000000","1")=="999999999999999999999","exact subtraction")
	var f=Ledger.new()
	f.settle(1000)
	check(not f.buy("homes","villa",1000),"insufficient funds")
	for i in range(f.campaign().size()):
		check(f.complete(i,1000),"campaign "+str(i))
	check(f.all_bonds(),"bond max")
	check(f.buy("homes","apartment",1000),"purchase home")
	check(not f.buy("homes","apartment",1000),"no duplicate purchase")
	check(f.buy("businesses","vending",1000),"buy business")
	var rate:int=f.income()
	check(f.upgrade("vending",1000),"upgrade")
	check(f.income()==rate+120,"income doubles")
	check(f.skip_days(30,1000),"simulated days")
	check(f.buy("businesses","tower",1000),"tower")
	for i in range(4):
		check(f.relationship_milestone(1000),"milestone "+str(i))
	check(f.legacy(1000),"legacy")
	var before:int=f.income()
	for i in range(3):
		check(f.family_next(1000),"family "+str(i))
	check(f.income()==before+1000000,"family trust")
	check(not f.family_next(1000),"no duplicate finale")
	for event in f.catalog["familyEvents"]:
		check(f.family_memory(event["id"],1000),"family memory")
	check(f.family_memory("morning",1000),"repeat family activity")
	check(f.state["familyMemories"].size()==5,"no duplicated memory")
	var restored=Ledger.new()
	check(restored.restore(JSON.parse_string(JSON.stringify(f.snapshot()))),"family save roundtrip")
	check(restored.state["family"]==3 and restored.income()==f.income(),"family income retained")
	quit(0 if failures==0 else 1)
