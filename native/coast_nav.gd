extends RefCounted
# Navigation for the bounded coastal scene. Grid cells are world meters.
const LIMIT:int=36
const CLEARANCE:float=0.85
var grid:=AStarGrid2D.new()

func configure(obstacles:Array[Rect2]) -> void:
	grid.region=Rect2i(-LIMIT,-LIMIT,LIMIT*2+1,LIMIT*2+1)
	grid.cell_size=Vector2.ONE
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	for y in range(-LIMIT,LIMIT+1):
		for x in range(-LIMIT,LIMIT+1):
			var cell:=Vector2i(x,y)
			for obstacle in obstacles:
				if obstacle.grow(CLEARANCE).has_point(Vector2(cell)):
					grid.set_point_solid(cell)
					break

func nearest(point:Vector3) -> Vector2i:
	var cell:=Vector2i(clampi(roundi(point.x),-LIMIT,LIMIT),clampi(roundi(point.z),-LIMIT,LIMIT))
	if not grid.is_point_solid(cell):
		return cell
	for radius in range(1,10):
		var best:=cell
		var distance:=INF
		for y in range(maxi(-LIMIT,cell.y-radius),mini(LIMIT,cell.y+radius)+1):
			for x in range(maxi(-LIMIT,cell.x-radius),mini(LIMIT,cell.x+radius)+1):
				var candidate:=Vector2i(x,y)
				if grid.is_point_solid(candidate):
					continue
				var d:=Vector2(candidate).distance_squared_to(Vector2(point.x,point.z))
				if d<distance:
					distance=d
					best=candidate
		if distance<INF:
			return best
	return cell

func route(start_pos:Vector3,end_pos:Vector3) -> PackedVector3Array:
	var start:=nearest(start_pos)
	var end:=nearest(end_pos)
	var result:=PackedVector3Array()
	if grid.is_point_solid(start) or grid.is_point_solid(end):
		return result
	for point in grid.get_id_path(start,end):
		result.append(Vector3(point.x,0,point.y))
	return result
