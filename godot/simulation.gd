extends RefCounted
const WORLD = preload("res://world.gd")
const FACTIONS = [
 {"name":"Your Republic","color":"63c9b1","trait":"Player"},
 {"name":"Veyran Directorate","color":"d16c77","trait":"Expansionist"},
 {"name":"Kestrel Union","color":"8aa6e5","trait":"Industrialist"},
 {"name":"Ordan Compact","color":"e0ac58","trait":"Opportunist"},
 {"name":"Solenne League","color":"b79be4","trait":"Researcher"},
 {"name":"Marrow Accord","color":"94ba68","trait":"Diplomat"}
]
# Player-facing effects and mechanics share the same data.
const BUILDINGS = {
 "industry":{"name":"Industry","icon":"I","cost":65,"days":2,"cash":9,"short":"+$9/day","detail":"Generates $9 every game day. Build industry to finance your next facilities."},
 "lab":{"name":"Laboratory","icon":"R","cost":75,"days":3,"research":3,"short":"+3 research/day","detail":"Produces 3 research points per game day for the Research branches."},
 "civic":{"name":"Civic hub","icon":"C","cost":55,"days":2,"influence":2,"capacity":1100,"recruit":110,"short":"+1,100 capacity","detail":"Increases the soldier capacity by 1,100, recruits 110 additional soldiers per day, and produces 2 influence per day."},
 "guard":{"name":"Garrison","icon":"G","cost":60,"days":2,"capacity":160,"defense":2,"adjacent_defense":1,"short":"+Defense / +160 cap","detail":"Adds 160 to soldier capacity, strengthens its own ground by 2 defense, and adds 1 defense to each neighboring owned point."},
 "shield":{"name":"Shield network","icon":"S","cost":95,"days":3,"mitigation":18,"short":"Crisis protection","detail":"Reduces the dollar loss from a rival strategic challenge by $18 per shield (minimum $10 loss). Having at least one also reduces stability damage."},
 "program":{"name":"Deterrence bureau","icon":"D","cost":110,"days":3,"short":"Strategic projects","detail":"Allows commissioning fictional strategic assets in the Doctrine panel. Requires Strategic Program research level 1; a project costs $90 and 24 research."}
}
const TECH = [
 ["Infrastructure","industry","+$3 per day per level"],
 ["Civic administration","admin","+1 influence per day per level; level 2 reduces neutral expansion's soldier cost"],
 ["Research network","science","+2 research per day per level"],
 ["Civil resilience","defense","+1 territorial defense per level"],
 ["Strategic program","deterrence","Level 1 unlocks the deterrence bureau"],
 ["Accord protocols","accord","Each level reduces escalation by 5 points"]
]
const STORY = [
 {"day":18,"title":"The first charter","body":"The emergency regional assembly has asked your new faction to publish its founding charter. Will you share it openly or prioritize research?"},
 {"day":45,"title":"The disputed archive","body":"A disputed collection of fictional pre-collapse records has surfaced. The other governments demand independent access."},
 {"day":80,"title":"The final accord","body":"The old council left a warning: every government had a chance to avoid collapse. Your advisers ask for a new regional accord."}
]
var world = WORLD.new()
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
var stats = {"claims":0,"builds":0,"research":0,"contests":0,"accords":0,"projects":0}
var seed_value = 1
var owned_cache:Array = []
var territory_revision=0
var terrain_epoch=0
var terrain_dirty:Dictionary={}
var frontier_cache:Array=[{},{},{},{},{},{}]
var center_sums:Array=[Vector2.ZERO,Vector2.ZERO,Vector2.ZERO,Vector2.ZERO,Vector2.ZERO,Vector2.ZERO]
var facility_points:Dictionary={}
var settling_points:Dictionary={}
var unsettled_by_faction:Array=[0,0,0,0,0,0]
var recruit_credit:Array=[0.0,0.0,0.0,0.0,0.0,0.0]
var expansion_target=-1
var expansion_message=""
var order_error=""
var fronts:Array=[]
var next_front_id=1
var commit_percent=35
var offers:Dictionary={}
const OPENING_TRUCE=10
const CAMPAIGN_LIMIT=120
const MAX_FRONTS=4
const NEUTRAL_COST=3
const DENSITY_SCALE=5.0625
const AREA_UNIT=81.0
const TARGET_RADIUS=3
func update_frontier_point(id:int):
 var owner=int(cells[id].owner)
 for cache in frontier_cache:cache.erase(id)
 for nb in world.sectors[id].neighbors:
  var n=int(cells[nb].owner)
  if n>=0 and n!=owner:frontier_cache[n][id]=true
func change_owner(id:int,n:int):
 var old=int(cells[id].owner)
 if old==n:return
 var point:Vector2=world.sectors[id].center
 if old>=0:
  owned_cache[old].erase(id);center_sums[old]-=point
  if settling_points.has(id):unsettled_by_faction[old]-=1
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
 return owned(n).size()*100.0/cells.size()
func reset_caches():
 owned_cache=[[],[],[],[],[],[]]
 frontier_cache=[{},{},{},{},{},{}]
 center_sums=[Vector2.ZERO,Vector2.ZERO,Vector2.ZERO,Vector2.ZERO,Vector2.ZERO,Vector2.ZERO]
 facility_points.clear();settling_points.clear();unsettled_by_faction=[0,0,0,0,0,0];terrain_dirty.clear();terrain_epoch+=1;territory_revision+=1
func rebuild_ownership():
 reset_caches()
 for id in range(cells.size()):
  var n=int(cells[id].owner)
  if n>=0 and n<6:
   owned_cache[n].append(id);center_sums[n]+=world.sectors[id].center
  if not cells[id].buildings.is_empty() or not cells[id].job.is_empty() or not cells[id].contest.is_empty():facility_points[id]=true
  if int(cells[id].get("settle_until",0))>day:mark_settling(id)
 for id in range(cells.size()):update_frontier_point(id)
func reset(name_text: String, color_text: String, level: int, is_sandbox: bool, seed_number: int = 12345):
 seed_value = seed_number
 rng.seed = seed_number
 day = 1; tension = 6; difficulty = level; founded = false; sandbox = is_sandbox; ending = ""; pending_story = -1; story_index=0;story_choices.clear()
 stats = {"claims":0,"builds":0,"research":0,"contests":0,"accords":0,"projects":0}
 events.clear(); factions.clear(); cells.clear(); relations.clear()
 reset_caches();recruit_credit=[0.0,0.0,0.0,0.0,0.0,0.0];expansion_target=-1;expansion_message="";fronts.clear();offers.clear();order_error="";next_front_id=1;commit_percent=35;territory_revision+=1
 for f in FACTIONS:
  factions.append({"name":f.name,"color":f.color,"trait":f.trait,"funds":250,"troops":2200,"influence":68,"research":32,"stability":76.0,"tech":{"industry":0,"admin":0,"science":0,"defense":0,"deterrence":0,"accord":0},"stock":0,"project_end":0,"hq":-1,"actions":0})
 factions[0].name=name_text.strip_edges().left(32) if not name_text.strip_edges().is_empty() else "Your Republic"
 factions[0].color=color_text
 factions[2].tech.industry=1
 factions[4].research=48
 for _i in world.sectors.size():
  cells.append({"owner":-1,"buildings":[],"positions":[],"job":{},"contest":{},"settle_until":0})
 for i in range(6):
  var row = []
  for j in range(6):
   row.append({"status":"self" if i==j else "neutral","trust":50 if i!=j else 100})
  relations.append(row)
 # Five fictional rivals start at distinct, freely invented game sectors.
 var origins=[0]
 for point in [Vector2(14.5/64,4.5/40),Vector2(11.5/64,20.5/40),Vector2(48.5/64,31.5/40),Vector2(53.5/64,15.5/40),Vector2(30.5/64,31.5/40)]:
  origins.append(world.hit(Vector2(point.x*world.WIDTH,point.y*world.HEIGHT)))
 for i in range(1,6): establish(i,origins[i])
 dispatch("Choose any unoccupied sector to found your nation.")
func establish(n:int,id:int):
 if id<0 or id>=cells.size() or cells[id].owner!=-1: return false
 change_owner(id,n)
 cells[id].buildings=["industry"];facility_points[id]=true
 var hq_center=world.sectors[id].center
 cells[id].positions=[[hq_center.x,hq_center.y]]
 # Seed a compact contiguous patch, independent of player expansion.
 var queue=[id]
 var marked={id:true}
 for step in range(5):
  var next=[]
  for i in queue:
   for nb in world.sectors[i].neighbors:
    if not marked.has(nb) and cells[nb].owner==-1:
     marked[nb]=true;change_owner(nb,n);next.append(nb)
  queue=next
 factions[n].hq=id
 if n==0:
  founded=true
  dispatch(factions[n].name+" has been founded.")
 return true
func dispatch(message: String):
 events.push_front({"day":day,"text":message})
 if events.size()>100: events.pop_back()
func owned(n:int)->Array:
 if n>=0 and n<6:return owned_cache[n]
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
 if n<0 or n>=6:return []
 var out=[]
 for id in frontier_cache[n]:
  if owner==-2 or int(cells[id].owner)==owner:out.append(id)
 return out
func building_count(n:int,kind:String)->int:
 var total=0
 for i in facility_points:
  if int(cells[i].owner)==n:total+=cells[i].buildings.count(kind)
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
func troop_capacity(n:int)->int:
 return 3000+roundi(settled_area(n)/DENSITY_SCALE*65)+building_count(n,"civic")*BUILDINGS.civic.capacity+building_count(n,"guard")*BUILDINGS.guard.capacity
func troop_regen(n:int)->int:
 return 180+roundi(settled_area(n)/DENSITY_SCALE*3)+building_count(n,"civic")*BUILDINGS.civic.recruit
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
 var funds=12+settled_area(n)/DENSITY_SCALE/8.0+building_count(n,"industry")*BUILDINGS.industry.cash+v.tech.industry*3
 var research=1+building_count(n,"lab")*BUILDINGS.lab.research+v.tech.science*2
 var influence=1+territory.size()/AREA_UNIT/3+building_count(n,"civic")*BUILDINGS.civic.influence+v.tech.admin
 for r in relations[n]:
  if r.status=="accord":funds+=5;influence+=1
 var scale=1.0 if n==0 else [0.85,1.0,1.18][difficulty]
 return {"funds":roundi(funds*scale),"influence":roundi(influence*scale),"research":roundi(research*scale)}
func can_pay(n:int,money:int,inf:int=0,rs:int=0)->bool:
 var f=factions[n]
 return f.funds>=money and f.influence>=inf and f.research>=rs
func pay(n:int,money:int,inf:int=0,rs:int=0)->bool:
 if not can_pay(n,money,inf,rs):return false
 factions[n].funds-=money; factions[n].influence-=inf; factions[n].research-=rs
 return true
func claim_price(n:int)->Vector2i:
 return Vector2i(1 if factions[n].tech.admin>=2 else 2,0)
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
func neutral_soldier_cost(n:int)->int:return NEUTRAL_COST-(1 if int(factions[n].tech.admin)>=2 else 0)
func start_front(n:int,target:int,fraction:int)->bool:
 if n==0:order_error=""
 if not founded or not ending.is_empty() or target<0 or target>=cells.size():return reject_order(n,"Found your nation and select a valid area.")
 var enemy=int(cells[target].owner)
 if enemy==n:return reject_order(n,"You already control this land.")
 if enemy>=0:
  if day<=OPENING_TRUCE:return reject_order(n,"Opening truce: conflicts unlock on day %d." % (OPENING_TRUCE+1))
  if relations[n][enemy].status=="accord":return reject_order(n,"This nation has an accord with you.")
  if relations[n][enemy].status!="war" and not can_pay(n,0,14):return reject_order(n,"Declaring conflict needs 14 influence.")
 var anchor=select_anchor(n,target,enemy)
 if anchor<0:return reject_order(n,"No connected frontier reaches this area.")
 var existing=fronts.filter(func(f):return int(f.owner)==n)
 var same=existing.filter(func(f):return int(f.target)==target and int(f.enemy)==enemy)
 if same.is_empty() and existing.size()>=MAX_FRONTS:return reject_order(n,"Four operations are active. Recall one to start another.")
 var troops=mini(available_troops(n),roundi(available_troops(n)*clampi(fraction,10,100)/100.0))
 if troops<neutral_soldier_cost(n)*3:return reject_order(n,"Not enough available soldiers. Recruit more or increase commitment.")
 if enemy>=0 and relations[n][enemy].status!="war" and not conflict(n,enemy):return reject_order(n,"Conflict is not available.")
 factions[n].troops-=troops
 if not same.is_empty():
  same[0].troops+=troops
 else:
  fronts.append({"id":next_front_id,"owner":n,"target":target,"enemy":enemy,"troops":troops,"anchor":anchor,"last":anchor,"progress":0})
  next_front_id+=1
 if n==0:
  expansion_message="Committed %d soldiers · %s" % [troops,"territory expansion" if enemy<0 else "border operation"]
  dispatch(expansion_message)
 sync_expansion_marker()
 return true
func begin_expansion(id:int)->bool:return start_front(0,id,commit_percent)
func wave_candidates(f:Dictionary,budget:int)->Array:
 # A click sets the direction of a LOCAL spreading wave, not a shortest path.
 # Every pulse selects a band of frontier points before claiming any of them,
 # preventing a single chain of instantly claimed neighboring points.
 var n=int(f.owner);var enemy=int(f.enemy);var anchor=int(f.anchor)
 var origin_pos=world.sectors[anchor].center
 var aim:Vector2=world.sectors[int(f.target)].center-origin_pos
 var direction=aim.normalized()
 var spacing=world.WIDTH/world.COLS
 var radius=(9.0+sqrt(float(maxi(0,int(f.progress))))*1.75)*spacing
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
  var land=maxf(1.0,owned(enemy).size()/2.25)
  cost=clampi(roundi((12+float(defender)/land*0.46+strength(enemy,id)*5)/2.25),8,38)
  if int(f.troops)<cost:return false
  factions[enemy].troops=maxi(0,defender-roundi(cost*0.55))
  cells[id].settle_until=day+4
  cells[id].job={};cells[id].contest={}
  if n==0:stats.contests+=1
 else:
  if int(f.troops)<cost:return false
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
  var steps=mini(budget*3,3+int(f.troops)/90)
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
 if kind=="program" and int(factions[n].tech.deterrence)<1:return "Requires Strategic Program research level 1."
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
 if not c.buildings.is_empty():return "This spot already has a building."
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
func tech_price(n:int,kind:String)->int:
 return 32*(factions[n].tech[kind]+1)+(12 if kind=="deterrence" else 0)
func research(n:int,kind:String)->bool:
 var f=factions[n]
 if not f.tech.has(kind) or f.tech[kind]>=3 or not pay(n,0,0,tech_price(n,kind)):return false
 f.tech[kind]+=1;f.actions+=1
 if kind=="accord": tension=maxf(0,tension-5)
 if n==0:stats.research+=1
 return true
func set_rel(n:int,m:int,status:String,trust:int):
 var r={"status":status,"trust":clampi(trust,0,100)}
 relations[n][m]=r;relations[m][n]=r.duplicate()
func talk(n:int,m:int)->bool:
 if n==m or relations[n][m].status=="war" or not pay(n,0,12):return false
 set_rel(n,m,relations[n][m].status,relations[n][m].trust+12)
 return true
func offer_accord(n:int)->bool:
 if n<=0 or n>=6 or relations[n][0].status!="neutral" or offers.has(n) or not can_pay(n,0,22):return false
 offers[n]=day+6;dispatch(factions[n].name+" offers your government an accord.");return true
func answer_offer(n:int,accept:bool)->bool:
 if not offers.has(n):return false
 offers.erase(n)
 if not accept:
  set_rel(0,n,relations[0][n].status,maxi(25,int(relations[0][n].trust)-12))
  dispatch("Your government declined "+factions[n].name+"'s offer.");return true
 return accord(n,0)
func accord(n:int,m:int)->bool:
 if n==m or relations[n][m].status!="neutral" or relations[n][m].trust<62 or not pay(n,0,22):return false
 if n==0:offers.erase(m)
 if m==0:offers.erase(n)
 set_rel(n,m,"accord",82);tension=maxf(0,tension-4)
 if n==0 or m==0:stats.accords+=1
 dispatch("%s and %s signed an accord." % [factions[n].name,factions[m].name]);return true
func conflict(n:int,m:int)->bool:
 if n==m or relations[n][m].status!="neutral" or not pay(n,0,14):return false
 if n==0:offers.erase(m)
 if m==0:offers.erase(n)
 set_rel(n,m,"war",10);tension=minf(100,tension+7)
 dispatch("%s entered a conflict with %s." % [factions[n].name,factions[m].name]);return true
func ceasefire(n:int,m:int)->bool:
 if n==m or relations[n][m].status!="war" or not pay(n,0,20):return false
 set_rel(n,m,"neutral",45);tension=maxf(0,tension-6)
 for f in fronts.duplicate():
  if (int(f.owner)==n and int(f.enemy)==m) or (int(f.owner)==m and int(f.enemy)==n):recall_front(int(f.id),"Ceasefire")
 for c in cells:
  if not c.contest.is_empty() and ((c.owner==n and c.contest.attacker==m) or (c.owner==m and c.contest.attacker==n)):c.contest={}
 dispatch("A regional ceasefire was agreed.");return true
func strength(n:int,id:int)->int:
 var bonus=cells[id].buildings.count("guard")*BUILDINGS.guard.defense
 for nb in world.sectors[id].neighbors:
  if int(cells[nb].owner)==n:bonus+=cells[nb].buildings.count("guard")*BUILDINGS.guard.adjacent_defense
 return 1+bonus+factions[n].tech.defense
func contest(n:int,id:int)->bool:
 if id<0 or id>=cells.size() or int(cells[id].owner)<0:return reject_order(n,"Choose rival territory.")
 return start_front(n,id,commit_percent if n==0 else 45)
func project(n:int)->bool:
 var f=factions[n]
 if f.project_end>0 or f.tech.deterrence<1 or building_count(n,"program")==0 or f.stock>=5 or not pay(n,90,0,24):return false
 f.project_end=day+3
 if n==0:stats.projects+=1
 dispatch(f.name+" commissioned a strategic project.")
 return true
func strategic_challenge(n:int,m:int)->bool:
 # Purely abstract faction-to-faction crisis interaction; no geographic targets.
 var f=factions[n]
 if n==m or f.stock<=0 or relations[n][m].status!="war" or not pay(n,0,15):return false
 f.stock-=1
 var shield=building_count(m,"shield")
 var effect=maxi(10,60-shield*BUILDINGS.shield.mitigation)
 factions[m].funds=maxi(0,factions[m].funds-effect)
 factions[m].stability=maxf(0,factions[m].stability-(3 if shield>0 else 8))
 tension=minf(100,tension+12)
 dispatch("%s challenged %s; regional escalation surged." % [f.name,factions[m].name]);return true
func mediate(n:int)->bool:
 if not pay(n,0,30):return false
 tension=maxf(0,tension-9);dispatch(factions[n].name+" sponsored crisis talks.");return true
func ai(n:int):
 var v=factions[n]
 var land=owned(n)
 if land.is_empty():return
 var neutral=border(n,-1)
 var types= ["industry","lab","civic","guard","shield","program"]
 var choices=[]
 if not neutral.is_empty() and available_troops(n)>350 and fronts.filter(func(f):return int(f.owner)==n and int(f.enemy)==-1).size()<2:
  var target=int(neutral[rng.randi_range(0,neutral.size()-1)])
  var visited={target:true}
  for step in range(18 if difficulty==0 else 28 if difficulty==1 else 38):
   var options=world.sectors[target].neighbors.filter(func(id):return int(cells[id].owner)==-1 and not visited.has(id))
   if options.is_empty():break
   target=int(options[rng.randi_range(0,options.size()-1)]);visited[target]=true
  choices.append({"w":88 if land.size()<810 else 64,"kind":"claim","id":target})
 var available=land.filter(func(id):return cells[id].job.is_empty() and cells[id].buildings.is_empty() and int(cells[id].settle_until)<=day)
 for kind in types:
  if available.is_empty() or (kind=="program" and v.tech.deterrence<1) or not can_pay(n,build_cost(n,kind)):continue
  var weight=36
  if kind=="industry" and building_count(n,kind)<3:weight=78 if n==2 else 61
  if kind=="lab" and building_count(n,kind)<2:weight=75 if n==4 else 59
  if kind=="civic" and building_count(n,kind)<2:weight=64
  if kind=="program" and building_count(n,kind)==0:weight=79 if n==1 else 55
  if kind=="shield":weight=45+int(tension/4)
  if kind=="guard":weight=50 if n==1 else 32
  choices.append({"w":weight,"kind":"build","id":available[rng.randi_range(0,available.size()-1)],"building":kind})
 for t in TECH:
  var k=t[1]
  if v.tech[k]<3 and can_pay(n,0,0,tech_price(n,k)):
   choices.append({"w":64 if n==4 or (n==1 and k=="deterrence") else 48,"kind":"research","id":k})
 for m in range(6):
  if m==n or owned(m).is_empty():continue
  var r=relations[n][m]
  if r.status=="neutral":
   if r.trust>=62 and can_pay(n,0,22) and (m!=0 or not offers.has(n)):choices.append({"w":70 if n==5 else 43,"kind":"accord","id":m})
   elif can_pay(n,0,12):choices.append({"w":65 if n==5 else 36,"kind":"talk","id":m})
   if n in [1,3] and day>OPENING_TRUCE and not border(n,m).is_empty() and tension<64 and available_troops(n)>450 and can_pay(n,0,14):choices.append({"w":90 if neutral.is_empty() else 56,"kind":"war","id":m})
  if r.status=="war":
   if tension>66 and can_pay(n,0,20):choices.append({"w":85,"kind":"peace","id":m})
   if available_troops(n)>350 and fronts.filter(func(f):return int(f.owner)==n and int(f.enemy)==m).is_empty():
    var candidates=border(n,m)
    if not candidates.is_empty():choices.append({"w":82,"kind":"contest","id":candidates[rng.randi_range(0,candidates.size()-1)]})
   if v.stock>0 and tension<70 and can_pay(n,0,15):choices.append({"w":72,"kind":"challenge","id":m})
 if v.stock<3 and v.project_end==0 and building_count(n,"program")>0 and can_pay(n,90,0,24):choices.append({"w":72 if n==1 else 55,"kind":"project","id":0})
 if tension>75 and can_pay(n,0,30):choices.append({"w":95,"kind":"mediate","id":0})
 for c in choices:c.w+=rng.randi_range(0,14)
 choices.sort_custom(func(a,b):return a.w>b.w)
 if choices.is_empty():return
 var c=choices[0]
 match c.kind:
  "claim":start_front(n,c.id,[25,36,48][difficulty])
  "build":build(n,c.id,c.building)
  "research":research(n,c.id)
  "accord":
   if int(c.id)==0:offer_accord(n)
   else:accord(n,c.id)
  "talk":talk(n,c.id)
  "war":
   var candidates=border(n,int(c.id))
   if not candidates.is_empty():start_front(n,int(candidates[rng.randi_range(0,candidates.size()-1)]),45)
  "peace":ceasefire(n,c.id)
  "contest":
   var enemy=int(cells[c.id].owner);var target=int(c.id)
   var seen={target:true}
   for step in range(9):
    var options=world.sectors[target].neighbors.filter(func(id):return int(cells[id].owner)==enemy and not seen.has(id))
    if options.is_empty():break
    target=int(options[rng.randi_range(0,options.size()-1)]);seen[target]=true
   start_front(n,target,45)
  "challenge":strategic_challenge(n,c.id)
  "project":project(n)
  "mediate":mediate(n)
 v.actions+=1
func score(n:int)->int:
 var f=factions[n]
 return int(owned(n).size()*10/AREA_UNIT)+f.stock*7+building_count(n,"industry")*5+int(f.stability/3)+int(f.funds/30)+relations[n].filter(func(r):return r.status=="accord").size()*22
func check_end():
 if not founded:return
 if tension>=100:ending="Mutual collapse"
 elif owned(0).is_empty():ending="Government in exile"
 elif not sandbox and territory_percent(0)>=50.0:ending="Regional leadership"
 elif not sandbox and day>=35 and relations[0].filter(func(r):return r.status=="accord").size()>=3 and factions[0].tech.accord>=2 and tension<25:ending="The new accord"
 elif not sandbox and day>=CAMPAIGN_LIMIT:
  ending="Regional leadership" if score(0)>=range(1,6).map(func(i):return score(i)).max() else "A divided region"
func recruit_step(day_fraction:float):
 if not founded or not ending.is_empty():return
 for n in range(6):
  if owned(n).is_empty():continue
  var room=maxi(0,troop_capacity(n)-total_soldiers(n))
  if room==0:
   recruit_credit[n]=0.0;continue
  var credit=float(recruit_credit[n])+troop_regen(n)*day_fraction
  var gained=mini(room,int(credit))
  factions[n].troops+=gained
  recruit_credit[n]=credit-gained if gained<room else 0.0
func tick(recruit_daily:bool=true):
 if not founded or not ending.is_empty():return
 day+=1;settle_expired()
 if recruit_daily:recruit_step(1.0)
 for n in offers.keys():
  if int(offers[n])<=day:offers.erase(n)
 for n in range(6):
  if owned(n).is_empty():continue
  var f=factions[n];var inc=income(n)
  for k in inc:f[k]=mini(30000,int(f[k])+inc[k])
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
  if c.buildings.is_empty() and c.job.is_empty() and c.contest.is_empty():facility_points.erase(id)
 for n in range(1,6):
  if (day+n)%[3,2,1][difficulty]==0:ai(n)
 var conflicts=0;var accords=0;var stocks=0
 for i in range(6):
  stocks+=factions[i].stock
  for j in range(i+1,6):
   if relations[i][j].status=="war":conflicts+=1
   if relations[i][j].status=="accord":accords+=1
 tension=clampf(tension+conflicts*.15+stocks*.025-accords*.08-.12,0,100)
 check_end()
 if ending.is_empty() and not sandbox and pending_story<0 and story_index<STORY.size() and day>=STORY[story_index].day:
  pending_story=story_index;dispatch("New archive dispatch: "+STORY[story_index].title)
func decide(choice:int):
 if pending_story<0:return
 var f=factions[0]
 if choice==0:f.influence+=30;tension=maxf(0,tension-7)
 else:f.research+=40;tension=minf(100,tension+3)
 story_choices.append({"day":day,"decision":"Published records" if choice==0 else "Retained records","title":STORY[pending_story].title})
 story_index+=1;pending_story=-1;check_end()
func snapshot()->Dictionary:
 return {"version":"0.4","grid_cols":world.COLS,"grid_rows":world.ROWS,"day":day,"tension":tension,"founded":founded,"difficulty":difficulty,"sandbox":sandbox,"ending":ending,"factions":factions,"cells":cells,"relations":relations,"events":events,"stats":stats,"story_index":story_index,"pending_story":pending_story,"story_choices":story_choices,"rng_state":str(rng.state),"fronts":fronts,"next_front_id":next_front_id,"commit_percent":commit_percent,"offers":offers,"recruit_credit":recruit_credit}
func migrated_id(id:int,old_cols:int,old_rows:int)->int:
 if id<0 or id>=old_cols*old_rows:return -1
 var col=id%old_cols;var row=id/old_cols
 return world.hit(Vector2((float(col)+0.5)/old_cols*world.WIDTH,(float(row)+0.5)/old_rows*world.HEIGHT))
func restore(data:Dictionary)->bool:
 if data.get("version","") not in ["0.3","0.4"] or not data.has_all(["day","tension","factions","cells","relations","events","stats","story_index","pending_story","story_choices","rng_state","founded","difficulty","sandbox","ending"]):return false
 var old_cols=int(data.get("grid_cols",64));var old_rows=int(data.get("grid_rows",40))
 if not ((old_cols==64 and old_rows==40) or (old_cols==96 and old_rows==60) or (old_cols==world.COLS and old_rows==world.ROWS)):return false
 if not data.factions is Array or data.factions.size()!=6 or not data.cells is Array or data.cells.size()!=old_cols*old_rows or not data.relations is Array or data.relations.size()!=6:return false
 for f in data.factions:
  if not f is Dictionary or not f.has_all(["name","color","tech","funds","influence","research","stability","stock","project_end","hq","actions","trait"]):return false
 for c in data.cells:
  if not c is Dictionary or not c.has_all(["owner","buildings","positions","job","contest"]):return false
 day=int(data.day);tension=float(data.tension);founded=data.founded;difficulty=int(data.difficulty);sandbox=data.sandbox;ending=data.ending
 factions=data.factions;relations=data.relations;events=data.events;stats=data.stats;story_index=int(data.story_index);pending_story=int(data.pending_story);story_choices=data.story_choices
 var legacy=old_cols!=world.COLS
 if legacy:
  cells=[]
  for row in range(world.ROWS):
   for col in range(world.COLS):
    var old_id=mini(old_rows-1,int((row+0.5)*old_rows/world.ROWS))*old_cols+mini(old_cols-1,int((col+0.5)*old_cols/world.COLS))
    var source=data.cells[old_id]
    cells.append({"owner":int(source.owner),"buildings":[],"positions":[],"job":{},"contest":{},"settle_until":int(source.get("settle_until",0))})
  # Reproject structures independently of sampled ownership.
  for old_id in range(data.cells.size()):
   var source=data.cells[old_id]
   var at=migrated_id(old_id,old_cols,old_rows)
   for i in range(source.buildings.size()):
    var pos=source.positions[i] if i<source.positions.size() else [world.sectors[at].center.x,world.sectors[at].center.y]
    var scaled=Vector2(float(pos[0]),float(pos[1])*world.HEIGHT/(682.0 if old_cols==64 else 670.0))
    var here=world.hit(scaled)
    if here<0 or int(cells[here].owner)!=int(source.owner):here=at;scaled=world.sectors[here].center
    cells[here].owner=int(source.owner);cells[here].buildings.append(source.buildings[i]);cells[here].positions.append([scaled.x,scaled.y])
   if not source.job.is_empty():
    var j=source.job.duplicate(true);var pos=j.position
    var scaled=Vector2(float(pos[0]),float(pos[1])*world.HEIGHT/(682.0 if old_cols==64 else 670.0));var here=world.hit(scaled)
    if here<0 or int(cells[here].owner)!=int(source.owner):here=at;scaled=world.sectors[here].center
    j.position=[scaled.x,scaled.y];cells[here].job=j
   if not source.contest.is_empty():cells[at].contest=source.contest
  for f in factions:f.hq=migrated_id(int(f.hq),old_cols,old_rows)
 else:
  cells=data.cells
 for c in cells:
  c.owner=int(c.owner);c.settle_until=int(c.get("settle_until",0))
 for f in factions:f.troops=int(f.get("troops",2200))
 rng.state=int(data.rng_state)
 rebuild_ownership();recruit_credit=[0.0,0.0,0.0,0.0,0.0,0.0]
 var saved_credit=data.get("recruit_credit",[])
 if saved_credit is Array and saved_credit.size()==6:
  for n in range(6):recruit_credit[n]=clampf(float(saved_credit[n]),0.0,0.999999)
 fronts=[];offers={};next_front_id=1;commit_percent=clampi(int(data.get("commit_percent",35)),10,100)
 for f in data.get("fronts",[]):
  if f is Dictionary and f.has_all(["id","owner","target","enemy","troops","last","progress"]) and int(f.owner) in range(6) and int(f.target) in range(old_cols*old_rows) and int(f.enemy) in range(-1,6) and int(f.troops)>=0:
   for k in ["id","owner","target","enemy","troops","last","progress"]:f[k]=int(f[k])
   f.anchor=int(f.get("anchor",f.last if f.last>=0 else f.target))
   if legacy:
    for k in ["target","last","anchor"]:f[k]=migrated_id(int(f[k]),old_cols,old_rows)
    f.progress=roundi(f.progress*float(world.COLS*world.ROWS)/(old_cols*old_rows))
   if f.anchor<0 or f.anchor>=cells.size():f.anchor=f.target
   fronts.append(f);next_front_id=maxi(next_front_id,int(f.id)+1)
 for k in data.get("offers",{}):
  if int(k) in range(1,6):offers[int(k)]=int(data.offers[k])
 next_front_id=maxi(next_front_id,int(data.get("next_front_id",1)));sync_expansion_marker();expansion_message=""
 return true
