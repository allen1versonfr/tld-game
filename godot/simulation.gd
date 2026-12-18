extends RefCounted
const WORLD = preload("res://world.gd")
const WORLD_FICTION = preload("res://world_fiction.gd")
const FACTIONS = [
 {"name":"Capital Republic","trait":"Player"},
 {"name":"Potomac Commonwealth","trait":"Expansionist"},
 {"name":"Fairfax Federation","trait":"Industrialist"},
 {"name":"Chesapeake Republic","trait":"Opportunist"},
 {"name":"Alden Union","trait":"Researcher"},
 {"name":"Montgomery Council","trait":"Diplomat"},
 {"name":"Loudoun Assembly","trait":"Industrialist"},
 {"name":"Free Maryland Alliance","trait":"Diplomat"}
]
# Rival names on the made-up world (v0.10); the classic map keeps the names above.
const WORLD_RIVAL_NAMES=["Veyl Dominion","Sunward Compact","Iron Tide Union","Halcyon Republic","Ashen Crown","Morrow League","Free Isles Accord"]
const FACTION_COLORS=["21d4b4","e44350","386df9","edcc32","a44de3","77d62d","f17e2b","efe5e8"]
const HQ_CASH=12
const HQ_CAPACITY=1000
const HQ_RECRUIT=220
const HQ_MAX_LEVEL=3
const HQ_REBUILD_COST=90
# Player-facing effects and mechanics share the same data.
const BUILDINGS = {
 "industry":{"name":"Industry","icon":"I","cost":65,"days":2,"cash":18,"short":"+$18/day","detail":"Generates $18 every game day. Build industry to finance your next facilities."},
 "civic":{"name":"Barracks","icon":"B","cost":55,"days":2,"influence":2,"capacity":1800,"recruit":260,"short":"+1,800 soldier cap","detail":"Raises your soldier capacity by 1,800 and recruits 260 extra soldiers per day."},
 "guard":{"name":"Fort","icon":"F","cost":60,"days":2,"capacity":400,"defense":2,"adjacent_defense":1,"short":"Harder to attack","detail":"Makes its own ground and the land around it cost attackers more soldiers. Also adds 400 soldier capacity."},
 # v0.9 military buildings. Several unlock shop weapons.
 "port":{"name":"Port","icon":"P","cost":120,"days":3,"cash":12,"water":true,"short":"+$12/day · boats","detail":"Earns $12 every day and lets your soldiers cross the sea by boat: click a coast across the water to land there. Must be built on the coast."},
 "bunker":{"name":"Bunker","icon":"K","cost":110,"days":3,"capacity":300,"armor":0.15,"short":"−15% strike losses","detail":"Each bunker cuts the soldiers you lose to enemy strikes by 15% (up to 60%) and adds 300 soldier capacity."},
 "battery":{"name":"Rocket Battery","icon":"R","cost":150,"days":3,"short":"Unlocks Artillery, Rocket Salvo","detail":"Needed to fire Artillery and Rocket Salvos from the shop."},
 "airdefense":{"name":"Air Defense","icon":"A","cost":180,"days":3,"intercept":0.4,"reach_km":9.0,"short":"Shoots down strikes","detail":"Each site has a 40% chance to shoot down an enemy air, naval or satellite strike aimed near it (several sites stack, up to 85%)."},
 "airfield":{"name":"Airfield","icon":"J","cost":220,"days":4,"short":"Unlocks Air Strike","detail":"Needed for Air Strikes, which only reach targets fairly close to one of your airfields."},
 "shipyard":{"name":"Naval Yard","icon":"N","cost":260,"days":4,"water":true,"short":"Unlocks Naval Group","detail":"Needed for Naval Group strikes. Must be built on the coast. Naval Groups hit land near the coast."},
 # Retired in v0.6 to keep the game simple. Kept so older saves still load.
 "lab":{"name":"Laboratory","icon":"R","cost":75,"days":3,"research":3,"legacy":true,"short":"Retired","detail":"Retired facility from older versions."},
 "shield":{"name":"Shield network","icon":"S","cost":95,"days":3,"mitigation":18,"legacy":true,"short":"Retired","detail":"Retired facility from older versions."},
 "program":{"name":"Deterrence bureau","icon":"D","cost":110,"days":3,"legacy":true,"short":"Retired","detail":"Retired facility from older versions."}
}
const PLAYABLE_BUILDINGS=["civic","industry","port","guard","bunker","battery","airdefense","airfield","shipyard"]
# Shop weapons. Fictional, abstract and conventional: no weapons of mass
# destruction. radius is in kilometers; loss is the share of the target
# nation's ready soldiers removed; bite captures that many passes of enemy
# border land around the impact; wreck destroys buildings in the radius.
const WEAPONS={
 "jammer":{"name":"Signal Jammer","icon":"W","cost":350,"radius":6.0,"loss":0.0,"bite":0,"jam_days":4,"short":"Rival can't attack for 4 days","detail":"Jams a rival nation: its attacks stop and it can't start new ones for 4 days; its buildings in the area stop working."},
 "salvo":{"name":"Rocket Salvo","icon":"S","cost":600,"radius":3.5,"loss":0.05,"bite":3,"needs":"battery","short":"Small strike, grabs border","detail":"Several small rockets: −5% of the target's ready soldiers and takes a little of its border land. Needs a Rocket Battery."},
 "reinforce":{"name":"Reinforcements","icon":"+","cost":800,"radius":0.0,"short":"+25% of your soldier cap now","detail":"Instantly adds soldiers equal to 25% of your capacity. Price rises 25% each use."},
 "artillery":{"name":"Artillery","icon":"T","cost":1000,"radius":5.0,"loss":0.09,"bite":5,"needs":"battery","short":"Strike · takes border land","detail":"−9% of the target's ready soldiers and takes a bite of its border land. Needs a Rocket Battery. Air Defense can't stop it."},
 "airstrike":{"name":"Air Strike","icon":"J","cost":2000,"radius":7.0,"loss":0.13,"bite":6,"needs":"airfield","air":true,"reach_km":45.0,"short":"Bigger strike · needs Airfield","detail":"−13% of the target's ready soldiers and takes border land. Needs an Airfield near the target. Air Defense can shoot it down."},
 "naval":{"name":"Naval Group","icon":"N","cost":3500,"radius":8.0,"loss":0.16,"bite":7,"needs":"shipyard","air":true,"coastal":true,"short":"Heavy strike near water","detail":"−16% of the target's ready soldiers and takes border land. Must target land near the coast. Needs a Naval Yard."},
 "satellite":{"name":"Satellite Beam","icon":"O","cost":9000,"radius":4.0,"loss":0.2,"bite":4,"wreck":true,"air":true,"short":"Destroys buildings","detail":"A fictional orbital beam: −20% of the target's ready soldiers and destroys every building in a 4 km circle."},
 "kinetic":{"name":"Kinetic Strike","icon":"K","cost":15000,"radius":9.0,"loss":0.28,"bite":9,"wreck":true,"air":true,"short":"Biggest strike","detail":"A fictional heavy strike from orbit: −28% of the target's ready soldiers, destroys buildings in a 9 km circle and takes a big bite of border land."}
}
const JAM_IMMUNITY_DAYS=6 # after a jam ends, the nation can't be jammed again for this many days
const WEAPON_ORDER=["jammer","salvo","reinforce","artillery","airstrike","naval","satellite","kinetic"]
# Research is now a series of yes/no decisions that pop up during the story.
# "yes" names the upgrade a Yes buys; "trust" changes trust with every government.
# Every story decision has a real trade-off: saying YES costs money now and
# brings a lasting downside, saying NO can hand a rival the advantage instead.
# They come roughly every 10-14 days so they don't pile up.
const DECISIONS = [
 {"id":"depots","day":8,"title":"Supply depots","body":"Your quartermasters want supply depots along the border so soldiers can push out faster. Someone has to staff and feed them every day.","cost":120,"yes":{"logistics":1,"upkeep":1},"yes_text":"Territory spreads 30% faster, but −$6 every day","no_text":"Keep the money, spread at normal speed"},
 {"id":"factories","day":18,"title":"Factory district","body":"Investors will build a factory district near your headquarters, but they want to bulldoze land your neighbors use too.","cost":150,"yes":{"industry":1},"yes_trust":-8,"yes_text":"+$8 every day, but −8 trust with everyone","no_trust":4,"no_text":"Refuse: +4 trust with everyone"},
 {"id":"drive","day":30,"title":"Recruitment drive","body":"Your generals want signing bonuses and training camps. Bonuses have to be paid every day, forever.","cost":200,"yes":{"recruit":1,"upkeep":1},"yes_text":"+25% soldiers per day, but −$6 every day","no_text":"Keep the money"},
 {"id":"archive","day":42,"title":"The disputed archive","body":"A trove of old industrial plans is for sale. If you don't buy it, the strongest rival will.","cost":260,"yes":{"industry":1},"yes_trust":-6,"yes_text":"+$8 every day, but −6 trust with everyone","no_trust":6,"no_rival":{"industry":1},"no_text":"Let it go: +6 trust, but your strongest rival gets +$8/day"},
 {"id":"forts","day":55,"title":"Border fortifications","body":"Engineers can fortify every border crossing. Walls make your land harder to take, but they also slow your own soldiers down.","cost":240,"yes":{"defense":1,"logistics":-1},"yes_text":"Rivals need more soldiers to take your land, but you spread 30% slower","no_text":"Keep the money and your speed"},
 {"id":"academy","day":68,"title":"Officer academy","body":"Trained officers take ground with fewer losses, but one soldier in ten has to leave the front to train them.","cost":350,"yes":{"assault":1},"yes_soldiers":0.1,"yes_text":"Attacks cost 20% fewer soldiers, but lose 10% of your soldiers now","no_rival":{"assault":1},"no_text":"Refuse: your strongest rival opens the academy instead"},
 {"id":"summit","day":82,"title":"The final accord","body":"Your advisers propose hosting a regional peace summit. Everyone would trust you more, but your generals would have to stand down.","cost":400,"yes":{"assault":-1},"yes_trust":15,"yes_text":"+15 trust with every government, but attacks cost 20% more soldiers","no_text":"Keep the money and your generals"}
]
const UPKEEP_CASH=6
# v0.6 had 11 decisions on these days; used to migrate old saves.
const OLD_DECISION_DAYS=[3,6,9,12,16,20,26,34,42,55,70]
const INDUSTRY_UPGRADE_CASH=8
const ALLIANCE_COST=100
const AID_COST=60
const AID_TRUST=12
const ALLY_INCOME=5
const ACCEPT_SCORE=60
const PEACE_SCORE=50
const PAYMENT_OPTIONS=[0,100,250]
var world = WORLD.new()
# "capital" = the classic D.C. map (older saves); "world" = the made-up world (v0.10).
var map_kind = "capital"
# Boats: a Port lets soldiers land on any coast within this many map points.
const BOAT_RANGE_CELLS = 150
func use_map(kind:String):
 if kind==map_kind and world!=null:return
 map_kind="world" if kind=="world" else "capital"
 world=WORLD_FICTION.new() if map_kind=="world" else WORLD.new()
func km(value:float)->float:return value*world.DISTANCE_SCALE
func land_tribe(id:int)->int:return world.tribe_of[id] if id>=0 and id<world.tribe_of.size() else -1
var rng = RandomNumberGenerator.new()
var factions: Array = []
var cells: Array = []
var relations: Array = []
var events: Array = []
var day = 1
var tension = 6.0
var player = 0
var difficulty = 1
var founded = false
var sandbox = false
var ending = ""
var pending_story = -1
var story_index = 0
var story_choices: Array = []
var pending_decision=-1
var decision_defer_until=0
var alliances:Array=[]
var next_alliance_id=1
var peace_offers:Dictionary={}
# AI demands to the player: nation -> {"kind":"tribute"|"surrender","amount":dollars,"until":day}
var last_attack_on_player:Dictionary={}
# The real game sets spread_ai so each rival's daily turn runs in its own frame
# (run_queued_ai), avoiding a freeze when every big nation thinks at once.
var spread_ai=false
var ai_queue:Array=[]
func run_queued_ai(count:int=1):
 for i in range(count):
  if ai_queue.is_empty() or not ending.is_empty():ai_queue.clear();return
  var n=int(ai_queue.pop_front())
  if n<faction_count() and not owned(n).is_empty():ai(n)
var last_strike:Dictionary={}
# Neutral local groups: troops and remaining land, indexed like world.tribes.
var tribes:Array=[]
var demands:Dictionary={}
var stats = {"claims":0,"builds":0,"research":0,"contests":0,"accords":0,"projects":0}
var seed_value = 1
var owned_cache:Array = []
var territory_revision=0
var terrain_epoch=0
var terrain_dirty:Dictionary={}
var frontier_cache:Array=[]
var center_sums:Array=[]
var facility_points:Dictionary={}
var settling_points:Dictionary={}
var unsettled_by_faction:Array=[]
var recruit_credit:Array=[]
var cash_credit:Array=[]
var expansion_target=-1
var expansion_message=""
var order_error=""
var fronts:Array=[]
var next_front_id=1
var commit_percent=35
var offers:Dictionary={}
const OPENING_TRUCE=7
# Relaxed: rivals can't attack the player before this day.
const RELAXED_GRACE_DAY=30
# Part of your soldiers at home fight any rival attack on you; defenders get an edge.
const HOME_GUARD_SHARE=0.25
const HOME_GUARD_EDGE=1.2
const CAMPAIGN_LIMIT=160
const MAX_FRONTS=4
# v0.6.1 has 1.61x more points than v0.6.0 (2.87x v0.5) over the same area.
# Capacity/income per area scale with it; spreading per second deliberately does not,
# so the same land takes longer to cover (Ali: bigger map, slower pace).
const NEUTRAL_COST=1
const DENSITY_SCALE=17.49
const AREA_UNIT=281.0
const TARGET_RADIUS=3
# Grids that already covered today's geographic extent (v0.5.0, v0.6.0).
# Grids that covered the v0.5-v0.7 map extent (world.MID_LAND).
const SAME_EXTENT_GRIDS=[Vector2i(264,168),Vector2i(352,224),Vector2i(448,284)]
const DIFFICULTY_NAMES=["Relaxed","Standard","Challenging","Brutal"]
const AI_INCOME=[0.9,1.05,1.25,1.5]
# Day from which rivals start hunting much weaker neighbors (never on Relaxed).
const PREY_FROM_DAY=[9999,20,14,10]
const AI_START_SOLDIERS=[0.9,1.1,1.3,1.5]
const AI_COMMIT=[25,38,50,60]
const AI_REACH=[24,37,50,60]
const DIPLOMACY_PENALTY=[-10,0,8,15]
func update_frontier_point(id:int):
 var owner=int(cells[id].owner)
 for cache in frontier_cache:cache.erase(id)
 for nb in world.sectors[id].neighbors:
  var n=int(cells[nb].owner)
  if n>=0 and n!=owner:frontier_cache[n][id]=true
func init_tribes():
 tribes=[]
 for t in world.tribes:tribes.append({"troops":roundi(int(t.cells)*float(t.density)),"cells":int(t.cells)})
func count_tribes():
 if tribes.size()!=world.tribes.size():init_tribes()
 for t in tribes:t.cells=0
 for id in range(cells.size()):
  if int(cells[id].owner)==-1 and land_tribe(id)>=0:tribes[land_tribe(id)].cells+=1
func tribe_at(id:int)->int:
 return world.tribe_of[id] if id>=0 and id<cells.size() and int(cells[id].owner)==-1 else -1
func tribe_defense(t:int)->int:
 # Extra soldiers it costs to take one point of this group's land.
 if t<0 or t>=tribes.size() or int(tribes[t].cells)<=0:return 0
 return roundi(float(tribes[t].troops)/float(tribes[t].cells))
func tribe_name(t:int)->String:return str(world.tribes[t].name) if t>=0 and t<world.tribes.size() else ""
func grow_tribes():
 # Local groups slowly rebuild their defenders, up to their starting strength.
 for t in range(tribes.size()):
  var cap=roundi(int(tribes[t].cells)*float(world.tribes[t].density))
  if int(tribes[t].troops)<cap:tribes[t].troops=mini(cap,int(tribes[t].troops)+maxi(1,int(tribes[t].cells)/40))
func change_owner(id:int,n:int):
 var old=int(cells[id].owner)
 if old==n:return
 if old==-1 and not tribes.is_empty() and land_tribe(id)>=0:
  var t=land_tribe(id);tribes[t].cells-=1
  if int(tribes[t].cells)<=0:
   tribes[t].troops=0
   if n==0:dispatch("The %s joined your nation." % tribe_name(t))
 elif n==-1 and not tribes.is_empty() and land_tribe(id)>=0:tribes[land_tribe(id)].cells+=1
 var point:Vector2=world.sectors[id].center
 if old>=0:
  owned_cache[old].erase(id);center_sums[old]-=point
  if settling_points.has(id):unsettled_by_faction[old]-=1
  if int(factions[old].hq)==id:
   var lost_level=int(factions[old].get("hq_level",1))
   factions[old].hq=-1;factions[old].hq_level=1;factions[old].hq_upgrade_end=0
   if not relocate_hq(old,maxi(1,lost_level-1)):
    dispatch(factions[old].name+" lost its headquarters. Government bonuses suspended.")
 cells[id].owner=n
 if n>=0:
  owned_cache[n].append(id);center_sums[n]+=point
  if settling_points.has(id):unsettled_by_faction[n]+=1
 update_frontier_point(id)
 for nb in world.sectors[id].neighbors:update_frontier_point(nb)
 territory_revision+=1;terrain_dirty[id]=true
func territory_center(n:int)->Vector2:
 return center_sums[n]/maxi(1,owned_cache[n].size())
func territory_percent(n:int)->float:
 return owned(n).size()*100.0/maxi(1,world.land_count)
func faction_count()->int:return factions.size()
func zero_credits()->Array:
 var values:Array=[];values.resize(faction_count());values.fill(0.0);return values
func reset_caches():
 ai_queue.clear()
 owned_cache=[];frontier_cache=[];center_sums=[];unsettled_by_faction=[]
 for n in range(maxi(FACTIONS.size(),faction_count())):
  owned_cache.append([]);frontier_cache.append({});center_sums.append(Vector2.ZERO);unsettled_by_faction.append(0)
 facility_points.clear();settling_points.clear();terrain_dirty.clear();terrain_epoch+=1;territory_revision+=1
func rebuild_ownership():
 reset_caches()
 for id in range(cells.size()):
  var n=int(cells[id].owner)
  if n>=0 and n<faction_count():
   owned_cache[n].append(id);center_sums[n]+=world.sectors[id].center
  if not cells[id].buildings.is_empty() or not cells[id].job.is_empty() or not cells[id].contest.is_empty() or (n>=0 and int(factions[n].hq)==id):facility_points[id]=true
  if int(cells[id].get("settle_until",0))>day:mark_settling(id)
 for id in range(cells.size()):update_frontier_point(id)
 count_tribes()
func reset(name_text: String, color_text: String, level: int, is_sandbox: bool, seed_number: int = 12345, map: String = "capital"):
 use_map(map)
 seed_value = seed_number
 rng.seed = seed_number
 day = 1; tension = 6; difficulty = level; founded = false; sandbox = is_sandbox; ending = ""; pending_story = -1; story_index=0;story_choices.clear()
 pending_decision=-1;decision_defer_until=0;alliances.clear();next_alliance_id=1;peace_offers.clear();demands.clear();last_attack_on_player={};last_strike={}
 stats = {"claims":0,"builds":0,"research":0,"contests":0,"accords":0,"projects":0}
 events.clear(); factions.clear(); cells.clear(); relations.clear()
 reset_caches();expansion_target=-1;expansion_message="";fronts.clear();offers.clear();order_error="";next_front_id=1;commit_percent=35;territory_revision+=1
 for f in FACTIONS:
  factions.append({"name":f.name,"color":"","trait":f.trait,"funds":400,"troops":3200,"influence":68,"research":32,"stability":76.0,"tech":{"industry":0,"admin":0,"science":0,"defense":0,"deterrence":0,"accord":0,"logistics":0,"recruit":0,"barracks":0,"assault":0},"stock":0,"project_end":0,"hq":-1,"hq_level":1,"hq_upgrade_end":0,"actions":0,"decision_index":0})
 factions[0].name=name_text.strip_edges().left(32) if not name_text.strip_edges().is_empty() else "Capital Republic"
 if map_kind=="world":
  for i in range(1,faction_count()):factions[i].name=WORLD_RIVAL_NAMES[(i-1)%WORLD_RIVAL_NAMES.size()]
 assign_colors(color_text)
 recruit_credit=zero_credits();cash_credit=zero_credits()
 factions[2].tech.industry=1
 factions[4].research=48
 for _i in world.sectors.size():
  cells.append({"owner":-1,"buildings":[],"positions":[],"job":{},"contest":{},"settle_until":0})
 init_tribes()
 for i in range(faction_count()):
  var row = []
  for j in range(faction_count()):
   row.append({"status":"self" if i==j else "neutral","trust":50 if i!=j else 100})
  relations.append(row)
 # Seven fictional rivals start at distinct, freely invented game sectors.
 var origins=[0]
 for point in world.start_points:origins.append(int(point))
 if origins.size()<faction_count():origins=[0]
 if origins.size()<faction_count():
  for point in [Vector2(0.25,0.19),Vector2(0.18,0.57),Vector2(0.83,0.76),Vector2(0.77,0.33),Vector2(0.51,0.16),Vector2(0.10,0.27),Vector2(0.52,0.84)]:
   origins.append(world.hit(Vector2(point.x*world.WIDTH,point.y*world.HEIGHT)))
 for i in range(1,faction_count()):
  establish(i,origins[i]);factions[i].troops=roundi(3200*AI_START_SOLDIERS[difficulty])
 dispatch("Choose any unoccupied sector to found your nation.")
func assign_colors(player_color:String):
 var palette=FACTION_COLORS.duplicate()
 var chosen=Color(player_color) if Color.html_is_valid(player_color) else Color(FACTION_COLORS[0])
 var closest=0;var dist=INF
 for i in palette.size():
  var c=Color(palette[i])
  var d=Vector3(c.r-chosen.r,c.g-chosen.g,c.b-chosen.b).length_squared()
  if d<dist:dist=d;closest=i
 palette.remove_at(closest)
 factions[0].color=chosen.to_html(false)
 for i in range(1,faction_count()):factions[i].color=palette[(i-1)%palette.size()]
func establish(n:int,id:int):
 if id<0 or id>=cells.size() or cells[id].owner!=-1 or world.is_water(id): return false
 change_owner(id,n)
 cells[id].buildings=["industry"];facility_points[id]=true
 var hq_center=world.sectors[id].center
 cells[id].positions=[[hq_center.x,hq_center.y]]
 # Seed a compact contiguous patch, independent of player expansion.
 var queue=[id]
 var marked={id:true}
 for step in range(9):
  var next=[]
  for i in queue:
   for nb in world.sectors[i].neighbors:
    if not marked.has(nb) and cells[nb].owner==-1:
     marked[nb]=true;change_owner(nb,n);next.append(nb)
  queue=next
 factions[n].hq=id;factions[n].hq_level=1;factions[n].hq_upgrade_end=0
 if n==0:
  founded=true
  dispatch(factions[n].name+" has been founded. Headquarters active.")
  for i in range(1,faction_count()):
   var edge=border(i,-1)
   if not edge.is_empty():start_front(i,int(edge[rng.randi_range(0,edge.size()-1)]),AI_COMMIT[difficulty])
 return true
func dispatch(message: String):
 events.push_front({"day":day,"text":message})
 if events.size()>100: events.pop_back()
func owned(n:int)->Array:
 if n>=0 and n<faction_count():return owned_cache[n]
 var out=[]
 for i in range(cells.size()):
  if cells[i].owner==n:out.append(i)
 return out
func adjacent(n:int,id:int)->bool:
 if id<0 or id>=cells.size():return false
 for i in world.sectors[id].neighbors:
  if cells[i].owner==n:return true
 return false
func border(n:int,owner:int=-2)->Array:
 if n<0 or n>=faction_count():return []
 var out=[]
 for id in frontier_cache[n]:
  if owner==-2 or int(cells[id].owner)==owner:out.append(id)
 return out
func building_count(n:int,kind:String)->int:
 var total=0
 for i in facility_points:
  if int(cells[i].owner)==n and int(cells[i].get("jammed_until",0))<=day:total+=cells[i].buildings.count(kind)
 return total
func mark_settling(id:int):
 if settling_points.has(id):return
 settling_points[id]=true
 var owner=int(cells[id].owner)
 if owner>=0:unsettled_by_faction[owner]+=1
func settle_expired():
 for id in settling_points.keys():
  if int(cells[id].settle_until)<=day:
   var owner=int(cells[id].owner)
   if owner>=0:unsettled_by_faction[owner]-=1
   settling_points.erase(id);territory_revision+=1;terrain_dirty[id]=true
func settled_area(n:int)->int:
 return owned(n).size()-int(unsettled_by_faction[n])
func hq_active(n:int)->bool:
 var id=int(factions[n].hq)
 return id>=0 and id<cells.size() and int(cells[id].owner)==n
func hq_level(n:int)->int:
 return int(factions[n].get("hq_level",1)) if hq_active(n) else 0
func hq_upgrade_cost(n:int)->int:return 150*maxi(1,hq_level(n))
func hq_upgrade_issue(n:int)->String:
 if not hq_active(n):return "Establish a headquarters first."
 if hq_level(n)>=HQ_MAX_LEVEL:return "Headquarters at maximum level."
 if int(factions[n].hq_upgrade_end)>0:return "Headquarters upgrade underway."
 if not can_pay(n,hq_upgrade_cost(n)):return "Needs $%d." % hq_upgrade_cost(n)
 return ""
func upgrade_hq(n:int)->bool:
 if not hq_upgrade_issue(n).is_empty():return false
 pay(n,hq_upgrade_cost(n));factions[n].hq_upgrade_end=day+2
 dispatch(factions[n].name+" began a headquarters upgrade.");return true
func hq_rebuild_issue(n:int,id:int)->String:
 if hq_active(n):return "Your headquarters is already active."
 if id<0 or id>=cells.size() or int(cells[id].owner)!=n:return "Select owned ground."
 var c=cells[id]
 if int(c.settle_until)>day:return "Ground is still settling."
 if not c.job.is_empty() or not c.buildings.is_empty():return "Select open settled ground."
 if not can_pay(n,HQ_REBUILD_COST):return "Needs $%d." % HQ_REBUILD_COST
 return ""
# When an HQ falls, it moves for free to the open, settled spot closest to the middle of the land that is left.
func relocate_hq(n:int,level:int)->bool:
 var land:Array=owned(n)
 if land.is_empty():return false
 var middle:Vector2=center_sums[n]/float(land.size())
 var pool:Array=land if land.size()<=400 else range(400).map(func(_i):return land[rng.randi_range(0,land.size()-1)])
 var best=-1;var best_d=INF
 for id in pool:
  var c=cells[id]
  if int(c.settle_until)>day or not c.buildings.is_empty() or not c.job.is_empty() or touches_rival(n,id):continue
  var d=world.sectors[id].center.distance_squared_to(middle)
  if d<best_d:best_d=d;best=id
 if best<0:return false
 factions[n].hq=best;factions[n].hq_level=level;factions[n].hq_upgrade_end=0
 facility_points[best]=true
 dispatch("%s lost its headquarters and moved it to safer ground (level %d)." % [factions[n].name,level])
 return true
func touches_rival(n:int,id:int)->bool:
 for nb in world.sectors[id].neighbors:
  var o=int(cells[nb].owner)
  if o>=0 and o!=n:return true
 return false
func rebuild_hq(n:int,id:int)->bool:
 if not hq_rebuild_issue(n,id).is_empty():return false
 pay(n,HQ_REBUILD_COST);factions[n].hq=id;factions[n].hq_level=1;factions[n].hq_upgrade_end=0
 facility_points[id]=true;dispatch(factions[n].name+" reestablished its headquarters.");return true
func upgrade_level(n:int,key:String)->int:
 return int(factions[n].tech.get(key,0))
func troop_capacity(n:int)->int:
 var base=3800+hq_level(n)*HQ_CAPACITY+roundi(settled_area(n)/DENSITY_SCALE*65)+building_count(n,"civic")*BUILDINGS.civic.capacity+building_count(n,"guard")*BUILDINGS.guard.capacity+building_count(n,"bunker")*BUILDINGS.bunker.capacity
 return roundi(base*(1.0+0.2*upgrade_level(n,"barracks")))
func troop_regen(n:int)->int:
 var base=300+hq_level(n)*HQ_RECRUIT+roundi(settled_area(n)/DENSITY_SCALE*4)+building_count(n,"civic")*BUILDINGS.civic.recruit
 return roundi(base*(1.0+0.25*upgrade_level(n,"recruit")))
func committed(n:int)->int:
 var count=0
 for f in fronts:
  if int(f.owner)==n:count+=int(f.troops)
 return count
func available_troops(n:int)->int:return int(factions[n].troops)
func total_soldiers(n:int)->int:return available_troops(n)+committed(n)
func build_cost(n:int,kind:String)->int:
 var count=building_count(n,kind)
 for id in facility_points:
  if int(cells[id].owner)==n and cells[id].job.get("kind","")==kind:count+=1
 return roundi(BUILDINGS[kind].cost*(1.0+minf(count,8)*0.23))
func income(n:int)->Dictionary:
 var v=factions[n]
 var territory=owned(n)
 var funds=16+hq_level(n)*HQ_CASH+settled_area(n)/DENSITY_SCALE/8.0+building_count(n,"industry")*BUILDINGS.industry.cash+building_count(n,"port")*BUILDINGS.port.cash+upgrade_level(n,"industry")*INDUSTRY_UPGRADE_CASH-upgrade_level(n,"upkeep")*UPKEEP_CASH
 var research=1+building_count(n,"lab")*BUILDINGS.lab.research+v.tech.science*2
 var influence=1+territory.size()/AREA_UNIT/3+building_count(n,"civic")*BUILDINGS.civic.influence+v.tech.admin
 for r in relations[n]:
  if r.status=="accord":funds+=ALLY_INCOME;influence+=1
 var scale=1.0 if n==0 else AI_INCOME[difficulty]
 return {"funds":roundi(funds*scale),"influence":roundi(influence*scale),"research":roundi(research*scale)}
func can_pay(n:int,money:int,inf:int=0,rs:int=0)->bool:
 var f=factions[n]
 return f.funds>=money and f.influence>=inf and f.research>=rs
func pay(n:int,money:int,inf:int=0,rs:int=0)->bool:
 if not can_pay(n,money,inf,rs):return false
 factions[n].funds-=money; factions[n].influence-=inf; factions[n].research-=rs
 return true
func claim_price(n:int)->Vector2i:
 return Vector2i(NEUTRAL_COST,0)
func claim(n:int,id:int,announce:bool=true)->bool:
 if id<0 or id>=cells.size() or cells[id].owner!=-1 or not adjacent(n,id):return false
 var cost=claim_price(n)
 if not pay(n,cost.x,cost.y):return false
 change_owner(id,n)
 factions[n].actions+=1
 if n==0:stats.claims+=1
 if announce:dispatch("%s extended its territory." % factions[n].name)
 return true
func player_fronts()->Array:return fronts.filter(func(f):return int(f.owner)==0)
func sync_expansion_marker():
 expansion_target=-1
 for f in fronts:
  if int(f.owner)==0 and int(f.enemy)==-1:expansion_target=int(f.target);break
# Your home guard fights a rival's attack on you: once when it starts, then once a day.
func home_guard_clash(f:Dictionary,announce:bool=false):
 if int(f.enemy)!=0 or int(f.owner)==0 or not fronts.has(f):return
 var home=available_troops(0)
 var guard=mini(roundi(home*HOME_GUARD_SHARE),ceili(int(f.troops)/HOME_GUARD_EDGE))
 if guard<50:return
 var killed=mini(int(f.troops),roundi(guard*HOME_GUARD_EDGE))
 factions[0].troops=home-guard;f.troops=int(f.troops)-killed
 stats.guard_kills=int(stats.get("guard_kills",0))+killed
 var name=factions[int(f.owner)].name
 if int(f.troops)<NEUTRAL_COST*3:
  fronts.erase(f);sync_expansion_marker()
  dispatch("Your home guard stopped %s's attack (%d of theirs fell, %d of yours)." % [name,killed,guard])
 elif announce:dispatch("Your home guard met %s's attack: %d of theirs fell, %d of yours." % [name,killed,guard])
func recall_front(front_id:int,reason:String="Recalled"):
 for f in fronts.duplicate():
  if int(f.id)!=front_id:continue
  var n=int(f.owner)
  if not owned(n).is_empty():factions[n].troops+=int(f.troops)
  fronts.erase(f)
  if n==0:expansion_message=reason;dispatch("Operation "+reason.to_lower()+".")
  break
 sync_expansion_marker()
func cancel_expansion():
 for f in player_fronts():recall_front(int(f.id))
 expansion_message="All operations recalled"
func route_distance(n:int,target:int,enemy:int=-1)->PackedInt32Array:
 var d=PackedInt32Array();d.resize(cells.size());d.fill(-1)
 if target<0 or target>=cells.size() or int(cells[target].owner) not in [enemy,n]:return d
 var q=PackedInt32Array([target]);d[target]=0;var head=0
 while head<q.size():
  var i=q[head];head+=1
  for nb in world.sectors[i].neighbors:
   if d[nb]<0 and int(cells[nb].owner) in [enemy,n]:
    d[nb]=d[i]+1;q.append(nb)
 return d
func select_anchor(n:int,target:int,enemy:int)->int:
 if target<0 or target>=cells.size() or int(cells[target].owner)!=enemy:return -1
 if frontier_cache[n].has(target):return target
 var seen=PackedByteArray();seen.resize(cells.size());seen[target]=1
 var queue=PackedInt32Array([target]);var head=0
 while head<queue.size():
  var id=queue[head];head+=1
  if frontier_cache[n].has(id):return id
  for nb in world.sectors[id].neighbors:
   if seen[nb]==0 and int(cells[nb].owner)==enemy:
    seen[nb]=1;queue.append(nb)
 return -1
func reachable_front(n:int,target:int,enemy:int)->bool:return select_anchor(n,target,enemy)>=0
func reject_order(n:int,text:String)->bool:
 if n==0:order_error=text
 return false
func neutral_soldier_cost(_n:int)->int:return NEUTRAL_COST
func truce_day(n:int,m:int)->int:
 return RELAXED_GRACE_DAY if difficulty==0 and m==0 and n!=0 else OPENING_TRUCE
func truce_over(n:int,m:int)->bool:return day>truce_day(n,m)
func start_front(n:int,target:int,fraction:int)->bool:
 if n==0:order_error=""
 if not founded or not ending.is_empty() or target<0 or target>=cells.size():return reject_order(n,"Found your nation and select a valid area.")
 var enemy=int(cells[target].owner)
 if enemy==n:return reject_order(n,"You already control this land.")
 if enemy>=0:
  if not truce_over(n,enemy):return reject_order(n,"Opening truce: conflicts unlock on day %d." % (truce_day(n,enemy)+1))
  if relations[n][enemy].status=="accord":return reject_order(n,"This nation is your ally. Leave the alliance first.")
 # On the world map, land on another continent can only be reached by boat: skip the slow route search.
 var anchor=select_anchor(n,target,enemy) if map_kind!="world" or on_my_landmass(n,target) else -1
 var landing=false
 if anchor<0:
  var boat=landing_issue(n,target)
  if not boat.is_empty():return reject_order(n,boat)
  landing=true;anchor=target
 var existing=fronts.filter(func(f):return int(f.owner)==n)
 var same=existing.filter(func(f):return int(f.target)==target and int(f.enemy)==enemy)
 if same.is_empty() and existing.size()>=MAX_FRONTS:return reject_order(n,"Four operations are active. Recall one to start another.")
 if int(factions[n].get("jammed_until",0))>day:return reject_order(n,"Your signals are jammed for %d more days." % (int(factions[n].jammed_until)-day))
 var troops=mini(available_troops(n),roundi(available_troops(n)*clampi(fraction,10,100)/100.0))
 if troops<neutral_soldier_cost(n)*3:return reject_order(n,"Not enough available soldiers. Recruit more or increase commitment.")
 if enemy>=0 and relations[n][enemy].status!="war" and not conflict(n,enemy):return reject_order(n,"Conflict is not available.")
 factions[n].troops-=troops
 if landing:
  # Boat landing: take the beach, then spread from there like any other attack.
  var t=land_tribe(target)
  var beach_cost=NEUTRAL_COST*4+(tribe_defense(t) if enemy<0 else NEUTRAL_COST*8)
  if enemy<0 and t>=0:tribes[t].troops=maxi(0,int(tribes[t].troops)-tribe_defense(t))
  troops-=mini(troops,beach_cost)
  change_owner(target,n);mark_settling(target)
  anchor=-1
  for nb in world.sectors[target].neighbors:
   if int(cells[nb].owner)==enemy:anchor=nb;break
  dispatch("%s landed soldiers by boat%s." % [factions[n].name,"" if enemy<0 else " on "+factions[enemy].name+"'s coast"])
  if enemy==0:last_attack_on_player={"from":n,"troops":troops,"day":day,"weapon":"a boat landing"}
  if anchor<0 or troops<neutral_soldier_cost(n)*3:
   factions[n].troops+=troops
   if n==0:expansion_message="Landed by boat";sync_expansion_marker()
   return true
  same=[]
 if not same.is_empty():
  same[0].troops+=troops
 else:
  fronts.append({"id":next_front_id,"owner":n,"target":target,"enemy":enemy,"troops":troops,"anchor":anchor,"last":anchor,"progress":0})
  next_front_id+=1
  if enemy==0:
   last_attack_on_player={"from":n,"troops":troops,"day":day}
   dispatch("%s is attacking you with %d soldiers!" % [factions[n].name,troops])
   home_guard_clash(fronts[-1],true)
 if n==0:
  expansion_message="Committed %d soldiers · %s" % [troops,"territory expansion" if enemy<0 else "border operation"]
  dispatch(expansion_message)
 sync_expansion_marker()
 return true
func begin_expansion(id:int)->bool:return start_front(0,id,commit_percent)
var landmass_cache:Dictionary={}
var landmass_revision:=-1
func on_my_landmass(n:int,id:int)->bool:
 # True if nation n already holds land on the same continent or island as this spot.
 if world.piece_of.is_empty() or id<0 or id>=world.piece_of.size():return true
 if landmass_revision!=territory_revision:
  landmass_cache.clear();landmass_revision=territory_revision
 if not landmass_cache.has(n):
  var pieces={}
  for c in owned(n):pieces[world.piece_of[c]]=true
  landmass_cache[n]=pieces
 return landmass_cache[n].has(world.piece_of[id])
func port_distance(n:int,id:int)->float:
 # Distance in map points from your nearest working Port to this spot.
 var best=INF
 for f in facility_points:
  if int(cells[f].owner)==n and cells[f].buildings.has("port") and building_active(f):
   best=minf(best,world.sectors[f].center.distance_to(world.sectors[id].center))
 return best/(world.WIDTH/world.COLS)
func landing_issue(n:int,target:int)->String:
 if map_kind!="world":return "No connected frontier reaches this area."
 if world.is_water(target):return "That's water. Pick land on the other side."
 if not world.is_coast(target):return "Boats can only land on a coast. Pick land by the water."
 var owner=int(cells[target].owner)
 if owner>=0 and int(factions[owner].hq)==target:return "Boats can't land right on a headquarters."
 if building_count(n,"port")<=0:return "Water is in the way. Build a Port on your coast to cross by boat."
 if port_distance(n,target)>BOAT_RANGE_CELLS:return "Too far by boat. Build a Port closer to this coast."
 return ""
func boat_target(n:int)->int:
 # AI: a random reachable coast that isn't ours, preferring empty land.
 if map_kind!="world" or building_count(n,"port")<=0 or world.coast_cells.is_empty():return -1
 for attempt in range(40):
  var id=int(world.coast_cells[rng.randi_range(0,world.coast_cells.size()-1)])
  var owner=int(cells[id].owner)
  if owner==n or (owner>=0 and (relations[n][owner].status!="war" or not truce_over(n,owner))):continue
  if on_my_landmass(n,id):continue
  if port_distance(n,id)<=BOAT_RANGE_CELLS:return id
 return -1
func wave_candidates(f:Dictionary,budget:int)->Array:
 # A click sets the direction of a LOCAL spreading wave, not a shortest path.
 # Every pulse selects a band of frontier points before claiming any of them,
 # preventing a single chain of instantly claimed neighboring points.
 var n=int(f.owner);var enemy=int(f.enemy);var anchor=int(f.anchor)
 var origin_pos=world.sectors[anchor].center
 var aim:Vector2=world.sectors[int(f.target)].center-origin_pos
 var direction=aim.normalized()
 var spacing=world.WIDTH/world.COLS
 var radius=(14.0+sqrt(float(maxi(0,int(f.progress))))*1.75)*spacing
 var candidates:Array=[]
 for id in border(n,enemy):
  var offset:Vector2=world.sectors[id].center-origin_pos
  var distance=offset.length()
  if distance>radius:continue
  var friends=0
  for nb in world.sectors[id].neighbors:
   if int(cells[nb].owner)==n:friends+=1
  # Compactness and breadth dominate; direction merely biases the advancing arc.
  var score_value=distance/spacing-0.28*offset.dot(direction)/spacing-friends*0.82
  candidates.append({"id":id,"score":score_value})
 candidates.sort_custom(func(a,b):return a.score<b.score)
 var out=[]
 for i in range(mini(budget,candidates.size())):out.append(candidates[i].id)
 return out
func capture_front_point(f:Dictionary,id:int)->bool:
 var n=int(f.owner);var enemy=int(f.enemy)
 var cost=neutral_soldier_cost(n)
 if enemy>=0:
  var defender=available_troops(enemy)
  var land=maxf(1.0,owned(enemy).size()/2.75)
  cost=clampi(roundi((12+float(defender)/land*0.46+strength(enemy,id)*5)/7.9*clampf(1.0-0.2*upgrade_level(n,"assault"),0.4,1.6)),2,12)
  if int(f.troops)<cost:return false
  factions[enemy].troops=maxi(0,defender-roundi(cost*0.55))
  cells[id].settle_until=day+4
  cells[id].job={};cells[id].contest={}
  if n==0:stats.contests+=1
 else:
  var t=land_tribe(id);var extra=tribe_defense(t)
  cost+=extra
  if int(f.troops)<cost:return false
  tribes[t].troops=maxi(0,int(tribes[t].troops)-extra)
  if n==0:stats.claims+=1
 f.troops-=cost
 change_owner(id,n)
 if enemy>=0:mark_settling(id)
 f.last=id;f.progress+=1;factions[n].actions+=1
 return true
func expansion_step(budget:int=3)->int:
 if not founded or not ending.is_empty():return 0
 var grown=0
 for f in fronts.duplicate():
  var n=int(f.owner);var enemy=int(f.enemy)
  if owned(n).is_empty() or (enemy>=0 and (owned(enemy).is_empty() or relations[n][enemy].status!="war")):
   recall_front(int(f.id),"Front closed");continue
  var speed_bonus=maxf(0.4,1.0+0.3*upgrade_level(n,"logistics"))
  var steps=roundi(mini(budget*10,6+int(f.troops)/60)*speed_bonus)
  var candidates=wave_candidates(f,steps)
  if candidates.is_empty():
   recall_front(int(f.id),"No open frontier");continue
  var captured=0
  var taken:Array=[]
  var center=Vector2.ZERO
  for id in candidates:
   if int(cells[id].owner)!=enemy or not adjacent(n,id):continue
   if capture_front_point(f,id):
    grown+=1;captured+=1;taken.append(id);center+=world.sectors[id].center
  if captured>0:
   center/=captured
   var nearest=INF
   for id in taken:
    var distance=world.sectors[id].center.distance_squared_to(center)
    if distance<nearest:nearest=distance;f.last=id
  if captured==0 or int(f.troops)<neutral_soldier_cost(n):
   recall_front(int(f.id),"Committed soldiers exhausted")
 sync_expansion_marker()
 return grown
func building_unlock_issue(n:int,kind:String)->String:
 if not BUILDINGS.has(kind):return "Unknown facility."
 if BUILDINGS[kind].get("legacy",false):return "This facility was retired."
 var cost=build_cost(n,kind)
 if not can_pay(n,cost):
  return "Need $%d more." % (cost-int(factions[n].funds))
 return ""
func build_issue(n:int,id:int,kind:String)->String:
 if not BUILDINGS.has(kind):return "Unknown facility."
 if id<0 or id>=cells.size():return "Choose land within the map."
 var c=cells[id]
 if int(c.owner)!=n:return "Build on land you control."
 if int(c.get("settle_until",0))>day:return "Territory stabilizes in %d days." % (int(c.settle_until)-day)
 if not c.job.is_empty():return "Construction already in progress."
 if not c.buildings.is_empty() or int(factions[n].hq)==id:return "This spot already has a building or headquarters."
 if BUILDINGS[kind].get("water",false) and not world.can_dock(id):return "Must be on the coast." if map_kind=="world" else "Must be within 2.5 km of a big river or the bay."
 return building_unlock_issue(n,kind)
func can_build(n:int,id:int,kind:String)->bool:return build_issue(n,id,kind).is_empty()
func building_progress(id:int,day_fraction:float=0.0)->float:
 if id<0 or id>=cells.size() or cells[id].job.is_empty():return 0.0
 var j=cells[id].job
 var started=int(j.get("start",int(j.end)-int(BUILDINGS[j.kind].days)))
 return clampf((day+day_fraction-started)/maxf(1.0,int(j.end)-started),0,1)
func build(n:int,id:int,kind:String,position:Vector2=Vector2.INF)->bool:
 if not can_build(n,id,kind):return false
 var b=BUILDINGS[kind]
 pay(n,build_cost(n,kind))
 var pos=position if position.is_finite() and world.hit(position)==id else world.sectors[id].center
 facility_points[id]=true
 cells[id].job={"kind":kind,"start":day,"end":day+b.days,"owner":n,"position":[pos.x,pos.y]}
 factions[n].actions+=1
 if n==0:stats.builds+=1
 dispatch("%s started construction: %s." % [factions[n].name,b.name])
 return true
func set_rel(n:int,m:int,status:String,trust:int):
 var r={"status":status,"trust":clampi(trust,0,100)}
 relations[n][m]=r;relations[m][n]=r.duplicate()
func change_trust(n:int,m:int,amount:int):
 if n==m:return
 set_rel(n,m,relations[n][m].status,int(relations[n][m].trust)+amount)
func change_trust_all(n:int,amount:int):
 for m in range(faction_count()):change_trust(n,m,amount)
# --- Alliances -------------------------------------------------------------
# A faction belongs to at most one alliance. Every pair of members has the
# "accord" relation, so allies never attack each other and earn ALLY_INCOME.
func alliance_of(n:int)->int:
 for i in range(alliances.size()):
  if n in alliances[i].members:return i
 return -1
func alliance_name(n:int)->String:
 var a=alliance_of(n)
 return alliances[a].name if a>=0 else ""
func allies(n:int)->Array:
 var a=alliance_of(n)
 if a<0:return []
 return alliances[a].members.filter(func(m):return int(m)!=n)
func default_alliance_name(n:int)->String:
 return factions[n].name.split(" ")[0]+" Pact"
func new_alliance(n:int,name_text:String)->int:
 var clean=name_text.strip_edges().left(32)
 alliances.append({"id":next_alliance_id,"name":clean if not clean.is_empty() else default_alliance_name(n),"members":[n],"founder":n})
 next_alliance_id+=1
 return alliances.size()-1
func found_alliance(n:int,name_text:String="")->bool:
 if n==0:order_error=""
 if alliance_of(n)>=0:return reject_order(n,"You are already in an alliance. Leave it first.")
 if not pay(n,ALLIANCE_COST):return reject_order(n,"Founding an alliance costs $%d." % ALLIANCE_COST)
 var a=new_alliance(n,name_text)
 dispatch("%s founded the %s." % [factions[n].name,alliances[a].name]);return true
func join_alliance(n:int,a:int):
 if alliance_of(n)==a:return
 if alliance_of(n)>=0:leave_alliance(n,false)
 a=clampi(a,0,alliances.size()-1)
 for m in alliances[a].members:
  set_rel(n,int(m),"accord",maxi(82,int(relations[n][m].trust)))
  offers.erase(m if n==0 else n);peace_offers.erase(m if n==0 else n)
 alliances[a].members.append(n)
func leave_alliance(n:int,announce:bool=true)->bool:
 var a=alliance_of(n)
 if a<0:return false
 var name_text=alliances[a].name
 alliances[a].members.erase(n)
 for m in alliances[a].members:set_rel(n,int(m),"neutral",maxi(30,int(relations[n][m].trust)-15))
 # One-member alliances only survive when it is the player's own.
 if alliances[a].members.is_empty() or (alliances[a].members.size()==1 and int(alliances[a].members[0])!=0):alliances.remove_at(a)
 if announce:dispatch("%s left the %s." % [factions[n].name,name_text])
 return true
func alliance_terms(decider:int,proposer:int,payment:int=0)->Dictionary:
 # How `decider` judges joining `proposer`. Reasons are shown to the player.
 var reasons:Array=[]
 if decider==proposer or owned(decider).is_empty():return {"accept":false,"score":0,"reasons":["Not available."]}
 var r=relations[decider][proposer]
 if r.status=="accord":return {"accept":false,"score":0,"reasons":["Already allied."]}
 if r.status=="war":return {"accept":false,"score":0,"reasons":["You are at war. Agree a ceasefire first."]}
 for k in allies(proposer):
  if relations[decider][k].status=="war":return {"accept":false,"score":0,"reasons":["They are at war with your ally %s." % factions[k].name]}
 var value=int(r.trust);reasons.append("Trust %d" % int(r.trust))
 var ratio=float(owned(proposer).size())/maxf(1.0,owned(decider).size())
 if ratio>=1.5:value+=12;reasons.append("+12 you are much bigger")
 elif ratio<0.5:value-=10;reasons.append("−10 you are much smaller")
 for k in range(faction_count()):
  if k!=decider and k!=proposer and relations[decider][k].status=="war" and relations[proposer][k].status=="war":
   value+=15;reasons.append("+15 shared enemy: %s" % factions[k].name)
 var current=alliance_of(decider)
 if current>=0 and current!=alliance_of(proposer):value-=35;reasons.append("−35 loyal to the %s" % alliances[current].name)
 if factions[decider].trait=="Diplomat":value+=10;reasons.append("+10 diplomatic government")
 elif factions[decider].trait=="Expansionist":value-=5;reasons.append("−5 expansionist government")
 if payment>0:value+=payment/10;reasons.append("+%d your payment of $%d" % [payment/10,payment])
 if proposer==0 and DIPLOMACY_PENALTY[difficulty]!=0:value-=DIPLOMACY_PENALTY[difficulty];reasons.append("%+d %s difficulty" % [-DIPLOMACY_PENALTY[difficulty],DIFFICULTY_NAMES[difficulty].to_lower()])
 return {"accept":value>=ACCEPT_SCORE,"score":value,"reasons":reasons}
func form_alliance(proposer:int,decider:int,payment:int=0)->bool:
 # Assumes the decider already agreed. Whoever has no alliance joins the other's;
 # if both have one, the decider switches to the proposer's.
 if payment>0 and not pay(proposer,payment):return false
 factions[decider].funds+=payment
 var a=alliance_of(proposer);var b=alliance_of(decider)
 if a<0 and b>=0:join_alliance(proposer,b);a=b
 else:
  if a<0:a=new_alliance(proposer,"")
  join_alliance(decider,a);a=alliance_of(proposer)
 tension=maxf(0,tension-4)
 if proposer==0 or decider==0:stats.accords+=1
 dispatch("%s and %s are now allies in the %s." % [factions[proposer].name,factions[decider].name,alliances[a].name]);return true
func propose_alliance(n:int,m:int,payment:int=0)->bool:
 if n==0:order_error=""
 if n==m or m<0 or m>=faction_count():return reject_order(n,"Choose another government.")
 if not can_pay(n,payment):return reject_order(n,"You don't have $%d to offer." % payment)
 var terms=alliance_terms(m,n,payment)
 if not terms.accept:
  if n==0:dispatch(factions[m].name+" refused your alliance offer.")
  return reject_order(n,"%s refused: %s" % [factions[m].name,", ".join(terms.reasons)])
 return form_alliance(n,m,payment)
func accord(n:int,m:int)->bool:return propose_alliance(n,m,0)
func offer_accord(n:int)->bool:
 if n<=0 or n>=faction_count() or relations[n][0].status!="neutral" or offers.has(n):return false
 offers[n]=day+6;dispatch(factions[n].name+" invites you into an alliance.");return true
func answer_offer(n:int,accept:bool)->bool:
 if not offers.has(n):return false
 offers.erase(n)
 if not accept:
  change_trust(0,n,-8)
  dispatch("Your government declined "+factions[n].name+"'s alliance offer.");return true
 if relations[0][n].status!="neutral":return false
 return form_alliance(n,0)
# --- War and peace ---------------------------------------------------------
func send_aid(n:int,m:int)->bool:
 if n==0:order_error=""
 if n==m or relations[n][m].status=="war":return reject_order(n,"You can't send aid to an enemy.")
 if not pay(n,AID_COST):return reject_order(n,"Sending aid costs $%d." % AID_COST)
 factions[m].funds+=AID_COST/2
 change_trust(n,m,AID_TRUST)
 if n==0:dispatch("You sent aid to %s. Trust +%d." % [factions[m].name,AID_TRUST])
 return true
func talk(n:int,m:int)->bool:return send_aid(n,m)
func conflict(n:int,m:int)->bool:
 if n==m or relations[n][m].status!="neutral":return false
 if n==0:offers.erase(m)
 if m==0:offers.erase(n)
 set_rel(n,m,"war",10);tension=minf(100,tension+7)
 # The victim's allies remember who started it.
 for k in allies(m):change_trust(n,k,-15)
 dispatch("%s declared war on %s." % [factions[n].name,factions[m].name]);return true
func ceasefire(n:int,m:int)->bool:
 if n==m or relations[n][m].status!="war":return false
 set_rel(n,m,"neutral",45);tension=maxf(0,tension-6)
 peace_offers.erase(m if n==0 else n)
 for f in fronts.duplicate():
  if (int(f.owner)==n and int(f.enemy)==m) or (int(f.owner)==m and int(f.enemy)==n):recall_front(int(f.id),"Ceasefire")
 for c in cells:
  if not c.contest.is_empty() and ((c.owner==n and c.contest.attacker==m) or (c.owner==m and c.contest.attacker==n)):c.contest={}
 dispatch("%s and %s agreed a ceasefire." % [factions[n].name,factions[m].name]);return true
func peace_terms(decider:int,proposer:int,payment:int=0)->Dictionary:
 if decider==proposer or relations[decider][proposer].status!="war":return {"accept":false,"score":0,"reasons":["You are not at war."]}
 var reasons:Array=[];var value=20;reasons.append("Base 20")
 var weariness=roundi(tension/2.0)
 if weariness>0:value+=weariness;reasons.append("+%d war weariness" % weariness)
 var theirs=total_soldiers(decider);var yours=total_soldiers(proposer)
 if theirs<yours:value+=20;reasons.append("+20 your army is bigger")
 elif theirs>yours*1.5:value-=15;reasons.append("−15 they think they're winning")
 if factions[decider].trait=="Diplomat":value+=10;reasons.append("+10 diplomatic government")
 if payment>0:value+=payment/8;reasons.append("+%d your payment of $%d" % [payment/8,payment])
 if proposer==0 and DIPLOMACY_PENALTY[difficulty]!=0:value-=DIPLOMACY_PENALTY[difficulty];reasons.append("%+d %s difficulty" % [-DIPLOMACY_PENALTY[difficulty],DIFFICULTY_NAMES[difficulty].to_lower()])
 return {"accept":value>=PEACE_SCORE,"score":value,"reasons":reasons}
func propose_peace(n:int,m:int,payment:int=0)->bool:
 if n==0:order_error=""
 if not can_pay(n,payment):return reject_order(n,"You don't have $%d to offer." % payment)
 var terms=peace_terms(m,n,payment)
 if not terms.accept:return reject_order(n,"%s refused peace: %s" % [factions[m].name,", ".join(terms.reasons)])
 pay(n,payment);factions[m].funds+=payment
 return ceasefire(n,m)
func answer_peace(n:int,accept:bool)->bool:
 if not peace_offers.has(n):return false
 peace_offers.erase(n)
 if not accept:dispatch("You rejected peace with "+factions[n].name+".");return true
 return ceasefire(n,0)
# --- Negotiation ------------------------------------------------------------
const MAX_COUNTER=3000
const NEGOTIATION_GOALS=["alliance","ceasefire","join_war"]
func war_terms(decider:int,proposer:int,target:int,payment:int=0)->Dictionary:
 # Would `decider` declare war on `target` because `proposer` asks?
 var reasons:Array=[]
 if target<0 or target>=faction_count() or target==decider or target==proposer or owned(target).is_empty():return {"accept":false,"score":0,"reasons":["Choose a nation to fight."]}
 if relations[decider][proposer].status=="war":return {"accept":false,"score":0,"reasons":["They are at war with you."]}
 if relations[decider][target].status=="war":return {"accept":false,"score":0,"reasons":["They are already at war with %s." % factions[target].name]}
 if relations[decider][target].status=="accord":return {"accept":false,"score":0,"reasons":["%s is their ally." % factions[target].name]}
 var value=int(relations[decider][proposer].trust)/2;reasons.append("+%d half their trust in you" % value)
 if relations[decider][proposer].status=="accord":value+=25;reasons.append("+25 you are allies")
 var grudge=(50-int(relations[decider][target].trust))/2
 if grudge!=0:value+=grudge;reasons.append("%+d how they feel about %s" % [grudge,factions[target].name])
 if border(decider,target).is_empty():value-=15;reasons.append("−15 no shared border")
 if total_soldiers(target)>total_soldiers(decider)*1.3:value-=20;reasons.append("−20 %s is stronger than them" % factions[target].name)
 if factions[decider].trait in ["Expansionist","Opportunist"]:value+=10;reasons.append("+10 aggressive government")
 if payment>0:value+=payment/10;reasons.append("+%d your payment of $%d" % [payment/10,payment])
 if proposer==0 and DIPLOMACY_PENALTY[difficulty]!=0:value-=DIPLOMACY_PENALTY[difficulty];reasons.append("%+d %s difficulty" % [-DIPLOMACY_PENALTY[difficulty],DIFFICULTY_NAMES[difficulty].to_lower()])
 return {"accept":value>=ACCEPT_SCORE,"score":value,"reasons":reasons}
func negotiation_terms(goal:String,decider:int,proposer:int,payment:int=0,target:int=-1)->Dictionary:
 match goal:
  "alliance":return alliance_terms(decider,proposer,payment)
  "ceasefire":return peace_terms(decider,proposer,payment)
  "join_war":return war_terms(decider,proposer,target,payment)
 return {"accept":false,"score":0,"reasons":["Unknown request."]}
func counter_offer(goal:String,decider:int,proposer:int,payment:int=0,target:int=-1)->int:
 # Smallest total payment the decider would take, or -1 if no price works.
 var terms=negotiation_terms(goal,decider,proposer,payment,target)
 if terms.accept:return payment
 if int(terms.score)==0 and terms.reasons.size()==1:return -1  # a hard "no", not a price question
 var per_point=8 if goal=="ceasefire" else 10
 var needed=PEACE_SCORE if goal=="ceasefire" else ACCEPT_SCORE
 var price=payment+(needed-int(terms.score))*per_point
 price=int(ceil(price/10.0))*10
 if price>MAX_COUNTER:return -1
 return price if negotiation_terms(goal,decider,proposer,price,target).accept else -1
func propose_joint_war(n:int,m:int,target:int,payment:int=0)->bool:
 if n==0:order_error=""
 if not can_pay(n,payment):return reject_order(n,"You don't have $%d to offer." % payment)
 var terms=war_terms(m,n,target,payment)
 if not terms.accept:return reject_order(n,"%s refused: %s" % [factions[m].name,", ".join(terms.reasons)])
 pay(n,payment);factions[m].funds+=payment
 change_trust(n,m,5)
 conflict(m,target)
 var edge=border(m,target)
 if not edge.is_empty():start_front(m,int(edge[rng.randi_range(0,edge.size()-1)]),AI_COMMIT[difficulty])
 dispatch("%s joined the war against %s at %s's request." % [factions[m].name,factions[target].name,factions[n].name]);return true
func negotiate(goal:String,n:int,m:int,payment:int=0,target:int=-1)->bool:
 match goal:
  "alliance":return propose_alliance(n,m,payment)
  "ceasefire":return propose_peace(n,m,payment)
  "join_war":return propose_joint_war(n,m,target,payment)
 return false
func make_demand(n:int,kind:String,amount:int)->bool:
 if demands.has(n) or owned(0).is_empty():return false
 demands[n]={"kind":kind,"amount":amount,"until":day+5};factions[n].last_demand=day
 if kind=="tribute":dispatch("%s demands $%d in tribute, or it declares war." % [factions[n].name,amount])
 else:dispatch("%s offers peace if you pay $%d." % [factions[n].name,amount])
 return true
func answer_demand(n:int,accept:bool)->bool:
 if not demands.has(n):return false
 var d=demands[n]
 if accept:
  if not pay(0,int(d.amount)):return reject_order(0,"You need $%d." % int(d.amount))
  factions[n].funds+=int(d.amount);demands.erase(n)
  if d.kind=="surrender":ceasefire(n,0)
  else:change_trust(0,n,8);dispatch("You paid %s's tribute." % factions[n].name)
  return true
 demands.erase(n)
 if d.kind=="tribute" and relations[n][0].status=="neutral":conflict(n,0)
 else:dispatch("You refused %s's demand." % factions[n].name)
 return true
func strength(n:int,id:int)->int:
 var bonus=cells[id].buildings.count("guard")*BUILDINGS.guard.defense
 for nb in world.sectors[id].neighbors:
  if int(cells[nb].owner)==n:bonus+=cells[nb].buildings.count("guard")*BUILDINGS.guard.adjacent_defense
 return 1+bonus+factions[n].tech.defense
func contest(n:int,id:int)->bool:
 if id<0 or id>=cells.size() or int(cells[id].owner)<0:return reject_order(n,"Choose rival territory.")
 return start_front(n,id,commit_percent if n==0 else 45)
# --- Story decisions (replace the research tree) ---------------------------
func current_decision()->Dictionary:
 return DECISIONS[pending_decision] if pending_decision>=0 and pending_decision<DECISIONS.size() else {}
func apply_decision(n:int,index:int,yes:bool):
 var d=DECISIONS[index]
 if yes:
  for k in d.yes:factions[n].tech[k]=upgrade_level(n,k)+int(d.yes[k])
  if d.has("yes_trust"):change_trust_all(n,int(d.yes_trust))
  if d.has("yes_soldiers"):factions[n].troops=roundi(int(factions[n].troops)*(1.0-float(d.yes_soldiers)))
 else:
  if d.has("no_trust"):change_trust_all(n,int(d.no_trust))
  if d.has("no_rival") and n==0:
   var rival=strongest_rival(n)
   if rival>=0:
    for k in d.no_rival:factions[rival].tech[k]=upgrade_level(rival,k)+int(d.no_rival[k])
    if n==0:dispatch("%s takes what you turned down: %s." % [factions[rival].name,d.title])
 factions[n].decision_index=index+1
func migrated_decision_index(index:int,version:String)->int:
 if version=="0.6" and index>=OLD_DECISION_DAYS.size():return DECISIONS.size()
 if version=="0.6" and index>0:
  # Count how many of the new decisions fall on or before the last old one answered.
  var old_day=OLD_DECISION_DAYS[mini(index,OLD_DECISION_DAYS.size())-1]
  index=DECISIONS.filter(func(d):return int(d.day)<=old_day).size()
 return clampi(index,0,DECISIONS.size())
func strongest_rival(n:int)->int:
 var best=-1
 for k in range(faction_count()):
  if k==n or owned(k).is_empty():continue
  if best<0 or total_soldiers(k)>total_soldiers(best):best=k
 return best
func answer_decision(yes:bool)->bool:
 if pending_decision<0:return false
 var d=DECISIONS[pending_decision]
 if yes and not pay(0,int(d.cost)):return false
 apply_decision(0,pending_decision,yes)
 if yes:stats.research+=1
 story_choices.append({"day":day,"title":d.title,"decision":("Yes · $%d · %s" % [int(d.cost),d.yes_text]) if yes else "No · "+str(d.no_text)})
 pending_decision=-1;decision_defer_until=0;check_end();return true
func defer_decision()->bool:
 if pending_decision<0:return false
 pending_decision=-1;decision_defer_until=day+5;return true
func decide(choice:int):answer_decision(choice==0)
func queue_decisions():
 var next=int(factions[0].get("decision_index",0))
 if pending_decision<0 and next<DECISIONS.size() and day>=int(DECISIONS[next].day) and day>=decision_defer_until:
  pending_decision=next;dispatch("Decision needed: "+DECISIONS[next].title)
 # Rival governments get the same choices and prices.
 for n in range(1,faction_count()):
  var i=int(factions[n].get("decision_index",0))
  if i<DECISIONS.size() and day>=int(DECISIONS[i].day):
   var cost=int(DECISIONS[i].cost)
   var yes=int(factions[n].funds)>=roundi(cost*1.5) and rng.randf()<0.55
   if yes:pay(n,cost)
   apply_decision(n,i,yes)
# --- Shop weapons ----------------------------------------------------------
func weapon_cost(n:int,kind:String)->int:
 var uses=int(factions[n].get("weapon_uses",{}).get(kind,0))
 var grow=0.25 if kind=="reinforce" else 0.1
 return roundi(int(WEAPONS[kind].cost)*(1.0+grow*mini(uses,12))/10.0)*10
func cells_within(id:int,km:float)->Array:
 var out:Array=[]
 if id<0 or id>=cells.size():return out
 var r=int(ceil(km/world.MAP_WIDTH_KM*world.COLS))
 var col=id%world.COLS;var row=id/world.COLS
 var r2=float(r*r)
 for dy in range(-r,r+1):
  var y=row+dy
  if y<0 or y>=world.ROWS:continue
  for dx in range(-r,r+1):
   var x=col+dx
   if x<0 or x>=world.COLS or dx*dx+dy*dy>r2:continue
   out.append(y*world.COLS+x)
 return out
func nearest_building_km(n:int,kind:String,id:int)->float:
 var best=INF
 for f in facility_points:
  if int(cells[f].owner)==n and cells[f].buildings.has(kind):
   best=minf(best,world.sectors[f].center.distance_to(world.sectors[id].center))
 return best/world.WIDTH*world.MAP_WIDTH_KM/world.DISTANCE_SCALE
func weapon_issue(n:int,kind:String,id:int=-1)->String:
 if not WEAPONS.has(kind):return "Unknown item."
 if not founded or owned(n).is_empty():return "Found your nation first."
 var w=WEAPONS[kind]
 if w.has("needs") and building_count(n,w.needs)<=0:return "Needs a %s." % BUILDINGS[w.needs].name
 if not can_pay(n,weapon_cost(n,kind)):return "Need $%d more." % (weapon_cost(n,kind)-int(factions[n].funds))
 if kind=="reinforce":return ""
 if id<0:return "Click a rival nation's land."
 var target=int(cells[id].owner)
 if target<0 or target==n:return "Aim at a rival nation's land."
 if relations[n][target].status=="accord":return "%s is your ally." % factions[target].name
 if not truce_over(n,target):return "Opening truce: strikes unlock on day %d." % (truce_day(n,target)+1)
 if kind=="jammer" and int(factions[target].get("jammed_until",-99))+JAM_IMMUNITY_DAYS>day:return "%s's signals recover first: it can be jammed again on day %d." % [factions[target].name,int(factions[target].jammed_until)+JAM_IMMUNITY_DAYS+1]
 if kind=="airstrike" and nearest_building_km(n,"airfield",id)>float(w.reach_km):return "Out of range: build an Airfield closer to the target."
 if w.get("coastal",false) and not world.near_water(id,km(6.0)):return "Naval Groups only reach land near the coast." if map_kind=="world" else "Naval Groups only reach land within 6 km of a big river or the bay."
 return ""
func intercept_chance(target:int,id:int)->float:
 var sites=0
 for f in facility_points:
  if int(cells[f].owner)==target and cells[f].buildings.has("airdefense"):
   if world.sectors[f].center.distance_to(world.sectors[id].center)/world.WIDTH*world.MAP_WIDTH_KM<=km(float(BUILDINGS.airdefense.reach_km)):sites+=1
 return minf(0.85,1.0-pow(1.0-float(BUILDINGS.airdefense.intercept),sites))
func use_weapon(n:int,kind:String,id:int=-1)->bool:
 if n==0:order_error=""
 var issue=weapon_issue(n,kind,id)
 if not issue.is_empty():return reject_order(n,issue)
 var w=WEAPONS[kind]
 pay(n,weapon_cost(n,kind))
 var uses:Dictionary=factions[n].get("weapon_uses",{});uses[kind]=int(uses.get(kind,0))+1;factions[n].weapon_uses=uses
 factions[n].actions+=1
 last_strike={"kind":kind,"by":n,"at":id,"day":day,"hit":true}
 if kind=="reinforce":
  var added=roundi(troop_capacity(n)*0.25)
  factions[n].troops=int(factions[n].troops)+added
  dispatch("%s called in %d reinforcements." % [factions[n].name,added]);return true
 var target=int(cells[id].owner)
 if relations[n][target].status!="war":conflict(n,target)
 if w.get("air",false) and rng.randf()<intercept_chance(target,id):
  last_strike.hit=false
  dispatch("%s's Air Defense shot down %s's %s." % [factions[target].name,factions[n].name,w.name]);return true
 var area=cells_within(id,km(float(w.radius)))
 if kind=="jammer":
  factions[target].jammed_until=day+int(w.jam_days)
  for f in fronts.duplicate():
   if int(f.owner)==target:recall_front(int(f.id),"Signals jammed")
  for c in area:
   if int(cells[c].owner)==target and facility_points.has(c):cells[c].jammed_until=day+int(w.jam_days)
  dispatch("%s jammed %s's signals for %d days." % [factions[n].name,factions[target].name,int(w.jam_days)]);return true
 # Soldiers lost, reduced by the target's bunkers.
 var armor=minf(0.6,building_count(target,"bunker")*float(BUILDINGS.bunker.armor))
 var lost=roundi(available_troops(target)*float(w.loss)*(1.0-armor))
 factions[target].troops=maxi(0,int(factions[target].troops)-lost)
 var wrecked=0
 if w.get("wreck",false):
  for c in area:
   if int(cells[c].owner)==target and not cells[c].buildings.is_empty() and int(factions[target].hq)!=c:
    wrecked+=cells[c].buildings.size();cells[c].buildings.clear();cells[c].positions.clear()
  if wrecked>0:terrain_epoch+=1
 # Take enemy land in the strike zone that touches your border.
 var taken=0
 for bite_round in range(int(w.bite)):
  var grabbed:Array=[]
  for c in area:
   if int(cells[c].owner)==target and adjacent(n,c) and int(factions[target].hq)!=c:grabbed.append(c)
  if grabbed.is_empty():break
  for c in grabbed:change_owner(c,n);mark_settling(c);taken+=1
 for c in area:
  if int(cells[c].owner)==target:cells[c].settle_until=maxi(int(cells[c].settle_until),day+3)
 dispatch("%s hit %s with %s: −%d soldiers%s%s." % [factions[n].name,factions[target].name,w.name,lost,(", %d buildings destroyed" % wrecked) if wrecked>0 else "",(", %d points taken" % taken) if taken>0 else ""])
 if target==0 and n!=0:last_attack_on_player={"from":n,"troops":lost,"day":day,"weapon":w.name}
 return true
func building_active(id:int)->bool:return int(cells[id].get("jammed_until",0))<=day
# --- Rival AI --------------------------------------------------------------
func ai(n:int):
 var v=factions[n]
 var land=owned(n)
 if land.is_empty():return
 if not hq_active(n):
  for id in land:
   if hq_rebuild_issue(n,id).is_empty():rebuild_hq(n,id);return
 var neutral=border(n,-1)
 var choices=[]
 if not neutral.is_empty() and available_troops(n)>350 and fronts.filter(func(f):return int(f.owner)==n and int(f.enemy)==-1).size()<1:
  var target=int(neutral[rng.randi_range(0,neutral.size()-1)])
  var visited={target:true}
  for step in range(AI_REACH[difficulty]):
   var options=world.sectors[target].neighbors.filter(func(id):return int(cells[id].owner)==-1 and not visited.has(id))
   if options.is_empty():break
   target=int(options[rng.randi_range(0,options.size()-1)]);visited[target]=true
  choices.append({"w":88 if land.size()<4450 else 64,"kind":"claim","id":target})
 if map_kind=="world" and available_troops(n)>900 and fronts.filter(func(f):return int(f.owner)==n).size()<2 and (neutral.size()<40 or rng.randf()<0.18):
  var shore=boat_target(n)
  if shore>=0:choices.append({"w":95 if neutral.size()<40 else 30,"kind":"claim","id":shore})
 if hq_level(n)<HQ_MAX_LEVEL and day>=5 and hq_upgrade_issue(n).is_empty():choices.append({"w":72,"kind":"hq_upgrade","id":0})
 # Sample open spots instead of scanning all of a big nation's land every turn
 # (the full scan took about 30 ms for a large nation and caused hitches).
 var available=[]
 for attempt in range(mini(land.size(),120)):
  var c=int(land[rng.randi_range(0,land.size()-1)])
  if cells[c].job.is_empty() and cells[c].buildings.is_empty() and int(cells[c].settle_until)<=day:available.append(c)
 for kind in PLAYABLE_BUILDINGS:
  if available.is_empty() or not can_pay(n,build_cost(n,kind)):continue
  var weight=36
  if kind=="industry" and building_count(n,kind)<3:weight=91 if n in [2,6] else 75
  if kind=="civic" and building_count(n,kind)<2:weight=83
  if kind=="guard":weight=50 if n==1 else 32
  if kind in ["battery","airfield","airdefense","bunker"]:weight=30 if building_count(n,kind)==0 and day>12 else 14
  var spot=available[rng.randi_range(0,available.size()-1)]
  if BUILDINGS[kind].get("water",false):
   spot=-1
   for attempt in range(60 if map_kind=="world" else 25):
    var c=available[rng.randi_range(0,available.size()-1)]
    if world.can_dock(c):spot=c;break
   if spot<0 and map_kind=="world" and not world.coast_cells.is_empty():
    for attempt in range(200):
     var c=int(world.coast_cells[rng.randi_range(0,world.coast_cells.size()-1)])
     if int(cells[c].owner)==n and cells[c].job.is_empty() and cells[c].buildings.is_empty() and int(cells[c].settle_until)<=day and world.can_dock(c):spot=c;break
   if spot<0:continue
   weight=34 if building_count(n,kind)<2 else 12
   if map_kind=="world" and kind=="port" and building_count(n,"port")==0 and neutral.size()<40:weight=120
  choices.append({"w":weight,"kind":"build","id":spot,"building":kind})
 var my_allies=allies(n)
 for m in range(faction_count()):
  if m==n or owned(m).is_empty():continue
  var r=relations[n][m]
  if r.status=="neutral":
   if m==0:
    if not offers.has(n) and alliance_terms(n,0).accept:choices.append({"w":70 if v.trait=="Diplomat" else 45,"kind":"invite_player","id":m})
   elif alliance_terms(m,n).accept and alliance_terms(n,m).accept:choices.append({"w":66 if v.trait=="Diplomat" else 40,"kind":"alliance","id":m})
   if int(r.trust)<60 and int(v.funds)>AID_COST*5:choices.append({"w":50 if v.trait=="Diplomat" else 24,"kind":"aid","id":m})
   if truce_over(n,m) and not border(n,m).is_empty() and available_troops(n)>450:
    if n in [1,3,6] and tension<64:choices.append({"w":90 if neutral.is_empty() else 56,"kind":"war","id":m})
    # Harder AI goes after neighbors much weaker than itself, including the player.
    if day>=PREY_FROM_DAY[difficulty] and total_soldiers(m)<total_soldiers(n)*0.7 and tension<70:choices.append({"w":52+difficulty*10+(8 if m==0 else 0),"kind":"war","id":m})
    # Honor the alliance: join wars your allies are fighting.
    for k in my_allies:
     if relations[k][m].status=="war":choices.append({"w":74,"kind":"war","id":m});break
  if r.status=="war":
   var losing=total_soldiers(n)<total_soldiers(m)*0.6
   if tension>66 or losing:
    if m==0:
     if not peace_offers.has(n):choices.append({"w":80,"kind":"peace_player","id":m})
    elif peace_terms(m,n).accept:choices.append({"w":85,"kind":"peace","id":m})
   if available_troops(n)>350 and fronts.filter(func(f):return int(f.owner)==n and int(f.enemy)==m).is_empty():
    var candidates=border(n,m)
    if not candidates.is_empty():choices.append({"w":82,"kind":"contest","id":candidates[rng.randi_range(0,candidates.size()-1)]})
 # Demands to the player: a price for peace when winning, or tribute on harder levels.
 # One demand per nation every 20 days at most, so they don't pile up.
 if not demands.has(n) and not owned(0).is_empty() and day-int(v.get("last_demand",-99))>=20:
  var r0=relations[n][0]
  var stronger=total_soldiers(n)>total_soldiers(0)*1.3
  if r0.status=="war" and stronger and not peace_offers.has(n):choices.append({"w":60,"kind":"demand","id":0,"demand":"surrender"})
  elif r0.status=="neutral" and stronger and difficulty>=1 and day>OPENING_TRUCE+6 and not border(n,0).is_empty():choices.append({"w":34+difficulty*6,"kind":"demand","id":0,"demand":"tribute"})
 # Strikes on enemies, using the same shop and prices as the player.
 if day>OPENING_TRUCE+8 and rng.randf()<0.35:
  for m in range(faction_count()):
   if m==n or owned(m).is_empty() or relations[n][m].status!="war":continue
   var edge=border(n,m)
   if edge.is_empty():continue
   var spot=int(edge[rng.randi_range(0,edge.size()-1)])
   for kind in ["kinetic","satellite","naval","airstrike","artillery","salvo","jammer"]:
    if int(factions[n].funds)>=weapon_cost(n,kind)*2 and weapon_issue(n,kind,spot).is_empty():
     choices.append({"w":58+difficulty*6,"kind":"strike","id":spot,"weapon":kind});break
   break
 if int(factions[n].troops)<troop_capacity(n)*0.3 and int(factions[n].funds)>=weapon_cost(n,"reinforce")*3 and rng.randf()<0.3:
  choices.append({"w":55,"kind":"strike","id":-1,"weapon":"reinforce"})
 for c in choices:c.w+=rng.randi_range(0,14)
 choices.sort_custom(func(a,b):return a.w>b.w)
 if choices.is_empty():return
 var c=choices[0]
 match c.kind:
  "claim":start_front(n,c.id,AI_COMMIT[difficulty])
  "build":build(n,c.id,c.building)
  "hq_upgrade":upgrade_hq(n)
  "invite_player":offer_accord(n)
  "alliance":propose_alliance(n,c.id)
  "aid":send_aid(n,c.id)
  "war":
   var candidates=border(n,int(c.id))
   if not candidates.is_empty():start_front(n,int(candidates[rng.randi_range(0,candidates.size()-1)]),45)
  "peace":ceasefire(n,c.id)
  "strike":use_weapon(n,c.weapon,int(c.id))
  "demand":
   var amount=clampi(roundi(int(factions[0].funds)*0.3/10.0)*10,100,1500)
   make_demand(n,c.demand,amount)
  "peace_player":
   peace_offers[n]=day+6;dispatch(factions[n].name+" asks you for a ceasefire.")
  "contest":
   var enemy=int(cells[c.id].owner);var target=int(c.id)
   var seen={target:true}
   for step in range(12):
    var options=world.sectors[target].neighbors.filter(func(id):return int(cells[id].owner)==enemy and not seen.has(id))
    if options.is_empty():break
    target=int(options[rng.randi_range(0,options.size()-1)]);seen[target]=true
   start_front(n,target,45)
 v.actions+=1
func score(n:int)->int:
 var f=factions[n]
 return int(owned(n).size()*10/AREA_UNIT)+building_count(n,"industry")*5+int(f.stability/3)+int(f.funds/30)+relations[n].filter(func(r):return r.status=="accord").size()*22
func check_end():
 if not founded:return
 if owned(0).is_empty():ending="Government in exile"
 elif not sandbox and territory_percent(0)>=50.0:ending="Regional leadership"
 elif not sandbox and day>=35 and allies(0).size()>=3 and alliance_territory_percent(0)>=50.0 and leads_alliance(0):ending="The new accord"
 elif not sandbox and day>=CAMPAIGN_LIMIT:
  ending="Regional leadership" if score(0)>=range(1,faction_count()).map(func(i):return score(i)).max() else "A divided region"
func leads_alliance(n:int)->bool:
 # "Lead an alliance": you must hold at least as much land as every ally.
 var mine=territory_percent(n)
 for k in allies(n):
  if territory_percent(k)>mine:return false
 return mine>0.0
func goal_text()->String:
 if sandbox:return "Sandbox: no time limit. Grow as large as you like."
 return "How to win: control half of the map, or lead an alliance of 4+ nations that together holds half the map, as its biggest member (from day 35). Otherwise the biggest score on day %d wins." % CAMPAIGN_LIMIT
func leader()->int:
 var best=-1
 for k in range(faction_count()):
  if best<0 or territory_percent(k)>territory_percent(best):best=k
 return best
func alliance_territory_percent(n:int)->float:
 var total=territory_percent(n)
 for k in allies(n):total+=territory_percent(k)
 return total
func recruit_step(day_fraction:float):
 if not founded or not ending.is_empty():return
 for n in range(faction_count()):
  if owned(n).is_empty():continue
  var room=maxi(0,troop_capacity(n)-total_soldiers(n))
  if room==0:
   recruit_credit[n]=0.0;continue
  var credit=float(recruit_credit[n])+troop_regen(n)*day_fraction
  var gained=mini(room,int(credit))
  factions[n].troops+=gained
  recruit_credit[n]=credit-gained if gained<room else 0.0
func cash_step(day_fraction:float):
 if not founded or not ending.is_empty():return
 for n in range(faction_count()):
  if owned(n).is_empty():continue
  var credit=float(cash_credit[n])+income(n).funds*day_fraction
  var payment=int(credit)
  factions[n].funds=mini(30000,int(factions[n].funds)+payment)
  cash_credit[n]=credit-payment
func tick(recruit_daily:bool=true):
 if not founded or not ending.is_empty():return
 day+=1;settle_expired();grow_tribes()
 for f in fronts.duplicate():home_guard_clash(f)
 if difficulty==0 and day==RELAXED_GRACE_DAY-3:dispatch("Safe start ends in 3 days: rivals can attack you from day %d." % (RELAXED_GRACE_DAY+1))
 if difficulty==0 and day==RELAXED_GRACE_DAY+1:dispatch("Your safe start is over. Rivals can attack you now.")
 if recruit_daily:recruit_step(1.0)
 for n in offers.keys():
  if int(offers[n])<=day:offers.erase(n)
 for n in demands.keys():
  if int(demands[n].until)<=day:
   var d=demands[n];demands.erase(n)
   if d.kind=="tribute" and relations[int(n)][0].status=="neutral":conflict(int(n),0)
 for n in peace_offers.keys():
  if int(peace_offers[n])<=day or relations[0][int(n)].status!="war":peace_offers.erase(n)
 for n in range(faction_count()):
  if owned(n).is_empty():continue
  var f=factions[n];var inc=income(n)
  for k in inc:
   if k!="funds" or recruit_daily:f[k]=mini(30000,int(f[k])+inc[k])
  if hq_active(n) and int(f.hq_upgrade_end)>0 and day>=int(f.hq_upgrade_end):
   f.hq_upgrade_end=0;f.hq_level=mini(HQ_MAX_LEVEL,int(f.hq_level)+1);dispatch(f.name+" completed headquarters level "+str(f.hq_level)+".")
  if f.project_end>0 and day>=f.project_end:
   f.project_end=0;f.stock+=1;tension=minf(100,tension+3);dispatch(f.name+" added a strategic asset.")
 for id in facility_points.keys():
  var c=cells[id]
  if not c.job.is_empty() and day>=c.job.end:
   if c.owner==c.job.owner:
    var finished=str(c.job.kind)
    c.buildings.append(finished);c.positions.append(c.job.position)
    if int(c.owner)==0:dispatch(BUILDINGS[finished].name+" completed: "+BUILDINGS[finished].short+".")
   c.job={}
  if not c.contest.is_empty() and day>=c.contest.end:
   var a=c.contest.attacker;var b=c.owner;c.contest={}
   if b>=0 and a!=b and adjacent(a,id) and relations[a][b].status=="war":
    var power=2+factions[a].tech.defense
    for nb in world.sectors[id].neighbors:
     if cells[nb].owner==a:power+=cells[nb].buildings.count("guard")
    if power+rng.randi_range(0,2)>=strength(b,id)+rng.randi_range(0,2):
     change_owner(id,a);c.settle_until=day+4;mark_settling(id);c.job={};dispatch(factions[a].name+" secured a disputed sector.")
  if c.buildings.is_empty() and c.job.is_empty() and c.contest.is_empty() and (int(c.owner)<0 or int(factions[int(c.owner)].hq)!=id):facility_points.erase(id)
 for n in range(1,faction_count()):
  if (day+n)%[2,1,1,1][difficulty]==0:
   if spread_ai:ai_queue.append(n)
   else:ai(n)
 var conflicts=0;var accords=0;var stocks=0
 for i in range(faction_count()):
  stocks+=factions[i].stock
  for j in range(i+1,faction_count()):
   if relations[i][j].status=="war":conflicts+=1
   if relations[i][j].status=="accord":accords+=1
 tension=clampf(tension+conflicts*.15+stocks*.025-accords*.08-.12,0,100)
 check_end()
 if ending.is_empty():queue_decisions()
func snapshot()->Dictionary:
 return {"version":"0.10","map":map_kind,"grid_cols":world.COLS,"grid_rows":world.ROWS,"day":day,"tension":tension,"founded":founded,"difficulty":difficulty,"sandbox":sandbox,"ending":ending,"factions":factions,"cells":cells,"relations":relations,"events":events,"stats":stats,"story_index":story_index,"pending_story":pending_story,"story_choices":story_choices,"rng_state":str(rng.state),"fronts":fronts,"next_front_id":next_front_id,"commit_percent":commit_percent,"offers":offers,"peace_offers":peace_offers,"demands":demands,"alliances":alliances,"next_alliance_id":next_alliance_id,"pending_decision":pending_decision,"decision_defer_until":decision_defer_until,"recruit_credit":recruit_credit,"cash_credit":cash_credit,"tribes":tribes.map(func(t):return int(t.troops))}
func same_extent_grid(old_cols:int)->bool:
 return SAME_EXTENT_GRIDS.any(func(g):return g.x==old_cols)
func grid_extent(old_cols:int)->Rect2:
 # v0.5+ grids already covered today's extent; earlier grids covered the smaller one.
 if old_cols==world.COLS:return world.LAND
 return world.MID_LAND if same_extent_grid(old_cols) else world.LEGACY_LAND
func migrated_id(id:int,old_cols:int,old_rows:int)->int:
 if id<0 or id>=old_cols*old_rows:return -1
 var col=id%old_cols;var row=id/old_cols
 var extent=grid_extent(old_cols)
 return world.hit(world.geo(extent.position.x+(float(col)+0.5)/old_cols*extent.size.x,extent.end.y-(float(row)+0.5)/old_rows*extent.size.y))
func migrate_position(pos:Array,old_cols:int)->Vector2:
 if old_cols==world.COLS:return Vector2(float(pos[0]),float(pos[1]))
 if same_extent_grid(old_cols):
  var mid=world.MID_LAND
  return world.geo(mid.position.x+float(pos[0])/world.WIDTH*mid.size.x,mid.end.y-float(pos[1])/world.MID_HEIGHT*mid.size.y)
 var extent=world.LEGACY_LAND
 return world.geo(extent.position.x+float(pos[0])/1080.0*extent.size.x,extent.end.y-float(pos[1])/(682.0 if old_cols==64 else 670.0)*extent.size.y)
func restore(data:Dictionary)->bool:
 # Older saves are all on the classic D.C. map. If the save is bad, keep the current map.
 var previous_world=world;var previous_kind=map_kind
 use_map("world" if str(data.get("map","capital"))=="world" else "capital")
 var ok=restore_save(data)
 if not ok:world=previous_world;map_kind=previous_kind
 return ok
func restore_save(data:Dictionary)->bool:
 if data.get("version","") not in ["0.3","0.4","0.6","0.7","0.8","0.9","0.10"] or not data.has_all(["day","tension","factions","cells","relations","events","stats","story_index","pending_story","story_choices","rng_state","founded","difficulty","sandbox","ending"]):return false
 var old_cols=int(data.get("grid_cols",64));var old_rows=int(data.get("grid_rows",40))
 if not ((old_cols==64 and old_rows==40) or (old_cols==96 and old_rows==60) or (old_cols==144 and old_rows==90) or SAME_EXTENT_GRIDS.has(Vector2i(old_cols,old_rows)) or (old_cols==world.COLS and old_rows==world.ROWS)):return false
 if map_kind=="world" and (old_cols!=world.COLS or old_rows!=world.ROWS):return false
 if not data.factions is Array or data.factions.size() not in [6,FACTIONS.size()] or not data.cells is Array or data.cells.size()!=old_cols*old_rows or not data.relations is Array or data.relations.size()!=data.factions.size():return false
 for row in data.relations:
  if not row is Array or row.size()!=data.factions.size():return false
 for f in data.factions:
  if not f is Dictionary or not f.has_all(["name","color","tech","funds","influence","research","stability","stock","project_end","hq","actions","trait"]):return false
 for c in data.cells:
  if not c is Dictionary or not c.has_all(["owner","buildings","positions","job","contest"]) or int(c.owner)<-1 or int(c.owner)>=data.factions.size():return false
 day=int(data.day);tension=float(data.tension);founded=data.founded;difficulty=clampi(int(data.difficulty),0,DIFFICULTY_NAMES.size()-1);sandbox=data.sandbox;ending=data.ending
 factions=data.factions;relations=data.relations;events=data.events;stats=data.stats;story_index=int(data.story_index);pending_story=int(data.pending_story);story_choices=data.story_choices
 var legacy=old_cols!=world.COLS
 if legacy:
  cells=[]
  var extent=grid_extent(old_cols)
  for sector in world.sectors:
   var lonlat=world.lonlat(sector.center)
   var owner=-1;var settle=0
   if extent.has_point(lonlat):
    var col=clampi(int((lonlat.x-extent.position.x)/extent.size.x*old_cols),0,old_cols-1)
    var row=clampi(int((extent.end.y-lonlat.y)/extent.size.y*old_rows),0,old_rows-1)
    var source=data.cells[row*old_cols+col]
    owner=int(source.owner);settle=int(source.get("settle_until",0))
   cells.append({"owner":owner,"buildings":[],"positions":[],"job":{},"contest":{},"settle_until":settle})
  # Reproject structures independently of sampled ownership.
  for old_id in range(data.cells.size()):
   var source=data.cells[old_id]
   var at=migrated_id(old_id,old_cols,old_rows)
   for i in range(source.buildings.size()):
    var scaled=migrate_position(source.positions[i],old_cols) if i<source.positions.size() else world.sectors[at].center
    var here=world.hit(scaled)
    if here<0 or int(cells[here].owner)!=int(source.owner):here=at;scaled=world.sectors[here].center
    cells[here].owner=int(source.owner);cells[here].buildings.append(source.buildings[i]);cells[here].positions.append([scaled.x,scaled.y])
   if not source.job.is_empty():
    var j=source.job.duplicate(true);var pos=j.position
    var scaled=migrate_position(pos,old_cols);var here=world.hit(scaled)
    if here<0 or int(cells[here].owner)!=int(source.owner):here=at;scaled=world.sectors[here].center
    j.position=[scaled.x,scaled.y];cells[here].owner=int(source.owner);cells[here].job=j
   if not source.contest.is_empty():cells[at].contest=source.contest
  for f in factions:f.hq=migrated_id(int(f.hq),old_cols,old_rows)
 else:
  cells=data.cells
 for c in cells:
  c.owner=int(c.owner);c.settle_until=int(c.get("settle_until",0))
 for f in factions:
  f.troops=int(f.get("troops",3200));f.decision_index=migrated_decision_index(int(f.get("decision_index",0)),str(data.get("version","")));f.hq_level=clampi(int(f.get("hq_level",1)),1,HQ_MAX_LEVEL);f.hq_upgrade_end=int(f.get("hq_upgrade_end",0))
 rng.state=int(data.rng_state)
 rebuild_ownership();recruit_credit=zero_credits();cash_credit=zero_credits()
 for key in ["recruit_credit","cash_credit"]:
  var saved_credit=data.get(key,[])
  var dest=recruit_credit if key=="recruit_credit" else cash_credit
  if saved_credit is Array and saved_credit.size()==faction_count():
   for n in range(faction_count()):dest[n]=clampf(float(saved_credit[n]),0.0,0.999999)
 fronts=[];offers={};next_front_id=1;commit_percent=clampi(int(data.get("commit_percent",35)),10,100)
 for f in data.get("fronts",[]):
  if f is Dictionary and f.has_all(["id","owner","target","enemy","troops","last","progress"]) and int(f.owner) in range(faction_count()) and int(f.target) in range(old_cols*old_rows) and int(f.enemy) in range(-1,faction_count()) and int(f.troops)>=0:
   for k in ["id","owner","target","enemy","troops","last","progress"]:f[k]=int(f[k])
   f.anchor=int(f.get("anchor",f.last if f.last>=0 else f.target))
   if legacy:
    for k in ["target","last","anchor"]:f[k]=migrated_id(int(f[k]),old_cols,old_rows)
    f.progress=roundi(f.progress*float(world.COLS*world.ROWS)/(old_cols*old_rows)*(grid_extent(old_cols).size.x*grid_extent(old_cols).size.y)/(world.LAND.size.x*world.LAND.size.y))
   if f.anchor<0 or f.anchor>=cells.size():f.anchor=f.target
   fronts.append(f);next_front_id=maxi(next_front_id,int(f.id)+1)
 for k in data.get("offers",{}):
  if int(k) in range(1,faction_count()):offers[int(k)]=int(data.offers[k])
 next_front_id=maxi(next_front_id,int(data.get("next_front_id",1)));sync_expansion_marker();expansion_message=""
 peace_offers={}
 for k in data.get("peace_offers",{}):
  if int(k) in range(1,faction_count()):peace_offers[int(k)]=int(data.peace_offers[k])
 demands={}
 var saved_demands=data.get("demands",{})
 if saved_demands is Dictionary:
  for k in saved_demands:
   var d=saved_demands[k]
   if int(k) in range(1,faction_count()) and d is Dictionary and str(d.get("kind","")) in ["tribute","surrender"]:
    demands[int(k)]={"kind":str(d.kind),"amount":clampi(int(d.get("amount",0)),0,MAX_COUNTER),"until":int(d.get("until",day))}
 pending_decision=clampi(int(data.get("pending_decision",-1)),-1,DECISIONS.size()-1) if str(data.get("version",""))!="0.6" else -1
 if pending_decision>=0 and pending_decision!=int(factions[0].decision_index):pending_decision=-1
 decision_defer_until=int(data.get("decision_defer_until",0))
 restore_alliances(data.get("alliances",null))
 # Neutral groups: counts come from the map; troops from the save when present.
 init_tribes();count_tribes()
 var saved_tribes=data.get("tribes",null)
 if saved_tribes is Array and saved_tribes.size()==tribes.size() and int(data.get("grid_cols",0))==world.COLS:
  for t in range(tribes.size()):tribes[t].troops=clampi(int(saved_tribes[t]),0,int(tribes[t].cells)*3)
 else:
  for t in range(tribes.size()):tribes[t].troops=roundi(int(tribes[t].cells)*float(world.tribes[t].density))
 next_alliance_id=maxi(int(data.get("next_alliance_id",1)),alliances.reduce(func(top,a):return maxi(top,int(a.id)+1),1))
 return true
func restore_alliances(saved):
 alliances=[]
 if saved is Array:
  var seen={}
  for a in saved:
   if not a is Dictionary or not a.get("members",null) is Array:continue
   var members=[]
   for m in a.members:
    if int(m) in range(faction_count()) and not seen.has(int(m)):members.append(int(m));seen[int(m)]=true
   if members.size()>=2 or (members.size()==1 and members[0]==0):
    alliances.append({"id":int(a.get("id",alliances.size()+1)),"name":str(a.get("name","Alliance")).left(32),"members":members,"founder":int(a.get("founder",members[0]))})
 else:
  # Older saves only stored pairwise accords: group connected accords into alliances.
  var group=range(faction_count())
  var root=func(i):
   while group[i]!=i:i=group[i]
   return i
  for i in range(faction_count()):
   for j in range(i+1,faction_count()):
    if relations[i][j].status=="accord":group[root.call(j)]=root.call(i)
  var by_root={}
  for i in range(faction_count()):
   var r=root.call(i)
   if not by_root.has(r):by_root[r]=[]
   by_root[r].append(i)
  for r in by_root:
   if by_root[r].size()>=2:alliances.append({"id":alliances.size()+1,"name":default_alliance_name(int(by_root[r][0])),"members":by_root[r],"founder":int(by_root[r][0])})
 # Relations must agree with membership: allies have accords, nobody else does.
 for i in range(faction_count()):
  for j in range(i+1,faction_count()):
   var same=alliance_of(i)>=0 and alliance_of(i)==alliance_of(j)
   if same and relations[i][j].status!="accord":set_rel(i,j,"accord",maxi(82,int(relations[i][j].trust)))
   elif not same and relations[i][j].status=="accord":set_rel(i,j,"neutral",int(relations[i][j].trust))
