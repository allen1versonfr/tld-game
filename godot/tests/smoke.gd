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
 check(sim.cells.size()==194400,"194400 invisible ownership points over the wider region")
 check(sim.world.tribes.size()>=80 and sim.tribes.size()==sim.world.tribes.size(),"neutral land is split into local groups")
 check(sim.faction_count()==8 and sim.factions.map(func(f):return f.color).size()==8,"eight powers")
 var palette={}
 for f in sim.factions:palette[f.color]=true
 check(palette.size()==8,"distinct faction colors")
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
 var destination=3*sim.world.COLS+10
 check(sim.begin_expansion(destination),"set automatic expansion destination")
 for step in range(25):
  sim.expansion_step(3)
  if sim.expansion_target<0:break
 check(sim.owned(0).size()>before,"continuous growth")
 check(sim.cells[destination].owner==0,"wave reaches clicked direction without individual claims")
 sim.cancel_expansion()
 check(sim.expansion_target<0,"recall clears old expansion")
 sim.factions[0].funds=1000
 check(sim.build(0,1,"industry"),"start construction")
 check(not sim.build(0,1,"civic"),"reject simultaneous same-sector construction")
 check(not sim.can_build(0,2,"lab") and sim.build_issue(0,2,"program").contains("retired"),"retired facilities can't be built")
 for i in range(4):sim.tick()
 check(sim.cells[1].buildings.has("industry"),"construction completes")
 check(sim.pending_decision<0,"no decision in the first week")
 check(sim.conflict(0,1),"declare war without any extra resource")
 check(sim.ceasefire(0,1),"ceasefire")
 sim.factions[0].funds=1000
 var trust_before=int(sim.relations[0][1].trust)
 check(sim.send_aid(0,1) and int(sim.relations[0][1].trust)==trust_before+sim.AID_TRUST,"aid raises trust")
 check(int(sim.factions[0].funds)==1000-sim.AID_COST,"aid costs the listed dollars")
 sim.set_rel(0,1,"neutral",95)
 check(sim.propose_alliance(0,1) and sim.relations[0][1].status=="accord","alliance with a trusting nation")
 var restored=Sim.new()
 var saved=JSON.parse_string(JSON.stringify(sim.snapshot()))
 check(restored.restore(saved),"restore serialized save")
 check(restored.day==sim.day and restored.owned(0).size()==sim.owned(0).size(),"save roundtrip")
 restored.tick()
 restored=null
 for dif in range(4):
  for seed_number in range(2):
   var s=Sim.new();s.reset("Test","63c9b1",dif,false,seed_number+100);s.establish(0,0)
   for d in range(Sim.CAMPAIGN_LIMIT+5):
    if s.pending_decision>=0:s.answer_decision(d%2==0)
    if not s.ending.is_empty():break
    s.tick()
    for step in range(8):s.expansion_step(3)
   check(not s.ending.is_empty(),"campaign ends")
   check(s.factions[1].actions>0,"AI active")
   check(s.factions.slice(1).filter(func(f):return int(f.decision_index)>=3).size()>=4,"AI answers the same decisions")
   check(s.cells.filter(func(c):return c.owner>=0).size()>100,"AI expansion")
 # v0.9 shop items and new buildings.
 var ws=Sim.new();ws.reset("Shop test","63c9b1",1,true,57);ws.establish(0,0)
 check(Sim.WEAPON_ORDER.size()==8 and Sim.PLAYABLE_BUILDINGS.has("port") and Sim.PLAYABLE_BUILDINGS.has("airfield"),"eight shop items and the new buildings")
 check(ws.weapon_issue(0,"artillery").contains("Rocket Battery"),"artillery needs a Rocket Battery")
 check(ws.weapon_issue(0,"airstrike").contains("Airfield"),"air strike needs an Airfield")
 ws.factions[0].funds=100000
 var shop_troops=ws.total_soldiers(0);var reinforce_price=ws.weapon_cost(0,"reinforce")
 check(ws.use_weapon(0,"reinforce") and ws.total_soldiers(0)>shop_troops,"reinforcements add soldiers")
 check(ws.weapon_cost(0,"reinforce")>reinforce_price,"reinforcements get pricier")
 var rival_cell=-1
 for c in range(ws.cells.size()):
  if int(ws.cells[c].owner)==1 and int(ws.factions[1].hq)!=c:rival_cell=c;break
 check(rival_cell>=0,"rival land to aim at")
 ws.day=ws.OPENING_TRUCE+1
 check(ws.weapon_issue(0,"jammer",rival_cell).is_empty(),"jammer usable on a rival")
 check(ws.use_weapon(0,"jammer",rival_cell) and int(ws.factions[1].jammed_until)>ws.day,"jammer jams the rival")
 check(not ws.start_front(1,ws.border(1,-1)[0] if not ws.border(1,-1).is_empty() else 0,50),"jammed nations can't attack")
 var hq0=int(ws.factions[0].hq)
 ws.cells[hq0].buildings.append("battery")
 ws.facility_points[hq0]=true
 check(ws.building_count(0,"battery")>=1 and ws.weapon_issue(0,"artillery",rival_cell).is_empty(),"battery unlocks artillery")
 ws.factions[1].troops=5000
 var rival_before=int(ws.factions[1].troops)
 check(ws.use_weapon(0,"artillery",rival_cell) and int(ws.factions[1].troops)<rival_before,"artillery costs the target soldiers")
 check(ws.relations[0][1].status=="war","a strike starts a war")
 check(ws.intercept_chance(1,rival_cell)==0.0,"no air defense, no interception")
 ws.cells[rival_cell].buildings.append("airdefense")
 ws.facility_points[rival_cell]=true
 check(absf(ws.intercept_chance(1,rival_cell)-0.4)<0.01,"air defense can shoot strikes down")
 check(ws.weapon_issue(0,"kinetic",ws.cells.size()-1)!="","can't aim at empty land")
 var shop_save=Sim.new()
 check(shop_save.restore(JSON.parse_string(JSON.stringify(ws.snapshot()))) and int(shop_save.factions[0].weapon_uses.get("reinforce",0))==1,"shop use counts saved")
 shop_save=null
 var coast=-1;var inland=-1
 for c in range(0,ws.cells.size(),97):
  if coast<0 and ws.world.near_water(c,2.5):coast=c
  if inland<0 and not ws.world.near_water(c,6.0):inland=c
 check(coast>=0 and inland>=0,"some land is by the water and some is not")
 var ftest=Sim.new();ftest.reset("Front test","63c9b1",1,true,31);ftest.establish(0,0)
 var money=int(ftest.factions[0].funds)
 var reserve=ftest.available_troops(0)
 check(ftest.start_front(0,10,35),"commit troops to neutral destination")
 check(ftest.start_front(0,15*ftest.world.COLS+2,35),"simultaneous second front")
 check(ftest.player_fronts().size()==2,"two active fronts")
 check(ftest.available_troops(0)+ftest.committed(0)==reserve,"troops conserved at commitment")
 var saved_front=Sim.new()
 check(saved_front.restore(JSON.parse_string(JSON.stringify(ftest.snapshot()))),"front save roundtrip")
 check(saved_front.player_fronts().size()==2 and saved_front.committed(0)==ftest.committed(0),"fronts survive save")
 saved_front=null
 ftest.expansion_step(3)
 check(int(ftest.factions[0].funds)==money,"territory does not spend credits")
 var before_recall=ftest.available_troops(0)+ftest.committed(0)
 ftest.cancel_expansion()
 check(ftest.player_fronts().is_empty() and ftest.available_troops(0)==before_recall,"recall returns unspent troops")
 var regen_before=ftest.available_troops(0);ftest.tick()
 check(ftest.available_troops(0)>regen_before,"passive reserve regeneration")
 var rival_point=int(ftest.border(0,-1)[0]);ftest.change_owner(rival_point,1)
 check(not ftest.start_front(0,rival_point,100),"opening truce blocks attack")
 ftest.day=ftest.OPENING_TRUCE+1;ftest.factions[0].troops=2200
 check(ftest.start_front(0,rival_point,100),"direct hostile front after truce")
 for i in range(4):ftest.expansion_step(3)
 check(ftest.cells[rival_point].owner==0,"continuous attack captures ground")
 check(ftest.cells[rival_point].settle_until>ftest.day,"captured ground stabilizes")
 check(ftest.settled_area(0)==ftest.owned(0).size()-1,"captured land does not raise soldier capacity until settled")
 check(not ftest.can_build(0,rival_point,"industry"),"unsettled ground prevents immediate construction")
 check(ftest.relations[0][1].status=="war","direct attack begins conflict")
 ftest.set_rel(0,2,"neutral",80);ftest.factions[2].influence=100
 check(ftest.offer_accord(2),"AI may offer accord")
 check(ftest.relations[0][2].status=="neutral","offer needs consent")
 check(ftest.answer_offer(2,true) and ftest.relations[0][2].status=="accord","player accepts AI accord")
 var old=JSON.parse_string(JSON.stringify(ftest.snapshot()));old.version="0.3";old.erase("fronts")
 for f in old.factions:f.erase("troops")
 for c in old.cells:c.erase("settle_until")
 var migration=Sim.new()
 check(migration.restore(old) and migration.available_troops(0)>0,"legacy save migrates")
 var legacy=JSON.parse_string(JSON.stringify(ftest.snapshot()))
 legacy.erase("grid_cols");legacy.erase("grid_rows");legacy.erase("fronts");legacy.cells=[]
 legacy.factions.resize(6);legacy.relations.resize(6)
 for row in legacy.relations:row.resize(6)
 for i in range(2560):
  legacy.cells.append({"owner":0 if i in [0,1,64,65] else -1,"buildings":["industry"] if i==0 else [],"positions":[[8.4,8.5]] if i==0 else [],"job":{},"contest":{}})
 for i in range(legacy.factions.size()):legacy.factions[i].hq=0 if i==0 else -1
 var scaled=Sim.new()
 check(scaled.restore(legacy),"migrate original 64x40 map save")
 check(scaled.cells.size()==194400 and scaled.owned(0).size()>4 and scaled.building_count(0,"industry")==1,"scale old territory and preserve HQ facility")
 scaled=null
 # Migrate the immediately previous 96×60 saves without warping facility positions.
 var prev=JSON.parse_string(JSON.stringify(ftest.snapshot()))
 prev.grid_cols=96;prev.grid_rows=60;prev.cells=[];prev.fronts=[]
 var old_hq=10*96+10
 var old_pos=Vector2((10.5)/96*144.0*7.5,(10.5)/60*670.0)
 for id in range(96*60):
  var owner=0 if id in [old_hq,old_hq+1,old_hq+96,old_hq+97] else -1
  prev.cells.append({"owner":owner,"buildings":["industry"] if id==old_hq else [],"positions":[[old_pos.x,old_pos.y]] if id==old_hq else [],"job":{},"contest":{},"settle_until":0})
 for n in range(prev.factions.size()):prev.factions[n].hq=old_hq if n==0 else -1
 var prevm=Sim.new()
 check(prevm.restore(prev),"migrate v0.4.2/v0.4.3 map")
 var moved_hq=int(prevm.factions[0].hq)
 check(prevm.cells[moved_hq].owner==0 and prevm.building_count(0,"industry")==1,"migrated HQ and facility")
 var expected_pos=prevm.migrate_position([old_pos.x,old_pos.y],96)
 var migrated_pos=prevm.cells[prevm.world.hit(expected_pos)].positions
 prevm=null
 check(not migrated_pos.is_empty() and is_equal_approx(float(migrated_pos[0][1]),expected_pos.y),"96x60 save preserves exact drop location")
 # Recruitment accumulates during a day rather than jumping and respects total cap.
 var recruits=Sim.new();recruits.reset("Recruitment","63c9b1",1,true,39);recruits.establish(0,0)
 var cap_before=recruits.troop_capacity(0)
 var soldiers_before=recruits.total_soldiers(0)
 check(recruits.start_front(0,10,35),"recruitment test front")
 check(recruits.total_soldiers(0)==soldiers_before,"commitment does not reduce total soldiers")
 recruits.expansion_step(3)
 check(recruits.troop_capacity(0)>cap_before,"settled expansion raises capacity live")
 var count_before=recruits.total_soldiers(0);recruits.recruit_step(0.25)
 check(recruits.total_soldiers(0)>count_before,"fractional day recruitment")
 recruits.factions[0].troops=recruits.troop_capacity(0)-recruits.committed(0)-1
 recruits.recruit_step(1.0)
 check(recruits.total_soldiers(0)==recruits.troop_capacity(0),"recruitment stops at total soldier cap")
 recruits.cancel_expansion()
 check(recruits.total_soldiers(0)==recruits.troop_capacity(0),"recall preserves total at capacity")
 for n in range(recruits.faction_count()):
  var expected={}
  check(recruits.settled_area(n)==recruits.owned(n).filter(func(id):return int(recruits.cells[id].settle_until)<=recruits.day).size(),"cached settled territory matches reference scan")
  for id in recruits.owned(n):
   for nb in recruits.world.sectors[id].neighbors:
    if recruits.cells[nb].owner!=n:expected[nb]=true
  var actual=recruits.border(n)
  check(actual.size()==expected.size() and actual.all(func(id):return expected.has(id)),"incremental frontier matches reference scan")
 recruits=null
 var broad=Sim.new();broad.reset("Wave test","63c9b1",1,true,41);broad.establish(0,0)
 var broad_before=broad.owned(0).size()
 check(broad.start_front(0,1*broad.world.COLS+10,75),"start spreading wave")
 for i in range(15):broad.expansion_step(3)
 var rows={};var cols={}
 for id in broad.owned(0):rows[id/broad.world.COLS]=true;cols[id%broad.world.COLS]=true
 check(broad.owned(0).size()>broad_before+25 and rows.size()>5 and cols.size()>5,"growth spreads broadly instead of narrow path")
 broad=null
 var closewave=Sim.new();closewave.reset("Near click","63c9b1",1,true,42);closewave.establish(0,0)
 var close_target=int(closewave.border(0,-1)[0])
 check(closewave.start_front(0,close_target,75),"near frontier click starts wave")
 for i in range(3):closewave.expansion_step(3)
 check(closewave.cells[close_target].owner==0 and not closewave.player_fronts().is_empty(),"wave keeps naturally spreading after clicked point is claimed")
 closewave=null
 # The displayed building effects must match the simulation.
 var economy=Sim.new();economy.reset("Facility test","63c9b1",1,true,53);economy.establish(0,0)
 var open=economy.owned(0).filter(func(id):return economy.cells[id].buildings.is_empty())
 check(economy.build_issue(0,open[0],"program").contains("retired"),"retired facility explained")
 economy.factions[0].funds=0
 check(economy.build_issue(0,open[0],"industry").contains("Need $"),"shortfall explained")
 check(economy.build_issue(0,0,"industry").contains("already has"),"occupied location explained")
 check(economy.build_issue(0,economy.factions[1].hq,"industry").contains("control"),"foreign location explained")
 economy.cells[open[0]].settle_until=economy.day+3
 check(economy.build_issue(0,open[0],"industry").contains("stabilizes"),"settling location explained")
 economy.cells[open[0]].settle_until=0
 economy.factions[0].funds=10000
 var initial_inc=economy.income(0)
 var initial_cap=economy.troop_capacity(0);var initial_regen=economy.troop_regen(0)
 var guard_id=int(open[2])
 var guard_neighbor=int(economy.world.sectors[guard_id].neighbors.filter(func(id):return economy.cells[id].owner==0)[0])
 var original_defense=economy.strength(0,guard_id);var neighboring_defense=economy.strength(0,guard_neighbor)
 var kinds=["industry","civic","guard"]
 for idx in kinds.size():
  var kind=kinds[idx];var price=economy.build_cost(0,kind);var balance=int(economy.factions[0].funds)
  check(economy.build(0,open[idx],kind),"construct "+kind)
  check(int(economy.factions[0].funds)==balance-price,"charge listed price "+kind)
  check(economy.build_issue(0,open[idx],kind).contains("in progress"),"construction feedback "+kind)
  check(economy.building_progress(open[idx],0.5)>0 and economy.building_progress(open[idx],0.5)<1,"progress "+kind)
  check(economy.build_cost(0,kind)>price,"queued building affects next price "+kind)
 for i in range(3):economy.tick()
 for kind in kinds:check(economy.building_count(0,kind)==(2 if kind=="industry" else 1),"completed "+kind)
 var new_inc=economy.income(0)
 check(new_inc.funds-initial_inc.funds==18,"industry adds listed dollars")
 check(economy.troop_capacity(0)-initial_cap==2200 and economy.troop_regen(0)-initial_regen==260,"civic and guard add listed soldier capacity and recruitment")
 check(economy.strength(0,guard_id)-original_defense==2 and economy.strength(0,guard_neighbor)-neighboring_defense==1,"garrison local and neighboring defense")
 check(economy.neutral_soldier_cost(0)==1,"neutral soldier cost")
 economy=null
 var hq=Sim.new();hq.reset("HQ test","21d4b4",1,true,77);hq.establish(0,0)
 var hq_cash=hq.income(0).funds;var hq_cap=hq.troop_capacity(0);var hq_recruit=hq.troop_regen(0)
 var cash_before=int(hq.factions[0].funds)
 hq.cash_step(0.25)
 check(hq.factions[0].funds>cash_before,"continuous fractional income")
 check(hq.upgrade_hq(0) and not hq.upgrade_hq(0),"HQ upgrade starts only once")
 hq.tick();check(hq.hq_level(0)==1,"HQ upgrade takes time")
 hq.tick();check(hq.hq_level(0)==2,"HQ upgrade completes")
 check(hq.income(0).funds-hq_cash==hq.HQ_CASH and hq.troop_capacity(0)-hq_cap==hq.HQ_CAPACITY and hq.troop_regen(0)-hq_recruit==hq.HQ_RECRUIT,"HQ exactly matches advertised bonuses")
 hq.change_owner(0,1)
 check(hq.hq_active(0) and int(hq.factions[0].hq)!=0 and hq.hq_level(0)==1,"HQ capture moves it to new ground one level lower")
 hq.facility_points.erase(int(hq.factions[0].hq));hq.factions[0].hq=-1
 check(not hq.hq_active(0) and hq.hq_level(0)==0,"no HQ means no HQ benefits")
 var rebuild=int(hq.owned(0)[0])
 check(hq.rebuild_hq(0,rebuild) and hq.hq_active(0) and hq.hq_level(0)==1,"HQ reestablishes government")
 check(not hq.can_build(0,rebuild,"industry"),"HQ occupies construction point")
 # Research is now story decisions: yes/no prompts with a dollar price.
 var story=Sim.new();story.reset("Story","63c9b1",1,false,12);story.establish(0,0);story.day=7;story.tick()
 check(story.pending_decision==0 and story.current_decision().id=="depots","decision appears on its day")
 story.tick();check(story.day==9,"decision does not pause gameplay")
 story.factions[0].funds=50
 check(not story.answer_decision(true) and story.pending_decision==0,"can't say yes without the dollars")
 check(story.defer_decision() and story.pending_decision<0,"ask me later")
 story.tick();check(story.pending_decision<0,"deferred decision waits")
 for i in range(5):story.tick()
 check(story.pending_decision==0,"deferred decision returns")
 story.factions[0].funds=1000
 var cash_before_yes=story.income(0).funds
 check(story.answer_decision(true) and int(story.factions[0].funds)==880 and story.upgrade_level(0,"logistics")==1,"yes charges the price and grants the upgrade")
 check(cash_before_yes-story.income(0).funds==story.UPKEEP_CASH,"depots come with a daily upkeep")
 check(story.story_choices.size()==1 and story.factions[0].decision_index==1,"decision recorded")
 story.tick()
 check(story.pending_decision<0,"decisions are spaced out")
 story.day=17;story.tick()
 check(story.pending_decision==1,"next decision follows")
 var income_before=story.income(0).funds;var trust_all=int(story.relations[0][2].trust)
 story.answer_decision(true)
 check(story.income(0).funds-income_before==story.INDUSTRY_UPGRADE_CASH,"factory decision adds listed income")
 check(int(story.relations[0][2].trust)==trust_all-8,"factory decision costs trust")
 for d in story.DECISIONS:
  check(d.yes_text.contains("but") or d.has("no_rival"),"decision has a downside: "+d.id)
 var turn_down=Sim.new();turn_down.reset("No","63c9b1",1,false,13);turn_down.establish(0,0)
 var big=turn_down.strongest_rival(0)
 turn_down.apply_decision(0,3,false)
 check(turn_down.upgrade_level(big,"industry")==1,"saying no can hand the strongest rival the prize")
 turn_down=null
 var decision_save=Sim.new()
 check(decision_save.migrated_decision_index(4,"0.6")==1 and decision_save.migrated_decision_index(11,"0.6")==decision_save.DECISIONS.size() and decision_save.migrated_decision_index(3,"0.7")==3,"old saves map to the new decision list")
 decision_save=null
 var cap=story.troop_capacity(0);story.factions[0].tech.barracks=1
 check(story.troop_capacity(0)>cap,"housing decision raises capacity")
 var regen=story.troop_regen(0);story.factions[0].tech.recruit=1
 check(story.troop_regen(0)>regen,"recruitment decision raises recruiting")
 var saved_story=Sim.new()
 check(saved_story.restore(JSON.parse_string(JSON.stringify(story.snapshot()))) and saved_story.factions[0].decision_index==story.factions[0].decision_index and saved_story.upgrade_level(0,"logistics")==1,"decisions survive save")
 story=null;saved_story=null
 # Neutral local groups defend their land and are absorbed when it is all taken.
 var tribal=Sim.new();tribal.reset("Tribes","63c9b1",1,true,77);tribal.establish(0,0)
 var edge=int(tribal.border(0,-1)[0]);var group=tribal.tribe_at(edge)
 check(group>=0 and tribal.tribe_defense(group)>0 and not tribal.tribe_name(group).is_empty(),"neutral land belongs to a named group with defenders")
 var before_troops=int(tribal.tribes[group].troops);var before_cells=int(tribal.tribes[group].cells)
 var front={"owner":0,"enemy":-1,"troops":500,"last":-1,"progress":0}
 check(tribal.capture_front_point(front,edge) and int(front.troops)<500-1 and int(tribal.tribes[group].troops)<before_troops and int(tribal.tribes[group].cells)==before_cells-1,"taking tribal land costs extra soldiers and weakens the group")
 tribal.tribes[group].troops=0;tribal.tick()
 check(int(tribal.tribes[group].troops)>0,"groups slowly rebuild defenders")
 var tribe_save=Sim.new()
 check(tribe_save.restore(JSON.parse_string(JSON.stringify(tribal.snapshot()))) and int(tribe_save.tribes[group].troops)==int(tribal.tribes[group].troops) and int(tribe_save.tribes[group].cells)==int(tribal.tribes[group].cells),"group strength survives save")
 tribal=null;tribe_save=null
 # Negotiations: offers, counter-offers and AI demands.
 var talk=Sim.new();talk.reset("Talk","63c9b1",1,false,21);talk.establish(0,0);talk.day=20
 talk.factions[0].funds=3000;talk.set_rel(0,3,"neutral",40)
 var price=talk.counter_offer("alliance",3,0,0)
 check(price>0 and not talk.negotiation_terms("alliance",3,0,0).accept and talk.negotiation_terms("alliance",3,0,price).accept,"they name a price that works")
 check(not talk.negotiate("alliance",0,3,0) and talk.relations[0][3].status!="accord","cheap offer refused")
 check(talk.negotiate("alliance",0,3,price) and talk.relations[0][3].status=="accord" and int(talk.factions[0].funds)==3000-price,"paying their price seals the alliance")
 talk.conflict(0,5);talk.set_rel(4,5,"neutral",10);talk.set_rel(0,4,"neutral",90)
 var war_price=talk.counter_offer("join_war",4,0,0,5)
 check(war_price>=0 and talk.negotiate("join_war",0,4,war_price,5) and talk.relations[4][5].status=="war","ally joins your war")
 check(talk.counter_offer("join_war",3,0,0,3)==-1,"impossible request has no price")
 talk.factions[0].funds=1000
 check(talk.make_demand(6,"tribute",300) and talk.demands.has(6),"AI can demand tribute")
 check(talk.answer_demand(6,true) and int(talk.factions[0].funds)==700 and not talk.demands.has(6),"paying tribute")
 talk.make_demand(7,"tribute",300)
 check(talk.answer_demand(7,false) and talk.relations[7][0].status=="war","refusing tribute means war")
 var saved_talk=Sim.new();talk.make_demand(2,"tribute",200)
 check(saved_talk.restore(JSON.parse_string(JSON.stringify(talk.snapshot()))) and saved_talk.demands.has(2),"demands survive save")
 talk=null;saved_talk=null
 # Player-made alliances, with reasons for accepting or refusing.
 var pact=Sim.new();pact.reset("Pact","63c9b1",1,true,64);pact.establish(0,0)
 pact.factions[0].funds=2000
 check(pact.found_alliance(0,"Northern League") and pact.alliance_name(0)=="Northern League","found a named alliance")
 check(int(pact.factions[0].funds)==2000-pact.ALLIANCE_COST,"founding costs the listed dollars")
 check(not pact.found_alliance(0,"Second"),"only one alliance at a time")
 pact.set_rel(0,3,"neutral",30)
 var refused=pact.alliance_terms(3,0)
 check(not refused.accept and refused.reasons.size()>0,"low trust refusal explains why")
 check(not pact.propose_alliance(0,3) and pact.order_error.contains("refused"),"refusal reported")
 check(pact.alliance_terms(3,0,250).score>refused.score,"payment improves the offer")
 pact.set_rel(0,3,"neutral",70);pact.set_rel(0,5,"neutral",70)
 var before_pay=int(pact.factions[3].funds)
 check(pact.propose_alliance(0,3,100) and int(pact.factions[3].funds)==before_pay+100,"accepted offer pays the ally")
 check(pact.propose_alliance(0,5),"invite second member")
 check(pact.allies(0).size()==2 and pact.relations[3][5].status=="accord","all members are allied with each other")
 check(not pact.start_front(0,int(pact.factions[3].hq),50),"can't attack an ally")
 var with_allies=pact.income(0).funds
 var pact_save=Sim.new()
 check(pact_save.restore(JSON.parse_string(JSON.stringify(pact.snapshot()))) and pact_save.alliance_name(0)=="Northern League" and pact_save.allies(0).size()==2,"alliances survive save")
 pact_save=null
 check(pact.leave_alliance(0) and pact.relations[0][3].status=="neutral" and pact.relations[3][5].status=="accord","leaving keeps the others together")
 check(pact.income(0).funds==with_allies-2*pact.ALLY_INCOME,"ally income stops after leaving")
 pact.set_rel(0,4,"war",10);pact.set_rel(0,6,"neutral",95)
 pact.set_rel(4,6,"neutral",50)
 pact.found_alliance(0,"League Two");pact.propose_alliance(0,6)
 pact.set_rel(4,6,"war",10)
 check(not pact.alliance_terms(4,0).accept,"can't ally while at war")
 var peace=pact.peace_terms(4,0,250)
 check(peace.score>pact.peace_terms(4,0,0).score,"payment improves peace terms")
 pact.factions[0].troops=99999;pact.tension=60
 check(pact.propose_peace(0,4,0) and pact.relations[0][4].status=="neutral","ceasefire by negotiation")
 pact.set_rel(0,2,"war",10);pact.peace_offers[2]=pact.day+3
 check(pact.answer_peace(2,true) and pact.relations[0][2].status=="neutral","accept AI ceasefire offer")
 # v0.6.0 saves (352x224, same area) keep their HQ in place on the finer grid.
 var v06=JSON.parse_string(JSON.stringify(pact.snapshot()))
 v06.grid_cols=352;v06.grid_rows=224;v06.cells=[];v06.fronts=[]
 var v06_hq=110*352+150
 var v06_pos=Vector2(150.5/352*1800.0,110.5/224*1140.0)
 var mid=pact.world.MID_LAND
 var v06_expect=pact.world.geo(mid.position.x+v06_pos.x/1800.0*mid.size.x,mid.end.y-v06_pos.y/1140.0*mid.size.y)
 for id in range(352*224):
  var owner=0 if id in [v06_hq,v06_hq+1,v06_hq+352,v06_hq+353] else -1
  v06.cells.append({"owner":owner,"buildings":["civic"] if id==v06_hq else [],"positions":[[v06_pos.x,v06_pos.y]] if id==v06_hq else [],"job":{},"contest":{},"settle_until":0})
 for n in range(v06.factions.size()):v06.factions[n].hq=v06_hq if n==0 else -1
 var v06m=Sim.new()
 check(v06m.restore(v06) and v06m.building_count(0,"civic")==1 and v06m.world.sectors[int(v06m.factions[0].hq)].center.distance_to(v06_expect)<6.0,"migrate v0.6.0 map without moving the HQ")
 check(v06m.alliance_name(0)==pact.alliance_name(0),"v0.6.0 alliances survive migration")
 migration=null;v06m=null
 # Harder difficulties are stricter in diplomacy and give rivals more soldiers.
 var easy=Sim.new();easy.reset("E","63c9b1",0,true,70)
 var brutal=Sim.new();brutal.reset("B","63c9b1",3,true,70)
 check(brutal.factions[1].troops>easy.factions[1].troops,"brutal rivals start with more soldiers")
 brutal.set_rel(0,2,"neutral",62);easy.set_rel(0,2,"neutral",62)
 check(easy.alliance_terms(2,0).score>brutal.alliance_terms(2,0).score,"brutal nations are harder to win over")
 easy=null
 check(brutal.alliance_terms(2,0).reasons.any(func(r):return str(r).contains("brutal")),"difficulty shown as a reason")
 brutal=null
 # Old saves only had pairwise accords; they become alliances.
 var old_pact=JSON.parse_string(JSON.stringify(pact.snapshot()));old_pact.erase("alliances")
 var old_pact_sim=Sim.new()
 check(old_pact_sim.restore(old_pact) and old_pact_sim.alliance_of(3)>=0 and old_pact_sim.alliance_of(3)==old_pact_sim.alliance_of(5),"legacy accords become alliances")
 old_pact_sim=null
 # v0.5.0 saves (264x168 over the same area) move to the finer grid without shifting.
 var v05=JSON.parse_string(JSON.stringify(ftest.snapshot()))
 v05.version="0.4";v05.grid_cols=264;v05.grid_rows=168;v05.cells=[];v05.fronts=[]
 var v05_hq=80*264+100
 var v05_pos=Vector2(100.5/264*1800.0,80.5/168*1140.0)
 var v05_expect=pact.world.geo(pact.world.MID_LAND.position.x+v05_pos.x/1800.0*pact.world.MID_LAND.size.x,pact.world.MID_LAND.end.y-v05_pos.y/1140.0*pact.world.MID_LAND.size.y)
 pact=null
 for id in range(264*168):
  var owner=0 if id in [v05_hq,v05_hq+1,v05_hq+264,v05_hq+265] else -1
  v05.cells.append({"owner":owner,"buildings":["industry"] if id==v05_hq else [],"positions":[[v05_pos.x,v05_pos.y]] if id==v05_hq else [],"job":{},"contest":{},"settle_until":0})
 for n in range(v05.factions.size()):v05.factions[n].hq=v05_hq if n==0 else -1
 var v05m=Sim.new()
 check(v05m.restore(v05),"migrate v0.5.0 map")
 var v05_new_hq=int(v05m.factions[0].hq)
 check(v05m.cells[v05_new_hq].owner==0 and v05m.building_count(0,"industry")==1 and v05m.world.sectors[v05_new_hq].center.distance_to(v05_expect)<7.0,"v0.5 HQ and building stay in place")
 check(v05m.owned(0).size()>=3,"v0.5 territory carries over to the wider map")
 v05m=null
 # --- Made-up world: water is a real barrier, Ports carry soldiers by boat ---
 var ws2=Sim.new()
 ws2.reset("Isle Test","#3a7bd5",1,false,4242,"world")
 check(ws2.map_kind=="world" and ws2.world.land_count>100000 and ws2.world.land_count<ws2.cells.size(),"world map has land and sea")
 check(ws2.world.continents.filter(func(c):return not c.island).size()>=4,"world has several continents")
 var sea_cell=-1
 for c in range(ws2.cells.size()):
  if ws2.world.is_water(c):sea_cell=c;break
 check(sea_cell>=0 and not ws2.establish(0,sea_cell),"cannot found a nation on water")
 var water_link=false
 for sec in ws2.world.sectors:
  if ws2.world.is_water(sec.id):continue
  for nb in sec.neighbors:
   if ws2.world.is_water(nb):water_link=true
 check(not water_link,"land never spreads straight into water")
 var home=-1
 for c in range(ws2.cells.size()):
  if not ws2.world.is_water(c) and ws2.world.coast_dist[c]==4 and ws2.cells[c].owner==-1:home=c;break
 check(home>=0 and ws2.establish(0,home),"found next to the coast")
 var dock=-1
 for c in ws2.owned(0):
  if c!=home and ws2.world.can_dock(c):dock=c;break
 check(dock>=0,"own a coastal spot for a Port")
 var shore=-1;var shore_d=INF
 for c in ws2.world.coast_cells:
  if ws2.world.piece_of[c]!=ws2.world.piece_of[home] and ws2.cells[c].owner==-1 and ws2.world.is_coast(c):
   var d=ws2.world.sectors[c].center.distance_to(ws2.world.sectors[dock].center)
   if d<shore_d:shore_d=d;shore=c
 check(shore>=0 and not ws2.on_my_landmass(0,shore) and ws2.on_my_landmass(0,home),"other landmass detected")
 ws2.factions[0].troops=5000
 check(not ws2.start_front(0,shore,50) and ws2.landing_issue(0,shore).contains("Port"),"landing without a Port is refused with a reason")
 ws2.cells[dock].buildings=["port"];ws2.facility_points[dock]=true
 check(ws2.landing_issue(0,shore)=="" and ws2.start_front(0,shore,50),"a Port lets soldiers land by boat")
 check(ws2.cells[shore].owner==0,"the boat takes the beach")
 var wsave=ws2.snapshot()
 check(str(wsave.version)=="0.10" and wsave.map=="world","world save records the map")
 var wload=Sim.new()
 check(wload.restore(JSON.parse_string(JSON.stringify(wsave))) and wload.map_kind=="world" and wload.cells[shore].owner==0 and wload.building_count(0,"port")==1,"world save loads back")
 var cload=Sim.new();cload.reset("Classic","#3a7bd5",1,false,4242,"world")
 check(cload.restore(JSON.parse_string(JSON.stringify(ftest.snapshot()))) and cload.map_kind=="capital","classic saves load on the classic map")
 ftest=null
 # Alliance win needs you to lead the alliance (be its biggest member).
 var lead=Sim.new();lead.reset("Lead","#3a7bd5",1,false,77,"capital");lead.establish(0,0)
 check(lead.leads_alliance(0),"alone you lead yourself")
 var big_ally=1
 lead.factions[0].funds=10000;lead.found_alliance(0,"Test Pact");lead.join_alliance(big_ally,lead.alliance_of(0))
 check(lead.allies(0).has(big_ally),"ally joined the test alliance")
 for c in range(4000):
  if int(lead.cells[c].owner)==-1:lead.change_owner(c,big_ally)
 check(not lead.leads_alliance(0),"a bigger ally means you don't lead the alliance")
 # Jammer: a nation can't be jammed again right after a jam ends.
 var jam=Sim.new();jam.reset("Jam","#3a7bd5",1,false,78,"capital");jam.establish(0,0)
 jam.day=jam.OPENING_TRUCE+1;jam.factions[0].funds=100000
 var jam_cell=-1
 for c in range(jam.cells.size()):
  if int(jam.cells[c].owner)==1 and int(jam.factions[1].hq)!=c:jam_cell=c;break
 check(jam.use_weapon(0,"jammer",jam_cell),"first jam works")
 jam.day=int(jam.factions[1].jammed_until)+2
 check(not jam.weapon_issue(0,"jammer",jam_cell).is_empty(),"no jamming again right after a jam ends")
 jam.day=int(jam.factions[1].jammed_until)+jam.JAM_IMMUNITY_DAYS+1
 check(jam.weapon_issue(0,"jammer",jam_cell).is_empty(),"jamming works again after the cooldown")
 # Losing an HQ moves it to safe ground for free, one level lower.
 var mv=Sim.new();mv.reset("Move","#3a7bd5",1,false,79,"capital");mv.establish(0,0)
 var moved_from=int(mv.factions[1].hq);mv.factions[1].hq_level=3
 for c in mv.owned(1):mv.cells[c].settle_until=0
 mv.change_owner(moved_from,0)
 check(mv.hq_active(1) and int(mv.factions[1].hq)!=moved_from and mv.hq_level(1)==2,"a lost HQ moves to new ground one level lower")
 # Your home guard fights an attack on you.
 mv.day=mv.OPENING_TRUCE+1;mv.factions[0].troops=40000
 mv.relations[2][0].status="war";mv.relations[0][2].status="war"
 var raid={"id":999,"owner":2,"target":0,"enemy":0,"troops":10000,"anchor":-1,"last":-1,"progress":0}
 mv.fronts.append(raid);mv.home_guard_clash(raid,true)
 check(int(raid.troops)==0 and not mv.fronts.has(raid) and mv.available_troops(0)==40000-ceili(10000/1.2),"home guard stops a smaller attack")
 # Relaxed: rivals can't attack you before day 31, you can attack them from day 8.
 var safe=Sim.new();safe.reset("Safe","#3a7bd5",0,false,80,"capital");safe.establish(0,0)
 safe.day=20
 check(not safe.truce_over(1,0) and safe.truce_over(0,1) and safe.truce_over(1,2),"Relaxed safe start only protects you")
 safe.day=31
 check(safe.truce_over(1,0),"Relaxed safe start ends after day 30")
 mv=null;safe=null
 # Rival turns can be spread over frames (the real game does this).
 var spread=Sim.new();spread.spread_ai=true;spread.reset("Spread","#3a7bd5",1,false,79,"capital");spread.establish(0,0)
 spread.tick(false)
 check(not spread.ai_queue.is_empty(),"rival turns wait in a queue")
 for i in range(10):spread.run_queued_ai(1)
 check(spread.ai_queue.is_empty(),"queued rival turns all run")
 # Free the big test worlds before the screen test (each holds a whole map).
 ws2=null;wload=null;cload=null;lead=null;jam=null;spread=null
 # Instantiate the real scene and exercise UI path, all tabs and drawing.
 var main=load("res://main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 check(main.sim.map_kind=="world","new games start on the made-up world")
 check(main.sim.spread_ai,"the real game spreads rival turns over frames")
 main.close_overlay()
 # The rest of this screen test uses the classic map, where cell 0 is land.
 main.sim.reset("Capital Republic",main.colors[0],1,false,4242,"capital")
 main.on_sector(0)
 check(main.sim.founded,"UI founding action")
 main.on_sector(int(main.sim.factions[0].hq))
 check(main.hq_panel.visible,"clicking your HQ opens the upgrade Yes/No box")
 main.hq_panel.visible=false
 check(main.sound.streams.size()==9 and main.sound.streams["found"].data.size()>0,"original sound cue generation")
 main.set_speed(0) # Stabilize control assertions while testing the live HUD.
 main.set_tool("expand");main.on_sector(3*main.sim.world.COLS+10)
 check(main.sim.expansion_target>=0,"UI destination set")
 for i in range(25):
  main.sim.expansion_step(3)
  if main.sim.expansion_target<0:break
 main.sim.factions[0].funds=1000
 # Click-and-place: click the building slot, then click your land.
 check(main.build_cards.values()[0]._get_drag_data(Vector2.ZERO)==null,"building slots no longer drag")
 main.set_tool("industry")
 main.map_view.click_world=main.sim.world.sectors[1].center
 main.on_sector(1)
 check(main.sim.cells[1].job.kind=="industry","click a building, then click your land to build")
 main.set_tool("industry");main.on_sector(1)
 check(main.sim.cells[1].job.kind=="industry" and not main.sim.order_error.contains("ERROR"),"a second click on a busy spot does nothing")
 # Weapons: first click locks the target, second click inside the circle fires.
 main.sim.day=main.sim.OPENING_TRUCE+1;main.sim.factions[0].funds=100000
 var ui_rival=-1
 for c in range(main.sim.cells.size()):
  if int(main.sim.cells[c].owner)==1 and int(main.sim.factions[1].hq)!=c:ui_rival=c;break
 main.set_tool("weapon:jammer");main.on_sector(ui_rival)
 check(main.map_view.aim==ui_rival and int(main.sim.factions[1].get("jammed_until",0))<=main.sim.day,"first weapon click only aims")
 main.on_sector(ui_rival)
 check(main.map_view.aim==-1 and int(main.sim.factions[1].jammed_until)>main.sim.day and main.tool=="expand","second click inside the circle fires")
 main.refresh()
 await process_frame
 for t in ["sector","government","buildings","diplomacy","log"]:
  main.set_tab(t)
  await process_frame
 check(main.funds_label.text.begins_with("$") and main.troop_label.text.contains(" / "),"new resource labels")
 check(main.troop_label.text.contains(main.short_number(main.sim.total_soldiers(0))+" / "+main.short_number(main.sim.troop_capacity(0))),"prominent total soldiers / max")
 check(main.troop_detail.text.contains("Ready") and main.troop_detail.text.contains("Fighting") and main.troop_label.get_theme_font_size("font_size")>=18,"readable soldier breakdown")
 check(main.troop_bar.max_value==main.sim.troop_capacity(0),"live capacity bar")
 var map_view=main.map_view
 map_view.update_terrain()
 var initial_epoch=map_view.loaded_epoch
 var changed=int(main.sim.border(0,-1)[0]);main.sim.change_owner(changed,0)
 map_view.update_terrain()
 check(map_view.loaded_epoch==initial_epoch and map_view.transition==0.0 and main.sim.terrain_dirty.is_empty(),"incremental GPU texture transition")
 var anchor=map_view.size/2
 var old_zoom=map_view.zoom
 map_view.zoom_by(2.0,anchor);map_view._process(0.016)
 check(map_view.zoom>old_zoom and map_view.zoom<map_view.zoom_target,"camera zoom eases instead of snapping")
 map_view.zoom_by(100.0,anchor)
 check(map_view.zoom_target==24.0,"deeper map zoom")
 map_view.zoom_by(0.001,anchor)
 check(map_view.zoom_target<1.0,"zoom out past the whole map")
 map_view.fit()
 check(main.build_cards.size()==Sim.PLAYABLE_BUILDINGS.size() and Sim.PLAYABLE_BUILDINGS.size()==9,"nine buildings in the bottom bar")
 check(not "influence_label" in main,"no influence counter")
 for kind in main.sim.PLAYABLE_BUILDINGS:
  check(main.build_cards[kind].cost_text.begins_with("$") and main.build_cards[kind].hotkey!="" and main.build_cards[kind].tooltip_text.contains(main.sim.BUILDINGS[kind].short),"building card shows cost and effect "+kind)
 main.sim.day=7;main.sim.tick();main.refresh()
 check(main.decision_panel.visible and main.decision_box.get_child_count()>3,"decision pops up on the map")
 main.sim.factions[0].funds=5000;main.refresh()
 main.answer_decision(true)
 check(not main.decision_panel.visible and main.sim.upgrade_level(0,"logistics")==1,"answering hides the pop-up")
 main.rival=2;main.set_tab("diplomacy")
 await process_frame
 main.show_building_guide()
 check(main.tab=="buildings" and main.right_panel.visible,"building guide available")
 check(main.shop_cards.size()==main.sim.WEAPON_ORDER.size(),"shop lists every item")
 sim=null
 main.toggle_shop()
 check(main.shop_panel.visible,"shop opens")
 main.toggle_shop()
 check(main.short_number(16700)=="16.7K" and main.short_number(9500)=="9.5K" and main.short_number(147000)=="147K","uppercase short numbers")
 main.set_speed(2)
 check(main.speed==2,"UI speed control")
 check(main.map_panel.size.x>main.right_panel.size.x,"map-first layout")
 main.toggle_sidebar();check(not main.right_panel.visible,"hide sidebar")
 main.toggle_sidebar();check(main.right_panel.visible,"restore sidebar")
 var u=Updater.new()
 root.add_child(u)
 check(u.newer("v0.10.1"),"version check accepts newer")
 check(not u.newer("v0.2.9") and not u.newer("v0.9.9") and not u.newer("v0.10.0") and not u.newer("v0.4.0-beta"),"reject old/equal/prerelease")
 var digest="sha256:"+"f".repeat(64)
 var tag="v0.10.1"
 var info={"tag_name":tag,"assets":[{"name":u.ASSET,"digest":digest,"size":123456,"browser_download_url":"https://github.com/"+u.REPO+"/releases/download/"+tag+"/"+u.ASSET}]}
 check(u.parse_release(info),"valid update metadata")
 info.assets[0].browser_download_url="https://example.com/evil.exe"
 check(not u.parse_release(info),"reject untrusted asset URL")
 info.assets[0].browser_download_url="https://github.com/"+u.REPO+"/releases/download/"+tag+"/"+u.ASSET
 info.assets[0].digest="sha256:bad"
 check(not u.parse_release(info),"reject wrong digest")
 # Test the manifest and actual package extraction with a small fixture.
 var fixture="user://test_update_fixture.exe"
 var zip_path="user://test_update_fixture.zip"
 var extract_path="user://test_update_extract.exe"
 var buf=PackedByteArray([77,90,0,1,2,3,4,5])
 var file=FileAccess.open(fixture,FileAccess.WRITE);file.store_buffer(buf);file.close()
 var archived=ZIPPacker.new();check(archived.open(zip_path)==OK,"create package fixture")
 archived.start_file(u.ASSET);archived.write_file(buf);archived.close_file();archived.close()
 var zip_file=FileAccess.open(zip_path,FileAccess.READ);var zip_size=zip_file.get_length();zip_file.close()
 var sha=FileAccess.get_sha256(fixture)
 var manifest={"schema":1,"tag":"v0.10.1","package":{"name":u.PACKAGE,"sha256":FileAccess.get_sha256(zip_path),"size":zip_size},"executable":{"name":u.ASSET,"sha256":sha,"size":buf.size()}}
 check(u.parse_manifest(manifest),"valid compressed manifest")
 check(u.compressed and u.remote_size==zip_size and u.binary_digest==sha,"package metadata retained")
 check(u.remote_url=="https://github.com/"+u.REPO+"/releases/download/v0.10.1/"+u.PACKAGE,"package uses fixed trusted URL")
 check(u.valid_file(zip_path,zip_size,manifest.package.sha256),"package digest and size")
 check(u.extract_package(zip_path,extract_path,buf.size(),sha),"extract and verify executable")
 check(u.valid_binary(extract_path,buf.size(),sha),"verified extracted binary")
 check(not u.extract_package(zip_path,extract_path,buf.size(),"f".repeat(64)),"reject incorrect executable digest")
 manifest.package.name="../evil.zip"
 check(not u.parse_manifest(manifest),"reject unexpected package path")
 manifest.package.name=u.PACKAGE;manifest.tag="v0.10.0"
 check(not u.parse_manifest(manifest),"reject current version manifest")
 var command=u.installer_command("C:/Ali's Game/Game.exe","C:/updates/fixture.exe",sha,123,"C:/log","C:/status")
 check(command.contains("Ali''s Game") and command.contains("IO.File]::Replace") and command.contains("Write-State 'ready'"),"installer loaded with safe literal quoting and handshake")
 for path in [fixture,zip_path,extract_path]:
  if FileAccess.file_exists(path):DirAccess.remove_absolute(path)
 u.queue_free()
 main.queue_free()
 await process_frame
 print("Native Godot smoke test: ", "PASS" if failures==0 else "FAIL", " (",failures," failures).")
 quit(failures)
