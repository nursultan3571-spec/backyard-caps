extends Node3D
var cam=Camera3D.new()
var caps=[]
var colors=["b72822","1267af","108453","793e96","b47722","485562","996142","138893","cf5722","617285","553567","40582d"]
var names=["Жигулёвский берег","Балтийский прибой","Степное","Старый причал","Золотой бочонок","Северный хмель","Три кабана","Карагандинское лето","Дворовое №7","Пенное 2001","Алтайский вечер","Батырское"]
var emblems=["★","◆","▲","●","Б","✦","III","К","7","01","М","БТ"]
var fracture_time=-1.0
var aim=Node3D.new()
var turn=0
var stage="choose"
var standing=false
var angle=0.0
var elevation=0.0
var power=0.0
var finger=-1
var hold=-1
var elapsed=0.0
var broken=false
var msg=""
var hud=CanvasLayer.new()

var start=[]
var safe=[]
var velocities=[]
var spin=[]
var finish=-1
var up=Vector3.UP

func mat(c):
 var m=StandardMaterial3D.new()
 m.albedo_color=Color(c)
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 return m

func put(parent,g,p,m):
 var a=MeshInstance3D.new()
 a.mesh=g
 a.material_override=m
 parent.add_child(a)
 a.position=p
 return a

func box(parent,p,dim,c):
 var g=BoxMesh.new()
 g.size=dim
 return put(parent,g,p,mat(c))

func tube(parent,p,r,h,c,top=1.0):
 var g=CylinderMesh.new()
 g.radial_segments=24
 g.top_radius=r*top
 g.bottom_radius=r
 g.height=h
 return put(parent,g,p,mat(c))

var track=preload("res://track.gd").new()
var props=preload("res://props.gd").new()
var editor=preload("res://editor.gd").new()
var ground_mesh
var near_view=false
var testing=false
var saved_colors=[]
var saved_names=[]
var saved_caps=[]
var built_sand=""
func mid(d):return track.mid(d)
func height(x,d):return props.floor_at(x,d,track.ground(x,d))
func surface(p):
 return track.surface(p.x,-p.z)
func rebuild():
 length_m=track.data.path.size()-1
 props.build(self)
 var sand=JSON.stringify([track.data.path,track.stamps])
 if ground_mesh and sand==built_sand:
  add_flags()
  return
 built_sand=sand
 if ground_mesh:ground_mesh.free()
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var noise=FastNoiseLite.new()
 noise.frequency=1.64
 seed(86)
 var rows=roundi((length_m+5)*10)
 for j in rows+1:
  var d=.1*j-2
  d+=min(0.,d+1)*15+max(0.,d-length_m-1)*7
  for i in 121:
   var x=i*.1-6
   x+=sign(x)*max(0,abs(x)-4.6)*15
   var edge=smoothstep(1.38,1.86,abs(x-mid(d)))
   var y=track.ground(x,d)+edge*(.044*randf()+.053*noise.get_noise_2d(x,d))
   var shade=smoothstep(-.27,.19,noise.get_noise_2d(x*.65,d*.65)+.15*noise.get_noise_2d(x*4,d*4))
   shade=lerp(shade,.86,.51*(1-edge))
   var tint=Color(.64,.68,.71).lerp(Color.WHITE,shade).darkened(.07*edge)
   match track.surface(x,d):
    4:tint*=Color(.61,.6,.63)
    5:tint*=Color(1.,.84,.65)
   st.set_color(tint)
   st.set_uv(Vector2(x,d)*.47)
   st.add_vertex(Vector3(x,y,-d))
   if i and j:
    var k=j*121+i
    for t in [k-122,k-1,k,k-122,k,k-121]:st.add_index(t)
 st.generate_normals()
 st.generate_tangents()
 var m=mat("e7d3b6")
 m.albedo_texture=preload("res://diff.jpg")
 m.normal_enabled=true
 m.normal_texture=preload("res://nor_gl.jpg")
 m.normal_scale=.5
 m.vertex_color_use_as_albedo=true
 ground_mesh=put(self,st.commit(),Vector3.ZERO,m)
 add_flags()
func add_flags():
 for side in [-1,1]:
  var x=mid(length_m)+side*1.42
  tube(props.world,Vector3(x,.82,-length_m),.027,1.65,"925731")
  for i in 8:
   for j in 5:
    var part=box(props.world,Vector3(x+side*(i+.5)*.104,1.09+j*.104-.007*i,.068*sin(i*.88)-length_m),Vector3(.11,.106,.023),"fff5d5" if (i+j)%2 else "201a14")
    part.rotation.y=-side*.41*cos(i*.88)
func terrain():
 rebuild()
 var m=ground_mesh.material_override
 var outer=PlaneMesh.new()
 outer.size=Vector2(150,140)
 var mo=m.duplicate()
 mo.uv1_scale=Vector3(65,61,1)
 mo.albedo_color=Color("947d62")
 put(self,outer,Vector3(0,-1.,-6),mo)
 var bg=mat("ffffff")
 bg.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 bg.albedo_texture=preload("res://yard.png")
 var q=QuadMesh.new()
 q.size=Vector2(125,41.67)
 var wall=put(self,q,Vector3(0,7.1,-54),bg)
 wall.cast_shadow=0
 box(self,Vector3(0,-1.3,-6),Vector3(72,.22,37),"bb976a")
 for i in 130:
  var d=randf_range(-2,36)
  var x=mid(d)+randf_range(1.55,6)*[-1,1].pick_random()
  var a=tube(self,Vector3(x,track.ground(x,d)+.02,-d),randf_range(.02,.085),.038,["866446","b49563","9e825f"].pick_random(),.65)
  a.scale.x=1.6
  a.rotation.y=randf()*PI
 for side in [-1,1]:
  var x=side*13.7
  var trunk=tube(self,Vector3(x,10,-27),2.04,23.4,"c6ac90",.78)
  trunk.material_override.albedo_texture=preload("res://bark.jpg")
  trunk.material_override.uv1_scale=Vector3(3,6,1)
  var z=-14 if side==-1 else -26
  var bench=Node3D.new()
  add_child(bench)
  bench.position=Vector3(side*10.,0,z)
  bench.rotation.y=.14*side
  for dz in [-6.5,6.5]:
   for dx in [-1.55,1.55]:
    box(bench,Vector3(dx,2.27,dz),Vector3(.26,4.54,.31),"3a3530")
   box(bench,Vector3(0,4.39,dz),Vector3(4.4,.29,.33),"292b26")
   box(bench,Vector3(side*2.14,6.3,dz),Vector3(.24,4.6,.29),"352e27")
  for j in 5:
   var c=["356553","366a58","47775f","527e64","305546"][j]
   box(bench,Vector3(.82*j-1.64,4.72,0),Vector3(.78,.26,17.6),c)
   box(bench,Vector3(side*2.,5.25+.8*j,0),Vector3(.26,.71,17.6),c)
   for dz in [-6.5,6.5]:
    tube(bench,Vector3(.82*j-1.64,4.86,dz),.07,.04,"574738")
    tube(bench,Vector3(side*1.86,5.25+.8*j,dz),.072,.05,"574738").rotation.z=PI/2
func arrow():
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for k in 26:
  var t=min(k/28.,.82) if k<25 else 1.
  var width=.066 if k<24 else (.185 if k==24 else .002)
  for j in [-1,1]:st.add_vertex(Vector3(width*j+.078*sin(PI*t),.21*sin(PI*t),-1.55*t))
  if k:
   for i in [-2,-1,0,0,-1,1]:st.add_index(2*k+i)
 var m=mat("1185ff98")
 m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.no_depth_test=true
 put(aim,st.commit(),Vector3.ZERO,m).cast_shadow=0
func make_cap(i):
 var a=Node3D.new()
 add_child(a)
 var c=colors[i]
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var rings=[[.139,-.047,0],[.154,-.045,0],[.164,-.031,.001],[.178,.034,.013],[.18,.048,.014],[.173,.051,.014],[.158,-.016,.003],[.148,-.029,0]]
 for k in rings.size():
  for j in 169:
   var t=j*TAU/168.0
   var r=rings[k][0]+rings[k][2]*cos(21*t)
   st.set_color(Color(c) if k<5 else Color("c6bba5"))
   st.add_vertex(Vector3(sin(t)*r,rings[k][1],cos(t)*r))
   if k*j>0:
    var idx=k*169+j
    for h in [idx-170,idx-1,idx,idx-170,idx,idx-169]:st.add_index(h)
 st.generate_normals()
 var metal=mat("ffffff")
 metal.vertex_color_use_as_albedo=true
 metal.metallic=.34
 metal.roughness=.24
 put(a,st.commit(),Vector3.ZERO,metal)
 tube(a,Vector3(0,-.038,0),.15,.019,c)
 tube(a,Vector3(0,-.021,0),.154,.016,"e2cca1")
 var ring=TorusMesh.new()
 ring.inner_radius=.122
 ring.outer_radius=.146
 put(a,ring,Vector3(0,-.012,0),mat("dbc08d"))
 var signet=Label3D.new()
 signet.text=emblems[i]
 signet.modulate=Color(c)
 signet.font_size=96
 signet.pixel_size=.00128
 signet.rotation.x=-PI/2
 signet.position.y=-.009
 a.add_child(signet)
 a.position=Vector3([0,-.58,.58,1.05][i%4],.05,0)
 a.visible=i<4
 caps.append(a)
 velocities.append(Vector3.ZERO)
 spin.append(Vector3.ZERO)

var level=0
var count_players=1
var length_m=8.
var titles=track.LABELS
var ui=preload("res://interface.gd").new()
var shots=[0,0,0,0]
var failed=false
var best=ConfigFile.new()
var follow=Vector3.ZERO
var sounds=[]
var track_color=0
func _ready():
 get_tree().quit_on_go_back=false
 level=get_tree().get_meta("track",0)
 count_players=get_tree().get_meta("players",1)
 track.official(level)
 seed(347)
 var env=Environment.new()
 env.background_mode=Environment.BG_COLOR
 env.background_color=Color("badeff")
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("fff8ec")
 env.ambient_light_energy=.38
 cam.environment=env
 add_child(cam)
 var sun=DirectionalLight3D.new()
 add_child(sun)
 sun.rotation_degrees=Vector3(-49,-47,0)
 sun.light_color=Color("ffe4ba")
 sun.light_energy=.81
 sun.shadow_enabled=true
 sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
 sun.directional_shadow_max_distance=32
 terrain()
 for i in 12:make_cap(i)
 saved_colors=colors.duplicate()
 saved_names=names.duplicate()
 saved_caps=caps.duplicate()
 add_child(aim)
 arrow()
 add_child(hud)
 best.load("user://best.cfg")
 for i in 4:
  var fx=AudioStreamPlayer.new()
  fx.stream=load("res://fx%d.wav"%i)
  add_child(fx)
  sounds.append(fx)
 ui.game=self
 hud.add_child(ui)
 ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 track_color=get_tree().get_meta("color",0)
 if get_tree().get_meta("instant",false):
  get_tree().set_meta("instant",false)
  choose(track_color)
 _process(0)

func sound(i):
 if sounds.size()>i:sounds[i].play()
func record():
 if testing or count_players!=1 or get_tree().get_meta("demo",false):return
 var n=best.get_value("v4",str(level),999)
 best.set_value("v4",str(level),min(n,shots[0]))
 best.save("user://best.cfg")
func clear_spot(p):
 return !props.solid(p) and p.y>-.19
func autoaim():
 var p=caps[turn].position
 var d=-p.z
 var next=min(d+3.,length_m)
 var x=mid(next)
 for o in props.active:
  var side=-o.n.position.z
  if o.id in [16,28,29,33] and d+.25<side and side<next+.84:
   x=o.n.position.x
   next=side
   break
 angle=atan2(x-p.x,max(.35,next-d))
func choose(i):
 track_color=i
 turn=0
 shots=[0,0,0,0]
 standing=false
 stage="ready"
 msg=""
 finish=-1
 cancel()
 elevation=0
 props.build(self)
 add_flags()
 for j in 12:
  var idx=(i+j)%12
  caps[j]=saved_caps[idx]
  names[j]=saved_names[idx]
  colors[j]=saved_colors[idx]
  caps[j].visible=j<count_players
  caps[j].rotation=Vector3.ZERO
  var x=[0,-.54,.54,1.03][j%4]
  caps[j].position=Vector3(x,height(x,0)+.05,0)
  spin[j]=Vector3.ZERO
  velocities[j]=Vector3.ZERO
 follow=caps[0].position
 autoaim()
func back_editor():
 props.build(self)
 add_flags()
 editor.open(self)
func restart(idx,instant):
 get_tree().set_meta("track",idx)
 get_tree().set_meta("instant",instant)
 get_tree().set_meta("players",count_players)
 get_tree().set_meta("color",track_color)
 get_tree().reload_current_scene()
func cancel():
 finger=-1
 hold=-1
 power=0
func view():
 standing=!standing
 cancel()
func touch(id,p,down):
 if stage=="edit":
  if down:editor.click(self,ui.pick(p),p,id)
  else:editor.release(self,id)
  return
 if !down:
  if id==hold:
   hold=-1
   if finger!=-1 and stage=="ready":shoot()
  if id==finger:cancel()
  return
 var key=ui.pick(p)
 if key=="edit":editor.open(self)
 elif key=="return":back_editor()
 elif key=="zoom":near_view=!near_view
 elif key=="view":view()
 elif key=="menu":restart(level,false)
 elif key=="again":choose(track_color)
 elif key=="next":restart((level+1)%5,true)
 elif stage=="choose":
  if key.begins_with("map"):restart(int(key.right(1)),false)
  if key.begins_with("color"):track_color=int(key.substr(5))
  if key=="play":choose(track_color)
  if key=="number":count_players=count_players%4+1
 elif stage=="ready" and !standing:
  if key=="fire" or (id!=10 and finger!=-1 and finger!=id):
   if finger!=-1 and hold==-1:hold=id
  elif finger==-1:
   finger=id
   msg=""
func drag(id,v,pos):
 if stage=="edit":editor.drag(self,id,pos)
 if id==finger and stage=="ready":
  var factor=.001 if id==10 and Input.is_key_pressed(KEY_SHIFT) else .0025
  angle=clamp(angle+v.x*factor,-1.48,1.48)
  elevation=clamp(elevation-v.y*factor*.84,0,.43633)
func _notification(what):
 if what==NOTIFICATION_WM_GO_BACK_REQUEST:
  if testing:back_editor()
  elif stage=="choose":get_tree().quit()
  else:restart(level,false)
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT:cancel()
func _input(e):
 if e is InputEventScreenTouch:
  if e.double_tap and e.pressed and stage=="ready" and finger==-1:
   if !standing and e.position.x<get_viewport().size.x*.33:
    near_view=!near_view
   else:view()
  elif e.canceled:cancel()
  else:touch(e.index,e.position,e.pressed)
 if e is InputEventScreenDrag:drag(e.index,e.relative,e.position)
 if e is InputEventMouseButton:
  if e.button_index==1:touch(10,e.position,e.pressed)
  if e.button_index==2:cancel()
 if e is InputEventMouseMotion:drag(10,e.relative,e.position)
 if e is InputEventKey and !e.echo:
  if stage=="edit":return
  if e.keycode==KEY_Z and e.pressed:near_view=!near_view
  if e.pressed and stage=="ready" and !standing:
   if e.keycode==KEY_R:
    cancel()
    elevation=0
    autoaim()
   if e.keycode in [KEY_LEFT,KEY_RIGHT]:
    angle=clamp(angle+(.005 if e.keycode==KEY_RIGHT else -.005),-1.48,1.48)
   if e.keycode in [KEY_UP,KEY_DOWN]:
    elevation=clamp(elevation+(.017453 if e.keycode==KEY_UP else -.017453),0,.43633)
  if e.keycode==KEY_TAB and e.pressed:view()
  if e.keycode==KEY_ESCAPE and e.pressed:
   if finger!=-1:cancel()
   elif testing:back_editor()
   elif stage!="choose":restart(level,false)
  if e.keycode==KEY_SPACE:
   if e.pressed and finger!=-1 and hold==-1:hold=11
   elif !e.pressed and hold==11:touch(11,Vector2.ZERO,false)
func _process(dt):
 var p=caps[turn].position
 follow=follow.lerp(p,1-exp(-dt*14))
 if stage=="edit":
  aim.hide()
  editor.camera(self)
 elif standing:
  cam.keep_aspect=Camera3D.KEEP_WIDTH
  cam.projection=Camera3D.PROJECTION_ORTHOGONAL
  cam.size=length_m+4
  cam.position=Vector3(5,16,-length_m*.5)
  cam.look_at(Vector3(0,0,-length_m*.5))
  aim.hide()
 else:
  cam.keep_aspect=Camera3D.KEEP_HEIGHT
  cam.projection=Camera3D.PROJECTION_PERSPECTIVE
  var z=.68 if near_view else 1.
  cam.position=Vector3(follow.x,2.24*z+follow.y*.82,follow.z+3.45*z)
  cam.rotation=Vector3(-.35,0,0)
  cam.fov=52
  if stage=="choose":
   cam.position=Vector3(-1.16,1.55,2.97)
   cam.rotation=Vector3(-.29,.04,0)
   for j in 12:
    var k=posmod(j-track_color,12)
    saved_caps[j].visible=k<4
    saved_caps[j].position.x=[0,-.58,.58,1.05][k%4]
  if hold!=-1:power=min(1,power+dt*.66)
  aim.visible=finger!=-1
  aim.position=p+up*.103
  aim.rotation=Vector3(elevation,-angle,0)
  aim.scale.z=1+power*.96
 ui.queue_redraw()
func shoot():
 shots[turn]+=1
 sound(0)
 msg=''
 failed=false
 stage="moving"
 start.clear()
 for c in caps:start.append(c.position)
 safe=start.duplicate()
 velocities[turn]=Vector3(sin(angle)*cos(elevation),sin(elevation),-cos(angle)*cos(elevation))*(.52+7*power)
 spin[turn]=Vector3(-elevation*4,3,0)
 elapsed=0
 broken=false
 fracture_time=-1
 finish=-1
 finger=-1
 hold=-1
 power=0

func _physics_process(dt):
 if stage!="moving":return
 for n in 3:
  if stage=="moving":step(dt/3)
func step(dt):
 elapsed+=dt
 var moving=false
 for i in count_players:
  var a=caps[i]
  var v=velocities[i]
  var p=a.position
  if v.length()<.001 and p.y<=height(p.x,-p.z)+.051:continue
  v.y-=10*dt
  p+=v*dt
  var x=p.x
  var d=-p.z
  var y=height(x,d)
  if abs(x-mid(d))>1.88 or d<-.8 or (d>=length_m and abs(x-mid(length_m))>1.45):
   failed=true
   a.position=safe[i]
   velocities[i]=Vector3.ZERO
   spin[i]=Vector3.ZERO
   continue
  if p.y<=y+.05:
   p.y=y+.05
   var normal=Vector3(height(x-.01,d)-height(x+.01,d),.02,height(x,d+.01)-height(x,d-.01)).normalized()
   if v.dot(normal)<0:v-=normal*v.dot(normal)*(1.22 if v.dot(normal)<-1.4 else 1.0)
   v=v.move_toward(Vector3.ZERO,dt*{4:3.5,5:4.1,6:2.16}[surface(p)])
   spin[i]=spin[i].move_toward(Vector3.ZERO,dt*12)
   if abs(x-mid(d))<1.26 and clear_spot(p) and a.basis.y.y>.7:safe[i]=p
  v=props.impact(i,p,v)
  for j in count_players:
   if j==i:continue
   var diff=p-caps[j].position
   if abs(diff.y)>.11:continue
   diff.y=0
   var dir=diff.normalized()
   var hit=(v-velocities[j]).dot(dir)
   if diff.length()<.39 and hit<0:
    sound(0)
    v-=dir*hit*.82
    velocities[j]+=dir*hit*.82
  a.position=p
  a.rotation+=spin[i]*dt
  if p.y>y+.06:moving=true
  velocities[i]=v*(1-.24*dt)
  if v.length()>.06:moving=true
  if d>=length_m and abs(x-mid(length_m))<1.45 and finish==-1:finish=i
 if props.advance(dt):moving=true
 if broken:
  if elapsed-fracture_time>.75:resolve()
 elif (elapsed>.45 and !moving) or elapsed>6 or finish!=-1:resolve()
func resolve():
 props.build(self)
 add_flags()
 for i in count_players:
  var a=caps[i]
  if broken:a.position=start[i]
  elif i!=finish and (a.basis.y.y<.4 or a.position.y>height(a.position.x,-a.position.z)+.17 or !clear_spot(a.position)):
   a.position=safe[i]
   failed=true
  a.rotation=Vector3.ZERO
  velocities[i]=Vector3.ZERO
  spin[i]=Vector3.ZERO
 if finish!=-1 and !broken and -caps[finish].position.z>=length_m:
  turn=finish
  sound(3)
  stage="won"
  record()
  return
 msg="Сломано! Крышка возвращена. Ход переходит дальше." if broken else ""
 if failed and !broken:msg='Возврат на песок'
 turn=(turn+1)%count_players
 stage="ready"
 elevation=0
 autoaim()
