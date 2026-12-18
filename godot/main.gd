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
var goal_text_label:Label
var goal_bar:ProgressBar
var attack_alert_shown:Dictionary={}
var income_label: Label
var day_label: Label
var decision_panel:PanelContainer
var decision_box:VBoxContainer
var decision_shown=-2
var alliance_name_edit:LineEdit
var offer_payment=0
var nego_with=-1
var nego_goal="alliance"
var nego_payment=0
var nego_war_target=-1
var nego_result=""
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
const SAVE_PATH="user://tld_save_v080.json"
const OLDER_SAVES=["user://tld_save_v070.json","user://tld_save_v061.json","user://tld_save_v060.json","user://tld_save_v050.json","user://tld_save_v044.json","user://tld_save_v042.json","user://tld_save_v04.json","user://tld_save_v03.json"]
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
func style(bg:String,border:String="293c46",radius:int=8,shadow:int=0)->StyleBoxFlat:
 var s=StyleBoxFlat.new()
 s.bg_color=Color(bg);s.border_color=Color(border);s.set_border_width_all(1);s.set_corner_radius_all(radius)
 s.content_margin_left=12;s.content_margin_right=12;s.content_margin_top=9;s.content_margin_bottom=9
 s.anti_aliasing=true;s.corner_detail=10
 if shadow>0:s.shadow_size=shadow;s.shadow_color=Color(0,0,0,0.38);s.shadow_offset=Vector2(0,3)
 return s
var ui_font:SystemFont
var ui_font_bold:SystemFont
func make_font(weight:int)->SystemFont:
 # Crisp system UI font (Segoe UI on Windows) with smooth antialiasing.
 var f=SystemFont.new()
 f.font_names=PackedStringArray(["Segoe UI","Segoe UI Variable Text","Inter","Noto Sans","Ubuntu","DejaVu Sans","Arial"])
 f.font_weight=weight;f.antialiasing=TextServer.FONT_ANTIALIASING_GRAY;f.hinting=TextServer.HINTING_LIGHT
 f.subpixel_positioning=TextServer.SUBPIXEL_POSITIONING_AUTO;f.allow_system_fallback=true
 return f
func theme_make()->Theme:
 var t=Theme.new()
 ui_font=make_font(500);ui_font_bold=make_font(650)
 t.default_font=ui_font
 t.default_font_size=16
 t.set_color("font_color","Label",Color("e6ece8"))
 for kind in ["Button","OptionButton","CheckBox"]:
  t.set_color("font_color",kind,Color("e2ece9"))
  t.set_color("font_hover_color",kind,Color("ffffff"))
  t.set_color("font_pressed_color",kind,Color("fff4dc"))
  t.set_color("font_disabled_color",kind,Color("6f7e86"))
  t.set_stylebox("normal",kind,style("1a2a34","33495300",7))
  t.set_stylebox("hover",kind,style("243a45","6fae9e",7))
  t.set_stylebox("pressed",kind,style("2d4f4a","8fdcc6",7))
  t.set_stylebox("disabled",kind,style("141f27","22323a00",7))
  t.set_stylebox("focus",kind,StyleBoxEmpty.new())
 t.set_stylebox("panel","PanelContainer",style("0f1a22ee","2a3e48",10,12))
 t.set_stylebox("panel","TooltipPanel",style("101c24f4","4f7a72",8,10))
 t.set_color("font_color","TooltipLabel",Color("e6ece8"))
 t.set_stylebox("background","ProgressBar",style("22323b","22323b",5))
 var fill=style("e2b471","e2b471",5);t.set_stylebox("fill","ProgressBar",fill)
 var grab=style("3b525c","3b525c00",4);grab.content_margin_left=3;grab.content_margin_right=3
 t.set_stylebox("grabber","VScrollBar",grab);t.set_stylebox("grabber_highlight","VScrollBar",style("56757f","56757f00",4))
 var track=StyleBoxEmpty.new();track.content_margin_left=4;track.content_margin_right=4
 t.set_stylebox("scroll","VScrollBar",track)
 t.set_constant("separation","HSeparator",10);t.set_constant("separation","VSeparator",10)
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
func small_button(parent:Node,txt:String,cb:Callable,disabled:bool=false)->Button:
 var b=button(parent,txt,cb,disabled);b.custom_minimum_size.y=28;b.add_theme_font_size_override("font_size",13);return b
func float_panel(parent:Control,preset:int,offset:Vector2)->PanelContainer:
 var p=PanelContainer.new();p.add_theme_stylebox_override("panel",style("0e1920e8","2a3e48",10,12));parent.add_child(p)
 p.set_anchors_and_offsets_preset(preset)
 p.position+=offset
 if preset in [Control.PRESET_TOP_RIGHT,Control.PRESET_BOTTOM_RIGHT]:p.grow_horizontal=Control.GROW_DIRECTION_BEGIN
 if preset in [Control.PRESET_BOTTOM_LEFT,Control.PRESET_BOTTOM_RIGHT,Control.PRESET_CENTER_BOTTOM]:p.grow_vertical=Control.GROW_DIRECTION_BEGIN
 return p
func short_number(value:int)->String:
 # 950 · 9.5k · 147k · 1.2M, like a quick-glance HUD.
 var v=absi(value);var sign_text="-" if value<0 else ""
 if v<1000:return sign_text+str(v)
 if v<10000:return sign_text+("%.1fk" % (v/1000.0)).replace(".0k","k")
 if v<1000000:return sign_text+"%dk" % (v/1000)
 return sign_text+("%.1fM" % (v/1000000.0)).replace(".0M","M")
func _ready():
 theme=theme_make()
 sound=Sound.new();add_child(sound)
 sim.reset("Capital Republic",colors[0],1,false,Time.get_ticks_msec())
 # v0.7: the map fills the window; everything else floats over it in small boxes.
 map_panel=PanelContainer.new();map_panel.add_theme_stylebox_override("panel",StyleBoxEmpty.new());map_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(map_panel)
 map_view=StrategyMap.new();map_view.sim=sim;map_view.font=ui_font;map_view.custom_minimum_size=Vector2(350,350);map_panel.add_child(map_view);map_view.sector_clicked.connect(on_sector);map_view.building_placed.connect(on_building_placed)
 var hud=Control.new();hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);hud.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(hud)
 # Top left: game clock, speed and menu.
 var clock=float_panel(hud,Control.PRESET_TOP_LEFT,Vector2(10,10))
 var clock_box=vbox(clock,4)
 var title_row=hbox(clock_box,10)
 title_row.add_child(lbl("THE LAST DOCTRINE",16,"ecd5ab"))
 day_label=lbl("DAY 01",16,"e6e8df");title_row.add_child(day_label)
 truce_label=lbl("TRUCE",13,"a2b6bb");title_row.add_child(truce_label)
 var speed_row=hbox(clock_box,4)
 for s in [0,1,2,4]:
  var b=small_button(speed_row,"Ⅱ" if s==0 else "%d×" % s,func():set_speed(s));speed_buttons.append(b)
 speed_row.add_child(VSeparator.new())
 small_button(speed_row,"Save",save_game);small_button(speed_row,"Load",load_game);small_button(speed_row,"New",show_setup)
 update_button=small_button(speed_row,"Updates",show_updates)
 sound_button=small_button(speed_row,"SFX On" if sound.enabled else "SFX Off",toggle_sound)
 mode_label=lbl("Found your nation",13,"b9cbc6");clock_box.add_child(mode_label)
 # Goal bar: how close you are to winning (50% of the map).
 goal_text_label=lbl("GOAL 50% of the map",12,"c6dad9");clock_box.add_child(goal_text_label)
 goal_bar=ProgressBar.new();goal_bar.max_value=50;goal_bar.show_percentage=false;goal_bar.custom_minimum_size=Vector2(0,8);clock_box.add_child(goal_bar)
 # Top right: ranking, your attacks, incoming offers.
 var board=float_panel(hud,Control.PRESET_TOP_RIGHT,Vector2(-10,10));board.custom_minimum_size.x=300
 var board_box=vbox(board,3)
 board_box.add_child(lbl("NATIONS",13,"e2c696"))
 nations_box=vbox(board_box,1)
 board_box.add_child(lbl("YOUR ATTACKS",13,"e2c696"))
 front_box=vbox(board_box,2)
 offer_box=vbox(board_box,3)
 # Right drawer: details, alliances, economy. Hidden until opened.
 right_panel=PanelContainer.new();right_panel.add_theme_stylebox_override("panel",style("0e1920f0","2a3e48",10,14));right_panel.clip_contents=true;hud.add_child(right_panel)
 right_panel.anchor_left=1;right_panel.anchor_right=1;right_panel.anchor_top=0;right_panel.anchor_bottom=1
 right_panel.grow_horizontal=Control.GROW_DIRECTION_BEGIN;right_panel.offset_left=-350;right_panel.offset_right=-10;right_panel.offset_top=400;right_panel.offset_bottom=-205
 right_panel.visible=false
 var right_layout=vbox(right_panel,6)
 var navigation=hbox(right_layout,4)
 small_button(navigation,"Territory",func():set_tab("sector"))
 small_button(navigation,"Alliances",func():set_tab("diplomacy"))
 small_button(navigation,"Economy",func():set_tab("government"))
 small_button(navigation,"Log",func():set_tab("log"))
 var close=small_button(navigation,"✕",toggle_sidebar);close.tooltip_text="Close panel"
 right_scroll=ScrollContainer.new();right_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;right_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL;right_layout.add_child(right_scroll)
 right_box=vbox(right_scroll,8);right_box.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 # Bottom left: news feed.
 var news=float_panel(hud,Control.PRESET_BOTTOM_LEFT,Vector2(10,-150));news.custom_minimum_size.x=400
 news.grow_vertical=Control.GROW_DIRECTION_BEGIN
 var news_box=vbox(news,2)
 var news_head=hbox(news_box,6);news_head.add_child(lbl("NEWS",13,"e2c696"))
 var news_fill=Control.new();news_fill.size_flags_horizontal=Control.SIZE_EXPAND_FILL;news_head.add_child(news_fill)
 small_button(news_head,"Full log",func():right_panel.visible=true;set_tab("log"))
 small_button(news_head,"Feedback",export_feedback)
 feed=lbl("",13,"d6e9e5");feed.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;feed.custom_minimum_size.x=380;news_box.add_child(feed)
 # Bottom right: zoom.
 var zoom=float_panel(hud,Control.PRESET_BOTTOM_RIGHT,Vector2(-10,-150));zoom.grow_horizontal=Control.GROW_DIRECTION_BEGIN;zoom.grow_vertical=Control.GROW_DIRECTION_BEGIN
 var zoom_row=hbox(zoom,4)
 small_button(zoom_row,"Command [C]",func():set_tool("expand"))
 small_button(zoom_row,"Inspect [I]",func():set_tool("inspect"))
 small_button(zoom_row,"−",func():map_view.zoom_by(0.8,map_view.size/2))
 small_button(zoom_row,"+",func():map_view.zoom_by(1.25,map_view.size/2))
 small_button(zoom_row,"Fit",func():map_view.fit())
 # Bottom center: one thin command bar.
 var bar_panel=float_panel(hud,Control.PRESET_CENTER_BOTTOM,Vector2(0,-10));bar_panel.grow_horizontal=Control.GROW_DIRECTION_BOTH;bar_panel.grow_vertical=Control.GROW_DIRECTION_BEGIN
 var bar=vbox(bar_panel,4)
 var tips=vbox(bar,2)
 notice=lbl("Click empty land to found your nation.",14,"d1e4df");notice.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;notice.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;notice.custom_minimum_size.x=200;tips.add_child(notice)
 build_info_label=lbl("",13,"cfe5dc");build_info_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;build_info_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;build_info_label.custom_minimum_size.x=200;tips.add_child(build_info_label)
 var command=hbox(bar,14)
 var force=vbox(command,1);force.custom_minimum_size.x=220
 troop_label=lbl("SOLDIERS 0 / 0",20,"e7fff2");force.add_child(troop_label)
 troop_bar=ProgressBar.new();troop_bar.show_percentage=false;troop_bar.custom_minimum_size.y=6
 var bar_fill=style("63c9b1","63c9b1",4);bar_fill.content_margin_top=2;bar_fill.content_margin_bottom=2
 var bar_bg=style("22323b","22323b",4);bar_bg.content_margin_top=2;bar_bg.content_margin_bottom=2
 troop_bar.add_theme_stylebox_override("fill",bar_fill);troop_bar.add_theme_stylebox_override("background",bar_bg);force.add_child(troop_bar)
 troop_detail=lbl("Available 0 · Deployed 0",13,"c0e9d6");force.add_child(troop_detail)
 command.add_child(VSeparator.new())
 var orders=vbox(command,2)
 orders.add_child(lbl("ATTACK WITH",12,"c6dad9"))
 var commit_controls=hbox(orders,3)
 for pct in [20,35,50,75,100]:
  var b=small_button(commit_controls,str(pct)+"%",func():set_commit(pct));fraction_buttons.append(b);b.custom_minimum_size.x=40
 small_button(commit_controls,"Recall [Esc]",stop_expansion)
 command.add_child(VSeparator.new())
 var money=vbox(command,1);money.custom_minimum_size.x=150
 funds_label=lbl("DOLLARS  —",20,"ecd5ab");money.add_child(funds_label)
 income_label=lbl("+$0/s",13,"d8c79a");money.add_child(income_label)
 command.add_child(VSeparator.new())
 var construction=hbox(command,4)
 for kind in sim.PLAYABLE_BUILDINGS:
  var k=kind
  var card=BuildingCard.new()
  card.kind=k;card.display_name=sim.BUILDINGS[k].name;card.marker=sim.BUILDINGS[k].icon
  card.add_theme_font_size_override("font_size",13);card.custom_minimum_size=Vector2(88,50)
  card.pressed.connect(func():set_tool(k))
  card.mouse_entered.connect(func():hovered_building=k;refresh_build_info())
  card.mouse_exited.connect(func():hovered_building="";refresh_build_info())
  construction.add_child(card);build_cards[k]=card
 command.add_child(VSeparator.new())
 var menus=vbox(command,3)
 small_button(menus,"Alliances",func():right_panel.visible=true;set_tab("diplomacy"))
 small_button(menus,"Economy",func():right_panel.visible=true;set_tab("government"))
 # Story decisions pop up at the top center without pausing the game.
 decision_panel=PanelContainer.new();decision_panel.custom_minimum_size.x=420;decision_panel.add_theme_stylebox_override("panel",style("15242cf4","d9b06d",12,16));decision_panel.visible=false;hud.add_child(decision_panel)
 decision_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP);decision_panel.grow_horizontal=Control.GROW_DIRECTION_BOTH;decision_panel.offset_top=150
 decision_box=vbox(decision_panel,8)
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
  if owned_fronts.is_empty():front_box.add_child(lbl("None — click land to attack",13,"9fb3b9"))
  for f in owned_fronts:
   var row=hbox(front_box,5);var fid=int(f.id)
   var l=lbl("",13,"dcefeb");l.size_flags_horizontal=Control.SIZE_EXPAND_FILL;l.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;row.add_child(l);front_labels[fid]=l
   small_button(row,"Recall",func():sim.recall_front(fid);refresh();notify("Operation recalled."))
 for f in owned_fronts:
  var fid=int(f.id)
  if front_labels.has(fid):
   front_labels[fid].text="%s  ·  %s" % ["Empty land" if int(f.enemy)<0 else "→ "+sim.factions[int(f.enemy)].name,short_number(int(f.troops))]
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
 return "%s  %s\n$%s" % [b.icon,b.name,short_number(sim.build_cost(0,k))]
func refresh_build_info():
 if build_info_label==null:return
 var k=hovered_building if sim.BUILDINGS.has(hovered_building) else tool
 if not sim.BUILDINGS.has(k):
  build_info_label.text="Drag a building icon onto your land."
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
 troop_label.text="SOLDIERS  %s / %s" % [short_number(total),short_number(cap)]
 troop_label.tooltip_text="Total recruited soldiers (available + deployed) / current capacity. Capacity grows with headquarters upgrades, settled territory, civic hubs, and garrisons."
 troop_detail.text="Ready %s  ·  Fighting %s  ·  %s" % [short_number(sim.available_troops(0)),short_number(sim.committed(0)),"Full" if total>=cap else "+"+short_number(roundi(rate/DAY_DURATION))+"/s"]
 troop_detail.tooltip_text="Only available soldiers can be committed. Recruitment pauses at capacity."
 troop_bar.max_value=maxi(1,cap);troop_bar.value=mini(cap,total)
 troop_bar.tooltip_text=troop_label.tooltip_text
func refresh_money():
 var f=sim.factions[0];var inc=sim.income(0)
 funds_label.text="DOLLARS  $%s" % short_number(int(f.funds))
 income_label.text="+$%s/s  ·  +$%s/day" % [("%.1f" % (inc.funds/DAY_DURATION)).replace(".0",""),short_number(int(inc.funds))]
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
  card.tooltip_text=sim.BUILDINGS[k].short+" · "+sim.BUILDINGS[k].detail+"\n"+("Drag onto owned land." if issue.is_empty() else issue)
 refresh_build_info()
 refresh_orders()
 refresh_decision()
 day_label.text="DAY %02d" % sim.day
func refresh_goal():
 if goal_bar==null or not sim.founded:return
 var mine=sim.territory_percent(0);var top=sim.leader()
 goal_bar.value=minf(mine,50.0)
 if top==0:goal_text_label.text="GOAL 50%%  ·  You lead with %.1f%%" % mine
 else:goal_text_label.text="GOAL 50%%  ·  You %.1f%%  ·  %s %.1f%%" % [mine,sim.factions[top].name.split(" ")[0],sim.territory_percent(top)]
 if sim.last_attack_on_player!=attack_alert_shown and not sim.last_attack_on_player.is_empty():
  attack_alert_shown=sim.last_attack_on_player.duplicate()
  var a=sim.last_attack_on_player
  notify("⚠ %s (%s) is attacking you!" % [sim.factions[int(a.from)].name,short_number(int(a.troops))],true)
func refresh():
 refresh_resources()
 refresh_goal()
 clear(offer_box)
 for n in sim.peace_offers.keys().slice(0,1):
  var other=int(n)
  offer_box.add_child(text_block(sim.factions[other].name+" asks for a ceasefire",13,"f2c995"))
  var answer=hbox(offer_box,4)
  small_button(answer,"Negotiate",func():open_negotiation(other))
  small_button(answer,"Accept peace",func():op(func():return sim.answer_peace(other,true),"Ceasefire agreed."))
  small_button(answer,"Keep fighting",func():op(func():return sim.answer_peace(other,false),"Offer rejected."))
 for n in sim.offers.keys().slice(0,1):
  var other=int(n)
  var their=sim.alliance_name(other)
  offer_box.add_child(text_block(sim.factions[other].name+" invites you to "+("join the "+their if not their.is_empty() else "form an alliance"),13,"a7e3cf"))
  var choices=hbox(offer_box,4)
  small_button(choices,"Accept",func():op(func():return sim.answer_offer(other,true),"Alliance formed."))
  small_button(choices,"Decline",func():op(func():return sim.answer_offer(other,false),"Offer declined."))
 for n in sim.demands.keys().slice(0,1):
  var other=int(n);var d=sim.demands[n]
  var text="%s demands $%s in tribute, or it attacks" % [sim.factions[other].name,short_number(int(d.amount))] if d.kind=="tribute" else "%s will stop the war if you pay $%s" % [sim.factions[other].name,short_number(int(d.amount))]
  offer_box.add_child(text_block(text,13,"f2a89a"))
  var reply=hbox(offer_box,4)
  small_button(reply,"Pay $%s" % short_number(int(d.amount)),func():op_alliance(func():return sim.answer_demand(other,true),"Paid."),not sim.can_pay(0,int(d.amount)))
  small_button(reply,"Refuse",func():op_alliance(func():return sim.answer_demand(other,false),"Demand refused."))
  small_button(reply,"Negotiate",func():open_negotiation(other))
 var waiting=sim.offers.size()+sim.peace_offers.size()-mini(1,sim.offers.size())-mini(1,sim.peace_offers.size())
 if waiting>0:offer_box.add_child(lbl("+%d more offers" % waiting,12,"9fb3b9"))
 refresh_decision()
 refresh_ranking()
 var lines=[]
 for i in range(mini(5,sim.events.size())):
  lines.append("%02d  %s" % [sim.events[i].day,sim.events[i].text])
 feed.text="\n".join(lines)
 render_right();map_view.queue_redraw()
func refresh_ranking():
 # Compact ranking: rank, nation, share of the map, soldiers. Click a rival to open diplomacy.
 clear(nations_box)
 var ranked=range(sim.faction_count()).filter(func(i):return not sim.owned(i).is_empty() or i==0)
 ranked.sort_custom(func(a,b):return sim.owned(a).size()>sim.owned(b).size())
 for r in range(ranked.size()):
  var i=int(ranked[r]);var index=i
  var row=hbox(nations_box,6)
  row.add_child(lbl(("▶" if i==0 else str(r+1)),13,"e7bd78" if i==0 else "8fa3a8"))
  var name_button=Button.new();name_button.flat=true;name_button.text=sim.factions[i].name;name_button.alignment=HORIZONTAL_ALIGNMENT_LEFT
  name_button.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;name_button.size_flags_horizontal=Control.SIZE_EXPAND_FILL;name_button.custom_minimum_size=Vector2(60,22)
  name_button.add_theme_font_size_override("font_size",13);name_button.add_theme_color_override("font_color",Color(sim.factions[i].color).lightened(0.18))
  var tag=sim.alliance_name(i)
  name_button.tooltip_text=sim.factions[i].name+(("\n"+tag) if not tag.is_empty() else "")+("\nAt war with you" if i>0 and sim.relations[0][i].status=="war" else "")
  name_button.pressed.connect(func():right_panel.visible=true;rival=index if index>0 else 1;set_tab("diplomacy") if index>0 else set_tab("sector"))
  row.add_child(name_button)
  if i>0 and sim.relations[0][i].status=="war":row.add_child(lbl("WAR",11,"f08383"))
  elif i>0 and sim.relations[0][i].status=="accord":row.add_child(lbl("ALLY",11,"8fe0b8"))
  var pct=lbl("%.1f%%" % sim.territory_percent(i),13,"dce7e4");pct.custom_minimum_size.x=46;pct.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT;row.add_child(pct)
  var men=lbl(short_number(sim.total_soldiers(i)),13,"b9d6cf");men.custom_minimum_size.x=40;men.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT;row.add_child(men)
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
 if not affordable:button(row,"Ask me later",func():sim.defer_decision();notify("This decision will come back in 5 days.");refresh())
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
 button(right_box,"Negotiate with %s…" % sim.factions[rival].name.split(" ")[0],func():open_negotiation(rival))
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
# --- Negotiation screen ------------------------------------------------------
func open_negotiation(n:int):
 if not sim.founded or n<=0 or n>=sim.faction_count():return
 nego_with=n;nego_payment=0;nego_result=""
 var status=sim.relations[0][n].status
 nego_goal="ceasefire" if status=="war" else "join_war" if status=="accord" else "alliance"
 nego_war_target=-1
 for k in range(1,sim.faction_count()):
  if k!=n and sim.relations[0][k].status=="war":nego_war_target=k;break
 render_negotiation()
func goal_label(goal:String)->String:
 return {"alliance":"Alliance","ceasefire":"Ceasefire","join_war":"Join my war"}[goal]
func render_negotiation():
 var n=nego_with
 var r=sim.relations[0][n]
 create_overlay("Negotiate with "+sim.factions[n].name,"%s  ·  Trust %d/100  ·  %s soldiers%s" % [relation_text(n),int(r.trust),short_number(sim.total_soldiers(n)),("  ·  "+sim.alliance_name(n)) if not sim.alliance_name(n).is_empty() else ""],"negotiation")
 overlay_box.add_child(lbl("YOU ASK FOR",13,"e2c696"))
 var goals=hbox(overlay_box,4)
 for goal in sim.NEGOTIATION_GOALS:
  var g=goal
  var allowed=(g=="ceasefire")==(r.status=="war") and not (g=="alliance" and r.status=="accord")
  var gb=small_button(goals,goal_label(g),func():nego_goal=g;nego_result="";render_negotiation(),not allowed)
  if nego_goal==g:gb.modulate=Color("e7bd78")
 if nego_goal=="join_war":
  overlay_box.add_child(lbl("Declare war on:",13,"c6dad9"))
  var targets=hflow(overlay_box)
  for k in range(1,sim.faction_count()):
   if k==n or sim.owned(k).is_empty():continue
   var t=k
   var tb=small_button(targets,sim.factions[k].name,func():nego_war_target=t;nego_result="";render_negotiation())
   tb.add_theme_color_override("font_color",Color(sim.factions[k].color).lightened(0.2))
   if nego_war_target==k:tb.modulate=Color("e7bd78")
 overlay_box.add_child(lbl("YOU OFFER",13,"e2c696"))
 var pay_row=hbox(overlay_box,4)
 for amount in [0,100,250,500,1000]:
  var amt=amount
  var pb=small_button(pay_row,"Nothing" if amt==0 else "$%s" % short_number(amt),func():nego_payment=amt;nego_result="";render_negotiation(),not sim.can_pay(0,amt))
  if nego_payment==amt:pb.modulate=Color("e7bd78")
 var terms=sim.negotiation_terms(nego_goal,n,0,nego_payment,nego_war_target)
 var needed=sim.PEACE_SCORE if nego_goal=="ceasefire" else sim.ACCEPT_SCORE
 overlay_box.add_child(lbl("%s  (%d / %d needed)" % ["They would ACCEPT" if terms.accept else "They would REFUSE",int(terms.score),needed],17,"9be6bf" if terms.accept else "f2a89a"))
 overlay_box.add_child(text_block(" · ".join(terms.reasons),13,"a9c3bf"))
 if not nego_result.is_empty():overlay_box.add_child(text_block(nego_result,14,"f4e2bb"))
 var counter=-1 if terms.accept else sim.counter_offer(nego_goal,n,0,nego_payment,nego_war_target)
 var actions=hbox(overlay_box,6)
 button(actions,"Send offer"+(" · $%s" % short_number(nego_payment) if nego_payment>0 else ""),func():send_negotiation(nego_payment))
 if counter>0:
  button(actions,"Accept their price · $%s" % short_number(counter),func():send_negotiation(counter),not sim.can_pay(0,counter))
 button(actions,"Close",func():close_overlay();refresh();set_speed(last_speed))
func send_negotiation(amount:int):
 var n=nego_with
 if sim.negotiate(nego_goal,0,n,amount,nego_war_target):
  sound.cue("complete");close_overlay();notify("%s agreed: %s." % [sim.factions[n].name,goal_label(nego_goal).to_lower()]);refresh();set_speed(last_speed);return
 sound.cue("error")
 var counter=sim.counter_offer(nego_goal,n,0,amount,nego_war_target)
 nego_payment=amount
 nego_result=("They refused, but would do it for $%s." % short_number(counter)) if counter>0 else "They refused. No price will change their mind right now."
 render_negotiation()
func hflow(parent:Node)->HFlowContainer:
 var f=HFlowContainer.new();f.add_theme_constant_override("h_separation",4);f.add_theme_constant_override("v_separation",4);parent.add_child(f);return f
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
 var path="user://playtest-v0.8.0.json"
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
