extends SceneTree
# Robot playtester. Plays one full game headless, the same way the real game
# advances time (80 spreading pulses per day, then the daily tick), and writes a
# JSON report. Run:
#   godot --headless --path godot --script res://tests/bot_playtest.gd -- <map> <difficulty> <style> <seed> <out.json>
# Styles: turtle (barely acts), builder (spreads and builds), warlord (also fights
# rivals and uses the shop), diplomat (builder that makes alliances).
const Sim=preload("res://simulation.gd")
const PULSES_PER_DAY=80 # DAY_DURATION 6.0 / EXPANSION_PULSE 0.075 in main.gd
var sim
var style="builder"
var rng=RandomNumberGenerator.new()
var report={}
var errors={} # order_error text -> count
var stuck_days=0
var cap_days=0
var cash_cap_days=0
var idle_troop_days=0
var boat_tries=0
var boat_landings=0
var player_attacks=0
var strikes_used={}
var buildings_built={}
var decisions={"yes":0,"no":0,"later":0}
var offers_seen=0
var offers_taken=0
var demands_seen=0
var demands_paid=0
var attacked_by={}
var land_curve={}
var rival_landings=0
var tribute_demands=0
var slow_days=0 # days whose tick took over 250 ms (a visible hitch in the real game)
var tick_ms=[]
var timeline=[]
var frame_ms=[]
var seen_attacks={}
var lost_hq_day=-1
var peak=0.0
var peak_day=0

func _initialize():
 var a=OS.get_cmdline_user_args()
 var map_kind=a[0] if a.size()>0 else "world"
 var difficulty=int(a[1]) if a.size()>1 else 1
 style=a[2] if a.size()>2 else "builder"
 var seed_number=int(a[3]) if a.size()>3 else 1
 var out=a[4] if a.size()>4 else "user://bot_report.json"
 rng.seed=seed_number*7919+difficulty
 sim=Sim.new()
 sim.set("spread_ai",true) # same as the real game (older versions ignore this)
 var t0=Time.get_ticks_msec()
 sim.reset("Robot Republic","#3a7bd5",difficulty,false,seed_number,map_kind)
 var home=pick_home()
 report={"map":map_kind,"difficulty":difficulty,"style":style,"seed":seed_number}
 if home<0 or not sim.establish(0,home):
  report["error"]="could not found a nation";write(out);quit(1);return
 var day_ms=[]
 var guard=0
 while sim.ending.is_empty() and guard<400:
  guard+=1
  var d0=Time.get_ticks_usec()
  play_day()
  day_ms.append((Time.get_ticks_usec()-d0)/1000.0)
  if sim.day%3==0 and sim.day<=60:
   var big=1
   for i in range(1,sim.faction_count()):
    if sim.total_soldiers(i)>sim.total_soldiers(big):big=i
   var enemy_fronts=sim.fronts.filter(func(f):return int(f.enemy)==0)
   timeline.append({"day":sim.day,"land":snapped(sim.territory_percent(0),0.01),"soldiers":sim.total_soldiers(0),"cap":sim.troop_capacity(0),"ready":sim.available_troops(0),"biggest_rival_soldiers":sim.total_soldiers(big),"enemy_fronts":enemy_fronts.size(),"enemy_troops":enemy_fronts.reduce(func(a,f):return a+int(f.troops),0),"wars":range(1,sim.faction_count()).filter(func(i):return sim.relations[0][i].status=="war").size(),"hq":int(sim.factions[0].hq)>=0})
  if sim.day in [5,10,20,40,60,80,100,120,140,160]:land_curve[str(sim.day)]=snapped(sim.territory_percent(0),0.01)
  var p=sim.territory_percent(0)
  if p>peak:peak=p;peak_day=sim.day
 day_ms.sort()
 var rivals=[]
 for i in range(1,sim.faction_count()):
  rivals.append({"name":sim.factions[i].name,"land":snapped(sim.territory_percent(i),0.01),"alive":not sim.owned(i).is_empty(),"ports":sim.building_count(i,"port"),"soldiers":sim.total_soldiers(i)})
 rivals.sort_custom(func(x,y):return x.land>y.land)
 var allies_now=sim.allies(0).size()
 report.merge({
  "ending":sim.ending,"end_day":sim.day,
  "final_land":snapped(sim.territory_percent(0),0.01),"peak_land":snapped(peak,0.01),"peak_day":peak_day,
  "land_curve":land_curve,"timeline":timeline,"rivals":rivals,"rivals_alive":rivals.filter(func(r):return r.alive).size(),
  "top_rival_land":rivals[0].land if not rivals.is_empty() else 0.0,
  "funds":int(sim.factions[0].funds),"soldiers":sim.total_soldiers(0),"capacity":sim.troop_capacity(0),
  "hq_level":sim.hq_level(0),"lost_hq_day":lost_hq_day,
  "buildings_built":buildings_built,"strikes_used":strikes_used,
  "boat_tries":boat_tries,"boat_landings":boat_landings,"rival_boat_landings":rival_landings,
  "player_attacks":player_attacks,"counterattacks":counterattacks,"attacked_by":attacked_by,
  "decisions":decisions,"offers_seen":offers_seen,"offers_taken":offers_taken,"demands_seen":demands_seen,"demands_paid":demands_paid,
  "allies":allies_now,
  "stuck_days":stuck_days,"days_at_soldier_cap":cap_days,"days_at_cash_cap":cash_cap_days,"days_idle_soldiers":idle_troop_days,
  "order_errors":errors,
  "ms_per_day_median":day_ms[day_ms.size()/2] if not day_ms.is_empty() else 0,
  "ms_per_day_p95":day_ms[int(day_ms.size()*0.95)] if not day_ms.is_empty() else 0,
  "tick_ms_max":tick_ms.max() if not tick_ms.is_empty() else 0,
  "tick_ms_median":sorted_mid(tick_ms),
  "slow_tick_days":slow_days,
  "frame_ms_max":frame_ms.max() if not frame_ms.is_empty() else 0,
  "frames_over_50ms":frame_ms.filter(func(x):return x>50.0).size(),
  "frames_over_100ms":frame_ms.filter(func(x):return x>100.0).size(),"tribute_demands":tribute_demands,
  "alliance_land":snapped(sim.alliance_territory_percent(0),0.01),
  "wall_seconds":(Time.get_ticks_msec()-t0)/1000.0,
 })
 write(out)
 quit(0)

func sorted_mid(a:Array)->float:
 if a.is_empty():return 0.0
 var b=a.duplicate();b.sort();return b[b.size()/2]
func write(out:String):
 var f=FileAccess.open(out,FileAccess.WRITE)
 f.store_string(JSON.stringify(report,"  "));f.close()

func pick_home()->int:
 # Like a person: open land, not on the coast edge, away from rival headquarters.
 var best=-1;var best_score=-1.0
 for attempt in range(400):
  var id=rng.randi_range(0,sim.cells.size()-1)
  if sim.world.is_water(id) or int(sim.cells[id].owner)!=-1:continue
  if sim.map_kind=="world" and int(sim.world.coast_dist[id])<6:continue
  var far=INF
  for i in range(1,sim.faction_count()):
   var hq=int(sim.factions[i].hq)
   if hq>=0:far=minf(far,sim.world.sectors[hq].center.distance_to(sim.world.sectors[id].center))
  if far>best_score:best_score=far;best=id
 return best

func note(text:String):
 if text.is_empty():return
 # Group similar messages ("... 3 days" -> "... N days").
 var key=text
 var re=RegEx.new();re.compile("[0-9]+")
 key=re.sub(key,"N",true)
 errors[key]=int(errors.get(key,0))+1

func play_day():
 for p in range(PULSES_PER_DAY):
  var f0=Time.get_ticks_usec()
  sim.expansion_step(3)
  if sim.has_method("run_queued_ai"):sim.run_queued_ai(1)
  sim.recruit_step(1.0/PULSES_PER_DAY)
  sim.cash_step(1.0/PULSES_PER_DAY)
  var fms=(Time.get_ticks_usec()-f0)/1000.0
  frame_ms.append(fms)
  if p%20==0:act(p==0)
 var t0=Time.get_ticks_usec()
 sim.tick(false)
 var ms=(Time.get_ticks_usec()-t0)/1000.0
 tick_ms.append(ms)
 if ms>250.0:slow_days+=1
 watch_events()
 if int(sim.factions[0].hq)<0 and lost_hq_day<0:lost_hq_day=sim.day
 if sim.total_soldiers(0)>=sim.troop_capacity(0):cap_days+=1
 if int(sim.factions[0].funds)>=29000:cash_cap_days+=1
 if sim.available_troops(0)>sim.troop_capacity(0)*0.8 and sim.player_fronts().is_empty():idle_troop_days+=1

var last_event=null
func watch_events():
 # events are newest-first and capped at 100: read until the last one we saw.
 for e in sim.events:
  if last_event!=null and is_same(e,last_event):break
  var t=str(e.text)
  if t.contains("landed soldiers by boat") and not t.begins_with("Robot Republic"):rival_landings+=1
  if t.contains("is attacking you"):
   var who=t.split(" is attacking")[0]
   attacked_by[who]=int(attacked_by.get(who,0))+1
  if t.contains("demands $"):tribute_demands+=1
 if not sim.events.is_empty():last_event=sim.events[0]

func act(daily:bool):
 if not sim.ending.is_empty():return
 if daily:
  answer_popups()
  build_things()
 if style=="turtle":
  # Barely plays: one small push every ten days.
  if daily and sim.day%10==0 and sim.player_fronts().is_empty():expand(25)
  return
 defend() # checked several times a day, like a person watching the alerts
 if style=="warlord" and daily:fight()
 if style=="diplomat" and daily:diplomacy()
 if sim.player_fronts().size()<2 and sim.available_troops(0)>max(400,sim.troop_capacity(0)*0.25):
  expand(35)

func expand(percent:int):
 var edge=sim.border(0,-1)
 if not edge.is_empty():
  # Click a spot a few steps out into neutral land, like a person aiming ahead.
  var target=int(edge[rng.randi_range(0,edge.size()-1)])
  var visited={target:true}
  for s in range(6):
   var options=sim.world.sectors[target].neighbors.filter(func(id):return int(sim.cells[id].owner)==-1 and not visited.has(id))
   if options.is_empty():break
   target=int(options[rng.randi_range(0,options.size()-1)]);visited[target]=true
  if sim.start_front(0,target,percent):return
  note(sim.order_error);return
 # No empty land touches us: cross by boat if we can (world map).
 if sim.map_kind=="world":
  if sim.building_count(0,"port")>0:
   var shore=pick_shore()
   if shore>=0:
    boat_tries+=1
    if sim.start_front(0,shore,percent):boat_landings+=1;return
    note(sim.order_error);return
  stuck_days+=1
  return
 stuck_days+=1

func pick_shore()->int:
 var best=-1;var best_d=INF
 for attempt in range(80):
  var id=int(sim.world.coast_cells[rng.randi_range(0,sim.world.coast_cells.size()-1)])
  var o=int(sim.cells[id].owner)
  if o==0 or sim.on_my_landmass(0,id):continue
  if o>0 and (sim.day<=sim.OPENING_TRUCE or sim.relations[0][o].status=="accord" or style!="warlord"):continue
  if not sim.landing_issue(0,id).is_empty():continue
  var d=sim.port_distance(0,id)
  if d<best_d:best_d=d;best=id
 return best

func build_things():
 var f=sim.factions[0]
 if sim.hq_level(0)<sim.HQ_MAX_LEVEL and sim.hq_upgrade_issue(0).is_empty() and int(f.funds)>sim.hq_upgrade_cost(0)+150:
  sim.upgrade_hq(0)
 if style=="turtle" and sim.day%5!=0:return
 var wants=[]
 var neutral_edge=sim.border(0,-1).size()
 if sim.map_kind=="world" and sim.building_count(0,"port")==0 and (neutral_edge<60 or sim.day>25):wants.append("port")
 if sim.building_count(0,"industry")<2+sim.day/15:wants.append("industry")
 if sim.building_count(0,"civic")<1+sim.day/20:wants.append("civic")
 if style=="warlord":
  for k in ["battery","airfield","airdefense"]:
   if sim.building_count(0,k)==0 and sim.day>12:wants.append(k)
 if sim.day>30 and sim.building_count(0,"guard")<sim.day/30:wants.append("guard")
 for kind in wants:
  if not sim.can_pay(0,sim.build_cost(0,kind)):continue
  var spot=find_spot(kind)
  if spot<0:note("no spot for "+kind);continue
  if sim.build(0,spot,kind):
   buildings_built[kind]=int(buildings_built.get(kind,0))+1
   return
  note(sim.build_issue(0,spot,kind))

func find_spot(kind:String)->int:
 var land=sim.owned(0)
 if land.is_empty():return -1
 var water=sim.BUILDINGS[kind].get("water",false)
 for attempt in range(120):
  var id=int(land[rng.randi_range(0,land.size()-1)])
  if water and not sim.world.can_dock(id):continue
  if sim.can_build(0,id,kind):return id
 if water and sim.map_kind=="world":
  for id in sim.world.coast_cells:
   if int(sim.cells[id].owner)==0 and sim.can_build(0,id,kind):return id
 return -1

func answer_popups():
 var dec=sim.current_decision()
 if not dec.is_empty():
  var cost=int(dec.get("cost",0))
  var yes=sim.can_pay(0,cost) and (style!="turtle") and rng.randf()<0.75
  if yes and sim.answer_decision(true):decisions.yes+=1
  elif not sim.can_pay(0,cost) and rng.randf()<0.5 and sim.defer_decision():decisions.later+=1
  elif sim.answer_decision(false):decisions.no+=1
 for n in sim.offers.keys():
  offers_seen+=1
  var accept=style=="diplomat" or (style=="builder" and rng.randf()<0.5)
  if sim.answer_offer(int(n),accept) and accept:offers_taken+=1
 for n in sim.demands.keys():
  demands_seen+=1
  var amount=int(sim.demands[n].get("amount",0))
  var pay=sim.can_pay(0,amount) and sim.total_soldiers(int(n))>sim.total_soldiers(0) and style!="warlord"
  if sim.answer_demand(int(n),pay) and pay:demands_paid+=1
 for n in sim.peace_offers.keys():
  sim.answer_peace(int(n),style!="warlord")

func fight():
 if sim.day<=sim.OPENING_TRUCE:return
 # Attack the weakest neighbor we touch.
 var best=-1;var best_ratio=0.0
 for i in range(1,sim.faction_count()):
  if sim.owned(i).is_empty() or sim.relations[0][i].status=="accord":continue
  var edge=sim.border(0,i)
  if edge.is_empty():continue
  var ratio=float(sim.total_soldiers(0))/maxf(1.0,float(sim.total_soldiers(i)))
  if ratio>best_ratio:best_ratio=ratio;best=i
 if best>=0 and best_ratio>1.1 and sim.player_fronts().filter(func(f):return int(f.enemy)==best).is_empty() and sim.available_troops(0)>sim.troop_capacity(0)*0.35:
  var edge=sim.border(0,best)
  var target=int(edge[rng.randi_range(0,edge.size()-1)])
  if sim.start_front(0,target,50):player_attacks+=1
  else:note(sim.order_error)
 # Shop: use the best strike we can afford on someone we're at war with.
 for i in range(1,sim.faction_count()):
  if sim.relations[0][i].status!="war" or sim.owned(i).is_empty():continue
  var targets=sim.border(0,i)
  if targets.is_empty():targets=sim.owned(i)
  var target=int(targets[rng.randi_range(0,targets.size()-1)])
  for kind in ["kinetic","satellite","airstrike","naval","artillery","rocket","jammer"]:
   if sim.weapon_issue(0,kind,target).is_empty() and int(sim.factions[0].funds)>sim.weapon_cost(0,kind)+300:
    if sim.use_weapon(0,kind,target):strikes_used[kind]=int(strikes_used.get(kind,0))+1
    else:note(sim.order_error)
    break
  break

var counterattacks=0
func defend():
 # Like a person: when someone is taking our land, hit back at them.
 if sim.day<=sim.OPENING_TRUCE:return
 for f in sim.fronts:
  if int(f.enemy)!=0:continue
  var foe=int(f.owner)
  if sim.player_fronts().filter(func(x):return int(x.enemy)==foe).size()>0:continue
  var edge=sim.border(0,foe)
  if edge.is_empty() or sim.available_troops(0)<1000:continue
  if sim.start_front(0,int(edge[rng.randi_range(0,edge.size()-1)]),60):counterattacks+=1
  else:note(sim.order_error)
  return
func diplomacy():
 if sim.day%4!=0:return
 for i in range(1,sim.faction_count()):
  if sim.owned(i).is_empty() or sim.relations[0][i].status!="neutral":continue
  var terms=sim.alliance_terms(i,0,0)
  if terms.get("accept",false):
   if sim.propose_alliance(0,i,0):offers_taken+=1;return
  elif int(sim.factions[0].funds)>600 and rng.randf()<0.3:
   sim.send_aid(0,i);return
 for i in range(1,sim.faction_count()):
  if sim.relations[0][i].status=="war" and sim.negotiate("ceasefire",0,i,0):return
