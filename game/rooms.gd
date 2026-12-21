extends "res://trial.gd"

const NAMES=["ELEKTRİK","ARŞİV","KAZAN","TELSİZ"]
const CENTERS=[Vector3(-4.5,0,6),Vector3(4.5,0,6),Vector3(4.5,0,-6),Vector3(-4.5,0,-6)]
const COLORS=["ffc358","88cbff","ff6740","68eaca"]
const HINTS=["İki sigorta seç. Akım toplamı hedefe eşit olmalı.","Vardiya 22.00’de başlar. Kayıtları eskiden yeniye seç.","Bir kol, kendi lambasını ve iki yanındakileri tersine çevirir.","Beş sinyali izle. Sonra aynı tuşlara aynı sırayla bas."]
var deep=true
var done=[false,false,false,false]
var panels=[]
var beacons=[]
var selected=[]
var target_sum=0
var switches=[3,5,8,12]
var times=[]
var bits=0
var initial_bits=0
var pattern=[]
var active=-1
var playback=-1.0
var played=-1
var feedback=""
var console_ui=Control.new()
var safe=0.0
var path_to_goal=PackedVector2Array()
var last_cell=Vector2i(100,100)
var destination=Vector3.ZERO
var rng=RandomNumberGenerator.new()

func _ready():
 rng.randomize()
 deep=not testing and not isolated
 super()
 ui.add_child(console_ui)
 console_ui.size=Vector2(1440,810)
 console_ui.hide()
 generate()
 if "--deep-route" in OS.get_cmdline_user_args(): full_run()
 elif "--rooms" in OS.get_cmdline_user_args(): room_test()
 elif "--gallery" in OS.get_cmdline_user_args(): gallery()

func generate():
 var a=rng.randi_range(0,3)
 var b=(a+rng.randi_range(1,3))%4
 target_sum=switches[a]+switches[b]
 times=[rng.randi_range(0,54),rng.randi_range(65,115),rng.randi_range(125,175),rng.randi_range(185,235)]
 for j in range(3,0,-1):
  var k=rng.randi_range(0,j)
  var tmp=times[j]
  times[j]=times[k]
  times[k]=tmp
 if times[0]==times.min(): times.reverse()
 initial_bits=63
 var omit=rng.randi_range(0,5)
 for j in 6:
  if j!=omit: initial_bits=initial_bits^mask(j)
 bits=initial_bits
 pattern.clear()
 for i in 5:
  var q=rng.randi_range(0,3)
  if i>0 and pattern[-1]==q: q=(q+1)%4
  pattern.append(q)

func mask(j):
 return ((7<<(j+1))>>2)&63

func build():
 super()
 paint("folder","ae9262")
 for i in 4:
  var center=CENTERS[i]
  var s=sign(center.x)
  var z=center.z
  var keyname="area"+str(i)
  paint(keyname,COLORS[i],1.6)
  sign3(Vector3(s*7.13,3.08,z),"0%d   /   %s"%[i+1,NAMES[i]],.273,COLORS[i],s*PI/2)
  var frame=box(Vector3(s*7.13,2.68,z),Vector3(.13,.075,2.63),keyname)
  var device=Vector3(s*2.68,1.53,z)
  box(Vector3(s*2.5,1.39,z),Vector3(.49,2.78,2.46),"steel",true)
  box(device+Vector3(.1*s,0,0),Vector3(.12,1.24,2.19),"black")
  var led=box(Vector3(s*2.87,1.94,z),Vector3(.055,.038,1.75),keyname)
  sign3(Vector3(s*2.88,1.59,z),NAMES[i],.29,COLORS[i],s*PI/2)
  sign3(Vector3(s*2.88,1.2,z),"B3    /    0"+str(i+1),.132,"d8e8e3",s*PI/2)
  box(Vector3(s*2.93,.91,z),Vector3(.5,.115,2.4),"steel")
  for j in 6:
   tube(Vector3(s*3.05,1,z+(j-2.5)*.31),.063,.077,keyname if j%2 else "red")
  panels.append(Vector3(2.88*s,1.52,z))
  beacons.append([led,frame])
  lamp(center+Vector3(0,2.7,0),COLORS[i],4.1,5)
  box(center+Vector3(0,3.45,0),Vector3(2.2,.075,.17),keyname)
  for end in [-1,1]:
   var wall_z=z+end*3.22
   for j in 3:
    var x=(3.25+j*1.34)*s
    if i==0:
     box(Vector3(x,1.36,wall_z),Vector3(1.21,2.72,.77),"steel",true)
     for row in 5:
      box(Vector3(x,.65+.39*row,wall_z-end*.4),Vector3(.93,.21,.05),"black")
      for col in 4:
       box(Vector3(x+.21*col-.33,.65+.39*row,wall_z-end*.46),Vector3(.085,.12,.075),"line" if col==row else "steel")
     tube(Vector3(x,3.12,wall_z),.067,.9,"pipe")
    elif i==1:
     box(Vector3(x,1.28,wall_z),Vector3(1.26,2.56,.51),"black",true)
     for row in 5:
      box(Vector3(x,.35+row*.46,wall_z-end*.27),Vector3(1.25,.046,.46),"steel")
      for col in 5:
       box(Vector3(x+.227*(col-2),.57+row*.46,wall_z-end*.33),Vector3(.193,.38,.31),"folder" if (row+j+col)%3 else "steel")
       box(Vector3(x+.227*(col-2),.64+row*.46,wall_z-end*.492),Vector3(.154,.054,.01),"line")
    elif i==2:
     var p=Vector3(x,1.58,wall_z-end*.28)
     blocks.append(Rect2(p.x-.88,p.z-.88,1.76,1.76))
     tube(p,.55,3.1,"pipe")
     for y in [.3,1.15,2.55,3]:
      tube(Vector3(x,y,p.z),.59,.1,"steel")
     tube(p+Vector3(0,.28,-end*.57),.21,.1,"black",1)
     tube(p+Vector3(0,.28,-end*.64),.17,.05,"folder",1)
     box(p+Vector3(0,.28,-end*.68),Vector3(.025,.275,.026),"red").rotation.z=j-.7
    else:
     box(Vector3(x,1.38,wall_z),Vector3(1.24,2.76,.8),"steel",true)
     for row in 8:
      var h=.42+row*.28
      box(Vector3(x,h,wall_z-end*.43),Vector3(1.13,.23,.07),"black")
      for j2 in 4:
       box(Vector3(x-.41+.119*j2,h,wall_z-end*.48),Vector3(.067,.037,.025),keyname if (row+j+j2)%3 else "amber")
      tube(Vector3(x+.36,h,wall_z-end*.5),.071,.13,"steel",1)

func menu(settings=false):
 super(settings)
 if state=="intro" and not settings:
  choice(435,"Klasik kaçış       ·     Normal",classic)

func classic():
 deep=false
 start()

func start():
 if state=="intro":
  if deep:
   base_time=100
   time=base_time
 super()

func required():
 if not done[0]: return 0
 if count==0: return -1
 if not done[1]: return 1
 if count==1: return -1
 if not done[2]: return 2
 if not done[3]: return 3
 return -1

func permitted(i):
 return not deep or (required()==-1 and count==i)

func station_at():
 for i in 4:
  var offset=panels[i]-cam.position
  if offset.length()<2.7 and offset.normalized().dot(-cam.basis.z)>.7 and abs(cam.position.x)>3.2:
   return i
 return -1

func update_game(dt,held):
 super(dt,held)
 if not deep or state!="run" or entry: return
 var i=required()
 var near=station_at()
 var goal=Vector3(0,1.6,-15.7)
 var name_tag="KUZEY KAPISI"
 if i>=0:
  goal=panels[i]
  name_tag="0%d  %s"%[i+1,NAMES[i]]
 elif count<3:
  goal=valves[count][0].global_position
  name_tag="VANA 0%d"%(count+1)
 status.text="ODA  %d/4     •     VANA  %d/3      /      %s"%[done.count(true),count,name_tag]
 if focus>=0 or aimed_pipe()>=0: return
 if near>=0:
  if near==i: hint.text="[ E ]    "+NAMES[i]+"    /    Paneli aç"
  elif done[near]: hint.text="Sistem açık    •    "+name_tag
  else: hint.text="Kilitli    •    Önce "+name_tag
  return
 var p=cam.position
 var via=guide(goal)
 var dir=cam.to_local(via)
 var arrow=["↑","↗","→","↘","↓","↙","←","↖"][posmod(roundi(atan2(dir.x,-dir.z)*4/PI),8)]
 hint.text="%s     %s    %d m"%[arrow,name_tag,ceili(p.distance_to(goal))]

func guide(goal):
 var p=cam.position
 var end=goal
 if abs(goal.x)<4 and abs(goal.x)>2: end.x=sign(goal.x)*4.45
 elif abs(goal.x)>9: end.x=sign(goal.x)*8.4
 else: end.z=-14.9
 if visible_path(p,end): return goal
 var from=cell(p)
 if last_cell!=from or destination!=goal:
  last_cell=from
  destination=goal
  path_to_goal=grid.get_point_path(from,cell(end))
 var via=p
 for point in path_to_goal:
  var step=Vector3(point.x,p.y,point.y)
  if not visible_path(p,step): break
  via=step
 return via if via.distance_to(p)>.01 else end

func haunt(dt):
 safe=maxf(0,safe-dt)
 if safe<=0: super(dt)

func _input(e):
 if state=="console":
  if e is InputEventKey and e.pressed and not e.echo:
   if e.keycode==KEY_ESCAPE: close_console()
   elif e.keycode==KEY_R: retry()
   elif e.keycode>=KEY_1 and e.keycode<=KEY_6: press_key(e.keycode-KEY_1)
  return
 if deep and state=="run" and e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_E:
  var j=station_at()
  if j>=0 and j==required():
   open_console(j)
   return
 super(e)

func open_console(j):
 active=j
 state="console"
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 console_ui.show()
 feedback=""
 for n in [status,hint,warn,timer,subtitle]: n.hide()
 if j==3: retry()
 else: draw_panel()

func close_console():
 state="run"
 active=-1
 playback=-1
 console_ui.hide()
 for n in [status,hint,timer,subtitle]: n.show()
 grab_delay=.16
 Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func retry():
 selected.clear()
 if active==2: bits=initial_bits
 if active==3:
  playback=0
  played=-1
 feedback=""
 draw_panel()

func fail():
 time-=5
 audio("clang",-12).pitch_scale=.55
 if awake: hear(Vector3(cam.position.x,0,cam.position.z))
 if time<=0:
  time=0
  close_console()
  stop("lost","SÜRE DOLDU","Panel hatası    /    Açılan vana %d"%count)
  return
 retry()
 feedback="Hatalı giriş    /    −5 sn"
 draw_panel()

func success():
 done[active]=true
 for n in beacons[active]: n.material_override=mats.green
 var location=NAMES[active]
 selected.clear()
 audio("hiss",-10)
 safe=2.8
 close_console()
 notice=location+"    /    Kilit açıldı"
 timeout=2.4

func press_key(k):
 if state!="console" or k<0 or k>=(6 if active==2 else 4) or playback>=0: return
 audio("clang",-21).pitch_scale=1.25+.18*k
 feedback=""
 match active:
  0:
   if selected.has(k): selected.erase(k)
   else: selected.append(k)
   if selected.size()==2:
    if switches[selected[0]]+switches[selected[1]]==target_sum: success()
    else: fail()
    return
  1:
   if selected.has(k): return
   var sorted=times.duplicate()
   sorted.sort()
   if times[k]!=sorted[selected.size()]:
    fail()
    return
   selected.append(k)
   if selected.size()==4:
    success()
    return
  2:
   bits=bits^mask(k)
   selected.append(k)
   if bits==63:
    success()
    return
   if selected.size()==7:
    fail()
    return
  3:
   if k!=pattern[selected.size()]:
    fail()
    return
   selected.append(k)
   if selected.size()==5:
    success()
    return
 draw_panel()

func _process(dt):
 super(dt)
 if state!="console" or playback<0: return
 playback+=dt
 var phase=floori(playback/.55)
 if phase==played: return
 played=phase
 if played>=5:
  playback=-1
  played=-1
 else: audio("clang",-14).pitch_scale=1+.27*pattern[played]
 draw_panel()

func banner(y,txt,sz,col):
 var l=label_at(90,y,1260,sz*1.53,sz)
 l.reparent(console_ui,false)
 l.text=txt
 l.modulate=Color(col)

func draw_panel():
 for n in console_ui.get_children():
  console_ui.remove_child(n)
  n.queue_free()
 var bg=ColorRect.new()
 bg.size=Vector2(1440,810)
 bg.color=Color("040d12ed")
 console_ui.add_child(bg)
 var tint=COLORS[active]
 banner(86,"K A R A S U     /     B 3          •          0%d   /   04          •          %d sn"%[active+1,ceili(time)],18,tint)
 banner(140,NAMES[active],50,"edf4ee")
 banner(228,HINTS[active],23,"cbced0")
 var task=""
 match active:
  0: task="HEDEF    %d A"%target_sum
  1: task="GECE VARDİYASI      /      %d kayıt okundu"%selected.size()
  2: task="ALTI LAMBAYI YAK     /     %d hamle kaldı"%(7-selected.size())
  3: task="DİNLE     •     %d / 5"%(played+1) if playback>=0 else "TEKRARLA     /     %d / 5"%selected.size()
 banner(304,task,25,tint)
 var total=6 if active==2 else 4
 for k in total:
  var on=selected.has(k)
  var txt=""
  match active:
   0: txt="%d A"%switches[k]
   1:
    var value=(times[k]+22*60)%1440
    txt="%02d : %02d"%[int(value/60),value%60]
   2:
    on=bool(bits&(1<<k))
    txt="AÇIK" if on else "KAPALI"
   3:
    on=played>=0 and pattern[played]==k
    txt=["I","II","III","IV"][k]
  var b=choice(397,txt,press_key.bind(k),on)
  b.reparent(console_ui,false)
  b.alignment=HORIZONTAL_ALIGNMENT_CENTER
  b.size=Vector2(170,105)
  b.position.x=720+(k-total*.5)*190+10
  b.focus_mode=Control.FOCUS_NONE
  var hover=b.get_theme_stylebox("normal").duplicate()
  hover.border_width_bottom=3
  hover.border_color=Color(tint)
  b.add_theme_stylebox_override("hover",hover)
  b.add_theme_color_override("font_hover_color",b.get_theme_color("font_color"))
  var number=label_at(b.position.x,511,170,37,18)
  number.reparent(console_ui,false)
  number.text="[ %d ]"%(k+1)
  number.modulate=Color(tint)
 banner(566,feedback,20,"ff967e")
 banner(648,"R   Yeniden dene        /        ESC   Panele ara ver        /        Hata   −5 sn",19,"bcc5c8")
 banner(696,"Sayaç ve takip durdu. Çözünce uzaklaşmak için 2,8 saniyen var.",17,"acbabc")

func solve_panel(j):
 if j==0:
  for i in 4:
   for b in 4:
    if b>i and switches[i]+switches[b]==target_sum:
     key(KEY_1+i,true)
     key(KEY_1+i,false)
     key(KEY_1+b,true)
     key(KEY_1+b,false)
     return
 if j==1:
  var ordered=times.duplicate()
  ordered.sort()
  for v in ordered: press_key(times.find(v))
 if j==2:
  for q in 64:
   var value=bits
   for k in 6:
    if q&(1<<k): value=value^mask(k)
   if value==63:
    for k in 6:
     if q&(1<<k): press_key(k)
    return
 if j==3:
  for k in 7: _process(.56)
  for k in pattern: press_key(k)

func full_run():
 deep=true
 start()
 key(KEY_SHIFT,true)
 for point in [Vector2(0,11.4),Vector2(-8.45,11.4),Vector2(-8.45,6),Vector2(-4.6,6),Vector2(-8.45,6),Vector2(-8.45,11.4),Vector2(8.45,11.4),Vector2(8.45,6),Vector2(4.6,6),Vector2(8.45,6),Vector2(8.45,.1),Vector2(8.45,-6),Vector2(4.6,-6),Vector2(8.45,-6),Vector2(8.45,-11.35),Vector2(-8.45,-11.35),Vector2(-8.45,-6),Vector2(-4.6,-6),Vector2(-8.45,-6),Vector2(-8.45,-11.35),Vector2(0,-11.35),Vector2(0,-15)]:
  key(KEY_W,true)
  for k in 330:
   var diff=point-Vector2(cam.position.x,cam.position.z)
   if diff.length()<.075 or state!="run": break
   if awake and safe<=0 and stun<=0 and ghost.position.distance_to(cam.position)<7 and visible_path(ghost.position,cam.position):
    key(KEY_W,false)
    cam.look_at(ghost.position+Vector3.UP*1.54)
    for tick in 43: _physics_process(1.0/60)
    key(KEY_W,true)
    continue
   cam.rotation=Vector3(0,atan2(-diff.x,-diff.y),0)
   _physics_process(1.0/60)
  key(KEY_W,false)
  if state!="run": break
  var j=required()
  if j>=0 and cam.position.distance_to(panels[j])<2.4:
   cam.look_at(panels[j])
   key(KEY_E,true)
   key(KEY_E,false)
   verify(state=="console","panel via E")
   solve_panel(j)
   print("Solved ",NAMES[j]," ",clock)
  elif j<0 and count<3 and cam.position.distance_to(valves[count][0].global_position)<2:
   cam.look_at(valves[count][0].global_position)
   key(KEY_E,true)
   for tick in 102: _physics_process(1.0/60)
   key(KEY_E,false)
   print("Valve ",count," ",clock)
 key(KEY_SHIFT,false)
 print("Deep route ",state," ",clock," ",cam.position)
 verify(state=="decision" and done.count(true)==4 and count==3,"deep route")
 await clean_quit()

func check_layouts():
 for j in 256:
  generate()
  var solutions=0
  for k in 4:
   for m in range(k+1,4):
    if switches[k]+switches[m]==target_sum: solutions+=1
  verify(solutions==1,"unique fuse")
  var possible=false
  for q in 64:
   var lamps_on=bits
   for k in 6:
    if q&(1<<k): lamps_on=lamps_on^mask(k)
   if lamps_on==63: possible=true
  verify(possible and bits!=63,"valid pressure")
  verify(pattern.size()==5 and times.size()==4 and times.min()!=times[0],"sequence")
 print("Generated layouts: 256")

func room_test():
 check_layouts()
 deep=true
 start()
 for j in 4:
  var c=CENTERS[j]
  var gate=Vector3(sign(c.x)*8.4,0,c.z)
  verify(free_at(c) and visible_path(c,gate),"door")
  verify(grid.get_point_path(cell(Vector3.ZERO),cell(c)).size()>0,"path")
  ghost.position=Vector3(gate.x,0,gate.z+3)
  path.clear()
  for tick in 270: hunt_step(c,2.5,.016)
  verify(ghost.position.distance_to(c)<.15,"ghost access")
  cam.position=c+Vector3.UP*1.65
  cam.look_at(panels[j])
  verify(station_at()==j and required()==j,"aim")
  open_console(j)
  var t=time
  if j==1:
   press_key(times.find(times.max()))
   verify(time==t-5 and selected.is_empty(),"midnight")
  if j==2:
   press_key(1)
   retry()
   verify(bits==initial_bits and selected.is_empty(),"reset")
  if j==3:
   for k in 7: _process(.56)
   press_key((pattern[0]+1)%4)
   verify(time==t-5 and playback>=0,"replay")
  if j==0:
   press_key(0)
   press_key(1 if target_sum!=8 else 2)
   verify(time==t-5 and not done[j],"penalty")
   for i in 4:
    for b in 4:
     if b>i and switches[i]+switches[b]==target_sum:
      press_key(i)
      press_key(b)
  if j==1:
   var sorted=times.duplicate()
   sorted.sort()
   for v in sorted: press_key(times.find(v))
  if j==2:
   var solution=0
   for q in 64:
    var value=bits
    for k in 6:
     if q&(1<<k): value=value^mask(k)
    if value==63: solution=q
   for k in 6:
    if solution&(1<<k): press_key(k)
  if j==3:
   for k in 7: _process(.56)
   for k in pattern: press_key(k)
  verify(done[j] and state=="run","unlock")
  if j!=2:
   var id=count
   verify(permitted(id),"valve")
   var v=valves[id][0]
   cam.position=v.global_position+Vector3(-sign(v.global_position.x)*1.5,.2,0)
   cam.look_at(v.global_position)
   for k in 102: update_game(1.0/60,true)
   verify(count==id+1,"action")
 verify(count==3 and done.count(true)==4,"route")
 cam.position=Vector3(0,1.65,-14.8)
 for k in 84: update_game(.016,false)
 verify(state=="decision","exit")
 print("Rooms result: ",check_ok)
 await clean_quit()

func gallery():
 await shot_room("menu")
 deep=true
 start()
 entry=false
 for i in 4:
  var c=CENTERS[i]
  cam.position=Vector3(sign(c.x)*7.9,1.6,c.z)
  cam.look_at(panels[i])
  await shot_room("room"+str(i))
  open_console(i)
  await shot_room("panel"+str(i))
  close_console()
 await clean_quit()

func shot_room(file):
 for k in 12: await get_tree().process_frame
 get_viewport().get_texture().get_image().save_png("/tmp/golge27/"+file+".png")
