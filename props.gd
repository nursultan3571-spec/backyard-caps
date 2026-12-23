extends RefCounted
var game
var active=[]
var world
# Each shape has its own visual, contacts, anchor and return transform.
func build(g):
 game=weakref(g)
 if is_instance_valid(world):world.free()
 world=Node3D.new()
 g.add_child(world)
 active=[]
 for row in g.track.items:spawn(g,row)
func rod(g,n,a,b,r,c):
 var t=g.tube(n,(a+b)*.5,r,a.distance_to(b),c,.86)
 t.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
 return t
func spawn(g,row):
 var n=Node3D.new()
 world.add_child(n)
 var id=int(row[0])
 var origin=Vector3(row[1],g.track.ground(row[1],row[2])-row[4],-row[2])
 if id==29:origin.y=-row[4]
 n.position=origin
 n.rotation=Vector3(row[7],row[3],row[8])
 var o={"n":n,"row":row,"id":id,"home":n.transform,"velocity":Vector3.ZERO,"pieces":[],"tilt":0.,"rate":0.,"fallen":false,"blocks":[],"mass":.6}
 active.append(o)
 var wood="d7a46b"
 var bark="704328"
 var white="fff1cb"
 match id:
  8,9:
   rod(g,n,Vector3.ZERO,Vector3(.05,.95,.02),.054,bark)
   if id==9:rod(g,n,Vector3(.03,.51,0),Vector3(-.19,.92,0),.04,bark)
   rect(o,0,0,.07,.06,.95)
  10,11,19,26,31:
   var w={10:.13,11:.23,19:1.,26:.5,31:.62}[id]
   var l=1.36 if id<12 else (2. if id==19 else 3.45)
   var y=.14 if id==31 else .025
   var plank=g.box(n,Vector3(0,y,0),Vector3(w,.05,l),"b98548" if id==19 else wood)
   o.pieces.append(plank)
   if id<12:
    for j in [-1,1]:g.tube(n,Vector3(0,y,j*l*.5),w*.5,.05,wood)
   if id>=26:
    for j in 34:g.box(plank,Vector3(-w*.42,.026,j*.1-1.65),Vector3(.11 if j%5==0 else .056,.004,.009),"533524")
   if id==31:rod(g,n,Vector3(-.36,.06,0),Vector3(.36,.06,0),.09,"806548")
  12,13,14,15,16:
   var radius=[.39,.36,.385,.51,.59][id-12]
   var half=[.49,.53,.98,1.58,1.12][id-12]
   o.radius=radius
   o.half=half
   o.mass=[.4,.29,.74,1.2,2.][id-12]
   var shell=Node3D.new()
   n.add_child(shell)
   o.pieces.append(shell)
   shell.position.y=radius
   if id!=16:shell.rotation.y=PI/2
   for j in 32:
    var t=TAU*j/32
    var c="9ecdd5"
    if id==12:c=white if j%4<2 else "cf3d35"
    if id==13:c="e1a45d" if j%2 else "c88c46"
    var wall=g.box(shell,Vector3(sin(t),cos(t),0)*radius,Vector3(radius*.202,.019,half*2),c)
    wall.rotation.z=-t
    if id>=14:
     wall.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
     wall.material_override.albedo_color.a=.36
     wall.cast_shadow=0
   for j in [-1,1]:
    var ring=TorusMesh.new()
    ring.inner_radius=radius-.018
    ring.outer_radius=radius+.021
    g.put(shell,ring,Vector3(0,0,j*half),g.mat(white if id<14 else "86b9bb")).rotation.x=PI/2
   if id!=16:
    g.tube(shell,Vector3(0,0,-half),radius,.024,"b57c42" if id<14 else "80aab2").rotation.x=PI/2
   if id in [14,15]:
    g.tube(shell,Vector3(0,0,half+.14),radius,.31,"99c7cb",.34).rotation.x=PI/2
    g.tube(shell,Vector3(0,0,half+.36),radius*.34,.15,"22559c").rotation.x=PI/2
    g.tube(shell,Vector3.ZERO,radius+.018,.77,"197095" if id==14 else "187756").rotation.x=PI/2
    for j in [-1,1]:g.tube(shell,Vector3(0,0,j*.32),radius+.024,.046,white).rotation.x=PI/2
   if id==16:
    for j in [-1,1]:rect(o,j*radius,0,.034,half,.87)
   else:rect(o,0,0,half,radius,radius*2)
  17,20,21:
   var r=[.18,.32,.48][0 if id==17 else id-19]
   var h=.36 if id==20 else .16
   g.tube(n,Vector3(0,h*.5,0),r,h,"1c8c9c" if id==17 else "837465",1. if id==17 else .7)
   rect(o,0,0,r,r,h)
  18,22:
   var dims=Vector3(.62,.22,.42) if id==18 else Vector3(1.45,.72,1.12)
   g.box(n,dims/2*Vector3.UP,dims,"d5b182" if id==18 else "aa5031")
   if id==18:g.box(n,Vector3(0,.112,0),Vector3(.41,.23,.43),"af4637")
   rect(o,0,0,dims.x/2,dims.z/2,dims.y)
  23:
   g.box(n,Vector3(0,.04,0),Vector3(.11,.045,1.35),white)
   g.tube(n,Vector3(0,.062,.72),.25,.084,white).scale.z=1.44
   rect(o,0,0,.09,.68,.09)
   rect(o,0,.72,.24,.34,.11)
  24,25,27,30,32:
   var r={24:.16,25:.042,27:.026,30:.047,32:.1}[id]
   var y=.15 if id in [27,30,32] else r
   if id>=27:
    for j in [-1,1]:rod(g,n,Vector3(.69*j,0,0),Vector3(.69*j,.39,0),.046,bark)
   for j in [-1,1]:
    var a=Vector3(.7*j,y,0)
    var part
    if id==32:part=g.box(n,a/2+Vector3.UP*y*.5,Vector3(.7,.28,.05),wood)
    else:part=rod(g,n,a,Vector3(0,y,0),r,{24:"557a47",25:"e33b35",27:"f77f39",30:wood}[id])
    o.pieces.append(part)
   rect(o,0,0,.72,r,y+r)
  28,33:
   for j in [-1,1]:
    var a=Vector3(.57*j,0,0)
    var b=Vector3(.01*j,1.23,0) if id==28 else Vector3(.55*j,.81,0)
    var piece=rod(g,n,a,b,.052,bark)
    if id==33:rod(g,piece,Vector3.ZERO,Vector3(.19*j,.36,0),.035,bark)
    o.pieces.append(piece)
  29:
   for j in [-1,1]:
    g.box(n,Vector3(j*.43,-.015,0),Vector3(.083,.09,2.62),bark)
   for j in 18:
    var p=g.box(n,Vector3(0,.042,(j-8.5)*.145),Vector3(1.34,.048,.138),wood if j%3 else "e8bd86")
    for side in [-1,1]:g.tube(p,Vector3(.67*side,0,0),.069,.048,wood)
func rect(o,x,z,w,h,top):
 o.blocks.append([Vector2(x,z),Vector2(w,h),top])
func floor_at(x,d,y):
 for o in active:
  if o.id not in [10,11,19,26,29,31]:continue
  var p=o.n.transform.affine_inverse()*Vector3(x,y,-d)
  var half={10:.069,11:.119,19:.50,26:.25,29:.724,31:.31}[o.id]
  var reach=1.31 if o.id==29 else (1.72 if o.id>=26 else (1. if o.id==19 else .68))
  if abs(p.x)<half and abs(p.z)<reach:
   var lift=.066 if o.id==29 else (.165+o.tilt*p.z if o.id==31 else .05)
   # Let the rounded rim ride over the low lip of the first and last slats.
   if o.id==29:lift*=smoothstep(0.,.28,reach-abs(p.z))
   y=max(y,(o.n.transform*Vector3(p.x,lift,p.z)).y)
 return y
func contacts(o,p):
 var local=o.n.transform.affine_inverse()*p
 var a=Vector2(local.x,local.z)
 if o.id in [28,33]:
  if local.y>(1.28 if o.id==28 else .9):return Vector3.ZERO
  var span=.57-(.455*max(0.,local.y) if o.id==28 else .01)
  var d=a-Vector2(span*signf(local.x if local.x!=0 else .001),0)
  if abs(local.x)<.001 and span>.247:return Vector3.ZERO
  if d.length()<.245:return o.n.basis*Vector3(d.x,0,d.y).normalized()
 for b in o.blocks:
  if local.y>b[2]+.05 or local.y<-.06:continue
  var v=a-b[0]
  var delta=v-v.clamp(-b[1],b[1])
  if delta.length()<.19:return o.n.basis*Vector3(delta.x,0,delta.y).normalized()
 return Vector3.ZERO
func solid(p):
 for o in active:
  if contacts(o,p)!=Vector3.ZERO:return true
 return false
func impact(i,p,v):
 var g=game.get_ref()
 for o in active:
  if o.fallen:continue
  if o.id==31:
   var u=o.n.to_local(p)
   if abs(u.x)<.31 and abs(u.z)<1.7 and u.y<.26:o.rate+=.018*u.z
  var normal=contacts(o,p)
  if normal==Vector3.ZERO:continue
  var hit=-(v-o.velocity).dot(normal)
  if hit<=0:continue
  if hit>.32:g.sound(2)
  if o.id in [28,30,32,33]:
   o.rate+=hit*.61
   v+=normal*hit*(1.38 if hit<3.6 else .86)
  elif o.row[5]:
   v+=normal*hit*(1.95 if o.id==27 else 1.52)
  else:
   var impulse=normal*hit*1.46/(1.+o.mass)
   v+=impulse*o.mass
   for peer in active:
    if o==peer or (o.row[6]>0 and peer.row[6]==o.row[6]):peer.velocity-=impulse
  g.spin[i].x-=hit*.43
 return v
func advance(dt):
 var g=game.get_ref()
 var moving=false
 for o in active:
  if o.velocity.length()>.01:
   o.n.position+=o.velocity*dt
   o.n.position.y=g.track.ground(o.n.position.x,-o.n.position.z)-o.row[4]
   if o.id in [12,13,14,15]:o.pieces[0].rotate_object_local(Vector3.RIGHT,o.velocity.z*dt/o.radius)
   o.velocity=o.velocity.move_toward(Vector3.ZERO,dt*3.7)
   moving=true
  if o.fallen:continue
  if o.id==31:
   o.tilt=clamp(o.tilt+o.rate*dt,-.085,.085)
   o.rate=lerp(o.rate,-o.tilt*2,dt*8)
   o.pieces[0].rotation.x=-o.tilt
  elif o.rate!=0 or o.tilt!=0:
   o.rate-=dt*(12*o.tilt+2.5*o.rate)
   o.tilt+=dt*o.rate
   o.n.rotation.x=o.row[7]-o.tilt
   if o.tilt>.42:
    o.fallen=true
    for j in o.pieces.size():
     var piece=o.pieces[j]
     piece.rotation=Vector3(0,(-1 if j==0 else 1)*.53,PI/2 if o.id!=32 else 0.)
     piece.position=Vector3(-.8 if j==0 else .8,.057,-.35)
    if !g.broken:
     g.broken=true
     g.fracture_time=g.elapsed
     g.sound(1)
   elif abs(o.rate)>.1:moving=true
 return moving
