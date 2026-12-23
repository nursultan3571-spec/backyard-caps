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
var status=Label.new()
var hint=Label.new()
var overview=Label.new()
var fire=Label.new()
var selection=[]
var size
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
 return 0.0 if d<3 else 0.82*sin((d-3)*0.66)
func gauss(x):
 return exp(-x*x)
func height(x,d):
 var b=abs(x-mid(d))
 return 0.41*gauss((b-1.76+0.055*sin(4*d))/.34)+.42*gauss((d-5.8)/(.87 if d<5.8 else .31))*gauss((x-.72)/.72)-.16*gauss((d-9)/.56)*gauss((x+.95)/.52)
func terrain():
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var noise=FastNoiseLite.new()
 noise.frequency=1.65
 for j in 321:
  var d=j*.075-5
  for i in 241:
   var x=i*.075-9
   x+=sign(x)*max(0,abs(x)-6)*5
   var edge=smoothstep(1.25,1.85,abs(x-mid(d)))
   var y=height(x,d)+edge*(.035*randf()+.05*noise.get_noise_2d(x,d))
   var shade=smoothstep(-.26,.16,noise.get_noise_2d(x*.65,d*.65)+.16*noise.get_noise_2d(x*4,d*4))
   shade=lerp(shade,.84,.55*(1-edge))
   st.set_color(Color(.69,.71,.74).lerp(Color.WHITE,shade).darkened(.06*edge))
   st.set_uv(Vector2(x,d)*.31)
   st.add_vertex(Vector3(x,y,-d))
   if i and j:
    var k=j*241+i
    for t in [k-242,k-1,k,k-242,k,k-241]:st.add_index(t)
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
 outer.size=Vector2(70,40)
 var mo=m.duplicate()
 mo.uv1_scale=Vector3(21,12,1)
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
  tube(self,Vector3(x,3,-13),.39,6.4,"4b3526",.75)
  for z in [-11,-9]:
   box(self,Vector3(x,.33,z),Vector3(.62,.66,.1),"423f35")
  for j in 4:
   box(self,Vector3(x+side*(.17*j-.25),.69,-10),Vector3(.15,.065,2.7),"396254")
   box(self,Vector3(x+side*.32,.84+.16*j,-10),Vector3(.066,.135,2.7),"386358")

func obstacles():
 for d in [2.6,10.5]:
  for side in [-1,1]:
   var base=Node3D.new()
   add_child(base)
   base.position=Vector3(mid(d)+side*.29,0,-d)
   tube(base,Vector3(0,.07,0),.048,.15,"644024",.91)
   var branch=Node3D.new()
   base.add_child(branch)
   branch.position.y=.14
   tube(branch,Vector3(0,.27,0),.044,.54,"724526",.74)
   tube(branch,Vector3(side*.076,.48,0),.031,.33,"684125",.6).rotation.z=-side*.49
   sticks.append(branch)
 add_child(rail)
 rail.position=Vector3(.18,0,-8.55)
 for side in [-1,1]:
  var plank=box(rail,Vector3(.2*side,.111,0),Vector3(.395,.205,.048),"cc9254")
  planks.append(plank)
  tube(rail,Vector3(.38*side,.15,-.04),.028,.3,"8c5129")
 add_child(cup)
 for i in 9:
  tube(cup,Vector3(0,(i-4)*.07,0),.17+.008*i,.071,"fff3cf" if i%2==0 else "df4430",1.04)
 tube(cup,Vector3(0,.318,0),.215,.004,"966347")
 reset_props()
 for side in [-1,1]:
  var x=mid(13)+side*1.38
  tube(self,Vector3(x,.64,-13),.023,1.28,"764123")
  for i in 6:
   for j in 4:
    box(self,Vector3(x+side*(i+.5)*.098,.92+j*.098,-13),Vector3(.099,.099,.009),"ffffff" if (i+j)%2 else "211e19")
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
 tube(a,Vector3(0,-.029,0),.165,.039,c,1.04)
 tube(a,Vector3.ZERO,.161,.022,"ffe8ba")
 for j in 21:
  var t=j*TAU/21
  var tooth=tube(a,Vector3(sin(t),0,cos(t))*.17,.026,.099,c,1.22)
  tooth.material_override.metallic=.32
  tooth.material_override.roughness=.23
 var ring=TorusMesh.new()
 ring.inner_radius=.273/2
 ring.outer_radius=.321/2
 put(a,ring,Vector3(0,.021,0),mat("d8c49d"))
 a.position=Vector3([0,-.58,.58,1.05][i],.05,0)
 caps.append(a)
 velocities.append(Vector3.ZERO)
 spin.append(Vector3.ZERO)
func panel(l,x,y,w,h,text,c,fs=22):
 hud.add_child(l)
 l.position=Vector2(x,y)
 l.size=Vector2(w,h)
 l.text=text
 l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 l.add_theme_font_size_override("font_size",fs)
 var style=StyleBoxFlat.new()
 style.bg_color=Color(c)
 style.set_corner_radius_all(22)
 l.add_theme_stylebox_override("normal",style)
func _ready():
 seed(347)
 size=get_viewport().get_visible_rect().size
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
 sun.directional_shadow_max_distance=32
 terrain()
 obstacles()
 for i in 4:make_cap(i)
 add_child(aim)
 box(aim,Vector3(0,0,-.54),Vector3(.079,.042,.89),"ffb600")
 tube(aim,Vector3(0,0,-1.12),.135,.34,"ffb600",0).rotation.x=-PI/2
 for a in aim.get_children():a.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 add_child(hud)
 panel(status,66,22,415,61,"","241b16e8")
 panel(overview,size.x-261,22,195,64,"СТОЯ","241b16e8")
 panel(hint,size.x/2-330,size.y-74,660,52,"","241b16cf",19)
 panel(fire,size.x-254,size.y-188,180,134,"УДАР","b8451e")
 for i in 4:
  var l=Label.new()
  panel(l,size.x/2-387+i*196,size.y-119,186,74,names[i],colors[i])
  selection.append(l)
 _process(0)
func choose(i):
 var tmp=caps[0].position
 caps[0].position=caps[i].position
 caps[i].position=tmp
 var a=caps[0]
 caps[0]=caps[i]
 caps[i]=a
 var n=names[0]
 names[0]=names[i]
 names[i]=n
 for l in selection:l.hide()
 stage="ready"
func view():
 standing=!standing
 finger=-1
 hold=-1
 power=0
func touch(id,p,down):
 if !down:
  if id==hold:
   hold=-1
   if stage=="ready" and finger!=-1:shoot()
  if id==finger:
   finger=-1
   hold=-1
   power=0
  return
 if overview.get_rect().has_point(p):
  view()
  return
 if stage=="choose":
  for i in 4:
   if selection[i].get_rect().has_point(p):choose(i)
  return
 if fire.get_rect().has_point(p):
  if stage=="won":get_tree().reload_current_scene()
  elif finger!=-1 and stage=="ready":hold=id
 elif !standing and stage=="ready" and finger==-1:
  finger=id
  msg=""
func drag(id,v):
 if id==finger and stage=="ready":
  angle=clamp(angle+v.x*.003,-1.52,1.52)
  elevation=clamp(elevation-v.y*.0024,0,.43)
func _input(e):
 if e is InputEventScreenTouch and e.canceled:
  hold=-1
  finger=-1
  power=0
  return
 if e is InputEventScreenTouch:touch(e.index,e.position,e.pressed and !e.canceled)
 if e is InputEventScreenDrag:drag(e.index,e.relative)
 if e is InputEventMouseButton and e.button_index==1:touch(10,e.position,e.pressed)
 if e is InputEventMouseMotion:drag(10,e.relative)
 if e is InputEventKey and !e.echo:
  if e.keycode==KEY_TAB and e.pressed:view()
  if e.keycode==KEY_SPACE:touch(11,fire.position+Vector2.ONE,e.pressed)
func _process(dt):
 var p=caps[turn].position
 if standing:
  cam.position=Vector3(8,10,-6.5)
  cam.look_at(Vector3(0,0,-6.5))
  cam.fov=54
 else:
  cam.position=Vector3(p.x,2.28+max(0,p.y)*.65,p.z+3.32)
  cam.rotation=Vector3(-.338,0,0)
  cam.fov=52
 if hold!=-1:power=min(1,power+dt*.76)
 aim.visible=finger!=-1 and !standing
 aim.position=p+up*.115
 aim.rotation=Vector3(elevation,-angle,0)
 aim.scale.z=1+power
 overview.text="К КРЫШКЕ" if standing else "СТОЯ"
 status.text="КРЫШКИ    ·    "+("Выбери крышку" if stage=="choose" else names[turn]+"   ·   "+str(roundi(rad_to_deg(elevation)))+"°")
 fire.visible=(stage=="ready" and !standing) or stage=="won"
 fire.text="ЗАНОВО" if stage=="won" else ("УДАР\n%d%%"%roundi(power*100) if finger!=-1 else "УДАР")
 hint.text="Выберите первую крышку   /   4 игрока на одном телефоне" if stage=="choose" else ("Обзор трассы" if standing else "Веди пальцем для прицела  •  Вторым зажми и отпусти УДАР")
 hint.visible=stage!="choose"
 if msg!="":hint.text=msg
 if stage=="moving":hint.text="Преграда сломана  ·  Ход потерян" if broken else "В движении"
 if stage=="won":hint.text="Победа!   "+names[turn]
func shoot():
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
 for i in 4:
  var a=caps[i]
  var v=velocities[i]
  var p=a.position
  if v.length()<.001 and p.y<=height(p.x,-p.z)+.051:continue
  v.y-=10*dt
  p+=v*dt
  var x=p.x
  var d=-p.z
  var y=height(x,d)
  if abs(x-mid(d))>1.88 or d<-.8:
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
   if abs(x-mid(d))<1.26 and abs(d-2.6)>.42 and abs(d-10.5)>.42 and abs(d-6.65)>.55 and abs(d-8.55)>.38 and a.basis.y.y>.7:safe[i]=p
  for b in sticks:
   var delta=p-b.get_parent().position
   delta.y=0
   var normal=delta.normalized()
   if delta.length()<.234 and v.dot(normal)<0 and p.y<.76 and abs(b.rotation.x)<1:
    var impact=-v.dot(normal)
    if impact>3.8:
     b.rotation.x=-1.54
     b.position.y=.045
     broken=true
     fracture_time=elapsed
     v*=.57
    else:
     b.rotation.x=-min(.3,impact*.1)
     v+=normal*impact*1.42
    spin[i].x-=impact
  var local=p-rail.position
  if abs(local.x)<.56 and abs(local.z)<.205 and p.y<.255 and local.z*v.z<0 and !broken:
   if abs(v.z)>3.8:
    broken=true
    fracture_time=elapsed
    planks[0].rotation=Vector3(-1.4,.67,0)
    planks[1].rotation=Vector3(1.35,-.8,0)
    v*=.48
   else:
    rail.rotation.x=-.16*sign(v.z)*-1
    v.z*=-.39
  var off=p-cup.position
  off.x-=clamp(off.x,-.25,.25)
  if off.length()<.39 and v.dot(off)<0:
   var impact=v.dot(off.normalized())*off.normalized()
   cup_v+=impact*1.25
   v-=impact*.65
   spin[i].x-=impact.length()*2
  for j in 4:
   if j==i:continue
   var diff=p-caps[j].position
   if abs(diff.y)>.11:continue
   diff.y=0
   var dir=diff.normalized()
   var hit=(v-velocities[j]).dot(dir)
   if diff.length()<.39 and hit<0:
    v-=dir*hit*.82
    velocities[j]+=dir*hit*.82
  a.position=p
  a.rotation+=spin[i]*dt
  velocities[i]=v*(1-.24*dt)
  if v.length()>.06:moving=true
  if d>=13 and abs(x-mid(13))<1.45 and finish==-1:finish=i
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
 for i in 4:
  var a=caps[i]
  if broken or (abs(a.position.x-.18)<.6 and abs(a.position.z+8.55)<.2):a.position=start[i]
  elif a.basis.y.y<.4 or a.position.y>height(a.position.x,-a.position.z)+.17 or a.position.distance_to(Vector3(.72,.05,-6.65))<.54:a.position=safe[i]
  a.rotation=Vector3.ZERO
  velocities[i]=Vector3.ZERO
  spin[i]=Vector3.ZERO
 for b in sticks:b.position.y=.14
 reset_props()
 if finish!=-1 and !broken:
  turn=finish
  stage="won"
  return
 msg="Сломано! Крышка возвращена. Ход переходит дальше." if broken else ""
 turn=(turn+1)%4
 stage="ready"
 elevation=0
 var p=caps[turn].position
 angle=atan2(mid(2-p.z)-p.x,2)
