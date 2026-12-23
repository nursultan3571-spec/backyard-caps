extends SceneTree
var g
var errors=0
func _initialize():run.call_deferred()
func verify(ok,label):
 if !ok:
  push_error(label)
  errors+=1
func play(r):
 g.angle=r[0]
 g.elevation=r[1]
 g.power=r[2]
 g.shoot()
 while g.stage=="moving":g.step(1./180)
func click(k,p=Vector2.ZERO):
 g.editor.click(g,k,p,0)
func run():
 set_meta("demo",true)
 for l in 5:
  set_meta("track",l)
  g=load("res://main.tscn").instantiate()
  root.add_child(g)
  g.choose(l)
  for r in preload("res://routes.gd").SHOTS[l]:
   play(r)
  print(l," ",g.stage," ",g.shots[0])
  verify(g.stage=="won","finish "+str(l))
  if l<4:g.free()
 g.editor.open(g)
 click("reset")
 g._process(0)
 var p=g.cam.unproject_position(Vector3(0,0,-4))
 click("tool14")
 click("",p)
 click("pick")
 click("",p)
 g.drag(0,Vector2.ZERO,g.cam.unproject_position(Vector3(.8,0,-4)))
 g.editor.release(g,0)
 verify(abs(g.track.items[0][1]-.8)<.01,"drag")
 click("undo")
 verify(abs(g.track.items[0][1])<.01,"undo")
 g.editor.slot=99
 click("save")
 click("reset")
 click("load")
 verify(g.track.items.size()==1,"load")
 click("test")
 play([0.,0.,.82])
 g.back_editor()
 verify(g.stage=="edit" and !g.testing,"return")
 click("reset")
 for x in [-.94,0.,.94]:g.track.place(0,x,4.)
 g.track.place(29,0.,4.)
 g.rebuild()
 click("test")
 play([0.,0.,.79])
 print("Bridge exit ",g.caps[0].position)
 verify(-g.caps[0].position.z>5.31,"bridge entry and exit")
 g.back_editor()
 click("reset")
 for i in 34:g.track.place(i,0.,i+1.)
 g.rebuild()
 verify(g.props.active.size()==26,"catalog")
 g.track.official(0)
 g.rebuild()
 g.count_players=4
 for power in [.55,1.]:
  g.choose(11)
  var origin=g.caps[0].position
  play([.185,0.,power])
  print("power ",power," broken ",g.broken," ",g.caps[0].position)
  verify(g.broken==(power==1.),"break threshold")
  verify(!g.broken or origin==g.caps[0].position,"return to origin")
  verify(g.turn==1,"next turn")
 g.choose(1)
 g.touch(0,Vector2(560,350),true)
 g.touch(1,Vector2(1130,550),true)
 g._process(.5)
 g.touch(1,Vector2.ZERO,false)
 verify(g.stage=="moving","touch")
 g.free()
 await create_timer(.55).timeout
 print("Errors ",errors)
 quit(errors)
