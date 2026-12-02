extends SceneTree
const Nav=preload("res://coast_nav.gd")
func _initialize() -> void:
	var nav:=Nav.new()
	var walls:Array[Rect2]=[Rect2(14,-29.5,12,9),Rect2(18,22,12,8),Rect2(-23,11,12,8)]
	for i in range(6):
		walls.append(Rect2(-34.5+i*10,-35.5,7,5))
	nav.configure(walls)
	var points:Array[Vector3]=[Vector3(0,0,5)]
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://campaign_catalog.json"))
	for mission in catalog["campaign"]:
		points.append(Vector3(mission["target"][0],0,mission["target"][1]))
	for i in range(1,points.size()):
		var goal:=nav.nearest(points[i])
		if Vector3(goal.x,0,goal.y).distance_to(points[i])>1.0 or nav.route(points[i-1],points[i]).is_empty():
			push_error("Unreachable mission "+str(i))
			quit(1)
			return
	var around:=nav.route(Vector3(-25,0,15),Vector3(-9,0,15))
	if around.size()<=16:
		push_error("Obstacle detour missing")
		quit(1)
		return
	print("10 campaign route checks and obstacle detour passed")
	quit(0)
