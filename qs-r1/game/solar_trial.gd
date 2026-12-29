extends RefCounted
# QS-02 trial only. Local X east, Y up, -Z north. No calendar or hour divisions.
const SAMPLES=[6.5,7.5,9.,12.,15.,17.,21.]
const TILT=34.*PI/180.
const SUN_RATE=6.
var fraction:=0.
var seconds:=8*3600
var day:=0
var locked:=-1
var lamp:DirectionalLight3D
var sky:Environment
var surface=[]
var direction:=Vector3.ZERO
var elevation:=0.

func setup(light,env,materials,terrain):
	lamp=light
	sky=env
	surface=materials.duplicate()
	surface.append_array(terrain)
	apply()

func advance(dt):
	if locked>=0:return
	fraction+=dt*SUN_RATE
	if fraction<1.:return
	seconds+=int(fraction)
	fraction-=int(fraction)
	if seconds>=86400:
		seconds-=86400
		day+=1
	apply()

func key(k):
	if k==KEY_SLASH:
		locked=-1
		return true
	if k!=KEY_COMMA and k!=KEY_PERIOD:return false
	var step=1 if k==KEY_PERIOD else -1
	if locked<0:
		locked=0 if step==1 else SAMPLES.size()-1
	else:
		locked=posmod(locked+step,SAMPLES.size())
	seconds=roundi(SAMPLES[locked]*3600.)
	apply()
	return true

func apply():
	var h=(seconds/3600.-6.)*PI/12.
	direction=Vector3(cos(h),sin(h)*cos(TILT),sin(h)*sin(TILT))
	elevation=rad_to_deg(asin(clampf(direction.y,-1.,1.)))
	var daylight=smoothstep(-6.,13.,elevation)
	var noon=smoothstep(3.,47.,elevation)
	var direct=smoothstep(0.,8.,elevation)
	# Godot emits along local -Z. Turn off the sole directional source below the horizon.
	lamp.basis=Basis.looking_at(-direction,Vector3.UP)
	lamp.visible=seconds>21600 and seconds<64800
	lamp.shadow_enabled=lamp.visible
	lamp.light_color=Color("ffae6e").lerp(Color("fff2d3"),noon)
	lamp.light_energy=(.87-.105*noon)*direct if lamp.visible else 0.
	sky.ambient_light_color=Color("7d98d2").lerp(Color("c6deff"),daylight)
	sky.ambient_light_energy=lerpf(.32,.49,daylight)
	sky.background_color=Color("1f3151").lerp(Color("ead5ab"),daylight)
	for mat in surface:
		mat.set_shader_parameter("sunlit",daylight)

func sample():
	return [day,seconds,locked,direction.x,direction.y,direction.z,elevation,lamp.visible,lamp.shadow_enabled,lamp.light_energy]
