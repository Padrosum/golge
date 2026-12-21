extends "res://game.gd"

var check_ok=true

func verify(ok,label):
 if not ok:
  push_error(label)
  check_ok=false

var lens=ShaderMaterial.new()
var panel=Control.new()
var menu_time=0.0
var reduced=false
var pulse
var drone
var ghost=Node3D.new()
var skull=Node3D.new()
var arms=[]
var grid=AStarGrid2D.new()
var repath=0.0
var path=PackedVector2Array()
var awake=false
var stun=0.0
var glare=0.0
var shock=0.0
var fear=0.0
var warn
var redlights=[]
var notice=""
var timeout=0.0
var travel=0.0
var option=false

func _ready():
 super()
 var film=ColorRect.new()
 ui.add_child(film)
 ui.move_child(film,0)
 film.size=Vector2(1440,810)
 film.mouse_filter=Control.MOUSE_FILTER_IGNORE
 lens.shader=preload("res://lens.gdshader")
 film.material=lens
 ui.add_child(panel)
 panel.size=film.size
 warn=label_at(0,95,1440,50,20)
 warn.modulate=Color("ffb579")
 pulse=audio("pulse",-80,true)
 drone=audio("drone",-9,true)
 for z in [-10,0,10]:
  for x in [-8,0,8]:
   var l=lamp(Vector3(x,2.48,z),"ff240a",0,5.5)
   redlights.append(l)
 create_ghost()
 reduced=get_tree().get_meta("gentle",false)
 if get_tree().get_meta("economy",false): quality()
 menu()

func textline(x,y,txt,sz,col):
 var l=label_at(x,y,710,sz*1.45,sz,HORIZONTAL_ALIGNMENT_LEFT)
 l.reparent(panel,false)
 l.text=txt
 l.modulate=Color(col)
 l.add_theme_constant_override("outline_size",0)
 return l

func stripe(x,y,w,h,c):
 var bar=ColorRect.new()
 panel.add_child(bar)
 bar.position=Vector2(x,y)
 bar.size=Vector2(w,h)
 bar.color=Color(c)

func choice(y,txt,action,primary=false):
 var b=Button.new()
 panel.add_child(b)
 b.position=Vector2(100,y)
 b.size=Vector2(370,55)
 b.text=txt
 b.alignment=HORIZONTAL_ALIGNMENT_LEFT
 b.add_theme_font_size_override("font_size",20)
 for k in ["normal","hover","pressed","focus"]:
  var s=StyleBoxFlat.new()
  s.content_margin_left=19
  s.content_margin_right=16
  s.bg_color=Color("eb952f" if primary else "162429bf") if k=="normal" else Color("ffbe65")
  s.border_width_left=3
  s.border_color=Color("ffb956" if primary else "678080")
  b.add_theme_stylebox_override(k,s)
  b.add_theme_color_override("font_"+("" if k=="normal" else k+"_")+"color",Color("0a171b" if primary or k!="normal" else "c1d1d1"))
 b.pressed.connect(action)
 b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
 return b

var reading=false
var page: RichTextLabel

func story():
 reading=true
 for c in panel.get_children():
  c.hide()
 stripe(0,0,1440,810,"071014da")
 stripe(190,72,43,3,"ffa438")
 textline(255,59,"G Ö L G E    /    H İ K Â Y E",18,"ffb356")
 page=RichTextLabel.new()
 panel.add_child(page)
 page.position=Vector2(190,125)
 page.size=Vector2(1060,531)
 page.add_theme_font_size_override("normal_font_size",24)
 page.add_theme_constant_override("line_separation",7)
 page.add_theme_color_override("default_color",Color("e2e4db"))
 page.text=FileAccess.get_file_as_string("res://HIKAYE.md").trim_prefix("# Gölge\n\n")
 page.focus_mode=Control.FOCUS_ALL
 page.grab_focus()
 choice(695,"‹     Ana menü",menu).position.x=190
 textline(735,705,"Kaydırarak oku     /     ESC   Geri dön",17,"b5c8c8")

func menu(settings=false):
 reading=false
 option=settings
 for c in panel.get_children():
  panel.remove_child(c)
  c.queue_free()
 for c in [shade,title,status,timer,hint]: c.hide()
 stripe(100,118,40,3,"ffa438")
 textline(155,104,"K A R A S U    /    P O M P A   İ S T A S Y O N U",16,"ffb356")
 var logo=textline(94,146,"G Ö L G E",85,"e6eeea")
 var bold=FontVariation.new()
 bold.base_font=ThemeDB.fallback_font
 bold.variation_embolden=.82
 logo.add_theme_font_override("font",bold)
 if settings:
  textline(100,300,"G Ö R Ü N T Ü   /   H A R E K E T",16,"c2d2ce")
  choice(344,"Grafik   ·   "+("Performans" if low else "Yüksek"),func(): quality(); menu(true))
  choice(411,"Efektler   ·   "+("Azaltılmış" if reduced else "Tam"),func(): gentle(); menu(true))
  choice(610,"‹     Geri",menu)
 else:
  textline(100,284,"100 saniye   •   Dört oda, üç vana ve kuzey kapısı.",20,"bfd0d0")
  textline(100,321,"Panelde zaman durur. Her hata 5 saniyeye mal olur.",20,"bfd0d0")
  choice(373,"Derin vardiya     ·     Zor",start,true)
  choice(497,"Hikâye    ·    Finali içerir",story)
  choice(559,"Ayarlar",func(): menu(true))
  choice(621,"Çıkış",leave_game)
 stripe(100,688,465,1,"43565a")
 textline(100,710,"WASD   Yürü     SHIFT   Koş     F   Fener     E   Vanayı çevir",16,"a1b5b6")
 textline(1230,713,"B 3    /    − 4 2  M",16,"cddada")

func quality():
 low=not low
 get_tree().set_meta("economy",low)
 env.volumetric_fog_enabled=not low
 env.ssr_enabled=not low
 env.ssao_enabled=not low
 get_viewport().scaling_3d_scale=.72 if low else 1.0

func gentle():
 reduced=not reduced
 get_tree().set_meta("gentle",reduced)

var grab_delay=0.0
func _input(e):
 if e is InputEventMouseMotion and (grab_delay>0 or "--photo" in OS.get_cmdline_user_args() or e.relative.length()>360): return
 if e is InputEventKey and e.pressed and not e.echo:
  if reading:
   if e.keycode==KEY_ESCAPE: menu()
   return
  if e.keycode==KEY_G:
   quality()
   if state=="intro": menu(option)
   return
  if e.keycode==KEY_H:
   gentle()
   if state=="intro": menu(option)
   return
  if state=="intro":
   if e.keycode==KEY_ESCAPE and option: menu()
   elif e.keycode==KEY_ENTER and not option and not get_viewport().gui_get_focus_owner(): start()
   elif e.keycode in [KEY_ESCAPE,KEY_Q]: leave_game()
   return
  if state!="run" and e.keycode==KEY_M:
   get_tree().reload_current_scene()
   return
 super(e)

func start():
 if state=="intro":
  panel.hide()
  cam.fov=73
  cam.position=Vector3(0,1.65,14)
  cam.rotation=Vector3.ZERO
  torch.visible=true
  ghost.hide()
  lens.set_shader_parameter("menu",0.)
  for n in [status,timer,hint]: n.show()
  drone.volume_db=-19
 grab_delay=.16
 super()

func stop(mode,txt,desc):
 super(mode,txt,desc)
 hint.text+="\n[ M ]   Ana menü        [ H ]   Kamera ve ışık efektleri"
 pulse.volume_db=-80
 warn.hide()

func _process(dt):
 grab_delay-=dt
 if state=="intro":
  menu_time+=dt
  var drift=0.0 if reduced else sin(menu_time*.26)
  cam.position=Vector3(1.28,1.15,9.4+drift*.54)
  cam.rotation=Vector3(.035,.39+drift*.038,-.024)
  cam.fov=62
  torch.visible=false
  ghost.position=Vector3(.18,0,2.5)
  pose(menu_time if not reduced else 0,0)
  redlights[4].light_energy=4+drift
  lamps[2].light_energy=.24
  lamps[3].light_energy=1.25
  water.position.y=-.03
  mats.pool.uv1_offset.x=menu_time*.017

func part(parent,pos,scale3,k="void"):
 var sphere=SphereMesh.new()
 sphere.radius=.5
 sphere.height=2.0 if k!="eye" else 1.0
 var n=mesh(sphere,pos,k,parent)
 n.scale=scale3
 return n

var body=Node3D.new()
var jaw=Node3D.new()
var legs=[]
var strands=[]

# Each section describes height, width, depth and forward offset.
func carve(parent,sections,finish):
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var n=28
 for i in sections.size():
  var ring=sections[i]
  for j in n:
   var a=TAU*j/n
   var r=1+.038*sin(7*a+i*.6)+.024*cos(11*a-i)
   st.add_vertex(Vector3(sin(a)*ring[1]*r,ring[0],ring[3]+cos(a)*ring[2]*r))
   if i:
    var b=(i-1)*n+j
    var c=(i-1)*n+(j+1)%n
    for idx in [b,b+n,c,c,b+n,c+n]: st.add_index(idx)
 st.generate_normals()
 return mesh(st.commit(),Vector3.ZERO,finish,parent)

func spike(root,a,b,r,t,k):
 var cone=CylinderMesh.new()
 cone.radial_segments=9
 cone.bottom_radius=r
 cone.top_radius=t
 cone.height=a.distance_to(b)
 var node=mesh(cone,(a+b)*.5,k,root)
 node.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
 return node

func create_ghost():
 seed(397)
 mats["skin"]=mats.steel.duplicate()
 mats.skin.albedo_color=Color("847679")
 mats.skin.metallic=.14
 paint("void","020307")
 paint("eye","ffe7b2",5)
 mats["bone"]=mats.wall.duplicate()
 mats.bone.uv1_scale=Vector3.ONE*2.4
 mats.bone.albedo_color=Color("e0cfb5")
 mats.bone.emission_enabled=true
 mats.bone.emission=Color("39281b")
 mats.bone.emission_energy_multiplier=.38
 paint("ash","524547")
 paint("lip","410e10")
 put(ghost,Vector3.ZERO)
 put(snarl,Vector3(0,1.5,0),ghost)
 snarl.stream=load("res://scream.wav")
 snarl.unit_size=4
 snarl.pitch_scale=.76
 snarl.volume_db=-8
 put(body,Vector3.ZERO,ghost)
 carve(body,[[.8,.02,.02,0],[.94,.18,.136,0],[1.2,.124,.111,-.05],[1.52,.28,.20,-.035],[1.78,.42,.228,0],[1.92,.27,.186,.032],[2.01,.109,.124,.153],[2.09,.04,.05,.26]],"skin")
 put(skull,Vector3(0,2.035,.31),body)
 carve(skull,[[-.119,.067,.085,.04],[-.042,.143,.132,.02],[.04,.182,.162,.02],[.146,.168,.163,-.022],[.218,.115,.105,-.05],[.251,.002,.002,-.06]],"bone")
 put(jaw,Vector3(0,-.042,.045),skull)
 carve(jaw,[[-.257,.002,.002,.095],[-.238,.074,.057,.093],[-.15,.109,.065,.089],[0,.125,.077,.044],[.034,.055,.025,.03]],"lip")
 part(jaw,Vector3(0,-.124,.126),Vector3(.184,.108,.097),"void")
 for i in range(-4,5):
  var x=i*.018
  for row in [-1,1]:
   var y=-.12+.097*row*(1-abs(i)*.079)
   spike(jaw,Vector3(x,y,.159),Vector3(x*.85,y-row*randf_range(.029,.072),.18),.010,.001,"bone")
 for s in [-1,1]:
  var eye_pos=Vector3(.076*s,.045,.164)
  for n in 4:
   var start=Vector3(s*(.051+.02*n),.04,.177-.004*n)
   spike(skull,start,start+Vector3(.006*s,-.085-randf()*.075,-.022),.009,.001,"void")
  part(skull,eye_pos,Vector3(.128,.05,.073),"void").rotation.z=s*.27
  part(skull,eye_pos+Vector3(0,.002,.037),Vector3(.013,.022,.013),"eye")
  spike(skull,Vector3(.026*s,.012,.18),Vector3(.016*s,-.032,.162),.007,.019,"void")
  spike(skull,Vector3(.145*s,-.003,.105),Vector3(.085*s,-.248,.179),.031,.006,"bone")
  for j in 8:
   var p=Vector3(s*(.135+j*.006),.145-j*.014,-.033)
   var end=p+Vector3(s*randf_range(.018,.11),-randf_range(.38,.85),-.08)
   strands.append(spike(skull,p,end,.027,.002,"void"))
  for j in 6:
   var p=Vector3(.032*s,1.76-j*.065,.211-j*.018)
   var edge=Vector3(s*(.346-j*.029),p.y+.06,.04)
   spike(body,p,edge,.013,.029,"ash")
   spike(body,edge,edge+Vector3(.06*s,.089,-.18),.03,.002,"ash")
  for j in 5:
   var base=Vector3(s*(.19+j*.055),1.81,-.066)
   var tip=base+Vector3(s*(.07+j*.065),.54-j*.094,-.255)
   spike(body,base,tip,.056,.001,"skin")
  var arm=put(Node3D.new(),Vector3(.38*s,1.79,0),body)
  arms.append(arm)
  var elbow=Vector3(.33*s,-.59,-.185)
  var hand=Vector3(.232*s,-1.22,.257)
  part(arm,Vector3.ZERO,Vector3(.255,.148,.29),"skin")
  spike(arm,Vector3.ZERO,elbow,.111,.061,"skin")
  spike(arm,elbow,hand,.078,.033,"skin")
  spike(arm,elbow,elbow+Vector3(.077*s,.063,-.257),.06,0,"ash")
  part(arm,hand,Vector3(.164,.128,.113),"skin")
  for j in range(-2,3):
   var p=hand+Vector3(.033*j,-.07,0)
   var end=p+Vector3(j*.035,-.238+abs(j)*.037,.105)
   spike(arm,p,end,.021,.012,"skin")
   spike(arm,end,end+Vector3(-j*.014,-.101,.109),.013,0,"bone")
  var leg=put(Node3D.new(),Vector3(.122*s,.99,0),ghost)
  legs.append(leg)
  var knee=Vector3(.116*s,-.46,.169)
  var ankle=Vector3(.07*s,-.91,-.096)
  spike(leg,Vector3.ZERO,knee,.115,.067,"skin")
  spike(leg,knee,ankle,.077,.032,"skin")
  spike(leg,ankle,ankle+Vector3(0,-.049,.274),.061,.019,"skin")
 for j in 29:
  var x=randf_range(-.2,.2)
  spike(body,Vector3(x,1.55,-.13),Vector3(x*1.9,randf_range(.1,.88),-.27),.066,.002,"void")
 grid.region=Rect2i(-22,-32,45,65)
 grid.cell_size=Vector2(.5,.5)
 grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
 grid.update()
 for i in range(-22,23):
  for j in range(-32,33):
   grid.set_point_solid(Vector2i(i,j),not free_at(Vector3(i*.5,0,j*.5)))

func cell(p):
 var id=Vector2i((Vector2(p.x,p.z)*2).round())
 var nearest=Vector2i.ZERO
 var best=INF
 for i in range(-2,3):
  for j in range(-2,3):
   var q=id+Vector2i(i,j)
   var d=Vector2(q).distance_to(Vector2(p.x,p.z)*2)
   if d<best and grid.is_in_boundsv(q) and not grid.is_point_solid(q):
    nearest=q
    best=d
 return nearest

func visible_path(a,b):
 var delta=b-a
 var ix=1.0/(delta.x if abs(delta.x)>.000001 else .000001)
 var iz=1.0/(delta.z if abs(delta.z)>.000001 else .000001)
 for rect in blocks:
  var x1=(rect.position.x-a.x)*ix
  var x2=(rect.end.x-a.x)*ix
  var z1=(rect.position.y-a.z)*iz
  var z2=(rect.end.y-a.z)*iz
  if maxf(0,maxf(minf(x1,x2),minf(z1,z2)))<minf(1,minf(maxf(x1,x2),maxf(z1,z2))): return false
 return true

var memory=Vector3.ZERO
var mode="sleep"
var cooldown=0.0
var attack=0.0
var recovery=0.0
var rush_goal=Vector3.ZERO
var snarl=AudioStreamPlayer3D.new()
var wait_left=0.0
var suspicion=0.0
var noise_left=0.0
var last_seen=Vector3.ZERO
var saw=false
var wind=0.0
var last_foot=Vector3.ZERO
var patrol=0

func hear(at):
 saw=false
 memory=at
 suspicion=6
 wait_left=0
 mode="listen"
 path.clear()

func pose(t,amount):
 body.rotation.x=.115+amount*.182+sin(t*3)*.021
 body.position.y=sin(travel*2)*.031-.18*amount
 skull.rotation.z=-.83 if stun>0 else .31*sin(t*1.7)+.16*cos(t*.43)
 skull.rotation.x=-body.rotation.x+.125*sin(t*1.38)
 jaw.rotation.x=-.16-.16*sin(t*3)-amount*.48
 for i in 2:
  var step=sin(travel+i*PI)
  legs[i].rotation.x=step*.41
  arms[i].rotation.x=-step*.37-.26-amount*.95
  arms[i].rotation.z=(1-i*2)*(.06*sin(t*2)+amount*.15)
 for j in strands.size():
  strands[j].rotation.z=sin(t*2+j)*.065

func hunt_step(destination,speed,dt):
 var goal=destination
 if not visible_path(ghost.position,goal):
  repath-=dt
  if path.is_empty() or (repath<=0 and Vector2(goal.x,goal.z).distance_to(path[-1])>1):
   path=grid.get_point_path(cell(ghost.position),cell(goal))
   repath=.25
  while path.size()>0 and path[0].distance_to(Vector2(ghost.position.x,ghost.position.z))<.028:
   path.remove_at(0)
  if path.is_empty(): return
  goal=Vector3(path[0].x,0,path[0].y)
 else: path.clear()
 var next=ghost.position.move_toward(goal,dt*speed)
 if free_at(next) and visible_path(ghost.position,next):
  travel+=ghost.position.distance_to(next)*3.2
  ghost.position=next
 else: path.clear()
 if ghost.position.distance_to(goal)>.01:
  ghost.rotation.y=lerp_angle(ghost.rotation.y,atan2(goal.x-ghost.position.x,goal.z-ghost.position.z),minf(1,dt*13))

func haunt(dt):
 var target=Vector3(cam.position.x,0,cam.position.z)
 var dist=target.distance_to(ghost.position)
 var open=visible_path(ghost.position,target)
 var aimed=(-cam.basis.z).dot((ghost.position+Vector3.UP*1.54-cam.position).normalized())
 var lit=torch.visible and aimed>.926 and open and dist<14
 var forward=ghost.basis.z.dot((target-ghost.position).normalized())
 var sees=open and (dist<3.5 or lit or (forward>-.12 and dist<(22 if torch.visible else 10)))
 var running=Input.is_key_pressed(KEY_SHIFT) and target.distance_to(last_foot)>dt*3
 last_foot=target
 noise_left=maxf(0,noise_left-dt)
 cooldown=maxf(0,cooldown-dt)
 stun=maxf(0,stun-dt)
 suspicion=maxf(0,suspicion-dt)
 fear=clampf(1-dist/10,0,1) if open else clampf(1-dist/6,0,.4)
 pulse.volume_db=-45+fear*41
 pulse.pitch_scale=.91+fear*.74
 wind=move_toward(wind,1.0 if attack>0 else 0.0,dt*4)
 pose(clock,wind)
 if stun>0:
  mode="stunned"
  saw=false
  return
 if lit:
  glare+=dt
  attack=0
  mode="dazzled"
  memory=target
  suspicion=5
  saw=false
  ghost.rotation.y=atan2(target.x-ghost.position.x,target.z-ghost.position.z)
  if glare>.65:
   stun=3.4
   cooldown=5
   glare=0
   audio("hiss",-9)
   notice="Gölge durdu. Koş!"
   timeout=1.5
  return
 glare=0
 if dist<.91 and open:
  audio("scream",-3)
  stop("caught","GÖLGE YAKALADI","Feneri üzerine tut. Köşeyi dönünce koşmayı bırak.")
  return
 if recovery>0:
  recovery=maxf(0,recovery-dt)
  mode="recover"
  return
 if attack>0:
  attack-=dt
  if attack>.55:
   mode="windup"
  else:
   mode="rush"
   hunt_step(rush_goal,6.85,dt)
   if attack<=0: recovery=.5
  return
 var speed=1.68+.41*count
 if sees:
  mode="chase"
  var lead=(target-last_seen).limit_length(dt*5.8)*(.42/dt) if saw else Vector3.ZERO
  if visible_path(ghost.position,target+lead) and free_at(target+lead): memory=target+lead
  else: memory=target
  last_seen=target
  suspicion=5
  wait_left=0
  if cooldown<=0 and dist>2.4 and dist<4.7:
   rush_goal=target
   ghost.rotation.y=atan2(target.x-ghost.position.x,target.z-ghost.position.z)
   attack=1.31
   cooldown=6
   snarl.play()
   notice="Atılacak! Yana kaç veya feneri tut!"
   timeout=.85
   saw=true
   return
 elif noise_left<=0 and ((running and dist<15) or progress>0):
  hear(target)
  noise_left=.48
 elif saw:
  memory=last_seen
  mode="search"
 saw=sees
 if not sees:
  if ghost.position.distance_to(memory)<.48 or suspicion<=0:
   if mode!="scan":
    mode="scan"
    wait_left=1.65
   wait_left-=dt
   ghost.rotation.y+=dt*3.85
   if wait_left>0: return
   var points=[Vector3(-9,0,12),Vector3(-9,0,-12),Vector3(0,0,-12),Vector3(9,0,0),Vector3(0,0,12)]
   patrol=(patrol+1)%points.size()
   memory=points[patrol]
   mode="patrol"
   suspicion=11
  if mode=="patrol": speed*=.68
 hunt_step(memory,speed,dt)
func update_game(dt,held):
 var before=count
 super(dt,held)
 if state!="run": return
 if count>before:
  if not awake:
   awake=true
   ghost.position=Vector3(0,0,0)
   ghost.show()
  hear(Vector3(cam.position.x,0,cam.position.z))
  shock=1.4
  if count!=2: audio("scream",-5)
  timeout=3.2
  notice="Bir şey uyandı. Feneri üzerine tut!" if count==1 else ("Gölge hızlandı!" if count==2 else "Kuzey kapısı açılıyor!")
 if awake: haunt(dt)
 if state!="run": return
 timeout-=dt
 warn.visible=timeout>0 or fear>.52
 warn.text=notice if timeout>0 else "Çok yakın   /   Feneri gölgeye doğrult"
 shock=maxf(0,shock-dt)
 var hit=0.0 if reduced else shock/1.4
 var motion=0.0 if reduced else 1.0
 var running=Input.is_key_pressed(KEY_SHIFT) and (Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_D))
 cam.fov=lerpf(cam.fov,73+motion*((6 if running else 0)+fear*4-hit*7),minf(dt*6,1))
 cam.rotation.z=motion*(sin(pace*1.74)*.005+hit*.027*sin(clock*39))
 cam.v_offset=motion*(sin(pace*3.49)*.024+hit*.039*cos(clock*27)+sin(clock*2.4)*.006)
 torch.rotation.y=motion*sin(pace*1.74)*.016
 torch.light_energy=6-3*hit
 lens.set_shader_parameter("stress",fear*(.83+.17*motion*sin(clock*8)))
 for i in lamps.size():
  var wave=1.0 if reduced else .86+.14*sin(clock*2+i)
  lamps[i].light_energy=(3.1 if not awake else 1.8)*wave*(1-.96*hit)
 for i in redlights.size():
  redlights[i].light_energy=(.1 if not awake else .83)+hit*3+motion*count*.23*(1+sin(clock*3+i))

func photo():
 await shot("menu")
 story()
 await shot("story")
 menu(true)
 await shot("settings")
 menu()
 start()
 await shot("frame")
 awake=true
 ghost.show()
 ghost.position=Vector3(0,0,9)
 stun=0
 torch.visible=false
 ghost.rotation.y=0
 hear(cam.position*Vector3(1,0,1))
 count=1
 await shot("shadow")
 state="photo"
 torch.visible=true
 ghost.position=Vector3(0,0,11.7)
 ghost.rotation.y=0
 pose(1,.32)
 await shot("face")
 snarl.stop()
 state="end"
 for child in get_children():
  if child is AudioStreamPlayer or child is AudioStreamPlayer3D: child.stop()
 await get_tree().create_timer(.35).timeout
 get_tree().quit(0 if check_ok else 1)

func shot(name):
 for i in 20: await get_tree().process_frame
 get_viewport().get_texture().get_image().save_png("/tmp/golge25/"+name+".png")

func test_game():
 story()
 if not page.text.contains("Bir defa da ağabeyim.") or time!=100 or state!="intro":
  get_tree().quit(1)
  return
 print("PASS: ",ProjectSettings.get_setting("application/config/name")," / story loaded ",page.text.length())
 menu()
 menu(true)
 quality()
 quality()
 gentle()
 gentle()
 menu()
 start()
 verify(not visible_path(Vector3.ZERO+Vector3(0,0,6),Vector3(9,0,6)),"legacy")
 for v in valves:
  cam.position=v[0].global_position+Vector3(-sign(v[0].global_position.x)*1.5,.2,0)
  verify(free_at(cam.position),"legacy")
  cam.look_at(v[0].global_position)
  for i in 110: update_game(.016,true)
 verify(count==3 and awake,"legacy")
 cam.position=Vector3(0,1.65,-15)
 for i in 90: update_game(.016,false)
 verify(state=="decision","legacy")
 start()
 cam.position=Vector3(9,1.65,6)
 ghost.position=Vector3(0,0,6)
 cam.look_at(Vector3(0,1.65,6))
 stun=0
 hear(Vector3(9,0,6))
 for i in 60: haunt(.016)
 verify(stun==0 and glare==0,"legacy")
 cam.position.z=7
 haunt(.016)
 verify(memory.z==6,"legacy")
 cam.position.z=6
 torch.visible=false
 var charged=false
 for i in 900:
  haunt(.016)
  verify(free_at(ghost.position),"legacy")
  if mode=="rush": charged=true
  if state=="caught": break
 verify(state=="caught" and charged,"legacy")
 start()
 ghost.position=Vector3(0,0,0)
 ghost.rotation.y=0
 cam.position=Vector3(0,1.65,3.5)
 cooldown=0
 attack=0
 recovery=0
 haunt(.016)
 verify(attack>0,"legacy")
 cam.position.x=1.45
 for i in 84: haunt(.016)
 verify(state=="run" and abs(ghost.position.x)<.2,"legacy")
 ghost.position=Vector3(0,0,6)
 recovery=0
 cam.position=Vector3(9,1.65,6)
 saw=false
 hear(ghost.position)
 for i in 110: haunt(.016)
 verify(mode=="patrol","legacy")
 var event=InputEventKey.new()
 event.keycode=KEY_SHIFT
 event.pressed=true
 Input.parse_input_event(event)
 Input.flush_buffered_events()
 cam.position.z=6.15
 noise_left=0
 haunt(.016)
 event=event.duplicate()
 event.pressed=false
 Input.parse_input_event(event)
 Input.flush_buffered_events()
 verify(mode=="listen" and abs(memory.z-6.15)<.001,"legacy")
 print("PASS: hidden movement, dodge, patrol, heard running")
 start()
 torch.visible=true
 ghost.position=Vector3(9,0,3)
 cam.rotation=Vector3.ZERO
 for i in 50: haunt(.016)
 verify(stun>0 and ghost.position.z==3,"legacy")
 update_game(101,false)
 verify(state=="lost","legacy")
 print("PASS: menu, valves, win, walls, pursuit, capture, flashlight, flood")
 snarl.stop()
 state="end"
 for child in get_children():
  if child is AudioStreamPlayer or child is AudioStreamPlayer3D: child.stop()
 await get_tree().create_timer(.28).timeout
 get_tree().quit(0 if check_ok else 1)
