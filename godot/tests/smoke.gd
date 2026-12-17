extends SceneTree
const Sim=preload("res://simulation.gd")
const Updater=preload("res://updater.gd")
var failures=0
func check(condition:bool,name_text:String):
 if not condition:
  failures+=1;printerr("FAIL: ",name_text)
func _initialize():
 call_deferred("run")
func run():
 var sim=Sim.new()
 sim.reset("Test nation","63c9b1",1,false,12)
 check(sim.cells.size()==2560,"2560 invisible ownership points")
 check(sim.world.boundary.size()>20,"official DC polygon loaded")
 check(sim.world.sectors.filter(func(s):return s.region=="District of Columbia").size()>0,"DC sectors")
 check(sim.world.sectors.filter(func(s):return s.region=="Northern Virginia").size()>0,"Virginia sectors")
 check(sim.world.sectors.filter(func(s):return s.region=="Maryland").size()>0,"Maryland sectors")
 check(sim.establish(0,0),"found nation")
 check(not sim.establish(0,int(sim.factions[1].hq)),"can't found in occupied area")
 var next=int(sim.border(0,-1)[0])
 check(sim.claim(0,next),"claim neighbor")
 check(not sim.claim(0,159),"can't claim non-neighbor")
 var before=sim.owned(0).size()
 var destination=3*sim.world.COLS+5
 check(sim.begin_expansion(destination),"set automatic expansion destination")
 for step in range(25):
  sim.expansion_step(3)
  if sim.expansion_target<0:break
 check(sim.owned(0).size()>before,"continuous growth")
 check(sim.cells[destination].owner==0,"click destination reached without individual claims")
 check(sim.expansion_target<0,"expansion stops at destination")
 sim.factions[0].funds=1000
 check(sim.build(0,1,"lab"),"start construction")
 check(not sim.build(0,1,"civic"),"reject simultaneous same-sector construction")
 for i in range(4):sim.tick()
 check(sim.cells[1].buildings.has("lab"),"construction completes")
 sim.factions[0].research=1000
 sim.factions[0].funds=1000
 check(sim.research(0,"deterrence"),"research strategic program")
 var program_id=int(sim.owned(0).filter(func(id):return sim.can_build(0,id,"program"))[0])
 check(sim.build(0,program_id,"program"),"build bureau")
 for i in range(3):
  sim.tick()
  if sim.pending_story>=0:sim.decide(0)
 check(sim.building_count(0,"program")==1,"bureau completed")
 check(sim.project(0),"commission reserve")
 for i in range(3):
  sim.tick()
  if sim.pending_story>=0:sim.decide(0)
 check(sim.factions[0].stock==1,"reserve completed")
 sim.factions[0].influence=200
 check(sim.conflict(0,1),"declare conflict")
 check(sim.strategic_challenge(0,1),"abstract strategic challenge")
 check(sim.factions[0].stock==0,"reserve consumed")
 check(sim.ceasefire(0,1),"ceasefire")
 check(sim.talk(0,1),"diplomatic talk")
 check(sim.talk(0,1),"second diplomatic talk")
 check(sim.accord(0,1),"trade accord")
 var restored=Sim.new()
 var saved=JSON.parse_string(JSON.stringify(sim.snapshot()))
 check(restored.restore(saved),"restore serialized save")
 check(restored.day==sim.day and restored.owned(0).size()==sim.owned(0).size(),"save roundtrip")
 restored.tick()
 for dif in range(3):
  for seed_number in range(3):
   var s=Sim.new();s.reset("Test","63c9b1",dif,false,seed_number+100);s.establish(0,0)
   for d in range(85):
    if s.pending_story>=0:s.decide(0)
    if not s.ending.is_empty():break
    s.tick()
   check(not s.ending.is_empty(),"campaign ends")
   check(s.factions[1].actions>0,"AI active")
   check(s.cells.filter(func(c):return c.owner>=0).size()>100,"AI expansion")
 # Instantiate the real scene and exercise UI path, all tabs and drawing.
 var main=load("res://main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.close_overlay()
 main.on_sector(0)
 check(main.sim.founded,"UI founding action")
 main.set_tool("expand");main.on_sector(3*main.sim.world.COLS+5)
 check(main.sim.expansion_target>=0,"UI destination set")
 for i in range(25):
  main.sim.expansion_step(3)
  if main.sim.expansion_target<0:break
 main.sim.factions[0].funds=1000
 var screen=main.map_view.to_screen(main.sim.world.sectors[1].center)
 check(main.map_view._can_drop_data(screen,{"type":"building","kind":"industry"}),"valid drag preview")
 main.map_view._drop_data(screen,{"type":"building","kind":"industry"})
 check(main.sim.cells[1].job.kind=="industry","UI native drag/drop build")
 check(not main.map_view._can_drop_data(main.map_view.to_screen(main.sim.world.sectors[2500].center),{"type":"building","kind":"industry"}),"reject unowned drag drop")
 check(not main.map_view._can_drop_data(screen,{"type":"building","kind":"industry"}),"reject occupied construction")
 main.refresh()
 await process_frame
 for t in ["sector","research","diplomacy","doctrine","campaign","archive"]:
  main.set_tab(t)
  await process_frame
 main.set_speed(2)
 check(main.speed==2,"UI speed control")
 var u=Updater.new()
 root.add_child(u)
 check(u.newer("v0.3.1"),"version check accepts newer")
 check(not u.newer("v0.2.9") and not u.newer("v0.3.0") and not u.newer("v0.4.0-beta"),"reject old/equal/prerelease")
 var digest="sha256:"+"f".repeat(64)
 var tag="v0.3.1"
 var info={"tag_name":tag,"assets":[{"name":u.ASSET,"digest":digest,"size":123456,"browser_download_url":"https://github.com/"+u.REPO+"/releases/download/"+tag+"/"+u.ASSET}]}
 check(u.parse_release(info),"valid update metadata")
 info.assets[0].browser_download_url="https://example.com/evil.exe"
 check(not u.parse_release(info),"reject untrusted asset URL")
 info.assets[0].browser_download_url="https://github.com/"+u.REPO+"/releases/download/"+tag+"/"+u.ASSET
 info.assets[0].digest="sha256:bad"
 check(not u.parse_release(info),"reject wrong digest")
 u.queue_free()
 main.queue_free()
 await process_frame
 print("Native Godot smoke test: ", "PASS" if failures==0 else "FAIL", " (",failures," failures).")
 quit(failures)
