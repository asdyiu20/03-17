extends RefCounted

static func part(f:FileAccess,parent:Node3D,packed=false):
	var count=f.get_32()
	var step=16 if packed else 24
	var data=f.get_buffer(count*step)
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(0,data.size(),step):
		if packed:st.set_color(Color8(data[i+12],data[i+13],data[i+14]))
		else:st.set_color(Color(data.decode_float(i+12),data.decode_float(i+16),data.decode_float(i+20)) * 1.24)
		st.add_vertex(Vector3(data.decode_float(i),data.decode_float(i+4),data.decode_float(i+8)))
	var m=MeshInstance3D.new()
	m.mesh=st.commit()
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	m.material_override=mat
	parent.add_child(m)
	return m

static func flash(parent,z,y):
	var m=MeshInstance3D.new()
	m.mesh=CylinderMesh.new()
	m.mesh.radial_segments=6
	m.mesh.top_radius=0
	m.mesh.bottom_radius=.044
	m.mesh.height=.21
	m.position=Vector3(0,y,z+.105)
	m.rotation.x=PI/2
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=Color("ffda87")
	m.material_override=mat
	parent.add_child(m)
	m.hide()
	return m
