extends "res://chapters.gd"

var lap_enabled=false
var first_valve=-1.0
var first_stun=-1.0
var seen_at=-1.0
var death_spot=""
var report
var sound_phase=0
var tone_timer=0.0
var audio_button
var probe
var capture
var previous_muted=false

func _ready():
 lap_enabled=get_tree().get_meta("lap",false)
 super()
 get_tree().auto_accept_quit=false
 if "--startup-test" in OS.get_cmdline_user_args(): startup_test()
 report=label_at(50,657,1340,113,18)
 report.hide()
 if "--mix" in OS.get_cmdline_user_args(): mix_test()
 if "--balance" in OS.get_cmdline_user_args(): balance_test()

func menu(settings=false):
 cancel_test()
 super(settings)
 if settings:
  audio_button=choice(610,"Yön testi   ·   Sol ve sağ",listen)
  for c in panel.get_children():
   if c is Button and c.text.contains("Geri"):
    c.position=Vector2(510,610)
 else:
  textline(100,746,"F8   Tur özeti   ·   "+("Açık" if lap_enabled else "Kapalı"),16,"ffbb68")

func cancel_test():
 if sound_phase>0:
  sound_phase=0
  AudioServer.set_bus_mute(0,previous_muted)
  if is_instance_valid(probe): probe.stop()
  if is_instance_valid(audio_button): audio_button.text="Yön testi   ·   Sol ve sağ"

func listen():
 if sound_phase>0:
  cancel_test()
  return
 if muted:
  audio_button.text="Önce sesi aç"
  return
 previous_muted=muted
 sound_phase=1
 tone_timer=0

func play_side(side):
 var a=put(AudioStreamPlayer3D.new(),Vector3(side*2.5,0,-.5),cam)
 a.stream=load("res://clang.wav")
 a.volume_db=-13
 a.unit_size=2.5
 a.pitch_scale=1.15
 a.finished.connect(a.queue_free)
 a.play()
 return a

func toggle_sound():
 cancel_test()
 super()

func _process(dt):
 super(dt)
 if sound_phase>0:
  tone_timer-=dt
  if tone_timer<=0:
   if sound_phase==3:
    cancel_test()
   else:
    audio_button.text="◀   SOL" if sound_phase==1 else "SAĞ   ▶"
    probe=play_side(-1 if sound_phase==1 else 1)
    tone_timer=1.95
    sound_phase+=1

func stamp(t):
 return "—" if t<0 else "%.1f sn"%t

func show_report():
 if not is_instance_valid(report): return
 report.visible=lap_enabled and state in ["won","caught","lost","pause"] and not reading
 report.text="İlk vana   %s       •       İlk görüş   %s       •       Fenerle durdurma   %s\n%s"%[stamp(first_valve),stamp(seen_at),stamp(first_stun),death_spot]

func _input(e):
 if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_F8 and not reading:
  lap_enabled=not lap_enabled
  get_tree().set_meta("lap",lap_enabled)
  if state=="intro": menu(option)
  elif state=="run": say_line("Tur özeti açık" if lap_enabled else "Tur özeti kapalı")
  show_report()
  return
 super(e)
 if reading and is_instance_valid(report): report.hide()

func start():
 cancel_test()
 super()
 show_report()

func stop(kind,headline,desc):
 if kind=="caught":
  var area="Batı" if cam.position.x< -2 else ("Doğu" if cam.position.x>2 else "Merkez")
  death_spot="Yakalanma   %s    /    %s    (%.1f, %.1f)"%[stamp(clock),area,cam.position.x,cam.position.z]
 super(kind,headline,desc)
 if kind in ["won","caught","lost","pause"]: hint.text+="\n[ F8 ]   Tur özeti"
 show_report()

func update_game(dt,held):
 super(dt,held)
 if count>0 and first_valve<0: first_valve=clock
 if stun>0 and first_stun<0 and awake: first_stun=clock
 if awake and seen_at<0 and cam.is_position_in_frustum(ghost.position+Vector3.UP*1.5) and visible_path(ghost.position,cam.position):
  seen_at=clock

func mix_test():
 for a in [drone,hum,alarm,pulse]: a.stop()
 capture=AudioEffectCapture.new()
 capture.buffer_length=1
 AudioServer.add_bus_effect(0,capture)
 await get_tree().create_timer(.5).timeout
 for side in [-1,1]:
  capture.clear_buffer()
  var a=play_side(side)
  await get_tree().create_timer(.55).timeout
  var data=capture.get_buffer(capture.get_frames_available())
  var l=0.0
  var r=0.0
  for sample in data:
   l+=sample.x*sample.x
   r+=sample.y*sample.y
  print("STEREO ",side," frames=",data.size()," L=",l," R=",r)
  verify(l>r*2 if side<0 else r>l*2,"stereo")
  if is_instance_valid(a): a.stop()
  await get_tree().create_timer(.15).timeout
 AudioServer.remove_bus_effect(0,AudioServer.get_bus_effect_count(0)-1)
 await clean_quit()

func balance_test():
 start()
 entry=false
 awake=true
 count=1
 ghost.show()
 cam.position=Vector3(0,1.65,6)
 for soft in [false,true]:
  reduced=soft
  for delay in [0,18,30,39,45,51,57,63,69]:
   state="run"
   ghost.position=Vector3(0,0,2.4)
   ghost.rotation=Vector3.ZERO
   attack=0
   recovery=0
   cooldown=0
   stun=0
   glare=0
   torch.visible=false
   cam.rotation=Vector3.ZERO
   var warned=false
   var windup=-1
   var max_pose=0.0
   for tick in 115:
    update_game(1.0/60,false)
    if state!="run": break
    if tick==0: warned=warn.visible and snarl.playing and warn.text.contains("Atılacak")
    if mode=="windup": max_pose=maxf(max_pose,wind)
    if mode=="rush" and windup<0: windup=tick
    if tick>=delay: cam.position.x=minf(1.5,cam.position.x+3.25/60)
   print("BALANCE reduced=",soft," delay=",delay," rush=",windup," pose=",max_pose," warning=",warned," outcome=",state)
   verify(warned and max_pose>.9 and windup in [46,47],"cue")
   if delay<=39: verify(state=="run","early dodge")
   if delay==69: verify(state=="caught","late dodge")
   cam.position.x=0
 state="run"
 ghost.position=Vector3(0,0,3)
 torch.visible=true
 glare=0
 var ticks=0
 while stun<=0 and ticks<80:
  haunt(1.0/60)
  ticks+=1
 torch.visible=false
 var locked=0
 while stun>0 and locked<260:
  haunt(1.0/60)
  locked+=1
 print("LIGHT ticks=",ticks," stun_ticks=",locked)
 verify(ticks in [39,40] and locked in [204,205],"stun timing")
 await clean_quit()

var quitting=false
func leave_game():
 if quitting: return
 quitting=true
 await clean_quit()

func _notification(what):
 if what==NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready(): leave_game()

func startup_test():
 await get_tree().create_timer(1.2).timeout
 menu(true)
 await get_tree().create_timer(.35).timeout
 menu()
 story()
 await get_tree().create_timer(.45).timeout
 print("UI: ",ProjectSettings.get_setting("application/config/name")," story=",page.text.length())
 leave_game()
