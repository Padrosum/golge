extends Node3D

var cam=Camera3D.new()
var torch=SpotLight3D.new()
var mats={}
var blocks=[]
var valves=[]
var water
var door
var lamps=[]
var time=100.0
var state="intro"
var count=0
var clock=0.0
var pace=0.0
var stride=0.0
var progress=0.0
var focus=-1
var ui=CanvasLayer.new()
var title
var hint
var status
var timer
var shade=ColorRect.new()
var alarm
var hum
var low=false
var env=Environment.new()

func put(n,p,parent=self):
 parent.add_child(n)
 n.position=p
 return n

func surface(k,color,scale_uv=3.0):
 var m=StandardMaterial3D.new()
 mats[k]=m
 m.albedo_color=Color(color)
 m.uv1_triplanar=true
 m.uv1_scale=Vector3.ONE/scale_uv
 m.albedo_texture=load("res://"+k+".png")
 m.normal_enabled=true
 m.normal_scale=.54
 m.normal_texture=load("res://"+k+"_n.png")
 m.roughness_texture=load("res://"+k+"_r.png")
 m.roughness_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_RED
 return m

func paint(k,col,power=0.0):
 var m=StandardMaterial3D.new()
 m.albedo_color=Color(col)
 if power>0:
  m.emission_enabled=true
  m.emission=Color(col)
  m.emission_energy_multiplier=power
 mats[k]=m

func mesh(shape,p,k,parent=self):
 var n=put(MeshInstance3D.new(),p,parent)
 n.mesh=shape
 n.material_override=mats[k]
 return n

func box(p,size,k,solid=false,parent=self):
 var b=BoxMesh.new()
 b.size=size
 if solid:
  blocks.append(Rect2(Vector2(p.x-size.x/2,p.z-size.z/2),Vector2(size.x,size.z)).grow(.31))
 return mesh(b,p,k,parent)

func tube(p,r,h,k,axis=0,parent=self):
 var b=CylinderMesh.new()
 b.top_radius=r
 b.bottom_radius=r
 b.height=h
 b.radial_segments=24
 var n=mesh(b,p,k,parent)
 if axis==1: n.rotation.x=PI/2
 if axis==2: n.rotation.z=PI/2
 return n

func sign3(p,txt,size,col="e2d8b9",angle=0.0):
 var l=put(Label3D.new(),p)
 l.text=txt
 l.font_size=100
 l.pixel_size=size/100
 l.outline_size=0
 l.modulate=Color(col)
 l.rotation.y=angle
 return l

func lamp(p,c,power,reach):
 var n=put(OmniLight3D.new(),p)
 n.light_color=Color(c)
 n.light_energy=power
 n.omni_range=reach
 n.omni_attenuation=1.35
 n.light_volumetric_fog_energy=.36
 return n

func setup_light():
 var world=WorldEnvironment.new()
 add_child(world)
 world.environment=env
 env.background_mode=Environment.BG_COLOR
 env.background_color=Color("091316")
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("829699")
 env.ambient_light_energy=.34
 env.tonemap_mode=Environment.TONE_MAPPER_ACES
 env.glow_enabled=true
 env.glow_intensity=.65
 env.ssao_enabled=true
 env.ssr_enabled=true
 env.volumetric_fog_enabled=true
 env.volumetric_fog_density=.023
 env.volumetric_fog_albedo=Color("abc4ca")
 put(cam,Vector3(0,1.65,14))
 cam.fov=73
 cam.near=.045
 put(torch,Vector3(.17,-.19,0),cam)
 torch.spot_range=23
 torch.spot_angle=29
 torch.spot_angle_attenuation=2.4
 torch.light_color=Color("fff1cb")
 torch.light_energy=6
 torch.spot_attenuation=1.08
 torch.shadow_enabled=true
 torch.light_volumetric_fog_energy=.12

func station(x,z,id):
 var root=put(Node3D.new(),Vector3(x,0,z))
 if x<0: root.rotation.y=PI
 box(Vector3(x,1.45,z),Vector3(.56,2.9,1.9),"steel",true)
 tube(Vector3(0,1.65,0),.29,3.3,"pipe",0,root)
 for y in [.45,1.0,1.94,2.65]:
  tube(Vector3(0,y,0),.38,.092,"steel",0,root)
 tube(Vector3(-.43,1.42,0),.14,.56,"steel",2,root)
 var wheel=put(Node3D.new(),Vector3(-.71,1.42,0),root)
 var t=TorusMesh.new()
 t.inner_radius=.335
 t.outer_radius=.411
 mesh(t,Vector3.ZERO,"red",wheel).rotation.z=PI/2
 for j in 3:
  tube(Vector3.ZERO,.026,.71,"red",0,wheel).rotation.x=j*PI/3
 tube(Vector3.ZERO,.085,.14,"steel",2,wheel)
 var led=box(Vector3(-.33,2.42,0),Vector3(.13,.1,1.36),"amber",false,root)
 var light=lamp(led.global_position-Vector3(sign(x)*.49,0,0),"ff641f",3,5)
 sign3(Vector3(x-sign(x)*.41,2.15,z),"V  /  0"+str(id),.22,"ffffff",-sign(x)*PI/2)
 valves.append([wheel,led,light,false])

func build():
 surface("wall","ffffff",3.6)
 surface("steel","ffffff",1.6).metallic=.56
 surface("pipe","ffffff",1.9).metallic=.36
 surface("floor","ffffff",3.2)
 var m=surface("pool","ffffff",5)
 m.roughness=.18
 m.metallic=.48
 m.normal_scale=.56
 paint("white","cdffff",5)
 paint("amber","ff600d",4)
 paint("green","4affae",3)
 paint("red","bd3016")
 paint("black","151918")
 paint("line","de9a35")
 box(Vector3(0,-.11,0),Vector3(23,.2,33),"floor")
 water=box(Vector3(0,-.09,0),Vector3(22,.1,32),"pool")
 box(Vector3(0,3.7,0),Vector3(23,.2,33),"wall")
 for side in [-1,1]:
  box(Vector3(0,1.8,16.2*side),Vector3(23,3.6,.4),"wall",true)
  box(Vector3(11.2*side,1.8,0),Vector3(.4,3.6,32),"wall",true)
  for z in [-6,6]:
   var x=4.55*side
   room_shell(side,z)
   for end in [-1,1]:
    for i in 4:
     box(Vector3(x+(i-1.5)*1.04,1.3,z+end*4.11),Vector3(.97,2.6,.22),"steel",true)
     for j in 6:
      box(Vector3(x+(i-1.5)*1.04,2.3-j*.065,z+end*4.23),Vector3(.59,.032,.035),"black")
     box(Vector3(x+(i-1.5)*1.04+.32,1.33,z+end*4.25),Vector3(.04,.21,.065),"line")
   for u in [-3,0,3]:
    box(Vector3(side*1.94,1.8,z+u),Vector3(.18,3.6,.24),"steel",true)
   for h in [.43,.73]:
    tube(Vector3(side*1.77,h,z),.099,8,"pipe",1)
    for u in range(-3,5,2):
     tube(Vector3(side*1.77,h,z+u),.126,.095,"steel",1)
   sign3(Vector3(side*1.985,1.92,z+1.48),"B"+str(3 if z<0 else 2),.86,"c3bfa2",-side*PI/2)
  for i in 3:
   var pos=side*(1.09+i*.33)
   tube(Vector3(pos,3.19,0),.145,32,"pipe" if i==1 else "steel",1)
   for z in range(-15,16,3):
    tube(Vector3(pos,3.19,z),.174,.078,"steel",1)
  for x in [side*.98,side*8.1]:
   box(Vector3(x,.002,0),Vector3(.045,.005,32),"line")
  for z in range(-14,16,4):
   tube(Vector3(side*10.72,1.8,z),.195,3.6,"steel")
   for h in [.48,2.56]:
    tube(Vector3(side*10.72,h,z),.24,.095,"pipe")
 for x in [0,-9,9]:
  for z in [-12,-6,0,6,12]:
   var warm=abs(z)==6
   box(Vector3(x,3.49,z),Vector3(4,.19,.18),"steel")
   box(Vector3(x,3.31,z),Vector3(1.72,.15,.48),"black")
   for d in [-.12,.12]:
    tube(Vector3(x,3.204,z+d),.036,1.46,"amber" if warm else "white",2)
   lamps.append(lamp(Vector3(x,2.92,z),"ff7335" if warm else "bff6ff",3.6,6.1))
 for z in [-12,0,12]:
  for side in [-1,1]:
   for h in [2.88,3.2]:
    tube(Vector3(side*6.32,h,z-1.46),.129,9.3,"pipe",2)
   for j in 3:
    var p=Vector3(side*(3.4+j*1.1),.009,z)
    for s in [-1,1]:
     box(p+Vector3(0,0,s*.21),Vector3(.1,.01,.61),"line").rotation.y=s*side*.73
 station(-10.35,11,1)
 station(10.35,0,2)
 station(-10.35,-11,3)
 for spec in [[10,"01   ◀    BATI"],[-2,"DOĞU    ▶   02"],[-15.98,"03   ◀    BATI"]]:
  sign3(Vector3(-4.55 if spec[0]!=-2 else 4.55,3.0,spec[0]+.025),spec[1],.36)
 door=box(Vector3(0,1.4,-15.75),Vector3(3,2.8,.21),"steel")
 for i in 13:
  box(Vector3(0,i*.21-1.27,.13),Vector3(3,.047,.06),"black",false,door)
 for side in [-1,1]:
  box(Vector3(side*1.55,1.5,-15.66),Vector3(.14,3,.32),"line")
 box(Vector3(0,3.08,-15.7),Vector3(3.2,.48,.2),"black")
 sign3(Vector3(0,3.08,-15.57),"↑    Ç I K I Ş",.32,"75ffae")
 lamp(Vector3(0,2.61,-15.15),"39ffac",2.3,5)
 box(Vector3(0,1.4,-15.96),Vector3(3,2.8,.04),"white")

func audio(k,db,repeat=false):
 var a=AudioStreamPlayer.new()
 add_child(a)
 a.stream=load("res://"+k+".wav")
 a.volume_db=db
 if repeat: a.finished.connect(a.play)
 else: a.finished.connect(a.queue_free)
 a.play()
 return a

func label_at(x,y,w,h,size,align=HORIZONTAL_ALIGNMENT_CENTER):
 var l=Label.new()
 ui.add_child(l)
 l.position=Vector2(x,y)
 l.size=Vector2(w,h)
 l.horizontal_alignment=align
 l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 l.add_theme_font_size_override("font_size",size)
 l.add_theme_constant_override("outline_size",6)
 l.add_theme_color_override("font_outline_color",Color(0,0,0,.65))
 return l

func _ready():
 setup_light()
 build()
 dress()
 add_child(ui)
 ui.add_child(shade)
 shade.size=Vector2(1440,810)
 shade.color=Color(0,.022,.029,.42)
 status=label_at(48,32,710,46,21,HORIZONTAL_ALIGNMENT_LEFT)
 timer=label_at(1110,32,280,46,27,HORIZONTAL_ALIGNMENT_RIGHT)
 timer.modulate=Color("ffbd60")
 title=label_at(0,238,1440,136,72)
 title.text="G Ö L G E"
 hint=label_at(0,395,1440,180,22)
 hint.text="KARASU   /   POMPA İSTASYONU     •     B3\n\nÜç vanayı aç. Su tavana ulaşmadan kuzey kapısından çık.\n\n[ ENTER ]   Vardiyayı başlat"
 status.text="WASD   Yürü     SHIFT   Koş     F   Fener     E   Vana     ESC   Menü"
 timer.text="100  SN"
 hum=audio("hum",-10,true)
 alarm=audio("alarm",-80,true)
func start():
 state="run"
 shade.hide()
 title.hide()
 hint.position.y=600
 Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func stop(mode,txt,desc):
 state=mode
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 shade.show()
 title.show()
 title.text=txt
 hint.position.y=385
 hint.text=desc+"\n\n[ R ]   Yeniden başla        [ Q ]   Çık"
 alarm.volume_db=-80

func _input(e):
 if e is InputEventMouseMotion and state=="run":
  cam.rotation.y-=e.relative.x*.0022
  cam.rotation.x=clamp(cam.rotation.x-e.relative.y*.0022,-1.44,1.44)
 if e is InputEventKey and e.pressed and not e.echo:
  match e.keycode:
   KEY_ENTER:
    if state in ["intro","pause"]: start()
   KEY_ESCAPE:
    if state=="run": stop("pause","DURAKLATILDI","[ ENTER ]   Devam et       [ G ]   Grafik kalitesini değiştir")
    elif state=="pause": start()
    else: leave_game()
   KEY_R:
    if state!="run": get_tree().reload_current_scene()
   KEY_Q:
    if state!="run": leave_game()
   KEY_F: torch.visible=not torch.visible
func free_at(p):
 for b in blocks:
  if b.has_point(Vector2(p.x,p.z)): return false
 return true

func _physics_process(dt):
 if state!="run": return
 var dir=Vector3(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
 var delta=dir.normalized().rotated(Vector3.UP,cam.rotation.y)*dt*(5.8 if Input.is_key_pressed(KEY_SHIFT) else 3.25)
 var old=cam.position
 if free_at(old+Vector3.RIGHT*delta.x): cam.position.x+=delta.x
 if free_at(cam.position+Vector3.BACK*delta.z): cam.position.z+=delta.z
 var distance=cam.position.distance_to(old)
 stride+=distance
 pace+=distance
 if stride>1.8:
  stride=0
  var step=audio("step",-14)
  step.pitch_scale=randf_range(.86,1.12)
 cam.position.y=1.65+max(0.0,water.position.y-.95)*.73
 update_game(dt,Input.is_key_pressed(KEY_E))

func update_game(dt,held):
 time=max(0,time-dt)
 clock+=dt
 water.position.y=-.065+.5*(base_time-time)/base_time+1.34*pow((base_time-time)/base_time,6)
 mats.pool.uv1_offset=Vector3(clock*.014,0,clock*.023)
 alarm.volume_db=-17 if time>25 else -7
 timer.text="%03d  SN" % int(ceil(time))
 if time<=0:
  stop("lost","TESİSİ SU BASTI","Açılan vana   %d / 3"%count)
  return
 var idx=-1
 var target=Vector3(0,1.6,-15.75)
 var best=INF
 for i in valves.size():
  var v=valves[i]
  if v[3] or not permitted(i): continue
  var diff=v[0].global_position-cam.position
  if diff.length()<best:
   best=diff.length()
   target=v[0].global_position
  if diff.length()<2.45 and diff.normalized().dot(-cam.basis.z)>.68: idx=i
 if focus!=idx or not held: progress=0
 focus=idx
 status.text="TAHLİYE     %d / 3      •      "%count+("Kuzey kapısına ulaş" if count==3 else "Sarı ışıklı vanaları aç")
 var vec=route(target)-cam.position
 var angle=wrapf(atan2(-vec.x,-vec.z)-cam.rotation.y,-PI,PI)
 var arrow=["↑","↖","←","↙","↓","↘","→","↗"][posmod(roundi(angle*4/PI),8)]
 hint.text=arrow+"    "+("ÇIKIŞ" if count==3 else "VANA")+"    %d m"%ceili(target.distance_to(cam.position))
 if idx>=0:
  var v=valves[idx]
  if held: progress+=dt/1.6
  v[0].rotation.x=progress*TAU
  hint.text="[ E ]   Basılı tut     •     Vana 0%d      %d%%"%[idx+1,mini(100,int(progress*100))]
  if progress>=1:
   v[3]=true
   v[1].material_override=mats.green
   v[2].light_color=Color("54ffae")
   audio("clang",-7)
   audio("hiss",-6)
   count+=1
   progress=0
 if count==3:
  door.position.y=min(4.4,door.position.y+dt*2)
  if abs(cam.position.x)<1.5 and cam.position.z<-14.45 and door.position.y>3.7:
   stop("decision","","")

func dress():
 seed(115)
 paint("paper","a99b7d")
 for j in 66:
  var p=Vector3(randf_range(-10,10),.011+randf()*.005,randf_range(-15,15))
  if free_at(p):
   box(p,Vector3(.21,.002,.29),"paper").rotation.y=randf()*TAU
   for k in 3:
    var bit=box(p+Vector3(randf()-.5,.003,randf()-.5),Vector3(randf_range(.03,.14),.021,.053),"steel")
    bit.rotation.y=randf()*TAU
 for side in [-1,1]:
  for z in [-12,0,12]:
   tube(Vector3(1.67*side,2.89,z-1.46),.19,.97,"steel")
   tube(Vector3(1.67*side,2.41,z-1.46),.21,.09,"pipe")
  for z in [-10,-2,2,10]:
   tube(Vector3(1.77*side,.55,z),.14,1.1,"steel")
   tube(Vector3(1.77*side,1.09,z),.165,.06,"pipe")
  for z in [-9,3]:
   for j in 3:
    var a=Vector3(1.25*side,3.17,z)
    for i in range(1,17):
     var t=i/16.0
     var b=Vector3(side*(1.25-.39*sin(t*PI)),3.17-(.56+j*.13)*sin(t*PI),z+t*6)
     var seg=tube((a+b)*.5,.019,a.distance_to(b)+.008,"black")
     seg.look_at(b)
     seg.rotate_object_local(Vector3.RIGHT,PI/2)
     a=b

func route(goal):
 var p=cam.position
 var lane=round(p.x/9)*9
 var end=round(goal.x/9)*9
 if lane==end: return goal
 var best=INF
 var cross_z=0
 for z in [-12,0,12]:
  var cost=abs(z-p.z)+abs(z-goal.z)+.2*abs(z-p.z)
  if cost<best:
   best=cost
   cross_z=z
 if abs(p.z-cross_z)>1.35 and abs(p.x-lane)<2.1:
  return Vector3(lane,p.y,cross_z)
 return Vector3(end,p.y,cross_z)

func leave_game():
 get_tree().quit()

var base_time=100.0
func permitted(_i):
 return true

func room_shell(side,z):
 box(Vector3(side*2.12,1.8,z),Vector3(.24,3.6,8),"wall",true)
 for s in [-1,1]:
  box(Vector3(side*4.55,1.8,z+3.88*s),Vector3(5.1,3.6,.24),"wall",true)
  box(Vector3(side*6.98,1.8,z+2.68*s),Vector3(.24,3.6,2.64),"wall",true)
  box(Vector3(side*7.06,1.34,z+1.32*s),Vector3(.25,2.68,.11),"line")
 box(Vector3(side*6.98,3.12,z),Vector3(.24,.96,2.8),"wall")
