extends SceneTree
var g
var n=0
func _initialize():run.call_deferred()
func tick():
 g._process(.05)
 await process_frame
 n+=1
func wait_frames(num):
 for f in num:await tick()
func run():
 set_meta("demo",true)
 for level in 3:
  set_meta("track",level)
  g=load("res://main.tscn").instantiate()
  root.add_child(g)
  g.set_process(false)
  g.set_physics_process(false)
  await wait_frames(30 if level==0 else 19)
  g.choose(0)
  g.view()
  await wait_frames(32)
  g.view()
  for r in [[[.54,0,0],[.79,0,.15]],[[.69,0,0],[.87,.38,0],[.72,-.24,.1]],[[.93,.112,0],[.69,0,0],[.8,.12,.05],[.63,-.52,.14],[.73,.45,.05]]][level]:
   g.touch(0,Vector2(460,334),true)
   var start=g.angle
   g.hold=1
   for f in range(1,22):
    g.angle=lerp(float(start),float(r[1]),smoothstep(0.,16.,float(f)))
    g.elevation=r[2]*smoothstep(0.,16.,float(f))
    g.power=max(0.,r[0]*f/21.-.033)
    await tick()
   g.power=r[0]
   g.touch(1,Vector2.ZERO,false)
   while g.stage=="moving":
    for step in 9:
     if g.stage=="moving":g.step(1./180)
    await tick()
   print(n," ",g.stage," ",g.caps[0].position)
   await wait_frames(21 if g.broken else 9)
  await wait_frames(27)
  g.free()
 quit()
