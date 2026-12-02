extends CharacterBody3D

var visual: Node3D
var legs: Array[Node3D]=[]
var arms:Array[Node3D]=[]
var phase:=0.0

func setup_actor(title: String,tint: Color) -> void:
	var collider:=CollisionShape3D.new()
	var shape:=CapsuleShape3D.new()
	shape.radius=0.28
	shape.height=1.65
	collider.shape=shape
	collider.position.y=0.825
	add_child(collider)
	collision_layer=2
	collision_mask=1
	visual=Node3D.new()
	add_child(visual)
	part(visual,Vector3(0,1.18,0),Vector3(0.48,0.60,0.30),tint)
	part(visual,Vector3(0,1.63,0),Vector3(0.29,0.31,0.29),Color("#bc896d"))
	part(visual,Vector3(0,1.79,0),Vector3(0.31,0.13,0.30),Color("#40302a"))
	for side in [-1,1]:
		var leg:=Node3D.new()
		visual.add_child(leg)
		leg.position=Vector3(side*0.13,0.88,0)
		part(leg,Vector3(0,-0.36,0),Vector3(0.20,0.72,0.22),Color("#26394a"))
		part(leg,Vector3(0,-0.77,-0.055),Vector3(0.23,0.17,0.34),Color("#202027"))
		legs.append(leg)
		var arm:=Node3D.new()
		visual.add_child(arm)
		arm.position=Vector3(side*0.32,1.44,0)
		part(arm,Vector3(0,-0.22,0),Vector3(0.16,0.46,0.17),Color("#bc896d"))
		arms.append(arm)
	var tag:=Label3D.new()
	tag.text=title
	tag.position.y=2.15
	tag.font_size=32
	tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	add_child(tag)

func part(parent: Node3D,at: Vector3,size: Vector3,tint: Color) -> void:
	var instance:=MeshInstance3D.new()
	var mesh:=BoxMesh.new()
	mesh.size=size
	instance.mesh=mesh
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=tint
	instance.material_override=mat
	parent.add_child(instance)
	instance.position=at

func walk(direction: Vector3,delta: float,pace:=1.0) -> void:
	var desired:=direction.limit_length(1.0)*4.5*pace
	velocity.x=move_toward(velocity.x,desired.x,delta*24)
	velocity.z=move_toward(velocity.z,desired.z,delta*24)
	velocity.y=-0.5 if is_on_floor() else velocity.y-20*delta
	move_and_slide()
	var planar:=Vector2(velocity.x,velocity.z).length()
	if planar>0.15:
		visual.rotation.y=lerp_angle(visual.rotation.y,atan2(-velocity.x,-velocity.z),minf(delta*12,1))
		phase+=delta*planar*3.2
	var swing:=sin(phase)*minf(planar/4.5,1)*0.65
	for i in range(legs.size()):
		legs[i].rotation.x=lerpf(legs[i].rotation.x,swing*(1 if i==0 else -1),minf(delta*15,1))
		arms[i].rotation.x=-legs[i].rotation.x*0.7
