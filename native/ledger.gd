extends RefCounted
const D=preload("res://decimal.gd")
const PATH:="user://shared-campaign-v5.json"
const DAY:int=86400000
var catalog: Dictionary
var state: Dictionary
var completed:int=0
var cash:String="0"

func _init() -> void:
	catalog=JSON.parse_string(FileAccess.get_file_as_string("res://campaign_catalog.json"))
	state=catalog["initial"].duplicate(true)

func campaign() -> Array:
	return catalog["campaign"]

func sync() -> void:
	cash=state["wallet"]
	state["cash"]=D.projection(cash)
	state["lifetime"]=D.projection(state["earned"])
	completed=state["partnerOps"].size()

func credit(amount: String) -> void:
	state["wallet"]=D.add(state["wallet"],amount)
	state["earned"]=D.add(state["earned"],amount)
	sync()

func whole(v: Variant,lo:int,hi:int) -> bool:
	return (v is int or v is float) and v>=lo and v<=hi and v==floor(v)

func income() -> int:
	var total:int=0
	for b in catalog["businesses"]:
		if b["id"] in state["businesses"]:
			total+=int(b["income"])*(1 << (int(state["levels"].get(b["id"],1))-1))
	for m in catalog["missions"]:
		if state["completed"].has(m["id"]):
			@warning_ignore("integer_division")
			var rate:int=int(m["pay"][int(state["completed"][m["id"]])])/2
			total+=maxi(100,rate)
	for j in catalog["jobs"]:
		if j["id"] in state["farmed"]:
			total+=int(j["pay"])
	for e in catalog["episodes"]:
		if state["episodes"].get(e["id"],{}).get("done",false):
			@warning_ignore("integer_division")
			var rate:int=int(e["reward"])/2
			total+=maxi(100,rate)
	for t in catalog["tracks"]:
		var medal:int=int(state["medals"].get(t["id"],0))
		if medal>0:
			@warning_ignore("integer_division")
			var rate:int=int(t["prize"])*medal/6
			total+=maxi(100,rate)
	for op in campaign():
		if state["partnerOps"].has(op["id"]):
			total+=int(op["rate"])
	for r in catalog["routes"]:
		total+=int(r["rate"])*int(state["driveMedals"].get(r["id"],0))
	if state["family"]>=3:
		total+=1000000
	return total

func settle(now:int) -> String:
	var last:int=int(state["lastIncome"])
	if last==0:
		state["lastIncome"]=now
		return "0"
	if now<=last:
		return "0"
	var numerator:=D.add(D.mul_small(str(now-last),income()),str(int(state["carry"])))
	var split:=D.div_small(numerator,DAY)
	state["carry"]=split[1]
	state["lastIncome"]=now
	credit(split[0])
	return split[0]

func ready(index:int) -> bool:
	return index==completed and index>=0 and index<campaign().size() and D.compare(state["earned"],str(int(campaign()[index]["req"])))>=0

func complete(index:int,now:int,choice:int=0) -> bool:
	settle(now)
	if not ready(index):
		return false
	var op: Dictionary=campaign()[index]
	if choice<0 or choice>=op["choices"].size():
		return false
	# Browser's opening story prerequisite, with the original first-choice reward.
	if not state["completed"].has("start"):
		state["completed"]["start"]=0
		credit("600")
	state["partnerOps"][op["id"]]=choice
	credit(str(int(op["reward"])))
	for key in state["bonds"]:
		state["bonds"][key]=mini(100,int(state["bonds"][key])+9)
	state["quote"]=op["line"]
	state["minutes"]=mini(1000000000000,int(state["minutes"])+60)
	state["log"].push_front(op["name"]+" · "+op["choices"][choice]["reply"])
	if state["log"].size()>60:
		state["log"].resize(60)
	sync()
	return true

func snapshot() -> Dictionary:
	return state.duplicate(true)

func restore(data: Variant) -> bool:
	if not data is Dictionary or data.get("version")!=5:
		return false
	for key in catalog["initial"]:
		if not data.has(key):
			return false
	if not D.valid(data["wallet"]) or not D.valid(data["earned"]) or D.compare(data["earned"],data["wallet"])<0:
		return false
	if not whole(data["lastIncome"],0,9007199254740991) or not whole(data["carry"],0,DAY-1) or not whole(data["minutes"],480,1000000000000) or not whole(data["family"],0,3) or not whole(data["stage"],0,4):
		return false
	for key in ["completed","partnerOps","episodes","medals","driveMedals","levels","bonds","skills","garageMods"]:
		if not data[key] is Dictionary:
			return false
	for key in ["businesses","cars","homes","farmed","log","memories","awards","familyMemories"]:
		if not data[key] is Array:
			return false
	if not data["quote"] is String:
		return false
	for key in catalog["initial"]["bonds"]:
		if not whole(data["bonds"].get(key),0,100):
			return false
	var allowed: Dictionary={}
	for b in catalog["businesses"]:
		allowed[b["id"]]=true
		if b["id"] in data["businesses"] and not whole(data["levels"].get(b["id"],1),1,5):
			return false
	for id in data["businesses"]:
		if not id is String or not allowed.has(id):
			return false
	for m in catalog["missions"]:
		if data["completed"].has(m["id"]) and not whole(data["completed"][m["id"]],0,m["pay"].size()-1):
			return false
	for t in catalog["tracks"]:
		if not whole(data["medals"].get(t["id"],0),0,3):
			return false
	for r in catalog["routes"]:
		if not whole(data["driveMedals"].get(r["id"],0),0,3):
			return false
	for e in catalog["episodes"]:
		if data["episodes"].has(e["id"]):
			var p: Variant=data["episodes"][e["id"]]
			if not p is Dictionary or not p.get("picks") is Array or p["picks"].size()>e["choices"].size():
				return false
			for i in range(p["picks"].size()):
				if not whole(p["picks"][i],0,int(e["choices"][i])-1):
					return false
			if p.get("done")!=(p["picks"].size()==e["choices"].size()):
				return false
	var count:=0
	for op in campaign():
		if data["partnerOps"].has(op["id"]):
			if count!=campaign().find(op) or not whole(data["partnerOps"][op["id"]],0,op["choices"].size()-1):
				return false
			count+=1
	if count!=data["partnerOps"].size():
		return false
	state=data.duplicate(true)
	state["wallet"]=D.norm(state["wallet"])
	state["earned"]=D.norm(state["earned"])
	for key in catalog["initial"]["skills"]:
		state["skills"][key]=100
	sync()
	return true

func save_local() -> bool:
	var temp:=PATH+".tmp"
	var file:=FileAccess.open(temp,FileAccess.WRITE)
	if file==null:
		return false
	file.store_string(JSON.stringify(snapshot()))
	file.flush()
	var err:=file.get_error()
	file.close()
	if err!=OK:
		return false
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(PATH))==OK

func load_local() -> bool:
	if not FileAccess.file_exists(PATH):
		return true
	var file:=FileAccess.open(PATH,FileAccess.READ)
	if file==null or file.get_length()>100000:
		return false
	return restore(JSON.parse_string(file.get_as_text()))
