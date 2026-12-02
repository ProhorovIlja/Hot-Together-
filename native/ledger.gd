extends RefCounted

const PATH := "user://coastal-native.json"
const CAP: int = 9000000000000000
const DAY: int = 86400
const MISSIONS := [
	{"name":"Waterfront partnership","target":Vector3(-19,0,-12),"reward":2500,"rate":600,"line":"Lucia: The first deal with both our names on it."},
	{"name":"Opening night","target":Vector3(18,0,-18),"reward":8500,"rate":2400,"line":"Jason: Nobody gets to take this away from us."},
	{"name":"A place of our own","target":Vector3(23,0,20),"reward":25000,"rate":8500,"line":"Lucia: This is only the beginning."}
]
var completed: int = 0
var cash: int = 0
var last_income: int = 0
var carry: int = 0

func income() -> int:
	var total: int = 0
	for i in range(completed):
		total += int(MISSIONS[i]["rate"])
	return total

func settle(now: int) -> int:
	if last_income == 0:
		last_income = now
		return 0
	if now <= last_income:
		return 0
	var elapsed := now-last_income
	var rate := income()
	@warning_ignore("integer_division")
	var days: int = elapsed / DAY
	var fraction := (elapsed % DAY)*rate+carry
	@warning_ignore("integer_division")
	var part: int = fraction / DAY
	carry = fraction % DAY
	var available := CAP-cash
	var payout: int = 0
	if rate>0:
		@warning_ignore("integer_division")
		var limit: int = available/rate
		payout = available if days>limit else mini(available,days*rate+part)
	cash += payout
	last_income = now
	return payout

func complete(index: int, now: int) -> bool:
	if index!=completed or index<0 or index>=MISSIONS.size():
		return false
	settle(now)
	cash=mini(CAP,cash+int(MISSIONS[index]["reward"]))
	completed+=1
	return true

func snapshot() -> Dictionary:
	return {"version":1,"completed":completed,"cash":str(cash),"last_income":str(last_income),"carry":carry}

func restore(data: Variant) -> bool:
	if not data is Dictionary or data.get("version")!=1:
		return false
	var n: Variant=data.get("completed")
	var r: Variant=data.get("carry")
	var c: Variant=data.get("cash")
	var t: Variant=data.get("last_income")
	if not (n is int or n is float) or not (r is int or r is float):
		return false
	if n<0 or n>MISSIONS.size() or n!=int(n) or r<0 or r>=DAY or r!=int(r):
		return false
	if not c is String or not t is String:
		return false
	if c.length()>16 or t.length()>16 or not c.is_valid_int() or not t.is_valid_int():
		return false
	if c.to_int()<0 or c.to_int()>CAP or t.to_int()<0:
		return false
	completed=int(n)
	carry=int(r)
	cash=c.to_int()
	last_income=t.to_int()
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
	if file==null or file.get_length()>4096:
		return false
	return restore(JSON.parse_string(file.get_as_text()))
