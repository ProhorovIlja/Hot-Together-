extends Node3D
const Actor = preload("res://actor.gd")
const Ledger = preload("res://ledger.gd")
var ledger = Ledger.new()
var pair: Array[CharacterBody3D] = []
var active := 0
var camera: Camera3D
var marker: Node3D
var objective: Label
var status: Label
var balance: Label
var controls: Array[Button] = []
var interaction: Button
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
	interaction.pressed.connect(func(): interact(0))
	var choice := make_button(top,"Alternative decision")
	choice.pressed.connect(func(): interact(1))
	var collect_button := make_button(top,"Collect income")
	collect_button.pressed.connect(collect_income)
	var transfer := make_button(top,"Import browser save")
	transfer.pressed.connect(open_import)
	var export_button := make_button(top,"Export shared save")
	export_button.pressed.connect(open_export)

func switch_partner() -> void:
	ledger.settle(now())
	active = 1-active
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
	status.text = message
	balance.text = "$"+str(ledger.cash)+"  •  $"+str(ledger.income())+"/day"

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
	if pair.size()!=2 or controls.size()!=4:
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
	var gap: Vector3 = leader.position-companion.position
	gap.y = 0
	companion.walk(gap.normalized() if gap.length()>1.65 else Vector3.ZERO,delta,1.10)
	var target: Vector3 = leader.position+Vector3(0,8.5,11)
	camera.position = camera.position.lerp(target,1.0-exp(-delta*5.0))
	camera.look_at(leader.position+Vector3(0,0.9,-1))
	if ledger.completed < ledger.campaign().size():
		var distance := int(leader.position.distance_to(marker.position))
		interaction.text = "Together ("+str(distance)+"m)"
	else:
		interaction.text = "Together"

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
	var dialog:=FileDialog.new()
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
	var dialog:=FileDialog.new()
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
