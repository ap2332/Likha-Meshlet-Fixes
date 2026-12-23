# SPDX-License-Identifier: MIT-0 OR 0BSD
extends Node3D

var camera := Camera3D.new()
var sun := DirectionalLight3D.new()
var failures := 0

func block(at: Vector3, dims: Vector3, tint: Color, instanced=false):
	var mesh := BoxMesh.new()
	mesh.size=dims
	var material:=StandardMaterial3D.new()
	material.albedo_color=tint
	material.metallic_specular=0
	mesh.material=material
	if instanced:
		var batch := MultiMesh.new()
		batch.transform_format=MultiMesh.TRANSFORM_3D
		batch.mesh=mesh
		batch.instance_count=1
		batch.set_instance_transform(0,Transform3D(Basis.IDENTITY,at))
		var multi:=MultiMeshInstance3D.new()
		multi.multimesh=batch
		add_child(multi)
		return multi
	var obj:=MeshInstance3D.new()
	obj.mesh=mesh
	obj.position=at
	add_child(obj)
	return obj

func sample_scene(label: String, point: Vector3) -> Color:
	for i in 10:
		await RenderingServer.frame_post_draw
	var img:=get_viewport().get_texture().get_image()
	var pixel:=Vector2i(camera.unproject_position(point))
	var total:=Color(0,0,0,0)
	for y in range(-4,5):
		for x in range(-4,5):
			total+=img.get_pixelv(pixel+Vector2i(x,y))
	if OS.has_environment("PROBE_DIR"):
		img.save_png(OS.get_environment("PROBE_DIR").path_join(label+".png"))
	print("SAMPLE ",label," ",total/81)
	return total/81

func check(label: String, valid: bool):
	print("CHECK ",label," ",valid)
	if not valid: failures+=1

func _ready():
	var world:=WorldEnvironment.new()
	world.environment=Environment.new()
	world.environment.background_mode=Environment.BG_COLOR
	world.environment.background_color=Color.BLACK
	world.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color=Color.WHITE
	world.environment.ambient_light_energy=.09
	add_child(world)
	add_child(camera)
	camera.near=.05
	camera.far=150
	camera.look_at_from_position(Vector3(0,2,8),Vector3.ZERO)
	add_child(sun)
	sun.rotation_degrees=Vector3(-89,0,0)
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=50
	var sky_light=DirectionalLight3D.new()
	sky_light.sky_mode=DirectionalLight3D.SKY_MODE_SKY_ONLY
	add_child(sky_light)
	move_child(sky_light,0)
	var ground=block(Vector3(0,-.25,0),Vector3(14,.5,14),Color(.72,.72,.72))
	var roof=block(Vector3(0,3,0),Vector3(4,.25,4),Color(.45,.45,.45))
	var sunlit:=await sample_scene("lit",Vector3(3,0,0))
	for mode in [0,1,2]:
		sun.directional_shadow_mode=mode
		var dark:=await sample_scene("shadow"+str(mode),Vector3.ZERO)
		check("shadow"+str(mode),sunlit.r>.35 and dark.r<sunlit.r*.62 and dark.r>.015)
	sun.shadow_enabled=false
	var direct:=await sample_scene("shadow_disabled",Vector3.ZERO)
	check("shadow_toggle",direct.r>sunlit.r*.85)
	sun.shadow_enabled=true
	roof.hide()
	var clear:=await sample_scene("uncovered",Vector3.ZERO)
	check("no_stale_shadow",clear.r>sunlit.r*.85)
	ground.hide()
	sun.visible=false
	world.environment.ambient_light_energy=1.0
	camera.look_at_from_position(Vector3(0,0,10),Vector3.ZERO)
	var wall=block(Vector3.ZERO,Vector3(5,5,.1),Color(.06,.9,.08))
	var debris=block(Vector3(0,0,-5),Vector3(4,4,.2),Color(.95,.04,.03),true)
	var front:=await sample_scene("front",Vector3.ZERO)
	check("multi_hidden",front.g>front.r+.35)
	wall.hide()
	var rear:=await sample_scene("rear",Vector3.ZERO)
	check("multi_revealed",rear.r>rear.g+.35)
	debris.hide()
	# A single-sided mirrored plane catches reversed winding, unlike a closed box.
	var plane=MeshInstance3D.new()
	plane.mesh=QuadMesh.new()
	plane.mesh.size=Vector2(5,5)
	plane.scale.x=-1
	add_child(plane)
	var mirrored:=await sample_scene("mirrored",Vector3.ZERO)
	check("mirrored",mirrored.r>.4)
	plane.hide()
	# A flat tinted sample should stay green through both material pipelines.
	var tint=StandardMaterial3D.new()
	tint.vertex_color_use_as_albedo=true
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for point in [Vector3(-3,3,0),Vector3(3,3,0),Vector3(0,-3,0)]:
		st.set_normal(Vector3.BACK)
		st.set_color(Color(.02,.65,.02))
		st.add_vertex(point)
	st.index()
	st.set_material(tint)
	var sample=MeshInstance3D.new()
	sample.mesh=st.commit()
	add_child(sample)
	var colored:=await sample_scene("vertex_color",Vector3.ZERO)
	check("vertex_color",colored.g>colored.r+.32)
	sample.hide()
	world.environment.volumetric_fog_density=.28
	world.environment.volumetric_fog_ambient_inject=0
	world.environment.volumetric_fog_albedo=Color.BLACK
	world.environment.volumetric_fog_emission=Color.BLACK
	world.environment.volumetric_fog_temporal_reprojection_enabled=false
	world.environment.volumetric_fog_enabled=true
	wall.show()
	var mist:=await sample_scene("fog",Vector3.ZERO)
	check("fog",mist.g<front.g*.65)
	world.environment.volumetric_fog_enabled=false
	wall.hide()
	var sphere:=SphereMesh.new()
	sphere.radial_segments=256
	sphere.rings=128
	sphere.radius=2
	sphere.height=4
	var sphere_node:=MeshInstance3D.new()
	sphere_node.mesh=sphere
	add_child(sphere_node)
	await get_tree().create_timer(1.5).timeout
	for z in [5,45,5]:
		print("DISTANCE ",z)
		camera.position.z=z
		var center:=await sample_scene("sphere"+str(z),Vector3.ZERO)
		check("sphere"+str(z),center.r>.4)
	print("PROBE_FAILURES ",failures)
	get_tree().quit(1 if failures else 0)
