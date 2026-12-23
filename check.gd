extends SceneTree
# Regression runs use the same three substeps per physics tick as the game.
func _initialize():
 run.call_deferred()

func run():
 set_meta("demo",true)
 var routes=[
  [[.54,0,0],[.79,0,.15]],
  [[.69,0,0],[.87,.38,0],[.72,-.24,.1]],
  [[.93,.112,0],[.69,0,0],[.8,.12,.05],[.63,-.52,.14],[.73,.45,.05]]
 ]
 for level in 3:
  set_meta("track",level)
  var g=load("res://main.tscn").instantiate()
  root.add_child(g)
  g.set_process(false)
  g.set_physics_process(false)
  g.choose(0)
  g.ui.hits["fire"]=Rect2(1200,520,170,112)
  g.touch(0,Vector2(400,300),true)
  g.touch(1,Vector2(1250,570),true)
  g._process(.6)
  assert(g.power>.3)
  g.touch(0,Vector2.ZERO,false)
  g.touch(1,Vector2.ZERO,false)
  assert(g.stage=="ready" and g.shots[0]==0)
  g.view()
  assert(g.standing)
  g.view()
  for r in routes[level]:
   g.angle=0
   g.elevation=0
   g.touch(0,Vector2(400,300),true)
   g.drag(0,Vector2(r[1]/.0025,-r[2]/.0021))
   g.touch(1,Vector2(1250,570),true)
   g._process(r[0]/.66)
   g.touch(1,Vector2.ZERO,false)
   assert(g.stage=="moving")
   while g.stage=="moving":g.step(1./180)
   if level==2 and g.shots[0]==1:
    assert(g.broken and g.caps[0].position==g.start[0])
  print("Track ",level+1, " ",g.stage," strokes ",g.shots)
  assert(g.stage=="won")
  if level==2:
   g.stage="ready"
   g.count_players=4
   g.choose(0)
   g.angle=.112
   g.power=.93
   g.shoot()
   while g.stage=="moving":g.step(1./180)
   assert(g.broken and g.turn==1)
   for k in 4:assert(g.caps[k].position==g.start[k])
   g.turn=0
   g.angle=.112
   g.power=.55
   g.shoot()
   var moved=false
   while g.stage=="moving":
    g.step(1./180)
    if g.sticks[1].rotation.x!=0:moved=true
   assert(moved and !g.broken and g.turn==1)
   print("Multiplayer rollback and light contact OK")
  g.queue_free()
  await process_frame
 await create_timer(.8).timeout
 quit()
