extends Control
const SIM = preload("res://simulation.gd")
const StrategyMap = preload("res://strategy_map.gd")
const BuildingCard = preload("res://building_card.gd")
const Sound = preload("res://sound.gd")
const Updater = preload("res://updater.gd")
var sim = SIM.new()
var sound
var sound_button:Button
var finance_accumulator=0.0
var map_view
var funds_label: Label
var day_label: Label
var decision_panel:PanelContainer
var decision_box:VBoxContainer
var decision_shown=-2
var alliance_name_edit:LineEdit
var offer_payment=0
var nations_box: VBoxContainer
var actions_box: VBoxContainer
var right_box: VBoxContainer
var feed: Label
var mode_label: Label
var right_scroll: ScrollContainer
var notice: Label
var overlay: Control
var overlay_box: VBoxContainer
var selected=-1
var rival=1
var tab="sector"
var tool="expand"
var speed=0
var last_speed=1
var accumulator=0.0
var expand_accumulator=0.0
var hud_accumulator=0.0
const EXPANSION_PULSE=0.075
const DAY_DURATION=6.0
const SAVE_PATH="user://tld_save_v061.json"
const OLDER_SAVES=["user://tld_save_v060.json","user://tld_save_v050.json","user://tld_save_v044.json","user://tld_save_v042.json","user://tld_save_v04.json","user://tld_save_v03.json"]
var updater
var update_button:Button
var update_status:Label
var update_progress_bar:ProgressBar
var update_progress_label:Label
var update_rendered_state=""
var start_name: LineEdit
var color_choice: OptionButton
var difficulty_choice: OptionButton
var mode_choice: OptionButton
var colors=SIM.FACTION_COLORS
var overlay_type=""
var speed_buttons=[]
var fraction_buttons=[]
var build_cards={}
var build_info_label:Label
var hovered_building=""
var troop_label:Label
var troop_detail:Label
var troop_bar:ProgressBar
var truce_label:Label
var front_box:VBoxContainer
var offer_box:VBoxContainer
var order_signature=""
var front_labels={}
var map_panel:PanelContainer
var right_panel:PanelContainer
func style(bg:String,border:String="293c46",radius:int=5)->StyleBoxFlat:
 var s=StyleBoxFlat.new()
 s.bg_color=Color(bg);s.border_color=Color(border);s.set_border_width_all(1);s.set_corner_radius_all(radius)
 s.content_margin_left=10;s.content_margin_right=10;s.content_margin_top=8;s.content_margin_bottom=8
 return s
func theme_make()->Theme:
 var t=Theme.new()
 t.default_font_size=16
 t.set_color("font_color","Label",Color("e3e9e5"))
 t.set_color("font_color","Button",Color("dfebe8"))
 t.set_color("font_hover_color","Button",Color("ffffff"))
 t.set_color("font_disabled_color","Button",Color("74828a"))
 t.set_stylebox("normal","Button",style("1a2a35","3a4d55",4))
 t.set_stylebox("hover","Button",style("2e4550","76a49c",4))
 t.set_stylebox("pressed","Button",style("34534f","83d2be",4))
 t.set_stylebox("disabled","Button",style("15212a","26363f",4))
 t.set_stylebox("panel","PanelContainer",style("111e28","31434d",5))
 t.set_stylebox("background","ProgressBar",style("263640","263640",3))
 var fill=style("deaf6f","deaf6f",3);t.set_stylebox("fill","ProgressBar",fill)
 return t
func lbl(txt:String,size_px:int=15,col:String="dce7e4")->Label:
 var l=Label.new();l.text=txt;l.add_theme_font_size_override("font_size",size_px);l.add_theme_color_override("font_color",Color(col));return l
func text_block(txt:String,size_px:int=15,col:String="bbcdcf")->Label:
 var l=lbl(txt,size_px,col);l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;return l
func vbox(parent:Node,gap:int=8)->VBoxContainer:
 var v=VBoxContainer.new();v.add_theme_constant_override("separation",gap);parent.add_child(v);return v
func hbox(parent:Node,gap:int=8)->HBoxContainer:
 var h=HBoxContainer.new();h.add_theme_constant_override("separation",gap);parent.add_child(h);return h
func button(parent:Node,txt:String,cb:Callable,disabled:bool=false)->Button:
 var b=Button.new();b.text=txt;b.custom_minimum_size.y=34;b.disabled=disabled;b.pressed.connect(cb);parent.add_child(b);return b
func panel(parent:Node,width:int=0)->PanelContainer:
 var p=PanelContainer.new();p.custom_minimum_size.x=width;parent.add_child(p);return p
func clear(n:Node):
 for c in n.get_children():n.remove_child(c);c.queue_free()
func separator(parent:Node):parent.add_child(HSeparator.new())
func _ready():
 theme=theme_make()
 sound=Sound.new();add_child(sound)
 sim.reset("Capital Republic",colors[0],1,false,Time.get_ticks_msec())
 var background=ColorRect.new();background.color=Color("0b141d");background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);background.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(background)
 var margin=MarginContainer.new();margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 for side in ["left","top","right","bottom"]:margin.add_theme_constant_override("margin_"+side,8)
 add_child(margin)
 var root=vbox(margin,8)
 var header=panel(root)
 var top=hbox(header,18)
 var brand=vbox(top,1);brand.add_child(lbl("THE LAST DOCTRINE",22,"ecd5ab"));brand.add_child(lbl("CAPITAL REGION  /  PLAYTEST "+Updater.VERSION,12,"92a7aa"))
 var spacer=Control.new();spacer.size_flags_horizontal=Control.SIZE_EXPAND_FILL;top.add_child(spacer)
 funds_label=lbl("DOLLARS  —",21,"ecd5ab");top.add_child(funds_label)
 button(top,"Save",save_game);button(top,"Load",load_game);button(top,"New",show_setup)
 update_button=button(top,"Updates",show_updates)
 var status=panel(root);var status_style=style("111e28","31434d",5);status_style.content_margin_top=3;status_style.content_margin_bottom=3;status.add_theme_stylebox_override("panel",status_style);var status_row=hbox(status,9)
 day_label=lbl("DAY 01",17,"e6e8df");status_row.add_child(day_label)
 for s in [0,1,2,4]:
  var b=button(status_row,"Ⅱ" if s==0 else "%d×" % s,func():set_speed(s));speed_buttons.append(b)
 truce_label=lbl("OPENING TRUCE",14,"a2b6bb");status_row.add_child(truce_label)
 var status_fill=Control.new();status_fill.size_flags_horizontal=Control.SIZE_EXPAND_FILL;status_row.add_child(status_fill)
 sound_button=button(status_row,"SFX On" if sound.enabled else "SFX Off",toggle_sound)
 var middle=hbox(root,8);middle.size_flags_vertical=Control.SIZE_EXPAND_FILL
 map_panel=panel(middle);map_panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 var map_box=vbox(map_panel,5);var map_header=hbox(map_box,7)
 mode_label=lbl("Found your nation",14,"e6dfca");map_header.add_child(mode_label)
 var filler=Control.new();filler.size_flags_horizontal=Control.SIZE_EXPAND_FILL;map_header.add_child(filler)
 button(map_header,"Command [C]",func():set_tool("expand"))
 button(map_header,"Inspect [I]",func():set_tool("inspect"))
 button(map_header,"−",func():map_view.zoom_by(0.8,map_view.size/2))
 button(map_header,"+",func():map_view.zoom_by(1.25,map_view.size/2))
 button(map_header,"Fit",func():map_view.fit())
 button(map_header,"Panels",toggle_sidebar)
 map_view=StrategyMap.new();map_view.sim=sim;map_view.size_flags_vertical=Control.SIZE_EXPAND_FILL;map_view.custom_minimum_size=Vector2(350,350);map_box.add_child(map_view);map_view.sector_clicked.connect(on_sector);map_view.building_placed.connect(on_building_placed)
 # Story decisions pop up over the top of the map without pausing the game.
 # Top-right corner, away from the HQ the camera centers on.
 decision_panel=PanelContainer.new();decision_panel.custom_minimum_size.x=390;decision_panel.add_theme_stylebox_override("panel",style("16262fee","e7bd78",7));decision_panel.visible=false;map_view.add_child(decision_panel)
 decision_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT);decision_panel.grow_horizontal=Control.GROW_DIRECTION_BEGIN;decision_panel.offset_right=-10;decision_panel.offset_top=10
 decision_box=vbox(decision_panel,8)
 var command=hbox(map_box,8)
 var force=vbox(command,2);force.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 troop_label=lbl("SOLDIERS 0 / 0",22,"e7fff2");troop_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;force.add_child(troop_label)
 troop_detail=lbl("Available 0 · Deployed 0 · +0/day",14,"c0e9d6");force.add_child(troop_detail)
 troop_bar=ProgressBar.new();troop_bar.show_percentage=false;troop_bar.custom_minimum_size.y=6
 var bar_fill=style("63c9b1","63c9b1",2);bar_fill.content_margin_top=2;bar_fill.content_margin_bottom=2
 var bar_bg=style("263640","263640",2);bar_bg.content_margin_top=2;bar_bg.content_margin_bottom=2
 troop_bar.add_theme_stylebox_override("fill",bar_fill);troop_bar.add_theme_stylebox_override("background",bar_bg);force.add_child(troop_bar)
 var orders=vbox(command,3)
 orders.add_child(lbl("SOLDIERS TO COMMIT",13,"c6dad9"))
 var commit_controls=hbox(orders,4)
 for pct in [20,35,50,75,100]:
  var b=button(commit_controls,str(pct)+"%",func():set_commit(pct));fraction_buttons.append(b);b.custom_minimum_size.x=42
 button(commit_controls,"Recall all [Esc]",stop_expansion)
 var construction=hbox(map_box,5)
 for kind in sim.PLAYABLE_BUILDINGS:
  var k=kind
  var card=BuildingCard.new()
  card.kind=k;card.display_name=sim.BUILDINGS[k].name;card.marker=sim.BUILDINGS[k].icon
  card.text=sim.BUILDINGS[k].name+"\n$"+str(sim.BUILDINGS[k].cost)+" · "+str(sim.BUILDINGS[k].days)+"d\n"+sim.BUILDINGS[k].short
  card.add_theme_font_size_override("font_size",14);card.custom_minimum_size.y=68;card.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  card.tooltip_text=sim.BUILDINGS[k].detail+" — drag onto your territory"
  card.pressed.connect(func():set_tool(k))
  card.mouse_entered.connect(func():hovered_building=k;refresh_build_info())
  card.mouse_exited.connect(func():hovered_building="";refresh_build_info())
  construction.add_child(card);build_cards[k]=card
 var build_info_row=hbox(map_box,8)
 build_info_label=text_block("Drag a building onto your territory, or select it and click an open spot.",14,"d1e4df")
 build_info_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL;build_info_label.custom_minimum_size.y=32;build_info_row.add_child(build_info_label)
 button(build_info_row,"Building guide",show_building_guide)
 button(build_info_row,"Economy & HQ",func():right_panel.visible=true;set_tab("government"))
 notice=text_block("Found your nation on neutral land. Right-drag to pan • scroll to zoom.",14,"d1e4df");map_box.add_child(notice)
 right_panel=panel(middle,300);right_panel.clip_contents=true;var right_layout=vbox(right_panel,6)
 right_layout.add_child(lbl("ACTIVE OPERATIONS",14,"e2c696"))
 front_box=vbox(right_layout,3)
 offer_box=vbox(right_layout,3)
 separator(right_layout)
 var navigation=hbox(right_layout,5)
 button(navigation,"Territory",func():set_tab("sector"))
 button(navigation,"Alliances",func():set_tab("diplomacy"))
 button(navigation,"Economy",func():set_tab("government"))
 right_scroll=ScrollContainer.new();right_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;right_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL;right_layout.add_child(right_scroll)
 right_box=vbox(right_scroll,8);right_box.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 separator(right_layout);right_layout.add_child(lbl("REGIONAL POWERS",14,"e2c696"))
 var nations_scroll=ScrollContainer.new();nations_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;nations_scroll.custom_minimum_size.y=130;right_layout.add_child(nations_scroll)
 nations_box=vbox(nations_scroll,3);nations_box.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 var footer=panel(root);var foot=hbox(footer,12);foot.add_child(lbl("DISPATCH",14,"e2c696"))
 feed=text_block("",14,"d6e9e5");feed.size_flags_horizontal=Control.SIZE_EXPAND_FILL;foot.add_child(feed)
 button(foot,"Log",func():right_panel.visible=true;set_tab("log"))
 button(foot,"Feedback",export_feedback)
 set_commit(sim.commit_percent)
 refresh()
 show_setup()
 updater=Updater.new();add_child(updater);updater.changed.connect(update_changed);updater.call_deferred("check")
func toggle_sound():
 sound_button.text="SFX On" if sound.toggle() else "SFX Off"
 sound.cue("click")
func toggle_sidebar():
 right_panel.visible=not right_panel.visible
func set_commit(pct:int):
 sim.commit_percent=pct
 for i in range(fraction_buttons.size()):
  fraction_buttons[i].modulate=Color("e7bd78") if [20,35,50,75,100][i]==pct else Color.WHITE
 refresh_resources()
func refresh_orders():
 var owned_fronts=sim.player_fronts()
 var ids=owned_fronts.map(func(f):return str(f.id))
 var signature=",".join(ids)
 if signature!=order_signature or front_box.get_child_count()==0:
  order_signature=signature;clear(front_box);front_labels.clear()
  if owned_fronts.is_empty():front_box.add_child(lbl("No soldiers committed",14,"bbcdcf"))
  for f in owned_fronts:
   var row=hbox(front_box,5);var fid=int(f.id)
   var l=lbl("",14,"dcefeb");l.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.add_child(l);front_labels[fid]=l
   button(row,"Recall",func():sim.recall_front(fid);refresh();notify("Operation recalled."))
 for f in owned_fronts:
  var fid=int(f.id)
  if front_labels.has(fid):
   front_labels[fid].text="%s · %s soldiers" % ["Expansion" if int(f.enemy)<0 else sim.factions[int(f.enemy)].name.left(10),format_number(int(f.troops))]
func set_speed(s:int):
 if overlay!=null or not sim.founded or not sim.ending.is_empty():s=0
 speed=s
 if s>0:last_speed=s
 for i in range(speed_buttons.size()):speed_buttons[i].modulate=Color("e7bd78") if [0,1,2,4][i]==s else Color.WHITE
func set_tool(k:String):
 if not sim.founded:
  notify("Found your nation first.",true);return
 sound.cue("click")
 tool=k;map_view.tool=k
 mode_label.text="Mode: "+(sim.BUILDINGS[k].name if sim.BUILDINGS.has(k) else "Command" if k=="expand" else k.capitalize())
 notify("Click land to start a spreading wave. Your HQ remains the center of your nation." if k=="expand" else "Select open owned land for "+sim.BUILDINGS[k].name+"." if sim.BUILDINGS.has(k) else "Click an opposing border point." if k=="contest" else "Select a point to inspect it.")
 if sim.BUILDINGS.has(k):
  var issue=sim.building_unlock_issue(0,k)
  if not issue.is_empty():notify(issue,true)
 refresh_build_info()
 map_view.queue_redraw()
func set_tab(t:String):
 sound.cue("click");tab=t;render_right()
func notify(txt:String,is_error:bool=false):
 if is_error:sound.cue("error")
 notice.text=txt;notice.add_theme_color_override("font_color",Color("ffc0b6") if is_error else Color("d1e4df"))
func format_number(value:int)->String:
 var raw=str(absi(value));var result=""
 for i in range(raw.length()):
  if i>0 and (raw.length()-i)%3==0:result+=","
  result+=raw[i]
 return ("-" if value<0 else "")+result
func build_card_text(k:String)->String:
 var b=sim.BUILDINGS[k]
 return "%s\n$%s · %dd\n%s" % [b.name,format_number(sim.build_cost(0,k)),int(b.days),b.short]
func refresh_build_info():
 if build_info_label==null:return
 var k=hovered_building if sim.BUILDINGS.has(hovered_building) else tool
 if not sim.BUILDINGS.has(k):
  build_info_label.text="Drag a building onto your territory, or select it and click an open spot."
  build_info_label.add_theme_color_override("font_color",Color("b7cbc8"));return
 var b=sim.BUILDINGS[k];var issue=sim.building_unlock_issue(0,k)
 build_info_label.text="%s · $%s · %d days — %s%s" % [b.name,format_number(sim.build_cost(0,k)),int(b.days),b.detail,"  "+issue if not issue.is_empty() else ""]
 build_info_label.add_theme_color_override("font_color",Color("e7b6a1") if not issue.is_empty() else Color("cfe5dc"))
func show_building_guide():
 right_panel.visible=true;set_tab("buildings")
func complete_placement(id:int,kind:String):
 sound.cue("build")
 selected=id;map_view.selected=id;tab="sector"
 tool="expand";map_view.tool=tool;mode_label.text="Mode: Command"
 notify("%s construction started · ready in %d days." % [sim.BUILDINGS[kind].name,int(sim.BUILDINGS[kind].days)])
 refresh()

func stop_expansion():
 sound.cue("recall");sim.cancel_expansion();notify("All operations recalled. Remaining soldiers returned.");refresh()
func on_building_placed(id:int,kind:String):
 complete_placement(id,kind)
func on_sector(id:int):
 selected=id;map_view.selected=id
 if not sim.founded:
  if sim.establish(0,id):
   sound.cue("found")
   tool="expand";map_view.tool=tool;mode_label.text="Mode: Command";map_view.focus_on(sim.world.sectors[id].center);set_speed(1);notify("Nation founded. Click land to spread your border; drag facilities onto your territory.")
  else:notify("That area already belongs to a rival.",true)
 elif not sim.ending.is_empty():return
 elif tool=="expand":
  if sim.begin_expansion(id):sound.cue("order");notify(sim.expansion_message)
  elif sim.cells[id].owner==0:notify("Owned territory. Drag a building onto it or select a new neutral destination.")
  else:notify(sim.order_error,true)
 elif tool=="contest":
  if sim.contest(0,id):sound.cue("alert");notify(sim.expansion_message)
  else:notify(sim.order_error if not sim.order_error.is_empty() else "Choose rival territory.",true)
 elif sim.BUILDINGS.has(tool):
  if sim.build(0,id,tool):complete_placement(id,tool);return
  else:notify(sim.build_issue(0,id,tool),true)
 tab="sector";refresh()
func op(callback:Callable,success:String="Order accepted."):
 if not sim.founded or not sim.ending.is_empty():return
 var ok=callback.call()
 if ok:sound.cue("order")
 notify(success if ok else "Order unavailable: check resources and conditions.",not ok)
 sim.check_end();refresh()
func refresh_soldiers():
 var cap=sim.troop_capacity(0);var total=sim.total_soldiers(0)
 var rate=sim.troop_regen(0)
 troop_label.text="SOLDIERS  %s / %s" % [format_number(total),format_number(cap)]
 troop_label.tooltip_text="Total recruited soldiers (available + deployed) / current capacity. Capacity grows with headquarters upgrades, settled territory, civic hubs, and garrisons."
 troop_detail.text="Available %s  ·  Deployed %s  ·  %s" % [format_number(sim.available_troops(0)),format_number(sim.committed(0)),"At capacity" if total>=cap else "+"+format_number(rate)+"/day"]
 troop_detail.tooltip_text="Only available soldiers can be committed. Recruitment pauses at capacity."
 troop_bar.max_value=maxi(1,cap);troop_bar.value=mini(cap,total)
 troop_bar.tooltip_text=troop_label.tooltip_text
func refresh_money():
 var f=sim.factions[0];var inc=sim.income(0)
 funds_label.text="DOLLARS  $%s  +$%s/d" % [format_number(int(f.funds)),format_number(int(inc.funds))]
 funds_label.tooltip_text="Current dollars and daily income. Industry and headquarters upgrades raise income."
func refresh_resources():
 refresh_money()
 refresh_soldiers()
 truce_label.text="TRUCE  %d d" % (sim.OPENING_TRUCE+1-sim.day) if sim.day<=sim.OPENING_TRUCE else "BORDERS OPEN"
 for k in build_cards:
  var card=build_cards[k]
  card.text=build_card_text(k)
  card.cost_text="$"+format_number(sim.build_cost(0,k))
  var issue=sim.building_unlock_issue(0,k)
  card.modulate=Color.WHITE if issue.is_empty() else Color("91a0a1")
  card.tooltip_text=sim.BUILDINGS[k].detail+"\n"+("Drag onto owned land." if issue.is_empty() else issue)
 refresh_build_info()
 refresh_orders()
 refresh_decision()
 day_label.text="DAY %02d" % sim.day
func refresh():
 refresh_resources()
 clear(offer_box)
 for n in sim.peace_offers.keys().slice(0,1):
  var other=int(n)
  offer_box.add_child(text_block(sim.factions[other].name+" asks for a ceasefire",14,"f2c995"))
  var answer=hbox(offer_box,4)
  button(answer,"Accept peace",func():op(func():return sim.answer_peace(other,true),"Ceasefire agreed."))
  button(answer,"Keep fighting",func():op(func():return sim.answer_peace(other,false),"Offer rejected."))
 for n in sim.offers.keys().slice(0,1):
  var other=int(n)
  var their=sim.alliance_name(other)
  offer_box.add_child(text_block(sim.factions[other].name+" invites you to "+("join the "+their if not their.is_empty() else "form an alliance"),14,"a7e3cf"))
  var choices=hbox(offer_box,4)
  button(choices,"Accept",func():op(func():return sim.answer_offer(other,true),"Alliance formed."))
  button(choices,"Decline",func():op(func():return sim.answer_offer(other,false),"Offer declined."))
 var waiting=sim.offers.size()+sim.peace_offers.size()-mini(1,sim.offers.size())-mini(1,sim.peace_offers.size())
 if waiting>0:offer_box.add_child(lbl("+%d more offers" % waiting,12,"9fb3b9"))
 refresh_decision()
 clear(nations_box)
 var ranked=range(sim.faction_count())
 ranked.sort_custom(func(a,b):return sim.owned(a).size()>sim.owned(b).size())
 for i in ranked:
  var index=i
  var b=button(nations_box,"%s · %.1f%%" % [sim.factions[i].name,sim.territory_percent(i)],func():rival=index if index>0 else 1;set_tab("diplomacy") if index>0 else set_tab("sector"))
  b.tooltip_text=sim.factions[i].name+" · "+format_number(sim.total_soldiers(i))+" soldiers";b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;b.add_theme_color_override("font_color",Color(sim.factions[i].color).lightened(0.18));b.custom_minimum_size.y=25;b.add_theme_font_size_override("font_size",14)
 var lines=[]
 for i in range(mini(1,sim.events.size())):
  lines.append("Day %02d  |  %s" % [sim.events[i].day,sim.events[i].text])
 feed.text="\n".join(lines)
 render_right();map_view.queue_redraw()
func refresh_decision():
 if decision_panel==null:return
 var d=sim.current_decision()
 decision_panel.visible=not d.is_empty() and sim.ending.is_empty()
 # Only rebuild when the decision or affordability changes, so buttons stay clickable.
 var affordable=not d.is_empty() and sim.can_pay(0,int(d.cost))
 var key=(sim.pending_decision*2+(1 if affordable else 0)) if not d.is_empty() else -1
 if key==decision_shown:return
 if decision_shown<0 and key>=0:sound.cue("alert")
 decision_shown=key;clear(decision_box)
 if d.is_empty():return
 decision_box.add_child(lbl("DECISION",13,"e7bd78"))
 decision_box.add_child(lbl(d.title,22,"f4e2bb"))
 decision_box.add_child(text_block(d.body,15,"d6e6e1"))
 var yes=button(decision_box,"YES  ·  $%s  —  %s" % [format_number(int(d.cost)),d.yes_text],func():answer_decision(true),not affordable)
 yes.add_theme_font_size_override("font_size",16)
 if not affordable:decision_box.add_child(text_block("You need $%s more." % format_number(int(d.cost)-int(sim.factions[0].funds)),13,"f2b3a4"))
 var row=hbox(decision_box,6)
 var no=button(row,"NO  —  "+str(d.no_text),func():answer_decision(false));no.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 if not affordable:button(row,"Ask me later",func():sim.defer_decision();notify("This decision will come back in 3 days.");refresh())
func answer_decision(yes:bool):
 var d=sim.current_decision()
 if d.is_empty():return
 if sim.answer_decision(yes):
  sound.cue("complete" if yes else "click")
  notify(("Approved: "+d.yes_text) if yes else ("Declined: "+d.title))
 else:notify("Not enough dollars.",true)
 refresh()
func detail_header(title:String,sub:String=""):
 right_box.add_child(lbl(title,20,"efdeba"))
 if sub!="":right_box.add_child(text_block(sub,13,"a8c1c3"))
 separator(right_box)
func render_right():
 if right_box==null:return
 var old=right_scroll.scroll_vertical
 clear(right_box)
 var f=sim.factions[0]
 match tab:
  "log":
   detail_header("How to win",sim.goal_text())
   if not sim.story_choices.is_empty():
    right_box.add_child(lbl("Your decisions",16,"efdeba"))
    for d in sim.story_choices:right_box.add_child(text_block("Day %d · %s\n%s" % [int(d.day),d.title,d.decision],13))
    separator(right_box)
   right_box.add_child(lbl("Regional dispatches",16,"efdeba"))
   for entry in sim.events:
    right_box.add_child(text_block("Day %02d  ·  %s" % [entry.day,entry.text],14,"d0e3df"))
    separator(right_box)
  "sector":
   if selected<0:
    detail_header("Found your government","Click any empty land on the map to place your headquarters. Then click land to spread your border.")
    right_box.add_child(text_block(sim.goal_text(),14,"edc184"))
   else:
    var c=sim.cells[selected];var s=sim.world.sectors[selected]
    detail_header("Territory",s.region)
    right_box.add_child(lbl("Independent" if c.owner==-1 else sim.factions[c.owner].name,16,"9cd5c0"))
    right_box.add_child(text_block("Facility: "+("Under construction" if not c.job.is_empty() else "Occupied" if not c.buildings.is_empty() else "Open placement")))
    if c.owner>=0 and sim.factions[c.owner].hq==selected:
     right_box.add_child(lbl("Headquarters · Level %d" % sim.hq_level(c.owner),16,"efdeba"))
     if c.owner==0:button(right_box,"Manage headquarters",func():set_tab("government"))
    if int(c.settle_until)>sim.day:right_box.add_child(lbl("Stabilizing · %d days" % (int(c.settle_until)-sim.day),13,"e6be84"))
    for kind in c.buildings:
     right_box.add_child(lbl(sim.BUILDINGS[kind].name,15,"efdeba"))
     right_box.add_child(text_block(sim.BUILDINGS[kind].detail,14))
    if not c.job.is_empty():
     right_box.add_child(text_block("Constructing: %s · %d days left" % [sim.BUILDINGS[c.job.kind].name,maxi(0,int(c.job.end)-sim.day)],14,"edc184"))
     var bar=ProgressBar.new();bar.max_value=1.0;bar.value=sim.building_progress(selected);bar.show_percentage=true;bar.custom_minimum_size.y=14;right_box.add_child(bar)
     right_box.add_child(text_block(sim.BUILDINGS[c.job.kind].detail,14))
    if not c.contest.is_empty():right_box.add_child(text_block("Territorial contest in progress.",14,"f88a86"))
    if c.owner==-1 and sim.founded:
     right_box.add_child(text_block("Click neutral land to commit soldiers to a spreading local front."))
    elif c.owner==0:
     right_box.add_child(text_block("Drag facilities from the bottom palette to any open area you control."))
     if not sim.hq_active(0):
      var issue=sim.hq_rebuild_issue(0,selected)
      button(right_box,"Reestablish HQ · $%d" % sim.HQ_REBUILD_COST,func():op(func():return sim.rebuild_hq(0,selected),"Headquarters reestablished."),not issue.is_empty())
      if not issue.is_empty():right_box.add_child(text_block(issue,13))
     right_box.add_child(text_block("Owned area: %.1f%% of the map" % sim.territory_percent(0),14,"edc184"))
    elif c.owner>=0 and sim.founded:
     button(right_box,"Open alliances & war",func():rival=int(c.owner);set_tab("diplomacy"))
     button(right_box,"Commit soldiers",func():op(func():return sim.contest(0,selected)),sim.day<=sim.OPENING_TRUCE or sim.relations[0][c.owner].status=="accord")
  "government":
   var level=sim.hq_level(0)
   detail_header("Government & economy","Headquarters provide permanent economic and recruitment bonuses while active.")
   right_box.add_child(lbl("Headquarters · Level %d/%d" % [level,sim.HQ_MAX_LEVEL] if level>0 else "Headquarters lost",18,"efdeba"))
   if level>0:
    right_box.add_child(text_block("+$%d/day · +%s capacity · +%s soldiers/day" % [level*sim.HQ_CASH,format_number(level*sim.HQ_CAPACITY),format_number(level*sim.HQ_RECRUIT)],15,"a8e6c9"))
    if int(f.hq_upgrade_end)>0:right_box.add_child(text_block("Upgrade in progress · %d days left" % (int(f.hq_upgrade_end)-sim.day),14,"ecc489"))
    var issue=sim.hq_upgrade_issue(0)
    if level<sim.HQ_MAX_LEVEL:
     button(right_box,"Upgrade HQ · $%d · 2d" % sim.hq_upgrade_cost(0),func():op(func():return sim.upgrade_hq(0),"HQ upgrade started."),not issue.is_empty())
     right_box.add_child(text_block("Next level adds $%d/day, %s capacity and %s recruits/day." % [sim.HQ_CASH,format_number(sim.HQ_CAPACITY),format_number(sim.HQ_RECRUIT)],13))
    button(right_box,"Locate HQ",func():map_view.focus_on(sim.world.sectors[int(f.hq)].center))
   else:
    right_box.add_child(text_block("Select any open settled point you own, then use Territory to rebuild your HQ for $%d." % sim.HQ_REBUILD_COST,14,"e8a784"))
   separator(right_box)
   detail_header("Economy")
   right_box.add_child(lbl("$%s / day" % format_number(sim.income(0).funds),22,"edce94"))
   right_box.add_child(text_block("Industry: %d · +$%d/day" % [sim.building_count(0,"industry"),sim.building_count(0,"industry")*sim.BUILDINGS.industry.cash],14))
   right_box.add_child(text_block("Civic hubs: %d · Garrison: %d" % [sim.building_count(0,"civic"),sim.building_count(0,"guard")],14))
   right_box.add_child(text_block("Recruitment: +%s/day" % format_number(sim.troop_regen(0)),14))
   right_box.add_child(text_block("Soldiers: %s / %s" % [format_number(sim.total_soldiers(0)),format_number(sim.troop_capacity(0))],14))
   button(right_box,"Construction guide",show_building_guide)
  "buildings":
   detail_header("Construction guide","Prices increase with completed or queued facilities of the same type. Benefits activate after construction.")
   for kind in sim.PLAYABLE_BUILDINGS:
    var k=kind;var b=sim.BUILDINGS[k]
    right_box.add_child(lbl(b.name,16,"efdeba"))
    right_box.add_child(text_block("$%s  ·  %d days  ·  %d completed" % [format_number(sim.build_cost(0,k)),int(b.days),sim.building_count(0,k)],13,"a7d4c6"))
    right_box.add_child(text_block(b.detail,12))
    var issue=sim.building_unlock_issue(0,k)
    if not issue.is_empty():right_box.add_child(text_block(issue,12,"e7b6a1"))
    button(right_box,"Select "+b.name,func():set_tool(k))
    separator(right_box)
  "diplomacy":
   render_alliances()
 right_scroll.set_deferred("scroll_vertical",old)
func relation_text(n:int)->String:
 var status=sim.relations[0][n].status
 return "Ally" if status=="accord" else "At war" if status=="war" else "At peace"
func render_alliances():
 # Your alliance
 var mine=sim.alliance_of(0)
 if mine>=0:
  var a=sim.alliances[mine]
  detail_header(a.name,"Allies can't attack each other and each ally adds $%d/day to your income." % sim.ALLY_INCOME)
  for m in a.members:right_box.add_child(lbl(("• You — " if int(m)==0 else "• ")+sim.factions[int(m)].name,15,sim.factions[int(m)].color))
  button(right_box,"Leave alliance",func():op(func():return sim.leave_alliance(0),"You left the alliance."))
 else:
  detail_header("Your alliance","You are not in an alliance. Found one and invite other nations, or accept an invitation.")
  alliance_name_edit=LineEdit.new();alliance_name_edit.placeholder_text="Alliance name";alliance_name_edit.max_length=32;alliance_name_edit.text=sim.default_alliance_name(0);right_box.add_child(alliance_name_edit)
  button(right_box,"Found alliance  ·  $%d" % sim.ALLIANCE_COST,func():op_alliance(func():return sim.found_alliance(0,alliance_name_edit.text),"Alliance founded. Now invite other nations."))
 separator(right_box)
 # Pick a nation
 right_box.add_child(lbl("Nations",16,"efdeba"))
 for i in range(1,sim.faction_count()):
  var idx=i
  var b=button(right_box,"%s  ·  %s" % [sim.factions[i].name,relation_text(i)],func():rival=idx;render_right())
  b.add_theme_color_override("font_color",Color(sim.factions[i].color).lightened(0.2));b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;b.custom_minimum_size.x=0;b.add_theme_font_size_override("font_size",14)
  if rival==i:b.add_theme_stylebox_override("normal",style("34534f","83d2be",4))
  if sim.owned(i).is_empty():b.disabled=true
 separator(right_box)
 # The selected nation
 var r=sim.relations[0][rival]
 right_box.add_child(lbl(sim.factions[rival].name,19,Color(sim.factions[rival].color).lightened(0.25).to_html(false)))
 var theirs=sim.alliance_name(rival)
 right_box.add_child(text_block("%s  ·  Trust %d/100  ·  %s soldiers%s" % [relation_text(rival),int(r.trust),format_number(sim.total_soldiers(rival)),"\nMember of the "+theirs if not theirs.is_empty() else ""],14,"b9d6cf"))
 if r.status=="accord":
  right_box.add_child(text_block("Your ally. Leave your alliance to end it.",14))
  return
 # Payment you add to make the offer more attractive
 right_box.add_child(lbl("Add a payment to your offer",14,"dce7e4"))
 var pay_row=hbox(right_box,4)
 for amount in sim.PAYMENT_OPTIONS:
  var amt=amount
  var pb=button(pay_row,"None" if amt==0 else "$%d" % amt,func():offer_payment=amt;render_right(),not sim.can_pay(0,amt))
  if offer_payment==amt:pb.modulate=Color("e7bd78")
 if not sim.can_pay(0,offer_payment):offer_payment=0
 var terms=sim.peace_terms(rival,0,offer_payment) if r.status=="war" else sim.alliance_terms(rival,0,offer_payment)
 var verdict="They would ACCEPT" if terms.accept else "They would REFUSE"
 right_box.add_child(lbl("%s  (%d / %d needed)" % [verdict,int(terms.score),sim.PEACE_SCORE if r.status=="war" else sim.ACCEPT_SCORE],15,"9be6bf" if terms.accept else "f2a89a"))
 right_box.add_child(text_block(" · ".join(terms.reasons),13,"a9c3bf"))
 if r.status=="war":
  button(right_box,"Propose ceasefire"+("  ·  pay $%d" % offer_payment if offer_payment>0 else ""),func():op_alliance(func():return sim.propose_peace(0,rival,offer_payment),"Ceasefire agreed."))
 else:
  var label="Invite to your alliance" if mine>=0 else "Propose alliance"
  button(right_box,label+("  ·  pay $%d" % offer_payment if offer_payment>0 else ""),func():op_alliance(func():return sim.propose_alliance(0,rival,offer_payment),"%s joined your alliance." % sim.factions[rival].name))
  button(right_box,"Send aid  ·  $%d  (+%d trust)" % [sim.AID_COST,sim.AID_TRUST],func():op_alliance(func():return sim.send_aid(0,rival),"Aid sent."))
  var truce=sim.day<=sim.OPENING_TRUCE
  button(right_box,"Declare war" if not truce else "Declare war (after day %d)" % sim.OPENING_TRUCE,func():op(func():return sim.conflict(0,rival),"War declared. Click their land to attack."),truce)
func op_alliance(callback:Callable,success:String):
 # Like op(), but shows the exact refusal reason from the simulation.
 if not sim.founded or not sim.ending.is_empty():notify("Found your nation first.",true);return
 var ok=callback.call()
 if ok:sound.cue("order");offer_payment=0
 notify(success if ok else (sim.order_error if not sim.order_error.is_empty() else "Not available right now."),not ok)
 sim.check_end();refresh()
func create_overlay(title:String,body:String,type:String):
 if overlay!=null:overlay.queue_free()
 overlay_type=type;speed=0
 overlay=ColorRect.new();overlay.color=Color(0.025,0.044,0.063,.91);overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(overlay)
 var center=CenterContainer.new();center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);overlay.add_child(center)
 var p=panel(center,490);p.custom_minimum_size.x=520
 overlay_box=vbox(p,12);overlay_box.add_child(lbl(title,28,"efdbb1"));overlay_box.add_child(text_block(body,15))
func close_overlay():
 if overlay!=null:overlay.queue_free();overlay=null
 overlay_type=""
func show_setup():
 create_overlay("Found a nation","Pick a name and color, then click any empty land to place your headquarters. Click land to spread, drag buildings onto your land, and answer the decisions that pop up.\n\n"+sim.goal_text(),"setup")
 start_name=LineEdit.new();start_name.text="Capital Republic";start_name.max_length=32;start_name.placeholder_text="Faction name";overlay_box.add_child(start_name)
 color_choice=OptionButton.new()
 for name_text in ["Turquoise","Crimson","Royal blue","Gold","Purple","Lime","Orange","Ivory"]:color_choice.add_item(name_text)
 overlay_box.add_child(color_choice)
 difficulty_choice=OptionButton.new()
 for text in sim.DIFFICULTY_NAMES:difficulty_choice.add_item(text)
 difficulty_choice.select(1);overlay_box.add_child(difficulty_choice)
 mode_choice=OptionButton.new();mode_choice.add_item("Story campaign");mode_choice.add_item("Sandbox");overlay_box.add_child(mode_choice)
 button(overlay_box,"Begin · choose headquarters",func():
  sim.reset(start_name.text,colors[color_choice.selected],difficulty_choice.selected,mode_choice.selected==1,Time.get_ticks_usec());accumulator=0.0;expand_accumulator=0.0;map_view.fit();selected=-1;map_view.selected=-1;tab="sector";tool="expand";map_view.tool=tool;mode_label.text="Found your nation";close_overlay();notify("Choose any vacant area to found your nation.");set_commit(sim.commit_percent);refresh())
 if not save_path().is_empty():button(overlay_box,"Continue saved campaign",load_game)
 if sim.founded:button(overlay_box,"Return to current game",func():close_overlay();set_speed(last_speed))
func show_end():
 create_overlay(sim.ending,"Day %d  •  %.1f%% of the map  •  score %d" % [sim.day,sim.territory_percent(0),sim.score(0)],"end")
 button(overlay_box,"New campaign",show_setup)
 button(overlay_box,"Save final report",save_game)
 button(overlay_box,"Export playtest feedback",export_feedback)
func save_game()->bool:
 if not sim.founded:notify("Found a nation before saving.");return false
 var file=FileAccess.open(SAVE_PATH,FileAccess.WRITE)
 if file==null:notify("Save failed.");return false
 file.store_string(JSON.stringify(sim.snapshot()));file.flush()
 var ok=file.get_error()==OK;file.close()
 notify("Saved campaign locally." if ok else "Save failed.");return ok
func save_path()->String:
 for path in [SAVE_PATH]+OLDER_SAVES:
  if FileAccess.file_exists(path):return path
 return ""
func load_game():
 var path=save_path()
 if path.is_empty():notify("No saved campaign found.");return
 var data=JSON.parse_string(FileAccess.get_file_as_string(path))
 if not data is Dictionary or not sim.restore(data):notify("Incompatible save.");return
 close_overlay();accumulator=0.0;expand_accumulator=0.0;map_view.fit();selected=int(sim.factions[0].hq);map_view.selected=selected;tab="sector";tool="expand";map_view.tool=tool;mode_label.text="Mode: Command";set_commit(sim.commit_percent);refresh();set_speed(0);notify("Campaign restored. Press 1× to resume.")
func export_feedback():
 var path="user://playtest-v0.6.1.json"
 var f=FileAccess.open(path,FileAccess.WRITE)
 if f==null:return
 f.store_string(JSON.stringify({"day":sim.day,"stats":sim.stats,"tension":sim.tension,"ending":sim.ending,"story":sim.story_choices},"\t"))
 OS.shell_open(ProjectSettings.globalize_path("user://"))
 notify("Feedback diagnostics saved in the game data folder.")
func _process(delta:float):
 if speed>0 and sim.founded and overlay==null:
  # More frequent, smaller waves; retain fractional timing instead of discarding it.
  var elapsed=minf(delta,0.15)*speed
  expand_accumulator+=elapsed
  var prior=sim.expansion_message
  var prior_claims=int(sim.stats.claims)+int(sim.stats.contests)
  var pulses=0
  while expand_accumulator>=EXPANSION_PULSE and pulses<8:
   expand_accumulator-=EXPANSION_PULSE;pulses+=1
   sim.expansion_step(3)
   sim.recruit_step(EXPANSION_PULSE/DAY_DURATION)
   sim.cash_step(EXPANSION_PULSE/DAY_DURATION)
  if int(sim.stats.claims)+int(sim.stats.contests)>prior_claims:sound.cue("spread")
  accumulator+=elapsed
  if accumulator>=DAY_DURATION:
   accumulator-=DAY_DURATION
   var before=sim.events[0] if not sim.events.is_empty() else {}
   sim.tick(false)
   for e in sim.events:
    if e==before:break
    if ((str(e.text).contains(" completed:") and not str(e.text).contains(" started")) or str(e.text).begins_with(sim.factions[0].name+" completed headquarters")):sound.cue("complete")
    if str(e.text).begins_with(sim.factions[0].name+" lost its headquarters"):sound.cue("alert")
   refresh()
  map_view.day_fraction=accumulator/DAY_DURATION
  hud_accumulator+=delta
  if hud_accumulator>=0.1:
   hud_accumulator=0.0;refresh_soldiers();refresh_orders();refresh_money()
   map_view.queue_redraw()
  finance_accumulator+=delta
  if finance_accumulator>=0.6:
   finance_accumulator=0.0;refresh_resources()
  if sim.expansion_message!=prior:
   notify(sim.expansion_message);refresh()
 if overlay==null and not sim.ending.is_empty():show_end()
func _unhandled_key_input(event):
 if event is InputEventKey and event.pressed and not event.echo and overlay==null:
  match event.keycode:
   KEY_SPACE:set_speed(0 if speed>0 else last_speed)
   KEY_1:set_speed(1)
   KEY_2:set_speed(2)
   KEY_3:set_speed(4)
   KEY_I:set_tool("inspect")
   KEY_C:set_tool("expand")
   KEY_ESCAPE:stop_expansion()
   KEY_X:set_tool("contest")

func update_changed():
 if updater==null:return
 update_button.text="Update available" if updater.state=="available" else "Updating…" if updater.state=="downloading" else "Install update" if updater.state=="ready" else "Installing…" if updater.state=="installing" else "Updates"
 if overlay_type=="updates":
  if updater.state=="downloading" and update_rendered_state=="downloading" and is_instance_valid(update_progress_bar) and is_instance_valid(update_progress_label):
   update_progress_bar.value=updater.progress*100;update_progress_label.text=updater.progress_detail
  else:render_update_status()
func show_updates():
 create_overlay("Game updates","Automatic checks use the official tld-game GitHub release channel. Downloads require your approval and are verified before installation.","updates")
 render_update_status()
func install_update():
 if sim.founded and not save_game():
  updater.update_status("error","Save failed. Installation canceled to protect your campaign.");return
 updater.install()
func render_update_status():
 if overlay_type!="updates" or updater==null:return
 clear(overlay_box);update_rendered_state=updater.state
 overlay_box.add_child(lbl("Game updates",28,"efdbb1"))
 overlay_box.add_child(text_block("Current version: "+Updater.VERSION))
 overlay_box.add_child(text_block(updater.message,15,"c2d8cc"))
 if updater.state in ["downloading","verifying","ready","installing"]:
  update_progress_bar=ProgressBar.new();update_progress_bar.max_value=100;update_progress_bar.value=updater.progress*100;update_progress_bar.custom_minimum_size.y=21;overlay_box.add_child(update_progress_bar)
  update_progress_label=text_block(updater.progress_detail,12,"c2d8cc");overlay_box.add_child(update_progress_label)
 match updater.state:
  "available":button(overlay_box,"Download "+updater.remote_tag,updater.download)
  "ready":button(overlay_box,"Save and install update",install_update)
  "checking","downloading":button(overlay_box,"Cancel",updater.cancel)
  "verifying","installing":pass
  "error":
   if updater.has_verified_download():button(overlay_box,"Retry install",install_update)
   if not updater.remote_tag.is_empty():button(overlay_box,"Retry download",updater.download)
   button(overlay_box,"Check again",updater.check)
  _:button(overlay_box,"Check now",updater.check)
 var links=hbox(overlay_box,4)
 button(links,"Open Releases",updater.open_releases)
 button(links,"Update folder",updater.open_update_folder)
 button(links,"Update log",updater.open_log)
 if updater.state!="installing":button(overlay_box,"Back",func():close_overlay();set_speed(last_speed))
