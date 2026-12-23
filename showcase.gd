extends SceneTree
var g
func _initialize():run.call_deferred()
func frames(num):
 for f in num:
  g._process(1./15)
  await process_frame
func click(key,x=0.,d=4.):
 g.editor.click(g,key,g.cam.unproject_position(Vector3(x,0,-d)),0)
func play(r):
 var a=g.angle
 g.finger=0
 g.hold=1
 for f in range(1,16):
  g.angle=lerp(float(a),float(r[0]),smoothstep(0.,11.,float(f)))
  g.elevation=r[1]*smoothstep(0.,11.,float(f))
  g.power=max(0.,r[2]*f/15.-.044)
  await frames(1)
 g.power=r[2]
 g.touch(1,Vector2.ZERO,false)
 while g.stage=="moving":
  for step in 18:
   if g.stage=="moving":g.step(1./180)
  await frames(1)
 print(g.stage," ",g.caps[0].position)
 await frames(7)
func run():
 set_meta("demo",true)
 for l in [0,1,2,4,3]:
  set_meta("track",l)
  g=load("res://main.tscn").instantiate()
  root.add_child(g)
  g.set_process(false)
  g.set_physics_process(false)
  g.track_color=l
  await frames(24 if l==0 else 9)
  if l==0:
   g.editor.open(g)
   await frames(12)
   click("reset")
   g.editor.focus=4.
   click("zoom")
   await frames(8)
   click("list")
   await frames(19)
   click("tool0")
   for x in [-.94,0.,.94]:
    click("",x)
    await frames(7)
   click("tool29")
   click("")
   await frames(15)
   click("tool28")
   click("",0.,7.)
   await frames(12)
   click("test")
   await frames(14)
   await play([0.,0.,.79])
   g.back_editor()
   await frames(9)
  else:
   g.choose(l)
   g.view()
   await frames(14)
   g.view()
   await frames(9)
   for r in preload("res://routes.gd").SHOTS[l]:
    await play(r)
    if l!=3:break
   if l==3:await frames(26)
  g.free()
 quit()
