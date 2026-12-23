extends Node3D
var cam=Camera3D.new()
var caps=[]
var colors=["c62a19","1764b9","108653","843ba5"]
var names=["Рубин","Волна","Тайга","Слива"]
var sticks=[]
var rail=Node3D.new()
var planks=[]
var fracture_time=-1.0
var cup=Node3D.new()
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
var cup_v=Vector3.ZERO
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

func mid(d):
 return 0.0 if d<3 else [.28,.69,1.04][level]*sin((d-3)*[.73,.56,.68][level])
func gauss(x):
 return exp(-x*x)
func height(x,d):
 var b=abs(x-mid(d))
 return 0.41*gauss((b-1.76+0.055*sin(4*d))/.34)+[.12,.45,.49][level]*gauss((d-5.8)/(.87 if d<5.8 else .31))*gauss((x-.72)/.72)-[0.,.08,.17][level]*gauss((d-9)/.56)*gauss((x+.95)/.52)
func terrain():
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var noise=FastNoiseLite.new()
 noise.frequency=1.65
 for j in 201:
  var d=j*.12-5
  d+=min(0,d+3)*5
  for i in 151:
   var x=i*.12-9
   x+=sign(x)*max(0,abs(x)-6)*5
   var edge=smoothstep(1.25,1.85,abs(x-mid(d)))
   var y=height(x,d)+edge*(.035*randf()+.05*noise.get_noise_2d(x,d))
   var shade=smoothstep(-.26,.16,noise.get_noise_2d(x*.65,d*.65)+.16*noise.get_noise_2d(x*4,d*4))
   shade=lerp(shade,.84,.55*(1-edge))
   st.set_color(Color(.69,.71,.74).lerp(Color.WHITE,shade).darkened(.06*edge))
   st.set_uv(Vector2(x,d)*.31)
   st.add_vertex(Vector3(x,y,-d))
   if i and j:
    var k=j*151+i
    for t in [k-152,k-1,k,k-152,k,k-151]:st.add_index(t)
 st.generate_normals()
 st.generate_tangents()
 var m=mat("dcc6aa")
 m.albedo_texture=preload("res://diff.jpg")
 m.normal_enabled=true
 m.normal_texture=preload("res://nor_gl.jpg")
 m.normal_scale=.72
 m.vertex_color_use_as_albedo=true
 put(self,st.commit(),Vector3.ZERO,m)
 var outer=PlaneMesh.new()
 outer.size=Vector2(90,78)
 var mo=m.duplicate()
 mo.uv1_scale=Vector3(27,23,1)
 mo.albedo_color=Color("947d62")
 put(self,outer,Vector3(0,-.21,-6),mo)
 var bg=mat("ffffff")
 bg.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 bg.albedo_texture=preload("res://yard.png")
 var q=QuadMesh.new()
 q.size=Vector2(66,22)
 var wall=put(self,q,Vector3(0,3.3,-24),bg)
 wall.cast_shadow=0
 box(self,Vector3(0,-.36,-6),Vector3(72,.22,37),"bb976a")
 for i in 130:
  var d=randf_range(-2,16)
  var x=mid(d)+randf_range(1.55,6)*[-1,1].pick_random()
  var a=tube(self,Vector3(x,height(x,d)+.02,-d),randf_range(.02,.085),.038,["866446","b49563","9e825f"].pick_random(),.65)
  a.scale.x=1.6
  a.rotation.y=randf()*PI
 for side in [-1,1]:
  var x=side*4.9
  var trunk=tube(self,Vector3(x,3,-13),.39,6.4,"c6ac90",.75)
  trunk.material_override.albedo_texture=preload("res://bark.jpg")
  trunk.material_override.uv1_scale=Vector3(1.8,5,1)
  for z in [-11,-9]:
   box(self,Vector3(x,.33,z),Vector3(.62,.66,.1),"423f35")
  for j in 4:
   box(self,Vector3(x+side*(.17*j-.25),.69,-10),Vector3(.15,.065,2.7),"396254")
   box(self,Vector3(x+side*.32,.84+.16*j,-10),Vector3(.066,.135,2.7),"386358")

func obstacles():
 for d in [[2.6],[2.6,8.8],[2.6,10.5,12.8]][level]:
  for side in [-1,1]:
   var base=Node3D.new()
   add_child(base)
   base.position=Vector3(mid(d)+side*[.61,.42,.31][level],0,-d)
   tube(base,Vector3(0,.07,0),.048,.15,"644024",.91)
   var branch=Node3D.new()
   base.add_child(branch)
   branch.position.y=.14
   tube(branch,Vector3(0,.27,0),.044,.54,"724526",.74)
   tube(branch,Vector3(side*.076,.48,0),.031,.33,"684125",.6).rotation.z=-side*.49
   sticks.append(branch)
 add_child(rail)
 rail.visible=level==2
 rail.position=Vector3(.18,0,-8.55)
 for side in [-1,1]:
  var plank=box(rail,Vector3(.2*side,.111,0),Vector3(.395,.205,.048),"cc9254")
  planks.append(plank)
  tube(rail,Vector3(.38*side,.15,-.04),.028,.3,"8c5129")
 add_child(cup)
 cup.visible=level>0
 for i in 14:
  var strip=SurfaceTool.new()
  strip.begin(Mesh.PRIMITIVE_TRIANGLES)
  for k in 5:
   var t=TAU*(i+k*.25)/14
   for j in 2:
    strip.add_vertex(Vector3(cos(t)*(.17+.067*j),-.315+.63*j,sin(t)*(.17+.067*j)))
   if k:
    for h in [-2,-1,0,0,-1,1]:strip.add_index(k*2+h)
  strip.generate_normals()
  put(cup,strip.commit(),Vector3.ZERO,mat("fff3cf" if i%2==0 else "cf3930"))
 tube(cup,Vector3(0,-.311,0),.17,.011,"e8cea3")
 var lip=TorusMesh.new()
 lip.inner_radius=.224
 lip.outer_radius=.25
 put(cup,lip,Vector3(0,.315,0),mat("fff8e6"))
 reset_props()
 for side in [-1,1]:
  var x=mid(length_m)+side*1.38
  tube(self,Vector3(x,.64,-length_m),.023,1.28,"764123")
  for i in 6:
   for j in 4:
    box(self,Vector3(x+side*(i+.5)*.098,.92+j*.098,-length_m),Vector3(.099,.099,.009),"ffffff" if (i+j)%2 else "211e19")
func reset_props():
 rail.rotation=Vector3.ZERO
 for plank in planks:plank.rotation=Vector3.ZERO
 for b in sticks:b.rotation=Vector3.ZERO
 cup.position=Vector3(.72,.244,-6.65)
 cup.rotation=Vector3(0,0,PI/2)
 cup_v=Vector3.ZERO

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
 signet.text=["★","◆","▲","●"][i]
 signet.modulate=Color(c)
 signet.font_size=96
 signet.pixel_size=.0019
 signet.rotation.x=-PI/2
 signet.position.y=-.009
 a.add_child(signet)
 a.position=Vector3([0,-.58,.58,1.05][i],.05,0)
 caps.append(a)
 velocities.append(Vector3.ZERO)
 spin.append(Vector3.ZERO)

var level=0
var count_players=1
var length_m=8.
var titles=["У лавочки","Через бугор","Змейка"]
var ui=preload("res://interface.gd").new()
var shots=[0,0,0,0]
var failed=false
var best=ConfigFile.new()
var follow=Vector3.ZERO
var sounds=[]
var track_color=0
func _ready():
 level=get_tree().get_meta("track",0)
 count_players=get_tree().get_meta("players",1)
 length_m=[8.,11.,14.][level]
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
 obstacles()
 for i in 4:make_cap(i)
 add_child(aim)
 box(aim,Vector3(0,0,-.54),Vector3(.079,.042,.89),"ffb600")
 tube(aim,Vector3(0,0,-1.12),.135,.34,"ffb600",0).rotation.x=-PI/2
 for a in aim.get_children():a.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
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
 if count_players!=1 or get_tree().get_meta("demo",false):return
 var n=best.get_value("times",str(level),999)
 best.set_value("times",str(level),min(n,shots[0]))
 best.save("user://best.cfg")
func clear_spot(p):
 for b in sticks:
  if p.distance_to(b.get_parent().position)<.244:return false
 if cup.visible and abs(p.x-.72)<.52 and abs(p.z+6.65)<.43:return false
 if rail.visible and abs(p.x-.18)<.61 and abs(p.z+8.55)<.22:return false
 return true
func autoaim():
 var p=caps[turn].position
 var d=-p.z
 var next=min(d+2.25,length_m)
 for b in sticks:
  var gate=-b.get_parent().position.z
  if gate>d+.18 and gate<next+.65:
   next=gate
   break
 angle=atan2(mid(next)-p.x,max(.35,next-d))
func choose(i):
 track_color=i
 var a=caps[0]
 caps[0]=caps[i]
 caps[i]=a
 var n=names[0]
 names[0]=names[i]
 names[i]=n
 var c=colors[0]
 colors[0]=colors[i]
 colors[i]=c
 for k in 4:
  caps[k].visible=k<count_players
  caps[k].position=Vector3([0,-.56,.56,1.05][k],.05,0)
 stage="ready"
 standing=false
 autoaim()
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
 if !down:
  if id==hold:
   hold=-1
   if finger!=-1 and stage=="ready":shoot()
  if id==finger:cancel()
  return
 var key=ui.pick(p)
 if key=="view":view()
 elif key=="menu":restart(level,false)
 elif key=="again":restart(level,true)
 elif key=="next":restart((level+1)%3,true)
 elif stage=="choose":
  if key.begins_with("map"):restart(int(key.right(1)),false)
  if key.begins_with("color"):track_color=int(key.right(1))
  if key=="play":choose(track_color)
  if key=="number":count_players=count_players%4+1
 elif stage=="ready" and !standing:
  if key=="fire":
   if finger!=-1 and hold==-1:hold=id
  elif finger==-1:
   finger=id
   msg=""
func drag(id,v):
 if id==finger and stage=="ready":
  var factor=.001 if id==10 and Input.is_key_pressed(KEY_SHIFT) else .0025
  angle=clamp(angle+v.x*factor,-1.48,1.48)
  elevation=clamp(elevation-v.y*factor*.84,0,.43633)
func _notification(what):
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT:cancel()
func _input(e):
 if e is InputEventScreenTouch:
  if e.canceled:cancel()
  else:touch(e.index,e.position,e.pressed)
 if e is InputEventScreenDrag:drag(e.index,e.relative)
 if e is InputEventMouseButton:
  if e.button_index==1:touch(10,e.position,e.pressed)
  if e.button_index==2:cancel()
 if e is InputEventMouseMotion:drag(10,e.relative)
 if e is InputEventKey and !e.echo:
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
   elif stage!="choose":restart(level,false)
  if e.keycode==KEY_SPACE:
   if e.pressed and finger!=-1 and hold==-1:hold=11
   elif !e.pressed and hold==11:touch(11,Vector2.ZERO,false)
func _process(dt):
 var p=caps[turn].position
 follow=follow.lerp(p,1-exp(-dt*14))
 if standing:
  cam.position=Vector3(7,8,-length_m*.5)
  cam.look_at(Vector3(0,0,-length_m*.5))
  cam.fov=51
 else:
  cam.position=Vector3(follow.x,2.24+max(0,follow.y)*.62,follow.z+3.45)
  cam.rotation=Vector3(-.35,0,0)
  cam.fov=52
  if stage=="choose" and !standing:
   cam.position=Vector3(-1.16,1.55,2.97)
   cam.rotation=Vector3(-.29,.04,0)
 if hold!=-1:power=min(1,power+dt*.66)
 aim.visible=finger!=-1 and !standing
 aim.position=p+up*.103
 aim.rotation=Vector3(elevation,-angle,0)
 aim.scale.z=1+power*.96
 for part in aim.get_children():
  part.cast_shadow=0
  part.material_override.albedo_color=Color("ffe075").lerp(Color("ff5027"),power)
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
   v=v.move_toward(Vector3.ZERO,dt*2.16)
   spin[i]=spin[i].move_toward(Vector3.ZERO,dt*12)
   if abs(x-mid(d))<1.26 and clear_spot(p) and a.basis.y.y>.7:safe[i]=p
  for b in sticks:
   var delta=p-b.get_parent().position
   delta.y=0
   var normal=delta.normalized()
   if delta.length()<.234 and v.dot(normal)<0 and p.y<.76 and abs(b.rotation.x)<1:
    var impact=-v.dot(normal)
    if impact>3.8:
     b.rotation.x=-1.54
     b.position.y=.045
     sound(1)
     broken=true
     fracture_time=elapsed
     v*=.57
    else:
     sound(2)
     b.rotation.x=-min(.3,impact*.1)
     v+=normal*impact*1.42
    spin[i].x-=impact
  var local=p-rail.position
  if rail.visible and abs(local.x)<.56 and abs(local.z)<.205 and p.y<.255 and local.z*v.z<0 and !broken:
   if abs(v.z)>3.8:
    sound(1)
    broken=true
    fracture_time=elapsed
    planks[0].rotation=Vector3(-1.4,.67,0)
    planks[1].rotation=Vector3(1.35,-.8,0)
    v*=.48
   else:
    rail.rotation.x=-.16*sign(v.z)*-1
    v.z*=-.39
  var off=p-cup.position
  var radius=lerp(.17,.237,clamp(.5-off.x/.63,0.,1.))
  off.x-=clamp(off.x,-.315,.315)
  if cup.visible and off.length()<radius+.16 and v.dot(off)<0:
   sound(2)
   var impact=v.dot(off.normalized())*off.normalized()
   cup_v+=impact*1.25
   v-=impact*.65
   spin[i].x-=impact.length()*2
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
 cup.position+=cup_v*dt
 cup.position.y=max(cup.position.y,.244+height(cup.position.x,-cup.position.z))
 cup.rotation.x+=cup_v.z*dt*3
 cup_v.y-=dt*10
 if cup.position.y<=.245+height(cup.position.x,-cup.position.z):cup_v.y=0
 cup_v=cup_v.move_toward(Vector3.ZERO,dt*3)
 if broken:
  if elapsed-fracture_time>.75:resolve()
 elif (elapsed>.45 and !moving and cup_v.length()<.1) or elapsed>6 or finish!=-1:resolve()
func resolve():
 for i in count_players:
  var a=caps[i]
  if broken:a.position=start[i]
  elif i!=finish and (a.basis.y.y<.4 or a.position.y>height(a.position.x,-a.position.z)+.17 or !clear_spot(a.position)):
   a.position=safe[i]
   failed=true
  a.rotation=Vector3.ZERO
  velocities[i]=Vector3.ZERO
  spin[i]=Vector3.ZERO
 for b in sticks:b.position.y=.14
 reset_props()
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
