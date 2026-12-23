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
  if hits[k].has_point(p):return k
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
 var best=g.best.get_value("times",str(l),0)
 var mobile=OS.has_feature("mobile")
 if g.stage=="choose" and g.standing:
  button("view","К крышкам",w-236,32,170,dark,cream)
  return
 if g.stage=="choose":
  var y=(h-622)*.5
  tile(60,y,472,622,dark,32)
  txt("В О   Д В О Р Е",96,y+52,350,18,honey)
  txt("Крышки",92,y+126,400,69,cream)
  for i in 3:
   var v=y+154+i*70
   var chosen=i==l
   tile(92,v,406,60,honey if chosen else Color("30514b"),14,"map"+str(i))
   txt("0%d    %s"%[i+1,g.titles[i]],110,v+38,284,22,ink if chosen else cream)
   for j in 3:tile(427+j*17,v+33-j*6,10,9+j*6, (ink if chosen else honey) if j<=i else Color("5c766e"),4)
  button("number","Игроков     "+str(g.count_players)+"   ›",92,y+376,195,cream,ink)
  txt((("Рекорд   %d"%best) if best else "Без рекорда") if g.count_players==1 else "По очереди",309,y+416,184,20,pale,true)
  for i in 4:
   var p=Vector2(142+i*102,y+485)
   hits["color"+str(i)]=Rect2(p-Vector2(42,37),Vector2(84,74))
   if i==g.track_color:draw_circle(p,36,honey)
   draw_circle(p,30,Color(g.colors[i]))
   txt(["★","◆","▲","●"][i],p.x-29,p.y+10,58,28,cream,true)
  button("play","На старт    →",92,y+536,406,honey,ink)
  button("view","К крышкам" if g.standing else "Стоя",w-236,32,170,dark,cream)
  return
 var i=g.turn
 button("menu","Трассы",62,28,133,dark,cream)
 button("view","К крышке" if g.standing else "Стоя",w-217,28,155,dark,cream)
 tile(w*.5-242,24,484,83,dark)
 txt("0%d   /   %s"%[l+1,g.titles[l]],w*.5-217,58,292,22,cream)
 txt("Удары   %d"%g.shots[i],w*.5+86,58,145,21,honey)
 tile(w*.5-213,80,426,5,Color("729184"),2)
 for j in range(g.count_players-1,-1,-1):
  var x=w*.5-213+426*clamp(-g.caps[j].position.z/g.length_m,0,1)
  draw_circle(Vector2(x,82),11 if i==j else 8,cream)
  draw_circle(Vector2(x,82),8 if i==j else 6,Color(g.colors[j]))
 if g.stage=="won":
  tile(w*.5-277,h*.5-108,554,216,dark,30)
  txt(g.names[i]+"   •   Финиш!",w*.5-260,h*.5-48,520,38,honey,true)
  txt("Удары   %d"%g.shots[i]+("     Рекорд   %d"%best if best else ""),w*.5-245,h*.5-7,490,21,cream,true)
  button("again","Ещё раз",w*.5-242,h*.5+19,195,cream,ink)
  button("next","Дальше   →" if l<2 else "Первая трасса",w*.5-33,h*.5+19,275,honey,ink)
  return
 if g.standing:
  for j in g.count_players:
   var p=g.cam.unproject_position(g.caps[j].position)
   draw_arc(p,18,0,TAU,36,cream,2,true)
  if g.count_players>1:
   for k in g.count_players:
    var x=w/2-g.count_players*117+234*k
    tile(x,h-96,219,60,dark)
    draw_circle(Vector2(x+25,h-66),11,Color(g.colors[k]))
    txt(g.names[k]+"   ·   "+str(g.shots[k]),x+49,h-58,165,22,honey if k==i else cream)
   return
  tile(w/2-174,h-88,348,56,dark)
  txt("СТАРТ     →     ФИНИШ",w/2-174,h-52,348,20,cream,true)
  return
 tile(62,h-142,288,111,dark)
 draw_circle(Vector2(90,h-109),11,Color(g.colors[i]))
 txt(g.names[i],112,h-101,126,22,cream)
 txt("%d°"%roundi(rad_to_deg(g.elevation)),260,h-101,70,24,honey,true)
 for j in 20:tile(83+9*j,h-76,7,19,honey if j<roundi(g.power*20) else Color("546e65"),3)
 txt("%d%%"%roundi(g.power*100),268,h-59,72,19,cream,true)
 if g.stage=="ready":
  button("fire",("УДАР" if mobile else "Пробел") if g.hold==-1 else "Отпусти",w-240,h-150,175,honey if g.finger!=-1 else cream,ink,112)
 var line="Веди пальцем по песку" if mobile else "Зажми ЛКМ и веди мышью"
 if g.finger!=-1:line="Зажми УДАР вторым пальцем" if mobile else "Удерживай пробел   •   Shift для точности"
 if g.hold!=-1:line="Отпусти для щелчка"
 if g.stage=="moving":line="Сломано! Ход потерян" if g.broken else ""
 elif g.msg!="":line=g.msg
 if line!="":
  tile(w*.5-306,h-90,612,52,dark,25)
  txt(line,w*.5-300,h-56,600,20,cream,true)
