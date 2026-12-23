extends SceneTree

func expand(path: String) -> String:
	var result := ""
	for line in FileAccess.get_file_as_string(path).split("\n"):
		if line.begins_with("#include"):
			result += expand(path.get_base_dir().path_join(line.get_slice('"', 1)))
		else:
			result += line+"\n"
	return result

func _initialize():
	var path := OS.get_cmdline_user_args()[0]
	var source := expand(path.path_join("servers/rendering/renderer_rd/shaders/meshlet_render.glsl"))
	var rd := RenderingServer.create_local_rendering_device()
	var failed := false
	for flag in ["", "#define MESHLET_DEPTH_ONLY", "#define MESHLET_USE_VIRTUAL_TEXTURES"]:
		var code := source.replace("#VERSION_DEFINES",flag).split("#[fragment]")
		var shader := RDShaderSource.new()
		shader.source_vertex = code[0].replace("#[vertex]","")
		shader.source_fragment = code[1]
		var spirv := rd.shader_compile_spirv_from_source(shader)
		for err in [spirv.compile_error_vertex,spirv.compile_error_fragment]:
			if not err.is_empty():
				printerr(err)
				failed = true
		print("variant ",flag," fragment bytes ",spirv.bytecode_fragment.size())
	var occ := RDShaderSource.new()
	occ.source_compute=expand(path.path_join("servers/rendering/renderer_rd/shaders/meshlet_occlusion_test.glsl")).replace("#[compute]","").replace("#VERSION_DEFINES","")
	var module := rd.shader_compile_spirv_from_source(occ)
	if not module.compile_error_compute.is_empty():
		printerr(module.compile_error_compute)
		failed=true
	print("occlusion bytes ",module.bytecode_compute.size())
	rd.free()
	quit(1 if failed else 0)

