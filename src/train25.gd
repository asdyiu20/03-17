extends MeshInstance3D
# One translucent mesh per rail. The bright front follows the damage volume.
func _init():
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var iron=Color("894337",.38)
	var glass=Color("251e28",.58)
	var rim=Color("ff753c",.83)
	var pale=Color("ffd596",.91)
	quad(st,-1.23,.32,1.23,1.08,iron)
	quad(st,-1.18,2.14,1.18,2.36,iron)
	quad(st,-1.23,1.08,1.23,1.16,rim)
	quad(st,-.31,.33,.31,2.14,glass)
	quad(st,-.27,1.28,.27,2.,iron)
	quad(st,-.33,2.18,.33,2.31,glass)
	for k in [0,1,3,4,5,7]:quad(st,-.24+.062*k,2.2,-.216+.062*k,2.29,pale)
	for s in [-1,1]:
		quad(st,s*.36,1.18,s*1.17,2.1,glass)
		for x in [.34,1.2]:
			quad(st,s*x-.02,.34,s*x+.02,2.15,rim)
		quad(st,s*.4,2.2,s*.64,2.28,pale)
		quad(st,s*.67,.69,s*.97,.88,pale)
		for y in [.65,1.11,2.23]:
			var a=Vector3(s*1.19,y,0.)
			var b=a+Vector3(0.,0.,-3.8)
			var h=Vector3.UP*.07
			var fade=Color(rim,0.)
			for v in [a,a+h,b,b,b+h,a+h]:
				st.set_color(fade if v.z<0. else rim)
				st.add_vertex(v)
	mesh=st.commit()
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	material_override=mat

func quad(st,x,y,w,h,c):
	st.set_color(c)
	for a in [Vector2(x,y),Vector2(w,y),Vector2(w,h),Vector2(w,h),Vector2(x,h),Vector2(x,y)]:
		st.add_vertex(Vector3(a.x,a.y,0.))
