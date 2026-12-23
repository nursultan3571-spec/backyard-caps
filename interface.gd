extends Control
var game
var hits={}
var ink=Color("122f2d")
var cream=Color("fff6df")
var honey=Color("ffca57")
var dark=Color("102c2bec")
var pale=Color("bccec1")
var font=ThemeDB.fallback_font
func pick(p):
 for k in hits:
  if hits[k].has_point(p):return "list" if k=="list2" else k
 return ""
func tile(x,y,w,h,c,r=18,key=""):
 var style=StyleBoxFlat.new()
 style.bg_color=c
 style.set_corner_radius_all(r)
 var rect=Rect2(x,y,w,h)
 draw_style_box(style,rect)
 if key!="":hits[key]=rect
func txt(s,x,y,w,fs,col,center=false):
 draw_string(font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_CENTER if center else HORIZONTAL_ALIGNMENT_LEFT,w,fs,col)
func button(key,s,x,y,w,c,fg,h=62):
 tile(x,y,w,h,c,17,key)
 txt(s,x,y+h*.5+8,w,22,fg,true)
func _draw():
 hits.clear()
 var g=game
 if g==null:return
 var w=size.x
 var h=size.y
 var l=g.level
 var best=g.best.get_value("v4",str(l),0)
 var mobile=OS.has_feature("mobile")
 if g.stage=="choose" and g.standing:
  button("view","К крышкам",w-236,32,170,dark,cream)
  return
 if g.stage=="edit":
  workshop(g,w,h)
  return
 if g.stage=="choose":
  var y=(h-668)*.5
  tile(55,y,462,668,dark,28)
  txt("Крышки",85,y+63,265,44,cream)
  button("number","Игроков "+str(g.count_players)+"  ›",335,y+19,155,cream,ink,55)
  for j in 5:
   var v=y+92+j*62
   var c=j==l
   tile(82,v,410,55,honey if c else Color("30514b"),13,"map"+str(j))
   txt("0%d    %s"%[j+1,g.titles[j]],100,v+36,278,21,ink if c else cream)
   var score=g.best.get_value("v4",str(j),0)
   if score:txt("★ "+str(score),380,v+35,90,20,ink if c else honey,true)
  tile(82,y+412,409,151,Color("b8b3a4"),19)
  tile(87,y+417,399,141,Color("48473f"),16)
  for j in 12:
   var p=Vector2(120+j%6*66,y+452+floor(j/6.)*70)
   hits["color"+str(j)]=Rect2(p-Vector2(31,32),Vector2(62,64))
   if j==g.track_color:draw_circle(p,32,honey)
   for k in 21:draw_circle(p+Vector2.from_angle(TAU*k/21)*24,3.9,Color(g.colors[j]))
   draw_circle(p,25,Color(g.colors[j]))
   draw_arc(p,20,0,TAU,42,cream,1.4,true)
   txt(g.emblems[j],p.x-24,p.y+8,48,23,cream,true)
  txt(g.names[g.track_color],80,y+592,410,21,cream,true)
  button("edit","Строить",82,y+606,178,cream,ink,50)
  button("play","На старт   →",270,y+606,221,honey,ink,50)
  button("view","Стоя",w-210,26,154,dark,cream)
  return
 var i=g.turn
 if g.testing:best=0
 if g.stage=="won":
  tile(w*.5-277,h*.5-108,554,216,dark,30)
  txt(g.names[i]+"   •   Финиш!",w*.5-260,h*.5-48,520,29,honey,true)
  txt("Удары   %d"%g.shots[i]+("     Рекорд   %d"%best if best else ""),w*.5-245,h*.5-7,490,21,cream,true)
  button("again","Ещё раз",w*.5-242,h*.5+19,195,cream,ink)
  button("return" if g.testing else "next","К стройке" if g.testing else ("Дальше   →" if l<4 else "Первая трасса"),w*.5-33,h*.5+19,275,honey,ink)
  return
 if mobile and g.stage=="ready" and g.finger!=-1:
  var pos=Vector2(w-145,h-117)
  draw_circle(pos,65,Color("15345270"))
  draw_arc(pos,60,-PI/2,-PI/2+TAU*g.power,48,Color("68caffdb"),6,true)
  txt("Удар",pos.x-58,pos.y+8,116,23,cream,true)

func workshop(g,w,h):
 var ed=g.editor
 var tools=g.track.TOOLS
 var selected=ed.selected
 var active=ed.index
 if active==-2:
  tile(40,25,w-80,h-50,dark)
  txt("Что положить на песок?",75,78,650,30,cream)
  button("pick","Закрыть",w-245,40,180,cream,ink)
  var width=(w-140)/6.
  for i in 36:
   var id=i if i<34 else (-3 if i==34 else -1)
   var label=tools[i] if i<34 else ("Путь" if i==34 else "Выделить")
   button("tool"+str(id),label,72+width*(i%6),132+((h-185)/6.)*floor(i/6.),width-10,honey if i<8 or i>=28 else cream,ink,63)
  return
 for i in g.track.data.parts.size():
  var row=g.track.data.parts[i]
  var at=g.cam.unproject_position(Vector3(row[1],0,-row[2]))
  if row[6]>0:draw_arc(at,13,0,TAU,28,honey,2,true)
  if i==selected:
   draw_arc(at,21,0,TAU,32,Color("228eff"),4,true)
   draw_circle(at,4,cream)
 button("exit","Меню",52,18,117,dark,cream)
 button("undo","Отмена",177,18,135,dark,cream)
 button("reset","Очистить",320,18,149,dark,cream)
 button("slot","Слот "+str(ed.slot),w/2-172,18,118,dark,honey)
 button("save","Запись",w/2-45,18,132,dark,cream)
 button("load","Загрузить",w/2+96,18,147,dark,cream)
 button("test","Испытать   →",w-260,18,205,honey,ink)
 button("zoom","Вся" if ed.zoom else "Ближе",w-164,101,114,dark,cream)
 if ed.zoom:
  button("left","←",w-164,170,54,dark,cream)
  button("right","→",w-104,170,54,dark,cream)
 for k in 2:button(["shorter","longer"][k],["−","+"][k],53+65*k,102,60,dark,cream)
 if selected>=0:
  var r=g.track.data.parts[selected]
  var labels=["Копия","Удалить","Поворот"]
  var keys=["copy","del","yaw"]
  if r[0]>=8:
   labels.append_array(["Наклон","Крен","Выше","Ниже","Открепить" if r[5] else "Закрепить","Разъед." if r[6]>0 else "Связать"])
   keys.append_array(["pitch","roll","up","down","fixed","split" if r[6]>0 else "join"])
  for j in keys.size():
   var width=(w-112)/keys.size()
   button(keys[j],labels[j],57+j*width,h-155,width-6,dark,cream,54)
 button("pick","Двигать",54,h-84,142,honey if active==-1 else cream,ink)
 button("list","Все предметы",206,h-84,211,dark,cream)
 button("prev","‹",427,h-84,66,cream,ink)
 button("list",tools[active] if active>=0 else ("Путь" if active==-3 else "Выделение"),503,h-84,225,honey,ink)
 hits["list2"]=Rect2(206,h-84,211,62)
 button("nexttool","›",738,h-84,66,cream,ink)
 var s=ed.message
 if s=="":s="Коснись песка для установки" if active>=0 else ("Меняй ось трассы касанием" if active==-3 else "Выбери центр детали и перетащи")
 tile(818,h-84,w-870,62,dark)
 txt(s,825,h-45,w-884,20,cream,true)
