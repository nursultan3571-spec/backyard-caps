extends RefCounted
var index=-1
var selected=-1
var history=[]
var slot=1
var focus=8.
var zoom=false
var message=""
var grab=-1
var pointer=Vector2.ZERO
var moved=false
var joint=-1
var group=1
func open(g):
 grab=-1
 joint=-1
 g.cancel()
 g.testing=false
 g.stage="edit"
 g.standing=false
 for a in g.caps:a.hide()
 focus=clamp(focus,0.,g.length_m)
func camera(g):
 var c=g.cam
 c.keep_aspect=Camera3D.KEEP_WIDTH
 c.projection=Camera3D.PROJECTION_ORTHOGONAL
 c.size=11 if zoom else g.length_m+4
 c.position=Vector3(0,14,-focus if zoom else -g.length_m/2.)
 c.look_at(c.position+Vector3.DOWN,Vector3.LEFT)
func coords(g,p):
 var t=g.cam.project_ray_origin(p)
 return Vector2(t.x,-t.z)
func snap(g):
 history.append(g.track.data.duplicate(true))
 if history.size()>50:history.pop_front()
func change(g):
 g.rebuild()
 grab=-1
 joint=-1
func click(g,key,p,id):
 var tr=g.track
 var parts=tr.data.parts
 var row=parts[selected] if selected>=0 else null
 message=""
 if key!="":grab=-1
 match key:
  "test":
   g.testing=true
   g.choose(g.track_color)
   return
  "exit":g.restart(g.level,false)
  "reset":
   snap(g)
   tr.blank(int(g.length_m))
   selected=-1
   change(g)
  "slot":slot=slot%5+1
  "save":message="Слот %d сохранён"%slot if tr.save_slot(slot) else "Ошибка записи"
  "load":
   snap(g)
   if tr.read_slot(slot):
    selected=-1
    message="Загружено • %d"%slot
    change(g)
   else:
    history.pop_back()
    message="Нет карты в слоте"
  "undo":
   if history.size():
    tr.load_map(history.pop_back())
    selected=-1
    change(g)
  "prev","nexttool":
   index=posmod(index+1+(1 if key=="nexttool" else -1),tr.TOOLS.size()+1)-1
   selected=-1
   joint=-1
  "pick":
   index=-1
   joint=-1
  "list":index=-2
  "zoom":
   zoom=!zoom
   if selected>=0:focus=row[2]
  "left","right":
   zoom=true
   focus=clamp(focus+(-4 if key=="left" else 4),0,g.length_m)
  "shorter","longer":
   if key=="longer" and tr.data.path.size()<42:
    snap(g)
    tr.data.path.append(tr.data.path.back())
    change(g)
   elif key=="shorter" and g.length_m>9:
    for a in parts:
     if a[2]>g.length_m-2:
      message="Освободи финиш"
      return
    snap(g)
    tr.data.path.pop_back()
    change(g)
  "join":
   if selected>=0:
    joint=selected
    index=-1
    message="Выбери вторую деталь"
  "del","copy","yaw","down","up","fixed","roll","pitch","split":
   if selected<0:return
   snap(g)
   match key:
    "del":
     parts.remove_at(selected)
     selected=-1
    "copy":
     if parts.size()<100:
      parts.append(row.duplicate())
      selected=parts.size()-1
      parts.back()[2]=clamp(row[2]+.75,1.,g.length_m-1)
      parts.back()[6]=0
    "yaw":row[3]=wrapf(row[3]+PI/12,-PI,PI)
    "pitch":row[7]=wrapf(row[7]+PI/12,-PI,PI)
    "roll":row[8]=wrapf(row[8]+PI/12,-PI,PI)
    "down","up":row[4]=clamp(row[4]+(.05 if key=="down" else -.05),-1.5,.7)
    "fixed":row[5]=!row[5]
    "split":row[6]=0
   tr.index()
   change(g)
  "":
   var at=coords(g,p)
   if abs(at.x)>4.2:return
   var x=clamp(at.x,-3.8,3.8)
   var d=clamp(at.y,1.,g.length_m-1.)
   if index==-3:
    snap(g)
    var k=roundi(d)
    tr.data.path[k]=clamp(x,-2.3,2.3)
    change(g)
   elif index==-1:
    var closest=-1
    var dist=.57 if zoom else max(.7,g.length_m*.035)
    for i in parts.size():
     var diff=at.distance_to(Vector2(parts[i][1],parts[i][2]))
     if diff<dist:
      dist=diff
      closest=i
    selected=closest
    if closest<0:return
    if joint!=-1 and joint!=closest:
     snap(g)
     for r in parts:group=max(group,int(r[6])+1)
     var a=parts[joint][6]
     var b=parts[closest][6]
     for r in parts:
      if r[6]>0 and r[6] in [a,b]:r[6]=group
     parts[joint][6]=group
     parts[closest][6]=group
     message="Связано"
     change(g)
    else:
     snap(g)
     grab=id
     pointer=at
     moved=false
   elif index>=0:
    if parts.size()>=100:
     message="Лимит 100 деталей"
     return
    snap(g)
    tr.place(index,x,d)
    selected=parts.size()-1
    change(g)
  _:
   if key.begins_with("tool"):
    index=int(key.substr(4))
    selected=-1
    joint=-1
func drag(g,id,p):
 if grab!=id or selected<0:return
 var at=coords(g,p)
 var shift=at-pointer
 if shift.length()<.025:return
 var rows=g.track.data.parts
 var r=rows[selected]
 for i in rows.size():
  if i==selected or (r[6]>0 and rows[i][6]==r[6]):
   rows[i][1]=clamp(rows[i][1]+shift.x,-3.8,3.8)
   rows[i][2]=clamp(rows[i][2]+shift.y,1.,g.length_m-1.)
 for obj in g.props.active:
  var a=obj.row
  if is_same(a,r) or (r[6]>0 and a[6]==r[6]):
   var y=0. if obj.id==29 else g.track.ground(a[1],a[2])
   obj.n.position=Vector3(a[1],y-a[4],-a[2])
 pointer=at
 moved=true
func release(g,id):
 if id==grab:
  grab=-1
  if moved:change(g)
  else:history.pop_back()
