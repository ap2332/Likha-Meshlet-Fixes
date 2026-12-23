# SPDX-License-Identifier: MIT-0 OR 0BSD
extends SceneTree

# Run the actual compute shader on a 16x16 viewport. Mip 0 is 8x8,
# mip 1 is 4x4. The sphere straddles all four central cells in mip 1.
var rd: RenderingDevice
var shader: RID
var pipeline: RID
var failed:=false
var identity:=PackedFloat32Array([1,0,0,0, 0,1,0,0, 0,0,1,0, 0,0,0,1])

func buf(values):
	var data=values.to_byte_array()
	return rd.storage_buffer_create(data.size(),data)

func test(label:String, depth:float, hole:int, shift:float, expected:int, z:float=-4.0, ortho:int=0):
	var fmt:=RDTextureFormat.new()
	fmt.width=8
	fmt.height=8
	fmt.mipmaps=2
	fmt.format=RenderingDevice.DATA_FORMAT_R32_SFLOAT
	fmt.usage_bits=RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT
	var pixels:=PackedFloat32Array()
	pixels.resize(80)
	pixels.fill(depth)
	if hole>=0:
		pixels[64+hole]=0.0
		for y in 2:
			for x in 2:
				pixels[(int(hole/4.0)*2+y)*8+2*(hole%4)+x]=0.0
	var tex:=rd.texture_create(fmt,RDTextureView.new(),[pixels.to_byte_array()])
	var sampler:=rd.sampler_create(RDSamplerState.new())
	var outbuf=buf(PackedInt32Array([0,0,0]))
	var resources=[buf(PackedInt32Array([1,0,0])),buf(identity),buf(PackedFloat32Array([0,0,z,.21, 0,0,0,0, 0,0,0,0])),tex,outbuf]
	var uniforms:Array[RDUniform]=[]
	for i in 5:
		var uniform:=RDUniform.new()
		uniform.binding=i
		uniform.uniform_type=RenderingDevice.UNIFORM_TYPE_STORAGE_BUFFER
		if i==3:
			uniform.uniform_type=RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE
			uniform.add_id(sampler)
		uniform.add_id(resources[i])
		uniforms.append(uniform)
	var set_id:=rd.uniform_set_create(uniforms,shader,0)
	var constants:=PackedInt32Array([1,1,2,ortho]).to_byte_array()
	constants.append_array(identity.to_byte_array())
	constants.append_array(PackedFloat32Array([1,1,0,.05,16,16,shift,0]).to_byte_array())
	var cmd:=rd.compute_list_begin()
	rd.compute_list_bind_compute_pipeline(cmd,pipeline)
	rd.compute_list_bind_uniform_set(cmd,set_id,0)
	rd.compute_list_set_push_constant(cmd,constants,constants.size())
	rd.compute_list_dispatch(cmd,1,1,1)
	rd.compute_list_end()
	rd.submit()
	rd.sync()
	var count=rd.buffer_get_data(outbuf).decode_u32(0)
	print("HIZ ",label," visible=",count," expected=",expected)
	if count!=expected: failed=true
	rd.free_rid(set_id)
	for rid in resources: rd.free_rid(rid)
	rd.free_rid(sampler)

func _initialize():
	var path=OS.get_cmdline_user_args()[0].path_join("servers/rendering/renderer_rd/shaders/meshlet_occlusion_test.glsl")
	var source:=RDShaderSource.new()
	source.source_compute=FileAccess.get_file_as_string(path).replace("#[compute]","").replace("#VERSION_DEFINES","")
	rd=RenderingServer.create_local_rendering_device()
	var spirv=rd.shader_compile_spirv_from_source(source)
	if not spirv.compile_error_compute.is_empty():
		printerr(spirv.compile_error_compute)
		quit(1)
		return
	shader=rd.shader_create_from_spirv(spirv)
	pipeline=rd.compute_pipeline_create(shader)
	test("occluded",.025,-1,0,0)
	test("occluder_behind",.006,-1,0,1)
	for i in [5,6,9,10]:
		test("partial_"+str(i),.3,i,0,1)
	test("offset_frustum",.3,7,.5,1)
	test("near_plane",.99,-1,0,1,-.1)
	test("orthographic",.99,-1,0,1,-4,1)
	test("offscreen",.99,-1,1,1)
	rd.free_rid(pipeline)
	rd.free_rid(shader)
	rd.free()
	quit(1 if failed else 0)
