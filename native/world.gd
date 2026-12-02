extends Node3D
const Actor = preload("res://actor.gd")
const Ledger = preload("res://ledger.gd")
const CoastNav = preload("res://coast_nav.gd")
var ledger = Ledger.new()
var pair: Array[Actor] = []
var navigator:=CoastNav.new()
var obstacles:Array[Rect2]=[]
var follow_path:=PackedVector3Array()
var follow_goal:=Vector2i(999,999)
var follow_index:=0
var repath_time:=0.0
var mission_window:Window
var save_dialog:FileDialog
var guide:Label
var active := 0
var camera: Camera3D
var marker: Node3D
var objective: Label
var status: Label
var balance: Label
var controls: Array[Button] = []
var interaction: Button
var life_window: Window
var save_blocked := false
var message := ""

func now() -> int:
	return int(Time.get_unix_time_from_system()*1000.0)

func _ready() -> void:
	save_blocked = not ledger.load_local()
	var paid: String = ledger.settle(now())
	message = "Recovered income: $" + str(paid) if paid != "0" else "Explore together."
	if save_blocked:
		message = "Save unreadable. Existing file preserved."
	else:
		ledger.save_local()
	build_world()
	navigator.configure(obstacles)
	build_hud()
	refresh()

func box(at: Vector3, size: Vector3, tint: Color, solid := false) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 0.78
	instance.material_override = mat
	add_child(instance)
	instance.position = at
	if solid:
		var body := StaticBody3D.new()
		var col := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		col.shape = shape
		body.add_child(col)
		add_child(body)
		body.position = at
	return instance

func build_world() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var material := ProceduralSkyMaterial.new()
	material.sky_top_color = Color("#4a7caa")
	material.sky_horizon_color = Color("#ffd2ad")
	material.ground_horizon_color = Color("#b78c83")
	sky.sky_material = material
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#b3c9f3")
	env.ambient_light_energy = 0.55
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38,-40,0)
	sun.light_color = Color("#ffdfbc")
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	add_child(sun)
	box(Vector3(0,-0.5,0),Vector3(76,1,76),Color("#ccbc98"),true)
	box(Vector3(-66,-0.65,0),Vector3(56,0.2,110),Color("#348b97"))
	box(Vector3(0,0.015,0),Vector3(8,0.03,76),Color("#454857"))
	box(Vector3(0,0.018,-7),Vector3(76,0.035,7),Color("#454857"))
	for i in range(-5,6):
		box(Vector3(0,0.045,i*6.0),Vector3(0.14,0.02,2.4),Color("#e5cda0"))
	box(Vector3(-27,-0.05,-12),Vector3(20,0.1,7),Color("#a47c59"))
	building(Vector3(20,0,-25),Vector3(12,7,9),Color("#ab7181"))
	building(Vector3(24,0,26),Vector3(12,5,8),Color("#e0c3ad"))
	building(Vector3(-17,0,15),Vector3(12,4,8),Color("#d0b59b"))
	for i in range(6):
		building(Vector3(-31+i*10.0,0,-33),Vector3(7,7+i%3*3,5),Color("#8d99a7"))
	for i in range(7):
		palm(Vector3(-33,0,-27+i*8.0))
		palm(Vector3(8,0,-29+i*9.0))
	for location in [Vector3(-38,1,0),Vector3(38,1,0)]:
		box(location,Vector3(0.5,2,76),Color("#9a9f99"),true)
	for location in [Vector3(0,1,-38),Vector3(0,1,38)]:
		box(location,Vector3(76,2,0.5),Color("#9a9f99"),true)
	for i in range(2):
		var actor := Actor.new()
		add_child(actor)
		actor.position = Vector3(i*1.6,0.05,5)
		actor.setup_actor("Jason" if i==0 else "Lucia",Color("#7799a5") if i==0 else Color("#dc647d"))
		pair.append(actor)
	camera = Camera3D.new()
	add_child(camera)
	camera.position = Vector3(0,9,16)
	camera.current = true
	camera.look_at(pair[0].position+Vector3.UP)
	marker = Node3D.new()
	add_child(marker)
	var ring := MeshInstance3D.new()
	var mesh := TorusMesh.new()
	mesh.inner_radius = 1.25
	mesh.outer_radius = 1.48
	ring.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#ffbd65")
	mat.emission_enabled = true
	mat.emission = Color("#ff9354")
	ring.material_override = mat
	marker.add_child(ring)

func building(at: Vector3,size: Vector3,tint: Color) -> void:
	obstacles.append(Rect2(Vector2(at.x-size.x/2,at.z-size.z/2),Vector2(size.x,size.z)))
	box(at+Vector3(0,size.y/2,0),size,tint,true)
	box(at+Vector3(0,size.y+0.12,0),Vector3(size.x+0.5,0.24,size.z+0.5),Color("#e4d7c6"))
	for row in range(1,int(size.y/2)+1):
		for col in range(-1,2):
			box(at+Vector3(col*size.x*0.28,row*1.55,size.z/2+0.03),Vector3(1.4,0.85,0.08),Color("#39576d"))

func palm(at: Vector3) -> void:
	box(at+Vector3(0,2.2,0),Vector3(0.30,4.4,0.30),Color("#896b50"))
	for i in range(6):
		var angle := i*TAU/6.0
		var leaf := box(at+Vector3(cos(angle)*0.85,4.45,sin(angle)*0.85),Vector3(2.1,0.15,0.65),Color("#4c7855"))
		leaf.rotation.y = -angle
		leaf.rotation.z = -0.24

func make_label(parent: Control,content: String,size: int) -> Label:
	var item := Label.new()
	item.text = content
	item.add_theme_font_size_override("font_size",size)
	parent.add_child(item)
	return item

func make_button(parent: Control,content: String) -> Button:
	var item := Button.new()
	item.text = content
	item.custom_minimum_size = Vector2(108,64)
	item.focus_mode = Control.FOCUS_NONE
	parent.add_child(item)
	return item

func build_hud() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var root := Control.new()
	canvas.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var top := VBoxContainer.new()
	root.add_child(top)
	top.position = Vector2(24,16)
	balance = make_label(top,"",28)
	objective = make_label(top,"",21)
	status = make_label(top,"",18)
	guide=make_label(top,"",18)
	var movement := HBoxContainer.new()
	root.add_child(movement)
	movement.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	movement.offset_left = 20
	movement.offset_top = -88
	for caption in ["Left","Forward","Back","Right"]:
		controls.append(make_button(movement,caption))
	var actions := HBoxContainer.new()
	root.add_child(actions)
	actions.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	actions.offset_left = -300
	actions.offset_right = -20
	actions.offset_top = -88
	var swap := make_button(actions,"Switch")
	swap.pressed.connect(switch_partner)
	interaction = make_button(actions,"Together")
	interaction.pressed.connect(open_mission)
	var collect_button := make_button(top,"Collect income")
	collect_button.pressed.connect(collect_income)
	var transfer := make_button(top,"Import browser save")
	transfer.pressed.connect(open_import)
	var export_button := make_button(top,"Export shared save")
	export_button.pressed.connect(open_export)
	var life_button := make_button(top,"Empire & family")
	life_button.pressed.connect(open_life)

func switch_partner() -> void:
	ledger.settle(now())
	active = 1-active
	follow_path.clear()
	follow_goal=Vector2i(999,999)
	repath_time=0.0
	message = "Playing as " + ("Jason" if active==0 else "Lucia")
	refresh()

func refresh() -> void:
	if ledger.completed < ledger.campaign().size():
		var mission: Dictionary = ledger.campaign()[ledger.completed]
		marker.visible = true
		marker.position = Vector3(float(mission["target"][0]),0.10,float(mission["target"][1]))
		objective.text = "NEXT: "+mission["name"]+" · reach the gold marker together"
	else:
		marker.visible = false
		objective.text = "All ten partner operations complete"
	status.text = message.substr(0,150)
	var shown:String=ledger.cash
	if shown.length()>22:
		shown=shown.substr(0,8)+"… ("+str(shown.length())+" digits)"
	balance.text = "$"+shown+"  •  $"+str(ledger.income())+"/day"

func interact(choice:int=0) -> void:
	if ledger.completed >= ledger.campaign().size():
		message = "Lucia: We make a pretty good team."
	elif pair[0].position.distance_to(marker.position)>3.0 or pair[1].position.distance_to(marker.position)>3.0:
		message = "Bring both partners to the marker."
	else:
		var mission: Dictionary = ledger.campaign()[ledger.completed]
		if ledger.complete(ledger.completed,now(),choice):
			message = mission["line"]+" · "+mission["choices"][choice]["reply"]
			if not save_blocked and not ledger.save_local():
				message += " (Save failed.)"
		else:
			message = "Operation locked. Collect permanent income first."
	refresh()

func _physics_process(delta: float) -> void:
	if pair.size()!=2 or controls.size()!=4 or is_instance_valid(life_window) or is_instance_valid(mission_window) or is_instance_valid(save_dialog):
		return
	var direction := Vector3.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT) or controls[0].button_pressed:
		direction.x -= 1
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT) or controls[3].button_pressed:
		direction.x += 1
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP) or controls[1].button_pressed:
		direction.z -= 1
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN) or controls[2].button_pressed:
		direction.z += 1
	var leader = pair[active]
	var companion = pair[1-active]
	leader.walk(direction,delta)
	companion.walk(follow_direction(leader.position,companion.position,delta),delta,1.10)
	var target: Vector3 = leader.position+Vector3(0,8.5,11)
	camera.position = camera.position.lerp(target,1.0-exp(-delta*5.0))
	camera.look_at(leader.position+Vector3(0,0.9,-1))
	if ledger.completed < ledger.campaign().size():
		var distance := int(leader.position.distance_to(marker.position))
		interaction.text = "Together ("+str(distance)+"m)"
		var offset:Vector3=marker.position-leader.position
		var compass: String= "East" if offset.x>0 else "West"
		if absf(offset.z)>absf(offset.x):
			compass="North" if offset.z<0 else "South"
		guide.text="Objective: "+compass+" · "+str(distance)+"m · Partner "+str(int(companion.position.distance_to(leader.position)))+"m"
		interaction.disabled=not pair_at_marker()
	else:
		interaction.text = "Together"
		interaction.disabled=false
		guide.text="Free exploration · all paired operations completed"

func _notification(what: int) -> void:
	if not is_node_ready():
		return
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		ledger.settle(now())
		if not save_blocked:
			ledger.save_local()
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		ledger.settle(now())
		if not save_blocked:
			ledger.save_local()
		refresh()

func collect_income() -> void:
	var paid:String=ledger.settle(now())
	message="Collected $"+paid
	if not save_blocked and not ledger.save_local():
		message+=" (Save failed.)"
	refresh()

func open_import() -> void:
	if is_instance_valid(save_dialog):
		return
	var dialog:=FileDialog.new()
	save_dialog=dialog
	dialog.file_mode=FileDialog.FILE_MODE_OPEN_FILE
	dialog.access=FileDialog.ACCESS_FILESYSTEM
	dialog.add_filter("*.json","Shared browser save")
	add_child(dialog)
	dialog.file_selected.connect(func(path:String):
		var f:=FileAccess.open(path,FileAccess.READ)
		if f!=null and f.get_length()<=100000 and ledger.restore(JSON.parse_string(f.get_as_text())):
			save_blocked=false
			ledger.settle(now())
			message="Imported shared save." if ledger.save_local() else "Imported in memory; save failed."
		else:
			message="Invalid shared v5 save. Existing progress preserved."
		refresh()
		dialog.queue_free()
	)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered_ratio(0.8)

func open_export() -> void:
	if is_instance_valid(save_dialog):
		return
	var dialog:=FileDialog.new()
	save_dialog=dialog
	dialog.file_mode=FileDialog.FILE_MODE_SAVE_FILE
	dialog.access=FileDialog.ACCESS_FILESYSTEM
	dialog.add_filter("*.json","Shared save")
	dialog.current_file="hot-together-save.json"
	add_child(dialog)
	dialog.file_selected.connect(func(path:String):
		ledger.settle(now())
		if not save_blocked:
			ledger.save_local()
		var f:=FileAccess.open(path,FileAccess.WRITE)
		if f!=null:
			f.store_string(JSON.stringify(ledger.snapshot()))
			f.close()
			message="Exported shared save."
		else:
			message="Export failed."
		refresh()
		dialog.queue_free()
	)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered_ratio(0.8)

func life_action(parent:Control,title:String,enabled:bool,action:Callable) -> void:
	var item:=make_button(parent,title)
	item.disabled=not enabled
	item.pressed.connect(func():
		if action.call():
			message=ledger.state["quote"]
			if not save_blocked and not ledger.save_local():
				message+=" (Save failed.)"
		else:
			message="Requirements not met."
		refresh()
		render_life(parent)
	)

func life_heading(parent:Control,title:String) -> void:
	make_label(parent,title,24)

func render_life(parent:Control) -> void:
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()
	life_heading(parent,"Permanent wealth · $"+ledger.cash.substr(0,40)+" · $"+str(ledger.income())+"/day")
	for days in [1,7,30]:
		var n:int=days
		life_action(parent,"Advance "+str(n)+" simulated days",true,func(): return ledger.skip_days(n,now()))
	for group in ["businesses","homes","cars"]:
		life_heading(parent,group.capitalize())
		for entry in ledger.catalog["shop"][group]:
			var id:String=entry["id"]
			var category:String=group
			var owned:bool=id in ledger.state[group]
			if not owned:
				life_action(parent,entry["name"]+" · $"+str(int(entry["cost"])),Ledger.D.compare(ledger.cash,str(int(entry["cost"])))>=0,func(): return ledger.buy(category,id,now()))
			elif group=="businesses":
				var level:int=int(ledger.state["levels"].get(id,1))
				var cost:int=int(entry["cost"])*level
				life_action(parent,entry["name"]+" · level "+str(level)+( " MAX" if level==5 else " · upgrade $"+str(cost)),level<5 and Ledger.D.compare(ledger.cash,str(cost))>=0,func(): return ledger.upgrade(id,now()))
			else:
				make_label(parent,entry["name"]+" · owned",18)
	life_heading(parent,"Together with Lucia")
	var stage:int=int(ledger.state["stage"])
	if stage<4:
		life_action(parent,ledger.catalog["milestones"][stage]["name"],ledger.milestone_ready(),func(): return ledger.relationship_milestone(now()))
	else:
		make_label(parent,"Married · permanent",18)
	for entry in ledger.catalog["dates"]:
		var id:String=entry["id"]
		life_action(parent,entry["name"]+" · $"+str(int(entry["cost"])),ledger.date_ready(entry),func(): return ledger.shared_date(id,now()))
	if not ledger.state["completed"].has("legacy"):
		life_action(parent,"Beyond the skyline · requires tower and maximum bond",ledger.legacy_ready(),func(): return ledger.legacy(now()))
	life_heading(parent,"Family")
	var family:int=int(ledger.state["family"])
	if family<3:
		var names:=["One last job","A clean break","Welcome home, Tomas"]
		life_action(parent,names[family],ledger.family_ready(),func(): return ledger.family_next(now()))
	else:
		make_label(parent,"Family trust · $1,000,000/day forever",20)
		for entry in ledger.catalog["familyEvents"]:
			var id:String=entry["id"]
			life_action(parent,entry["name"],true,func(): return ledger.family_memory(id,now()))

func open_life() -> void:
	if is_instance_valid(life_window) or is_instance_valid(mission_window) or is_instance_valid(save_dialog):
		return
	ledger.settle(now())
	life_window=Window.new()
	life_window.title="Empire and family"
	life_window.size=Vector2i(850,590)
	add_child(life_window)
	var scroll:=ScrollContainer.new()
	life_window.add_child(scroll)
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var body:=VBoxContainer.new()
	body.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(body)
	life_window.close_requested.connect(func():
		life_window.queue_free()
		life_window=null
		refresh()
	)
	render_life(body)
	life_window.popup_centered()

func follow_direction(leader:Vector3,companion:Vector3,delta:float) -> Vector3:
	var gap:=leader-companion
	gap.y=0
	if gap.length()<=1.55:
		follow_path.clear()
		follow_goal=Vector2i(999,999)
		return Vector3.ZERO
	repath_time=maxf(0.0,repath_time-delta)
	var cell:=navigator.nearest(leader)
	if follow_path.is_empty() or (repath_time<=0.0 and cell!=follow_goal):
		follow_path=navigator.route(companion,leader)
		follow_goal=cell
		follow_index=0
		repath_time=0.30
	while follow_index<follow_path.size():
		var offset:=follow_path[follow_index]-companion
		offset.y=0
		if offset.length()>0.45:
			return offset.normalized()
		follow_index+=1
	# Stay put rather than pushing through a blocked wall.
	return Vector3.ZERO

func pair_at_marker() -> bool:
	return pair.size()==2 and pair[0].position.distance_to(marker.position)<=3.0 and pair[1].position.distance_to(marker.position)<=3.0

func close_mission() -> void:
	if is_instance_valid(mission_window):
		mission_window.queue_free()
		mission_window=null

func open_mission() -> void:
	if is_instance_valid(mission_window) or is_instance_valid(life_window) or is_instance_valid(save_dialog):
		return
	if ledger.completed>=ledger.campaign().size():
		interact()
		return
	if not pair_at_marker():
		message="Bring both partners to the marker."
		refresh()
		return
	ledger.settle(now())
	if not ledger.ready(ledger.completed):
		message="Operation locked. Grow permanent income first."
		refresh()
		return
	var op:Dictionary=ledger.campaign()[ledger.completed]
	var index:int=ledger.completed
	mission_window=Window.new()
	mission_window.title=op["name"]
	mission_window.size=Vector2i(800,450)
	add_child(mission_window)
	var margin:=MarginContainer.new()
	mission_window.add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge in ["left","right","top","bottom"]:
		margin.add_theme_constant_override("margin_"+edge,24)
	var body:=VBoxContainer.new()
	margin.add_child(body)
	body.add_theme_constant_override("separation",12)
	var intro:=make_label(body,op["desc"],23)
	intro.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var dialogue:=make_label(body,"Lucia: "+op["line"],20)
	dialogue.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	make_label(body,"Reward $"+str(int(op["reward"]))+" · +$"+str(int(op["rate"]))+"/day permanently",19)
	for i in range(op["choices"].size()):
		var choice:int=i
		var button:=make_button(body,op["choices"][i]["title"])
		button.pressed.connect(func():
			if ledger.completed==index and pair_at_marker():
				close_mission()
				interact(choice)
		)
	var back:=make_button(body,"Return without choosing")
	back.pressed.connect(close_mission)
	mission_window.close_requested.connect(close_mission)
	mission_window.popup_centered()
