extends "res://night.gd"

var prefs=ConfigFile.new()
var testing=OS.get_cmdline_user_args().has("--deep-route") or OS.get_cmdline_user_args().has("--rooms") or OS.get_cmdline_user_args().has("--gallery") or OS.get_cmdline_user_args().has("--mix") or OS.get_cmdline_user_args().has("--balance") or OS.get_cmdline_user_args().has("--check") or OS.get_cmdline_user_args().has("--bench") or OS.get_cmdline_user_args().has("--photo") or OS.get_cmdline_user_args().has("--route")
var isolated="--reload-test" in OS.get_cmdline_user_args()
var watches=[]
var tick_time=0.0
var reach_time=0.0
var muted=false
var captions=true
var ready_to_save=false
var posts=[]
var entry=true
var last_post=-1
var taps=0
var pair_time=0.0
var echo_time=0.0
var ringing=-1
var ring_time=0.0
var subtitle
var sub_time=0.0
var sequence=[]
var mark
var hand
var fingers=Node3D.new()
var beam=SpotLight3D.new()
var counter
var flash=ColorRect.new()
var hold=0.0
var released=false
var step_ready=false
var backing=StyleBoxFlat.new()
var ending=""
var elapsed=0.0
var paused_at="run"
var second_voice=0.0
var attack_caption=0.0

func _ready():
 super()
 if not testing: prefs.load(save_path())
 muted=prefs.get_value("options","mute",false)
 captions=prefs.get_value("options","captions",true)
 reduced=prefs.get_value("options","gentle",false)
 if low!=prefs.get_value("options","low",false): quality()
 ready_to_save=true
 AudioServer.set_bus_mute(0,muted)
 ui.add_child(flash)
 flash.size=Vector2(1440,810)
 flash.mouse_filter=Control.MOUSE_FILTER_IGNORE
 flash.color=Color.TRANSPARENT
 ui.move_child(flash,1)
 subtitle=label_at(0,555,1440,55,22)
 subtitle.modulate=Color("ffe1ac")
 equipment()
 menu()
 var args=OS.get_cmdline_user_args()
 if "--check" in args: test_game()
 elif "--bench" in args: benchmark()
 elif "--photo" in args: photos()
 elif "--route" in args: play_route()
 elif "--reload-test" in args: reload_test()

func save_path():
 return "user://test-%s.cfg"%OS.get_process_id() if isolated else "user://karasu.cfg"

func reload_test():
 if not get_tree().has_meta("restart_check"):
  get_tree().set_meta("restart_check",true)
  toggle_sound()
  gentle()
  quality()
  event(1)
  finish("hold")
  finish("leave")
  await get_tree().process_frame
  get_tree().reload_current_scene()
  return
 verify(entry and count==0 and sequence.is_empty() and not hand.visible and not mark.visible,"new scene")
 verify(muted and reduced and low and prefs.has_section_key("ends","hold") and prefs.has_section_key("ends","leave"),"saved")
 DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path()))
 if check_ok: print("PASS: scene reload, preferences and endings")
 await clean_quit()

func save_settings():
 if not ready_to_save or testing: return
 for k in {"low":low,"gentle":reduced,"mute":muted,"captions":captions}:
  prefs.set_value("options",k,{"low":low,"gentle":reduced,"mute":muted,"captions":captions}[k])
 if prefs.save(save_path())!=OK: push_warning("Ayarlar kaydedilemedi")

func quality():
 super()
 save_settings()

func gentle():
 super()
 save_settings()

func menu(settings=false):
 if state=="won":
  get_tree().reload_current_scene()
  return
 super(settings)
 if settings:
  choice(478,"Ses   ·   "+("Kapalı" if muted else "Açık"),toggle_sound)
  choice(545,"Yönlü altyazı   ·   "+("Açık" if captions else "Kapalı"),toggle_captions)
 else:
  var n=int(prefs.has_section_key("ends","leave"))+int(prefs.has_section_key("ends","hold"))
  textline(1050,62,"SONLAR     %d / 2"%n,18,"ffba6a")

func toggle_sound():
 muted=not muted
 AudioServer.set_bus_mute(0,muted)
 save_settings()
 menu(true)

func toggle_captions():
 captions=not captions
 save_settings()
 menu(true)

func equipment():
 paint("outside","aaceda",.85)
 for n in get_children():
  if n is MeshInstance3D and n.position.is_equal_approx(Vector3(0,1.4,-15.96)): n.material_override=mats.outside
 paint("brass","efa951",.32)
 paint("shade","040707")
 for z in [12.65,0,-12]:
  for s in [-1,1]:
   var p=Vector3(1.76*s,1.42,z)
   var pipe=put(Node3D.new(),p)
   tube(Vector3.ZERO,.128,3.46,"pipe",0,pipe)
   for y in [-.37,.37]:
    tube(Vector3(0,y,0),.159,.078,"brass",0,pipe)
   for y in [-.085,.085]:
    tube(Vector3(0,y,0),.134,.053,"white",0,pipe)
   blocks.append(Rect2(p.x-.45,z-.45,.9,.9))
   posts.append([pipe,p])
   for x in range(roundi(p.x*2)-2,roundi(p.x*2)+3):
    for q in range(roundi(z*2)-2,roundi(z*2)+3):
     if not free_at(Vector3(x*.5,0,q*.5)): grid.set_point_solid(Vector2i(x,q),true)
 for s in [-1,1]:
  var x=s*.53
  box(Vector3(x,1.72,15.84),Vector3(1.01,1.36,.08),"steel")
  box(Vector3(x,1.72,15.78),Vector3(.94,1.28,.04),"black")
  sign3(Vector3(x,2.21,15.74),"KARASU    /    B3",.085,"f0a64d",PI)
  sign3(Vector3(x,1.92,15.74),"ALİ   KAYA" if s>0 else "VELİ   KAYA",.129,"ffffff",PI)
  watches.append(sign3(Vector3(x,1.62,15.74),"23 : 58 : 20" if s>0 else "00 : 00 : 00",.137,"ffbb63",PI))
  sign3(Vector3(x,1.29,15.74),"GECE    •    0"+str(1 if s>0 else 2),.075,"bcd2cf",PI)
 lamp(Vector3(0,2.5,15.12),"e6a767",1.4,2.2)
 mark=put(Node3D.new(),Vector3.ZERO)
 part(mark,Vector3(0,.009,-1.25),Vector3(.52,.008,1.86),"shade")
 part(mark,Vector3(0,.009,-2.34),Vector3(.39,.008,.52),"shade")
 for s in [-1,1]:
  part(mark,Vector3(s*.34,.01,-1.57),Vector3(.126,.006,1.24),"shade").rotation.y=s*.35
 mark.hide()
 hand=put(Node3D.new(),Vector3(.8,1.28,-15.33))
 part(hand,Vector3.ZERO,Vector3(.21,.15,.093),"bone")
 spike(hand,Vector3(0,-.51,-.36),Vector3(0,-.075,0),.11,.067,"skin")
 for j in 5:
  var a=Vector3((j-2)*.04,.065,0)
  spike(hand,a,a+Vector3((j-2)*.032,.21-.035*abs(j-2),.09),.024,.013,"bone")
 hand.hide()
 put(fingers,Vector3(0,-.7,-.55),cam)
 for side in [-1,1]:
  var palm=Vector3(.255*side,0,0)
  part(fingers,palm,Vector3(.155,.141,.071),"skin")
  spike(fingers,palm,palm+Vector3(.075*side,-.38,.04),.043,.072,"skin")
  for i in range(-2,3):
   var p=palm+Vector3(i*.029,.079,0)
   var end=p+Vector3(.019*i,.19-.024*abs(i),-.027)
   spike(fingers,p,end,.015,.009,"skin")
   spike(fingers,end,end+Vector3(.011*i,.079,.026),.01,0,"bone")
 fingers.hide()
 put(beam,Vector3(0,1.65,-11.75))
 beam.spot_angle=19
 beam.spot_range=7
 beam.light_energy=9
 beam.light_volumetric_fog_energy=2
 beam.hide()
 counter=lamp(Vector3(0,1.78,-13.4),"fff3d6",0,6)

func say_line(line,seconds=1.6):
 subtitle.text=line if captions or muted else ""
 sub_time=seconds

func aimed_pipe():
 var best=.91
 var index=-1
 for j in posts.size():
  var diff=posts[j][1]-cam.position
  var score=diff.normalized().dot(-cam.basis.z)
  if diff.length()<2.65 and score>best:
   best=score
   index=j
 return index

func strike(p,pitch):
 var a=put(AudioStreamPlayer3D.new(),p)
 a.stream=load("res://clang.wav")
 a.unit_size=3
 a.pitch_scale=pitch
 a.volume_db=-6
 a.finished.connect(a.queue_free)
 a.play()

func ring(j):
 if j<0 or echo_time>0: return
 if last_post!=j or pair_time<=0: taps=0
 last_post=j
 pair_time=2
 taps+=1
 strike(posts[j][1],1.4)
 if awake: hear(posts[j][1]-Vector3(sign(posts[j][1].x)*.7,1.42,0))
 if taps==2:
  echo_time=.7
  taps=0
  ringing=j

func echoes(dt):
 pair_time-=dt
 sub_time-=dt
 if sub_time<=0: subtitle.text=""
 if echo_time>0:
  echo_time-=dt
  if echo_time<=0:
   var p=posts[ringing][1]
   var source=p+Vector3(sign(p.x)*3,0,0)
   strike(source,.77)
   var near=INF
   for i in posts.size():
    var d=posts[i][1].distance_to(cam.position)
    if d<near:
     near=d
     ringing=i
   ring_time=.68
   var local=cam.to_local(source)
   var dir=("→ Sağ" if local.x>0 else "← Sol") if abs(local.x)>abs(local.z) else ("↑ Ön" if local.z<0 else "↓ Arka")
   say_line(dir+"   /   Duvarın ardından tek vuruş")
   if awake: hear(Vector3(p.x*.6,0,p.z))
 if ring_time>0:
  ring_time=maxf(0,ring_time-dt)
  posts[ringing][0].position.x=posts[ringing][1].x+sin(ring_time*63)*.065*ring_time
 if second_voice>0:
  second_voice-=dt
  if second_voice<=0:
   audio("gelme",-10)
   say_line("“Gelme!”   /   Kendi sesin",2)

func _input(e):
 if reading:
  super(e)
  return
 if state=="film": return
 if state=="decision":
  if e is InputEventMouseMotion and not testing and grab_delay<=0 and e.relative.length()<360:
   cam.rotation.y-=e.relative.x*.0022
   cam.rotation.x=clamp(cam.rotation.x-e.relative.y*.0022,-1.2,1.2)
  if e is InputEventKey and e.pressed and e.keycode==KEY_ESCAPE:
   paused_at="decision"
   stop("pause","DURAKLATILDI","[ ENTER ]   Devam et")
  return
 if e is InputEventKey and e.pressed and not e.echo:
  if state=="won" and e.keycode==KEY_T:
   panel.show()
   for c in [title,hint,status,timer,shade,subtitle]: c.hide()
   story()
   return
  if state=="run" and e.keycode==KEY_E: ring(aimed_pipe())
 super(e)

func start():
 var resume=state=="pause" and paused_at=="decision"
 super()
 if resume: stop("decision","","")
 paused_at="run"

func stop(kind,headline,desc):
 if kind=="decision":
  state=kind
  backing.bg_color=Color("081416e8")
  hint.add_theme_stylebox_override("normal",backing)
  status.add_theme_stylebox_override("normal",backing)
  hint.size=Vector2(1120,88)
  hint.position=Vector2(160,650)
  alarm.volume_db=-80
  pulse.volume_db=-80
  warn.hide()
  subtitle.text=""
  status.text="KUZEY KAPISI    /    Bi tut."
  timer.text=""
  released=false
  step_ready=false
  hold=0
  return
 hint.remove_theme_stylebox_override("normal")
 status.remove_theme_stylebox_override("normal")
 hint.position.x=0
 hint.size=Vector2(1440,180)
 super(kind,headline,desc)
 subtitle.text=""
 if kind=="won": hint.text+="\n[ T ]   Hikâyeyi oku"

func event(i):
 sequence.append(i)
 if i==1:
  mark.position=Vector3(cam.position.x,0,cam.position.z)
  mark.rotation.y=cam.rotation.y+.28
  mark.show()
 elif i==2:
  audio("gelme",-13).pitch_scale=.87
  say_line("“Gelme!”   /   Yankı")
  second_voice=1.3
 else:
  hand.show()

func update_game(dt,held):
 if state!="run": return
 echoes(dt)
 var j=aimed_pipe()
 if entry:
  if cam.position.z>12.12 and abs(cam.position.x)<2.55:
   timer.text="B3   /   GİRİŞ"
   status.text="Vardiya kartları arkanda   •   Koridora girince süre başlar"
   hint.text="Pirinç halkalı kırmızı boruya bak   /   E × 2"
   if j>=0: hint.text="[ E ]   Vur    •    %d / 2"%taps
   return
  entry=false
 var old=count
 super(dt,held and j<0)
 if state!="run": return
 if count!=old: event(count)
 if j>=0: hint.text="[ E ]   Boruya vur    •    %d / 2"%taps
 if mark.visible:
  mark.position.y=water.position.y+.057
  mark.position.y=maxf(.008,mark.position.y)
  mark.rotation.y=lerp_angle(mark.rotation.y,cam.rotation.y+PI,dt*1.05)
  if count>=2: mark.hide()
 if hand.visible:
  reach_time+=dt
  hand.position.y=1.32+.12*sin(clock*3)
  hand.position.z=lerpf(-15.94,-15.33,clampf(reach_time,0,1))

func choose(dt,forward,held):
 if not forward: step_ready=true
 if not held: released=true
 var facing=-cam.basis.z.z
 if facing>.55 and released and held: hold+=dt
 else: hold=0
 hint.text="Çıkmak için W’ye tekrar bas     •     Kapıyı tutmak için arkana dön ve E’yi basılı tut"
 if facing>.55: hint.text="[ E ]   Bi tut     %d%%"%int(100*hold/1.4)
 if facing<-.55 and forward and step_ready:
  cam.position.z-=dt*1.75
  if cam.position.z< -15.58: finish("leave")
 elif hold>=1.4: finish("hold")

func finish(kind):
 ending=kind
 elapsed=0
 state="film"
 prefs.set_value("ends",ending,true)
 save_settings()
 for c in [hint,status,timer,subtitle]: c.hide()
 cam.position=Vector3(0,1.6,-15.42)
 cam.rotation=Vector3(0,PI,0)
 cam.v_offset=0
 ghost.hide()
 torch.visible=false
 hand.hide()
 lens.set_shader_parameter("stress",0.)
 if kind=="leave":
  beam.visible=true
  fingers.show()
  counter.light_energy=6
  audio("hiss",-9)
 else:
  strike(Vector3(-1,1.6,-13),1.15)
  counter.light_color=Color("ffab52")
  counter.light_energy=3

func film(dt):
 var prev=elapsed
 elapsed+=dt
 if ending=="leave":
  fingers.position.y=lerpf(-.7,-.14,smoothstep(.06,1.4,elapsed))
  flash.color=Color(1,.97,.83,minf(elapsed*.28,.25 if reduced else .66))
  door.position.y=maxf(1.4,4.4-elapsed*2)
 else:
  for at in [.38,1.63]:
   if prev<at and elapsed>=at: strike(Vector3(1,1.6,-13),.88 if at>1 else 1.15)
  flash.color=Color(1,.62,.19,.36*minf(elapsed*.46,1))
 if elapsed>3.1:
  flash.color=Color.TRANSPARENT
  counter.light_energy=0
  fingers.hide()
  beam.hide()
  hint.show()
  stop("won","EŞİK" if ending=="leave" else "İKİ VURUŞ","%.1f sn    /    %d son keşfedildi"%[clock,int(prefs.has_section_key("ends","leave"))+int(prefs.has_section_key("ends","hold"))])

func _physics_process(dt):
 if state=="run":
  tick_time+=dt
  for i in watches.size():
   var seconds=(int(tick_time)+86400-i*100)%86400
   watches[i].text="%02d : %02d : %02d"%[int(seconds/3600),int(seconds/60)%60,seconds%60]
 if state=="decision": choose(dt,Input.is_key_pressed(KEY_W),Input.is_key_pressed(KEY_E))
 elif state=="film": film(dt)
 else: super(dt)

func rewind():
 sequence.clear()
 count=0
 awake=false
 attack=0
 hold=0
 state="run"
 time=100
 clock=0
 entry=true
 door.position.y=1.4
 hand.hide()
 mark.hide()
 for v in valves: v[3]=false
 cam.position=Vector3(0,1.65,14)
 cam.rotation=Vector3.ZERO
 torch.visible=true
 stun=30

func test_game():
 start()
 update_game(3,false)
 verify(time==100,"lobby")
 cam.look_at(posts[0][1])
 verify(aimed_pipe()==0,"pipe aim")
 ring(0)
 ring(0)
 for tick in 50: echoes(.016)
 verify(ring_time>0 and subtitle.text!="","echo")
 awake=true
 ring(0)
 verify(mode=="listen","lure")
 var n=0
 for order in [[0,1,2],[0,2,1],[1,0,2],[1,2,0],[2,0,1],[2,1,0]]:
  rewind()
  for idx in order:
   var wheel=valves[idx][0]
   cam.position=wheel.global_position+Vector3(-sign(wheel.global_position.x)*1.5,.2,0)
   cam.look_at(wheel.global_position)
   verify(aimed_pipe()<0,"overlap")
   for i in 107: update_game(.016,true)
  verify(sequence==[1,2,3] and hand.visible,"events")
  cam.position=Vector3(0,1.65,-14.6)
  cam.rotation=Vector3.ZERO
  for i in 100: update_game(.016,false)
  verify(state=="decision","decision")
  if n%2==0:
   cam.rotation.y=PI
   choose(2,false,true)
   verify(state=="decision","unintentional hold")
   choose(.01,false,false)
   choose(1.5,false,true)
   verify(ending=="hold","hold")
  else:
   choose(.016,false,false)
   choose(.7,true,false)
   verify(ending=="leave","leave")
  film(3.2)
  verify(state=="won","final")
  n+=1
 verify(prefs.has_section_key("ends","leave") and prefs.has_section_key("ends","hold"),"save")
 rewind()
 entry=false
 time=.001
 count=3
 door.position.y=4
 cam.position.z=-15
 update_game(.01,false)
 verify(state=="lost","priority")
 rewind()
 state="intro"
 panel.show()
 entry=false
 stun=0
 sequence.clear()
 if not check_ok:
  get_tree().quit(1)
  return
 print("PASS: lobby, pipe, lure, 6 orders, decisions, both endings, flood priority")
 super()

func photos():
 await shot("menu")
 menu(true)
 await shot("settings")
 menu()
 start()
 cam.rotation.y=PI
 await shot("cards")
 cam.look_at(posts[0][1])
 ring(0)
 ring(0)
 await shot("pipe")
 cam.position=Vector3(0,1.65,-14.6)
 cam.rotation=Vector3.ZERO
 hand.show()
 stop("decision","","")
 door.position.y=4.4
 cam.rotation.y=-.35
 hand.position.z=-15.3
 await shot("door")
 finish("leave")
 elapsed=1.35
 await shot("light")
 await clean_quit()

func benchmark():
 start()
 entry=false
 cam.position.z=9
 get_window().content_scale_mode=Window.CONTENT_SCALE_MODE_VIEWPORT
 get_window().content_scale_size=Vector2i(1920,1080)
 ui.scale=Vector2.ONE*4/3
 DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
 for economy in [false,true]:
  if economy!=low: quality()
  for i in 40: await get_tree().process_frame
  var samples=[]
  var prev=Time.get_ticks_usec()
  for i in 180:
   cam.rotation.y=sin(i*.037)*.32
   await get_tree().process_frame
   var now=Time.get_ticks_usec()
   samples.append((now-prev)*.001)
   prev=now
  samples.sort()
  print("BENCH ",get_viewport().get_texture().get_size()," low=",low," mean_ms=",samples.reduce(func(a,b): return a+b)/180," median=",samples[90]," p95=",samples[171])
 await clean_quit()

func clean_quit():
 state="end"
 snarl.stop()
 for child in get_children():
  if child is AudioStreamPlayer or child is AudioStreamPlayer3D: child.stop()
 await get_tree().create_timer(.35).timeout
 get_tree().quit(0 if check_ok else 1)

func key(code,down):
 var e=InputEventKey.new()
 e.keycode=code
 e.pressed=down
 Input.parse_input_event(e)
 Input.flush_buffered_events()

func play_route():
 start()
 key(KEY_SHIFT,true)
 for point in [Vector2(-8.3,11.5),Vector2(-8.3,1),Vector2(8.3,1),Vector2(-8.3,1),Vector2(-8.3,-11),Vector2(0,-12),Vector2(0,-14.9)]:
  key(KEY_W,true)
  for i in 400:
   var diff=point-Vector2(cam.position.x,cam.position.z)
   if diff.length()<.08 or state!="run": break
   cam.rotation.y=atan2(-diff.x,-diff.y)
   cam.rotation.x=0
   if awake and stun<=0 and ghost.position.distance_to(cam.position)<7 and visible_path(ghost.position,cam.position):
    key(KEY_W,false)
    cam.look_at(ghost.position+Vector3.UP*1.54)
    for k in 43: _physics_process(1.0/60)
    key(KEY_W,true)
    continue
   _physics_process(1.0/60)
  key(KEY_W,false)
  if state!="run": break
  for v in valves:
   if v[3] or v[0].global_position.distance_to(cam.position)>2: continue
   cam.look_at(v[0].global_position)
   key(KEY_E,true)
   for j in 101: _physics_process(1.0/60)
   key(KEY_E,false)
   print("Valve ",count," time=",clock," pos=",cam.position)
 key(KEY_SHIFT,false)
 print("Route ",state," ",clock," ",cam.position)
 verify(count==3 and state=="decision","full route")
 await clean_quit()
