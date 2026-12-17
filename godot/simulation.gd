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
const BUILDINGS = {
 "industry":{"name":"Industry","icon":"I","cost":65,"days":2,"detail":"+5 funds / day"},
 "lab":{"name":"Laboratory","icon":"R","cost":75,"days":3,"detail":"+3 research / day"},
 "civic":{"name":"Civic hub","icon":"C","cost":55,"days":2,"detail":"+2 influence / day"},
 "guard":{"name":"Garrison","icon":"G","cost":60,"days":2,"detail":"+2 sector strength"},
 "shield":{"name":"Shield network","icon":"S","cost":95,"days":3,"detail":"Absorbs rival strategic pressure"},
 "program":{"name":"Deterrence bureau","icon":"D","cost":110,"days":3,"detail":"Enables abstract strategic projects"}
}
const TECH = [
 ["Infrastructure","industry","More funds per day"],
 ["Civic administration","admin","Cheaper territorial claims"],
 ["Research network","science","More research per day"],
 ["Civil resilience","defense","Increased sector strength"],
 ["Strategic program","deterrence","Unlocks deterrence bureau"],
 ["Accord protocols","accord","Reduces escalation on research"]
]
const STORY = [
 {"day":8,"title":"The first charter","body":"The emergency regional assembly has asked your new faction to publish its founding charter. Will you share it openly or prioritize research?"},
 {"day":22,"title":"The disputed archive","body":"A disputed collection of fictional pre-collapse records has surfaced. The other governments demand independent access."},
 {"day":42,"title":"The final accord","body":"The old council left a warning: every government had a chance to avoid collapse. Your advisers ask for a new regional accord."}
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
var expansion_target=-1
var expansion_message=""
const AREA_UNIT=16.0
const TARGET_RADIUS=3
func change_owner(id:int,n:int):
 var old=int(cells[id].owner)
 if old==n:return
 if old>=0:owned_cache[old].erase(id)
 cells[id].owner=n
 if n>=0:owned_cache[n].append(id)
 territory_revision+=1
func territory_percent(n:int)->float:
 return owned(n).size()*100.0/cells.size()
func rebuild_ownership():
 owned_cache=[[],[],[],[],[],[]]
 for id in range(cells.size()):
  var n=int(cells[id].owner)
  if n>=0 and n<6:owned_cache[n].append(id)
 territory_revision+=1
func reset(name_text: String, color_text: String, level: int, is_sandbox: bool, seed_number: int = 12345):
 seed_value = seed_number
 rng.seed = seed_number
 day = 1; tension = 6; difficulty = level; founded = false; sandbox = is_sandbox; ending = ""; pending_story = -1; story_index=0;story_choices.clear()
 stats = {"claims":0,"builds":0,"research":0,"contests":0,"accords":0,"projects":0}
 events.clear(); factions.clear(); cells.clear(); relations.clear()
 owned_cache=[[],[],[],[],[],[]];expansion_target=-1;expansion_message="";territory_revision+=1
 for f in FACTIONS:
  factions.append({"name":f.name,"color":f.color,"trait":f.trait,"funds":250,"influence":68,"research":32,"stability":76.0,"tech":{"industry":0,"admin":0,"science":0,"defense":0,"deterrence":0,"accord":0},"stock":0,"project_end":0,"hq":-1,"actions":0})
 factions[0].name=name_text.strip_edges().left(32) if not name_text.strip_edges().is_empty() else "Your Republic"
 factions[0].color=color_text
 factions[2].tech.industry=1
 factions[4].research=48
 for _i in world.sectors.size():
  cells.append({"owner":-1,"buildings":[],"positions":[],"job":{},"contest":{}})
 for i in range(6):
  var row = []
  for j in range(6):
   row.append({"status":"self" if i==j else "neutral","trust":50 if i!=j else 100})
  relations.append(row)
 # Five fictional rivals start at distinct, freely invented game sectors.
 var origins = [0,4*64+14,20*64+11,31*64+48,15*64+53,31*64+30]
 for i in range(1,6): establish(i,origins[i])
 dispatch("Choose any unoccupied sector to found your nation.")
func establish(n:int,id:int):
 if id<0 or id>=cells.size() or cells[id].owner!=-1: return false
 change_owner(id,n)
 cells[id].buildings=["industry"]
 var hq_center=world.sectors[id].center
 cells[id].positions=[[hq_center.x,hq_center.y]]
 # Seed a compact contiguous patch, independent of player expansion.
 var queue=[id]
 var marked={id:true}
 for step in range(2):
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
 var seen={}
 var out=[]
 for i in owned(n):
  for j in world.sectors[i].neighbors:
   if cells[j].owner!=n and (owner==-2 or cells[j].owner==owner) and not seen.has(j):
    seen[j]=true;out.append(j)
 return out
func building_count(n:int,kind:String)->int:
 var total=0
 for i in owned(n):total+=cells[i].buildings.count(kind)
 return total
func income(n:int)->Dictionary:
 var v=factions[n]
 var territory=owned(n)
 var funds=3+territory.size()*2/AREA_UNIT+building_count(n,"industry")*5+v.tech.industry*3
 var research=1+building_count(n,"lab")*3+v.tech.science*2
 var influence=1+territory.size()/AREA_UNIT/3+building_count(n,"civic")*2+v.tech.admin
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
func begin_expansion(id:int)->bool:
 if not founded or not ending.is_empty() or id<0 or id>=cells.size() or cells[id].owner!=-1:return false
 expansion_target=id;expansion_message="Growing toward destination"
 dispatch(factions[0].name+" set a territorial expansion destination.")
 return true
func cancel_expansion():
 expansion_target=-1;expansion_message=""
func route_distance(n:int,target:int)->PackedInt32Array:
 # Connectivity search across neutral/owned fictional simulation points.
 var d=PackedInt32Array();d.resize(cells.size());d.fill(-1)
 if target<0 or target>=cells.size() or (cells[target].owner!=-1 and cells[target].owner!=n):return d
 var q=PackedInt32Array([target]);d[target]=0;var head=0
 while head<q.size():
  var i=q[head];head+=1
  for nb in world.sectors[i].neighbors:
   if d[nb]<0 and cells[nb].owner in [-1,n]:
    d[nb]=d[i]+1;q.append(nb)
 return d
func grow_toward(n:int,target:int,budget:int,field:PackedInt32Array=PackedInt32Array())->int:
 if budget<=0 or target<0 or target>=cells.size() or cells[target].owner not in [-1,n]:return 0
 if field.is_empty():field=route_distance(n,target)
 var grown=0
 for step in range(budget):
  var best=-1
  var best_score=INF
  for id in border(n,-1):
   if field[id]<0:continue
   # A broad front beats a one-cell-wide path. Favor connected, compact growth.
   var friends=0
   for nb in world.sectors[id].neighbors:
    if cells[nb].owner==n:friends+=1
   var score_value=float(field[id])-friends*2.5
   if score_value<best_score:best_score=score_value;best=id
  if best<0 or not claim(n,best,false):break
  grown+=1
 return grown
func expansion_step(budget:int=3)->int:
 if expansion_target<0 or not founded or not ending.is_empty():return 0
 if cells[expansion_target].owner not in [-1,0]:
  cancel_expansion();expansion_message="Destination became occupied";return 0
 if cells[expansion_target].owner==0:
  cancel_expansion();expansion_message="Destination reached";dispatch("Expansion destination reached.");return 0
 var field=route_distance(0,expansion_target)
 var reachable=false
 for id in border(0,-1):
  if field[id]>=0:reachable=true;break
 if not reachable:
  cancel_expansion();expansion_message="No connected route to destination";return 0
 if not can_pay(0,claim_price(0).x):
  expansion_message="Waiting for funds";return 0
 var grown=grow_toward(0,expansion_target,budget,field)
 expansion_message="Growing toward destination"
 if cells[expansion_target].owner==0:
  cancel_expansion();expansion_message="Destination reached";dispatch("Expansion destination reached.")
 return grown
func can_build(n:int,id:int,kind:String)->bool:
 if id<0 or id>=cells.size() or not BUILDINGS.has(kind):return false
 var c=cells[id]
 return c.owner==n and c.job.is_empty() and c.buildings.is_empty() and (kind!="program" or factions[n].tech.deterrence>=1) and can_pay(n,BUILDINGS[kind].cost)
func build(n:int,id:int,kind:String,position:Vector2=Vector2.INF)->bool:
 if not can_build(n,id,kind):return false
 var b=BUILDINGS[kind]
 pay(n,b.cost)
 var pos=position if position.is_finite() and world.hit(position)==id else world.sectors[id].center
 cells[id].job={"kind":kind,"end":day+b.days,"owner":n,"position":[pos.x,pos.y]}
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
func accord(n:int,m:int)->bool:
 if n==m or relations[n][m].status!="neutral" or relations[n][m].trust<62 or not pay(n,0,22):return false
 set_rel(n,m,"accord",82);tension=maxf(0,tension-4)
 if n==0 or m==0:stats.accords+=1
 dispatch("%s and %s signed an accord." % [factions[n].name,factions[m].name]);return true
func conflict(n:int,m:int)->bool:
 if n==m or relations[n][m].status!="neutral" or not pay(n,0,14):return false
 set_rel(n,m,"war",10);tension=minf(100,tension+7)
 dispatch("%s entered a conflict with %s." % [factions[n].name,factions[m].name]);return true
func ceasefire(n:int,m:int)->bool:
 if n==m or relations[n][m].status!="war" or not pay(n,0,20):return false
 set_rel(n,m,"neutral",45);tension=maxf(0,tension-6)
 for c in cells:
  if not c.contest.is_empty() and ((c.owner==n and c.contest.attacker==m) or (c.owner==m and c.contest.attacker==n)):c.contest={}
 dispatch("A regional ceasefire was agreed.");return true
func strength(n:int,id:int)->int:
 return 1+cells[id].buildings.count("guard")*2+factions[n].tech.defense
func contest(n:int,id:int)->bool:
 if id<0 or id>=cells.size():return false
 var c=cells[id]
 if c.owner<0 or c.owner==n or not adjacent(n,id) or not c.contest.is_empty() or relations[n][c.owner].status!="war" or not pay(n,40,8):return false
 c.contest={"attacker":n,"end":day+2}
 tension=minf(100,tension+1.8)
 if n==0:stats.contests+=1
 dispatch("%s is contesting a fictional sector." % factions[n].name)
 return true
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
 var effect=maxi(10,60-shield*18)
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
 if not neutral.is_empty():
  var price=claim_price(n)
  if can_pay(n,price.x,price.y):
   choices.append({"w":78 if land.size()<160 else 55,"kind":"claim","id":neutral[rng.randi_range(0,neutral.size()-1)]})
 for kind in types:
  var available=land.filter(func(id):return can_build(n,id,kind))
  if available.is_empty():continue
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
   if r.trust>=62 and can_pay(n,0,22):choices.append({"w":70 if n==5 else 43,"kind":"accord","id":m})
   elif can_pay(n,0,12):choices.append({"w":65 if n==5 else 36,"kind":"talk","id":m})
   if n in [1,3] and day>12 and not border(n,m).is_empty() and tension<64 and can_pay(n,0,14):choices.append({"w":78 if neutral.is_empty() else 49,"kind":"war","id":m})
  if r.status=="war":
   if tension>66 and can_pay(n,0,20):choices.append({"w":85,"kind":"peace","id":m})
   for id in border(n,m):
    if cells[id].contest.is_empty() and can_pay(n,40,8):choices.append({"w":65,"kind":"contest","id":id})
   if v.stock>0 and tension<70 and can_pay(n,0,15):choices.append({"w":72,"kind":"challenge","id":m})
 if v.stock<3 and v.project_end==0 and building_count(n,"program")>0 and can_pay(n,90,0,24):choices.append({"w":72 if n==1 else 55,"kind":"project","id":0})
 if tension>75 and can_pay(n,0,30):choices.append({"w":95,"kind":"mediate","id":0})
 for c in choices:c.w+=rng.randi_range(0,14)
 choices.sort_custom(func(a,b):return a.w>b.w)
 if choices.is_empty():return
 var c=choices[0]
 match c.kind:
  "claim":grow_toward(n,c.id,10 if difficulty==0 else 16 if difficulty==1 else 20)
  "build":build(n,c.id,c.building)
  "research":research(n,c.id)
  "accord":accord(n,c.id)
  "talk":talk(n,c.id)
  "war":conflict(n,c.id)
  "peace":ceasefire(n,c.id)
  "contest":contest(n,c.id)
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
 elif not sandbox and territory_percent(0)>=34.4:ending="Regional leadership"
 elif not sandbox and day>=35 and relations[0].filter(func(r):return r.status=="accord").size()>=3 and factions[0].tech.accord>=2 and tension<25:ending="The new accord"
 elif not sandbox and day>=75:
  ending="Regional leadership" if score(0)>=range(1,6).map(func(i):return score(i)).max() else "A divided region"
func tick():
 if not founded or not ending.is_empty() or pending_story!=-1:return
 day+=1
 for n in range(6):
  if owned(n).is_empty():continue
  var f=factions[n];var inc=income(n)
  for k in inc:f[k]=mini(30000,int(f[k])+inc[k])
  if f.project_end>0 and day>=f.project_end:
   f.project_end=0;f.stock+=1;tension=minf(100,tension+3);dispatch(f.name+" added a strategic reserve.")
 for id in range(cells.size()):
  var c=cells[id]
  if not c.job.is_empty() and day>=c.job.end:
   if c.owner==c.job.owner:c.buildings.append(c.job.kind);c.positions.append(c.job.position)
   c.job={}
  if not c.contest.is_empty() and day>=c.contest.end:
   var a=c.contest.attacker;var b=c.owner;c.contest={}
   if b>=0 and a!=b and adjacent(a,id) and relations[a][b].status=="war":
    var power=2+factions[a].tech.defense
    for nb in world.sectors[id].neighbors:
     if cells[nb].owner==a:power+=cells[nb].buildings.count("guard")
    if power+rng.randi_range(0,2)>=strength(b,id)+rng.randi_range(0,2):
     change_owner(id,a);c.job={};dispatch(factions[a].name+" secured a disputed sector.")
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
 if ending.is_empty() and not sandbox and story_index<STORY.size() and day>=STORY[story_index].day:pending_story=story_index
func decide(choice:int):
 if pending_story<0:return
 var f=factions[0]
 if choice==0:f.influence+=30;tension=maxf(0,tension-7)
 else:f.research+=40;tension=minf(100,tension+3)
 story_choices.append({"day":day,"decision":"Published records" if choice==0 else "Retained records","title":STORY[pending_story].title})
 story_index+=1;pending_story=-1;check_end()
func snapshot()->Dictionary:
 return {"version":"0.3","day":day,"tension":tension,"founded":founded,"difficulty":difficulty,"sandbox":sandbox,"ending":ending,"factions":factions,"cells":cells,"relations":relations,"events":events,"stats":stats,"story_index":story_index,"pending_story":pending_story,"story_choices":story_choices,"rng_state":str(rng.state),"expansion_target":expansion_target}
func restore(data:Dictionary)->bool:
 if data.get("version","")!="0.3" or not data.has_all(["day","tension","factions","cells","relations","events","stats","story_index","pending_story","story_choices","rng_state","founded","difficulty","sandbox","ending"]):return false
 if not data.factions is Array or data.factions.size()!=6 or not data.cells is Array or data.cells.size()!=world.sectors.size() or not data.relations is Array or data.relations.size()!=6:return false
 for f in data.factions:
  if not f is Dictionary or not f.has_all(["name","color","tech","funds","influence","research","stability","stock","project_end","hq","actions","trait"]):return false
 for c in data.cells:
  if not c is Dictionary or not c.has_all(["owner","buildings","positions","job","contest"]):return false
 day=int(data.day);tension=float(data.tension);founded=data.founded;difficulty=int(data.difficulty);sandbox=data.sandbox;ending=data.ending
 factions=data.factions;cells=data.cells;relations=data.relations;events=data.events;stats=data.stats;story_index=int(data.story_index);pending_story=int(data.pending_story);story_choices=data.story_choices
 for c in cells:c.owner=int(c.owner)
 rng.state=int(data.rng_state)
 rebuild_ownership();expansion_target=int(data.get("expansion_target",-1));expansion_message=""
 return true
