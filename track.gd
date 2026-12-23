extends RefCounted
# Positions in the file are [tool, x, distance, yaw, burial, fixed, joint, pitch, roll].
const TOOLS=["Яма","Насыпь","Трамплин","Полувал","Вода","Рыхлый","Укатать","Сгладить",
 "Веточка","Рогатка","Палочка","Эскимо","Стакан","Вафля","Бутылка 0,5","Бутылка 1,5","Тоннель","Пробка","Коробок","Картон","Камешек","Плитняк","Кирпич","Ложка","Шланг","Соломинка","Линейка","Резинка",
 "Домик","Мостик","Шлагбаум","Качели","Заборчик","Арка"]
const LABELS=["У лавочки","После пломбира","Змейка","Через овраг","До темноты"]
var data={}
var stamps=[]
var items=[]
var spans=[]
func load_map(raw):
 data=raw.duplicate(true)
 index()
func index():
 stamps=[]
 items=[]
 spans=[]
 for row in data.parts:
  if row[0]<8:stamps.append(row)
  else:
   items.append(row)
   if int(row[0]) in [19,26,29,31]:spans.append(row)
func place(id,x,d,yaw=0.0):
 var r=[id,x,d,yaw,0.,!(id in [12,13,14,15,17,18,20,23,25]),0,0.,0.]
 data.parts.append(r)
 index()
 return r
func mid(d):
 var a=data.path
 var t=clampf(d,0,a.size()-1.001)
 var k=floori(t)
 return cubic_interpolate(a[k],a[k+1],a[max(0,k-1)],a[min(k+2,a.size()-1)],t-k)
func local(row,x,d):
 return Vector2(x-row[1],row[2]-d).rotated(row[3])
func ground(x,d):
 var b=abs(x-mid(d))
 var n=(b-1.8+.045*sin(4*d+x)+.036*cos(6*x-d))/.31
 var y=(.42+.038*sin(3*d))*exp(-n*n)
 for a in stamps:
  if abs(a[2]-d)>2.0:continue
  var p=local(a,x,d)
  var t=p.length_squared()
  match int(a[0]):
   0:y-=.63*(1-smoothstep(.29,1.05,t))
   1:y+=.39*exp(-t*2.5)
   2:y+=.47*(1-smoothstep(.24,.86,abs(p.x)))*smoothstep(-1.42,.16,-p.y)*(1-smoothstep(.14,.52,-p.y))
   3:y+=.53*(1-smoothstep(.78,1.12,abs(p.x)))*(1-smoothstep(.05,.42,abs(p.y)))
   7:y*=smoothstep(.15,1.,t)
 return clampf(y,-.86,.88)
func surface(x,d):
 var kind=6
 for r in stamps:
  if r[0]>=4 and r[0]<=6 and Vector2(x-r[1],d-r[2]).length_squared()<1.12:kind=int(r[0])
 return kind
func ids():
 return JSON.stringify(data).sha256_text().left(12)
func save_slot(slot):
 var f=FileAccess.open("user://yard%d.json"%slot,FileAccess.WRITE)
 if f==null:return false
 f.store_string(JSON.stringify(data))
 f.close()
 return true
func read_slot(slot):
 var path="user://yard%d.json"%slot
 if !FileAccess.file_exists(path):return false
 var raw=JSON.parse_string(FileAccess.get_file_as_string(path))
 if !(raw is Dictionary) or raw.get("version")!=1 or !(raw.get("path") is Array) or !(raw.get("parts") is Array):return false
 if raw.path.size()<10 or raw.path.size()>42 or raw.parts.size()>100:return false
 for x in raw.path:
  if typeof(x)!=TYPE_FLOAT or abs(x)>2.6:return false
 for r in raw.parts:
  if !(r is Array) or r.size()!=9:return false
  for k in [0,1,2,3,4,6,7,8]:
   if typeof(r[k])!=TYPE_FLOAT or abs(r[k])>500:return false
  if r[0]<0 or r[0]>=TOOLS.size() or typeof(r[5])!=TYPE_BOOL:return false
  r[0]=int(r[0])
 load_map(raw)
 return true
func blank(n):
 var a=[]
 for i in n+1:a.append(0.)
 load_map({"version":1,"path":a,"parts":[]})
func official(idx):
 blank([16,20,24,29,35][idx])
 for k in data.path.size():
  data.path[k]=[.38,.69,.82,1.,1.22][idx]*sin(max(0,k-4)*[.4,.42,.43,.47,.44][idx])
 match idx:
  0:
   place(33,0,3)
   place(1,1.,6)
   place(12,-.88,8)
   place(28,mid(11),11)
   place(6,0,13)
  1:
   place(28,0,3)
   place(10,-.56,5,1.57)
   place(2,.5,7)
   place(12,.56,8.13)
   place(13,-1.54,12)
   place(0,.2,13)
   place(33,mid(16),16)
   place(18,.48,18)
  2:
   place(33,0,2.7)
   for i in 5:
    var d=5.+i*2.63
    place(3,mid(d)+(.93 if i%2 else -.93),d)
   place(5,mid(17),17)
   place(28,mid(19),19)
   place(14,mid(21)+.97,21,1.55)
  3:
   place(4,0,3)
   for d in [7.,17.,25.]:
    for x in [-.96,0.,.96]:place(0,mid(d)+x,d)
    place(29,mid(d),d)
   place(16,mid(11),11)
   place(20,mid(13)-.6,13)
   place(2,mid(21),21)
  4:
   place(28,0,2.6)
   place(2,.52,6)
   place(32,.61,7.21)
   place(14,mid(9)-.85,9,1.4)
   for i in 3:place(3,mid(11+2*i)+(.93 if i%2 else -.93),11+2*i)
   place(4,mid(17),17)
   place(16,mid(19),19)
   for x in [-1.,0.,1.]:place(0,mid(23)+x,23)
   place(29,mid(23),23)
   place(31,mid(26),26)
   place(15,mid(28)+1.,28,1.57)
   place(28,mid(30),30)
   place(12,mid(32)-.87,32)
