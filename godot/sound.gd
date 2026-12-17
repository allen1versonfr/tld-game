extends Node
## Short original procedural UI/strategy cues; no third-party audio or music.
const CFG="user://tld_settings.cfg"
var enabled=true
var streams:Dictionary={}
var cooldown:Dictionary={}
var players:Array[AudioStreamPlayer]=[]
func _ready():
 var config=ConfigFile.new()
 if config.load(CFG)==OK:enabled=bool(config.get_value("audio","effects",true))
 for i in range(5):
  var voice=AudioStreamPlayer.new();voice.volume_db=-13.0;add_child(voice);players.append(voice)
 streams["click"]=tone([420.0],0.08)
 streams["found"]=tone([220.0,330.0,440.0],0.34)
 streams["order"]=tone([300.0,440.0],0.16)
 streams["spread"]=tone([195.0],0.06)
 streams["build"]=tone([280.0,360.0],0.18)
 streams["complete"]=tone([392.0,523.25,659.25],0.29)
 streams["alert"]=tone([294.0,220.0,294.0],0.35)
 streams["recall"]=tone([440.0,330.0],0.15)
 streams["error"]=tone([180.0,140.0],0.17)
func tone(notes:Array,duration:float)->AudioStreamWAV:
 var rate=22050
 var samples=roundi(rate*duration)
 var bytes=PackedByteArray();bytes.resize(samples*2)
 var segment=float(samples)/notes.size()
 for i in range(samples):
  var index=mini(notes.size()-1,int(i/segment))
  var local=fmod(i,segment)/segment
  var t=float(i)/rate
  var frequency=float(notes[index])
  var envelope=minf(1,local*18.0)*pow(maxf(0.0,1.0-local),1.7)
  var wave=(sin(TAU*frequency*t)+0.20*sin(TAU*frequency*2*t)+0.06*sin(TAU*frequency*3*t))*envelope
  bytes.encode_s16(i*2,roundi(clampf(wave,-1.0,1.0)*14500))
 var audio=AudioStreamWAV.new();audio.format=AudioStreamWAV.FORMAT_16_BITS;audio.mix_rate=rate;audio.stereo=false;audio.data=bytes
 return audio
func toggle()->bool:
 enabled=not enabled
 var config=ConfigFile.new();config.load(CFG);config.set_value("audio","effects",enabled);config.save(CFG)
 if not enabled:
  for voice in players:voice.stop()
 return enabled
func cue(kind:String):
 if not enabled or not streams.has(kind):return
 var now=Time.get_ticks_msec()
 var gap=460 if kind=="spread" else 200
 if now-int(cooldown.get(kind,-10000))<gap:return
 cooldown[kind]=now
 for voice in players:
  if voice.playing:continue
  voice.stream=streams[kind];voice.volume_db=-25.0 if kind=="spread" else -13.0;voice.play();return
