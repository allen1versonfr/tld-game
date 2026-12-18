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
var counter_button:Button
var counter_target:int=-1
var counter_until:int=0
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
const SAVE_PATH="user://tld_save_v0100.json"
const OLDER_SAVES=["user://tld_save_v090.json","user://tld_save_v080.json","user://tld_save_v070.json","user://tld_save_v061.json","user://tld_save_v060.json","user://tld_save_v050.json","user://tld_save_v044.json","user://tld_save_v042.json","user://tld_save_v04.json","user://tld_save_v03.json"]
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
 # 950 · 9.5K · 147K · 1.2M, like a quick-glance HUD.
 var v=absi(value);var sign_text="-" if value<0 else ""
 if v<1000:return sign_text+str(v)
 if v<100000:return sign_text+("%.1fK" % (v/1000.0)).replace(".0K","K")
 if v<1000000:return sign_text+"%dK" % (v/1000)
 return sign_text+("%.1fM" % (v/1000000.0)).replace(".0M","M")
func _ready():
 theme=theme_make()
 sound=Sound.new();add_child(sound)
 sim.spread_ai=true # rivals think in separate frames, so the game never freezes on a new day
 sim.reset("Capital Republic",colors[0],1,false,Time.get_ticks_msec(),"world")
 # v0.7: the map fills the window; everything else floats over it in small boxes.
 map_panel=PanelContainer.new();map_panel.add_theme_stylebox_override("panel",StyleBoxEmpty.new());map_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(map_panel)
 map_view=StrategyMap.new();map_view.sim=sim;map_view.font=ui_font;map_view.custom_minimum_size=Vector2(350,350);map_panel.add_child(map_view);map_view.sector_clicked.connect(on_sector);map_view.building_placed.connect(on_building_placed);map_view.sector_right_clicked.connect(on_sector_right)
 var hud=Control.new();hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);hud.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(hud)
 build_hud(hud)
 set_commit(sim.commit_percent)
 refresh()
 show_setup()
 updater=Updater.new();add_child(updater);updater.changed.connect(update_changed);updater.call_deferred("check")
const COMMIT_STEPS=[10,25,35,50,75]
const HudIcon = preload("res://hud_icon.gd")
var shop_panel:PanelContainer
var shop_cards={}
var player_swatch:ColorRect
var player_name_label:Label
var player_share_label:Label
var attack_pct_label:Label
var attack_info_label:Label
var commit_marker:ColorRect
var rank_button:Button
var nations_panel:PanelContainer
var front_head:Label
var orders_panel:PanelContainer
var goal_marker:ColorRect
var leader_label:Label
var tips_panel:PanelContainer
var command_bar:PanelContainer
var hq_panel:PanelContainer
var hq_box:VBoxContainer
var map_choice:OptionButton
func header(parent:Node,txt:String,col:String="8fa6ab")->Label:
 var l=lbl(txt,11,col);l.add_theme_font_override("font",ui_font_bold);parent.add_child(l);return l
func big(parent:Node,txt:String,size_px:int,col:String)->Label:
 var l=lbl(txt,size_px,col);l.add_theme_font_override("font",ui_font_bold);parent.add_child(l);return l
func slim_bar(parent:Node,fill_col:String,height:int=6)->ProgressBar:
 var b=ProgressBar.new();b.show_percentage=false;b.custom_minimum_size.y=height
 var f=style(fill_col,fill_col,3);f.content_margin_top=0;f.content_margin_bottom=0
 var g=style("22323b","22323b",3);g.content_margin_top=0;g.content_margin_bottom=0
 b.add_theme_stylebox_override("fill",f);b.add_theme_stylebox_override("background",g);parent.add_child(b);return b
func bar_marker(bar:Control,col:String)->ColorRect:
 # A thin gold tick drawn on top of a bar (attack size, win goal).
 var m=ColorRect.new();m.color=Color(col);m.mouse_filter=Control.MOUSE_FILTER_IGNORE;m.custom_minimum_size=Vector2(3,0)
 m.anchor_top=0;m.anchor_bottom=1;m.offset_top=-3;m.offset_bottom=3;m.offset_left=-1;m.offset_right=2;bar.add_child(m);return m
func place_marker(m:ColorRect,fraction:float):
 m.anchor_left=clampf(fraction,0,1);m.anchor_right=m.anchor_left;m.offset_left=-1;m.offset_right=2
func vline(parent:Node):
 var v=VSeparator.new();v.add_theme_constant_override("separation",6);parent.add_child(v)
func build_hud(hud:Control):
 # ---- Top left: truce timer, map-control race, clock and menu.
 var clock=float_panel(hud,Control.PRESET_TOP_LEFT,Vector2(10,10));clock.custom_minimum_size.x=330
 var clock_box=vbox(clock,5)
 var title_row=hbox(clock_box,10)
 header(title_row,"THE LAST DOCTRINE","e2c696")
 var spacer=Control.new();spacer.size_flags_horizontal=Control.SIZE_EXPAND_FILL;title_row.add_child(spacer)
 day_label=big(title_row,"DAY 01",14,"e6e8df")
 truce_label=big(clock_box,"TRUCE",15,"9fd8ff")
 truce_label.tooltip_text="Nobody can attack another nation until the truce ends. Spread into empty land while it lasts."
 header(clock_box,"MAP CONTROL")
 goal_bar=slim_bar(clock_box,"63c9b1",10);goal_bar.max_value=100
 goal_marker=bar_marker(goal_bar,"e7bd78");place_marker(goal_marker,0.5)
 goal_bar.tooltip_text="Hold half the map (gold line) to win."
 var race=hbox(clock_box,8)
 goal_text_label=lbl("You 0%",13,"dfeae6");race.add_child(goal_text_label)
 var race_fill=Control.new();race_fill.size_flags_horizontal=Control.SIZE_EXPAND_FILL;race.add_child(race_fill)
 header(race,"GOAL 50%","e7bd78")
 leader_label=lbl("",13,"f0cd84");clock_box.add_child(leader_label)
 var speed_row=hbox(clock_box,4)
 for sp in [0,1,2,4]:
  var b=small_button(speed_row,"Ⅱ" if sp==0 else "%d×" % sp,func():set_speed(sp));speed_buttons.append(b);b.custom_minimum_size.x=34
 var menu=MenuButton.new();menu.text="☰ Menu";menu.flat=false;menu.add_theme_font_size_override("font_size",13);menu.custom_minimum_size.y=28;speed_row.add_child(menu)
 var pop=menu.get_popup()
 for item in ["Save game","Load game","New game","Alliances","Economy","Building guide","Game log","Send feedback","Check for updates"]:pop.add_item(item)
 pop.id_pressed.connect(menu_pick)
 sound_button=small_button(speed_row,"♪ On" if sound.enabled else "♪ Off",toggle_sound)
 update_button=small_button(speed_row,"Updates",show_updates);update_button.visible=false
 mode_label=lbl("Found your nation",12,"9fb3b9");clock_box.add_child(mode_label)
 # ---- Top right: rank pill; the full list opens on click. Attacks and offers appear under it.
 var right_col=VBoxContainer.new();right_col.add_theme_constant_override("separation",6);right_col.mouse_filter=Control.MOUSE_FILTER_IGNORE;hud.add_child(right_col)
 right_col.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT);right_col.grow_horizontal=Control.GROW_DIRECTION_BEGIN;right_col.position+=Vector2(-10,10);right_col.custom_minimum_size.x=300
 rank_button=Button.new();rank_button.text="#1 • 0%";rank_button.add_theme_font_override("font",ui_font_bold);rank_button.add_theme_font_size_override("font_size",16)
 rank_button.add_theme_stylebox_override("normal",style("0e1920e8","e7bd78",16,8));rank_button.add_theme_stylebox_override("hover",style("1a2a34f0","ffd58f",16,8))
 rank_button.size_flags_horizontal=Control.SIZE_SHRINK_END;rank_button.tooltip_text="Your rank and share of the map. Click to see every nation."
 rank_button.pressed.connect(func():nations_panel.visible=not nations_panel.visible);right_col.add_child(rank_button)
 nations_panel=PanelContainer.new();nations_panel.add_theme_stylebox_override("panel",style("0e1920e8","2a3e48",10,12));nations_panel.visible=false;right_col.add_child(nations_panel)
 var nations_layout=vbox(nations_panel,3);header(nations_layout,"NATIONS  ·  click one to talk","e2c696")
 nations_box=vbox(nations_layout,1)
 orders_panel=PanelContainer.new();orders_panel.add_theme_stylebox_override("panel",style("0e1920e8","2a3e48",10,12));right_col.add_child(orders_panel)
 var board_box=vbox(orders_panel,3)
 front_head=header(board_box,"YOUR ATTACKS","e2c696")
 front_box=vbox(board_box,2)
 offer_box=vbox(board_box,3)
 # ---- Right drawer: details, alliances, economy. Hidden until opened.
 right_panel=PanelContainer.new();right_panel.add_theme_stylebox_override("panel",style("0e1920f0","2a3e48",10,14));right_panel.clip_contents=true;hud.add_child(right_panel)
 right_panel.anchor_left=1;right_panel.anchor_right=1;right_panel.anchor_top=0;right_panel.anchor_bottom=1
 right_panel.grow_horizontal=Control.GROW_DIRECTION_BEGIN;right_panel.offset_left=-360;right_panel.offset_right=-10;right_panel.offset_top=60;right_panel.offset_bottom=-150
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
 # ---- Bottom: one full-width command bar.
 var bar_panel=PanelContainer.new();bar_panel.add_theme_stylebox_override("panel",style("0b151cf2","2a3e48",12,14));hud.add_child(bar_panel);command_bar=bar_panel
 bar_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM);bar_panel.grow_horizontal=Control.GROW_DIRECTION_BOTH;bar_panel.grow_vertical=Control.GROW_DIRECTION_BEGIN;bar_panel.position.y-=8
 var command=hbox(bar_panel,5)
 # Player.
 var who=vbox(command,3);who.custom_minimum_size.x=96
 var who_row=hbox(who,6)
 player_swatch=ColorRect.new();player_swatch.custom_minimum_size=Vector2(14,14);player_swatch.size_flags_vertical=Control.SIZE_SHRINK_CENTER;who_row.add_child(player_swatch)
 player_name_label=big(who_row,"Your nation",14,"eef3ef");player_name_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;player_name_label.custom_minimum_size.x=74;player_name_label.clip_text=true
 player_share_label=lbl("0% of the map",12,"a9bfc0");who.add_child(player_share_label)
 vline(command)
 # Soldiers.
 var force=vbox(command,2);force.custom_minimum_size.x=150
 header(force,"SOLDIERS")
 troop_label=big(force,"0 / 0",22,"7ef0b6")
 troop_bar=slim_bar(force,"63c9b1",7)
 commit_marker=bar_marker(troop_bar,"e7bd78")
 troop_detail=lbl("Ready 0 · Fighting 0",11,"a9d9c4");force.add_child(troop_detail)
 vline(command)
 # Attack size.
 var orders=vbox(command,3)
 var attack_head=hbox(orders,6);header(attack_head,"ATTACK");attack_pct_label=header(attack_head,"35%","e7bd78")
 var commit_controls=hbox(orders,3)
 for pct in COMMIT_STEPS:
  var b=small_button(commit_controls,str(pct)+"%",func():set_commit(pct));fraction_buttons.append(b);b.custom_minimum_size.x=36
 var recall=small_button(commit_controls,"✕",stop_expansion);recall.tooltip_text="Recall every attack [Esc]"
 attack_info_label=lbl("",12,"a9bfc0");orders.add_child(attack_info_label)
 vline(command)
 # Dollars.
 var money=vbox(command,2);money.custom_minimum_size.x=92
 header(money,"DOLLARS")
 funds_label=big(money,"$0",22,"f0cd84")
 income_label=lbl("+$0/s",12,"d8c79a");money.add_child(income_label)
 vline(command)
 # Buildings 1-9.
 var construction=hbox(command,3)
 var i=0
 for kind in sim.PLAYABLE_BUILDINGS:
  var k=kind;i+=1
  var card=BuildingCard.new()
  card.kind=k;card.display_name=sim.BUILDINGS[k].name;card.marker=sim.BUILDINGS[k].icon;card.hotkey=str(i);card.font_bold=ui_font_bold
  card.custom_minimum_size=Vector2(52,72)
  card.pressed.connect(func():set_tool(k))
  card.mouse_entered.connect(func():hovered_building=k;refresh_build_info())
  card.mouse_exited.connect(func():hovered_building="";refresh_build_info())
  construction.add_child(card);build_cards[k]=card
 vline(command)
 var shop_button=BuildingCard.new();shop_button.kind="shop";shop_button.item_type="menu";shop_button.display_name="Shop";shop_button.cost_text="SHOP";shop_button.font_bold=ui_font_bold
 shop_button.accent=Color("8ff0a8");shop_button.custom_minimum_size=Vector2(62,72);shop_button.tooltip_text="Shop: strikes, jammers and reinforcements [B]"
 shop_button.pressed.connect(toggle_shop);command.add_child(shop_button)
 # ---- Shop: cards for every item, above the bar.
 shop_panel=PanelContainer.new();shop_panel.add_theme_stylebox_override("panel",style("0b151cf4","3c5a4c",12,16));shop_panel.visible=false;hud.add_child(shop_panel)
 shop_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM);shop_panel.grow_horizontal=Control.GROW_DIRECTION_BOTH;shop_panel.grow_vertical=Control.GROW_DIRECTION_BEGIN;shop_panel.position.y-=118
 var shop_box=vbox(shop_panel,8)
 var shop_head=hbox(shop_box,8);big(shop_head,"SHOP",18,"8ff0a8")
 var shop_hint=lbl("Pick an item, then click a rival's land. Air Defense can shoot down air, sea and space strikes.",13,"a9bfc0");shop_head.add_child(shop_hint)
 var shop_fill=Control.new();shop_fill.size_flags_horizontal=Control.SIZE_EXPAND_FILL;shop_head.add_child(shop_fill)
 small_button(shop_head,"✕",toggle_shop)
 var grid=GridContainer.new();grid.columns=4;grid.add_theme_constant_override("h_separation",8);grid.add_theme_constant_override("v_separation",8);shop_box.add_child(grid)
 for kind in sim.WEAPON_ORDER:
  var k=kind
  var card=BuildingCard.new();card.kind=k;card.item_type="weapon";card.wide=true;card.font_bold=ui_font_bold
  card.display_name=sim.WEAPONS[k].name;card.short_text=sim.WEAPONS[k].short;card.accent=Color("ffb070") if k!="reinforce" else Color("8ff0a8")
  if k=="jammer":card.accent=Color("9fd8ff")
  if k in ["satellite","kinetic"]:card.accent=Color("d6a4ff")
  card.custom_minimum_size=Vector2(276,86);card.tooltip_text=sim.WEAPONS[k].detail
  card.pressed.connect(func():pick_weapon(k))
  grid.add_child(card);shop_cards[k]=card
 # ---- Hints just above the bar.
 tips_panel=float_panel(hud,Control.PRESET_CENTER_BOTTOM,Vector2(0,-104));tips_panel.grow_horizontal=Control.GROW_DIRECTION_BOTH;tips_panel.custom_minimum_size.x=560
 tips_panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var tips=vbox(tips_panel,1)
 notice=lbl("Click empty land to found your nation.",14,"d1e4df");notice.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;notice.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;notice.custom_minimum_size.x=520;tips.add_child(notice)
 counter_button=button(tips,"⚔  Counter-attack",func():counter_attack())
 counter_button.visible=false;counter_button.size_flags_horizontal=Control.SIZE_SHRINK_CENTER;counter_button.custom_minimum_size.x=220
 counter_button.add_theme_stylebox_override("normal",style("8f3a2e","e08a6e",7));counter_button.add_theme_stylebox_override("hover",style("a8473a","f0a080",7))
 counter_button.add_theme_color_override("font_color",Color("fff1ea"))
 build_info_label=lbl("",12,"cfe5dc");build_info_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;build_info_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;build_info_label.custom_minimum_size.x=520;tips.add_child(build_info_label)
 # ---- Bottom left: news. Bottom right: zoom.
 var news=float_panel(hud,Control.PRESET_BOTTOM_LEFT,Vector2(10,-104));news.custom_minimum_size.x=330;news.grow_vertical=Control.GROW_DIRECTION_BEGIN
 news.mouse_filter=Control.MOUSE_FILTER_PASS
 var news_box=vbox(news,2)
 header(news_box,"NEWS","e2c696")
 feed=lbl("",12,"d6e9e5");feed.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;feed.custom_minimum_size.x=310;news_box.add_child(feed)
 var zoom=float_panel(hud,Control.PRESET_BOTTOM_RIGHT,Vector2(-10,-104));zoom.grow_horizontal=Control.GROW_DIRECTION_BEGIN;zoom.grow_vertical=Control.GROW_DIRECTION_BEGIN
 var zoom_row=hbox(zoom,4)
 var zoom_out=small_button(zoom_row,"−",func():map_view.zoom_by(0.8,map_view.size/2));zoom_out.custom_minimum_size.x=30
 var zoom_in=small_button(zoom_row,"+",func():map_view.zoom_by(1.25,map_view.size/2));zoom_in.custom_minimum_size.x=30
 small_button(zoom_row,"Fit",func():map_view.fit())
 small_button(zoom_row,"Inspect",func():set_tool("inspect"))
 # ---- Story decisions pop up at the top center without pausing the game.
 decision_panel=PanelContainer.new();decision_panel.custom_minimum_size.x=440;decision_panel.add_theme_stylebox_override("panel",style("15242cf4","d9b06d",12,16));decision_panel.visible=false;hud.add_child(decision_panel)
 decision_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP);decision_panel.grow_horizontal=Control.GROW_DIRECTION_BOTH;decision_panel.offset_top=24
 decision_box=vbox(decision_panel,8)
 # ---- HQ upgrade: click your HQ for a Yes/No box.
 hq_panel=PanelContainer.new();hq_panel.custom_minimum_size.x=380;hq_panel.add_theme_stylebox_override("panel",style("15242cf4","f4d093",12,16));hq_panel.visible=false;hud.add_child(hq_panel)
 hq_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP);hq_panel.grow_horizontal=Control.GROW_DIRECTION_BOTH;hq_panel.offset_top=24
 hq_box=vbox(hq_panel,8)
 hud.move_child(shop_panel,-1) # The shop sits on top of the news and hints.
func show_hq_prompt():
 # One click on your HQ: price, what you get, Yes or No.
 clear(hq_box)
 var f=sim.factions[0];var level=sim.hq_level(0)
 hq_box.add_child(lbl("HEADQUARTERS",13,"e7bd78"))
 hq_box.add_child(lbl("Level %d" % level,22,"f4e2bb"))
 if level>=sim.HQ_MAX_LEVEL:
  hq_box.add_child(text_block("Your headquarters is at the top level (%d)." % sim.HQ_MAX_LEVEL,15,"d6e6e1"))
  button(hq_box,"OK",func():hq_panel.visible=false)
 elif int(f.hq_upgrade_end)>0:
  hq_box.add_child(text_block("Upgrade to level %d is underway. Ready on day %d." % [level+1,int(f.hq_upgrade_end)],15,"d6e6e1"))
  button(hq_box,"OK",func():hq_panel.visible=false)
 else:
  var cost=sim.hq_upgrade_cost(0)
  hq_box.add_child(text_block("Upgrade to level %d?\nYou get +$%d/day, +%s soldier cap and +%d recruits/day. Takes 2 days." % [level+1,sim.HQ_CASH,format_number(sim.HQ_CAPACITY),sim.HQ_RECRUIT],15,"d6e6e1"))
  var issue=sim.hq_upgrade_issue(0)
  var yes=button(hq_box,"YES  ·  $%s" % format_number(cost),func():
   if sim.upgrade_hq(0):sound.cue("build");notify("Headquarters upgrade started. Ready in 2 days.")
   else:notify(sim.hq_upgrade_issue(0),true)
   hq_panel.visible=false;refresh(),not issue.is_empty())
  yes.add_theme_font_size_override("font_size",16)
  if not issue.is_empty():hq_box.add_child(text_block(issue if not issue.begins_with("Needs") else "You need $%s more." % format_number(cost-int(f.funds)),13,"f2b3a4"))
  button(hq_box,"NO",func():hq_panel.visible=false)
 hq_panel.visible=true;sound.cue("click")
func menu_pick(id:int):
 match id:
  0:save_game()
  1:load_game()
  2:show_setup()
  3:right_panel.visible=true;set_tab("diplomacy")
  4:right_panel.visible=true;set_tab("government")
  5:show_building_guide()
  6:right_panel.visible=true;set_tab("log")
  7:export_feedback()
  8:show_updates()
func toggle_shop():
 sound.cue("click")
 shop_panel.visible=not shop_panel.visible
 tips_panel.visible=not shop_panel.visible
 if shop_panel.visible:refresh_shop()
func pick_weapon(k:String):
 if not sim.founded:notify("Found your nation first.",true);return
 if k=="reinforce":
  op_alliance(func():return sim.use_weapon(0,"reinforce"),"Reinforcements arrived.");return
 var issue=sim.weapon_issue(0,k)
 if issue.begins_with("Needs") or issue.begins_with("Need $") or issue.begins_with("Found"):notify(issue,true);return
 shop_panel.visible=false;tips_panel.visible=true
 set_tool("weapon:"+k)
func refresh_shop():
 for k in shop_cards:
  var issue=sim.weapon_issue(0,k)
  var ok=issue.is_empty() or issue.begins_with("Click") or issue.begins_with("Aim")
  shop_cards[k].set_state("$"+format_number(sim.weapon_cost(0,k)),int(sim.factions[0].get("weapon_uses",{}).get(k,0)),ok,tool=="weapon:"+k)
  shop_cards[k].tooltip_text=sim.WEAPONS[k].detail+("" if ok else "\n"+issue)
func toggle_sound():
 sound_button.text="♪ On" if sound.toggle() else "♪ Off"
 sound.cue("click")
func toggle_sidebar():
 right_panel.visible=not right_panel.visible
func set_commit(pct:int):
 sim.commit_percent=pct
 for i in range(fraction_buttons.size()):
  var on=COMMIT_STEPS[i]==pct
  fraction_buttons[i].add_theme_stylebox_override("normal",style("e7bd78" if on else "1a2a34","e7bd78" if on else "33495300",7))
  fraction_buttons[i].add_theme_color_override("font_color",Color("1a1408") if on else Color("e2ece9"))
 if attack_pct_label!=null:attack_pct_label.text="%d%%" % pct
 refresh_resources()
func refresh_orders():
 var owned_fronts=sim.player_fronts()
 var ids=owned_fronts.map(func(f):return str(f.id))
 var signature=",".join(ids)
 if signature!=order_signature or front_box.get_child_count()==0:
  order_signature=signature;clear(front_box);front_labels.clear()
  for f in owned_fronts:
   var row=hbox(front_box,5);var fid=int(f.id)
   var l=lbl("",13,"dcefeb");l.size_flags_horizontal=Control.SIZE_EXPAND_FILL;l.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;row.add_child(l);front_labels[fid]=l
   small_button(row,"Recall",func():sim.recall_front(fid);refresh();notify("Operation recalled."))
 front_head.visible=not owned_fronts.is_empty()
 orders_panel.visible=not owned_fronts.is_empty() or offer_box.get_child_count()>0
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
 tool=k;map_view.tool=k;map_view.aim=-1
 if k.begins_with("weapon:"):
  var wk=k.substr(7)
  mode_label.text="Aiming: "+sim.WEAPONS[wk].name+"  ·  Esc to cancel"
  notify("Click a rival's land to aim %s ($%s), then click again inside the circle to fire. Esc cancels." % [sim.WEAPONS[wk].name,format_number(sim.weapon_cost(0,wk))])
  refresh_build_info();map_view.queue_redraw();return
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
  build_info_label.text="Click a building, then click your land to place it."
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
   tool="expand";map_view.tool=tool;mode_label.text="Mode: Command";map_view.focus_on(sim.world.sectors[id].center);set_speed(1);notify("Nation founded. Click land to spread your border. To build, click a building below, then click your land.")
  else:notify("That area already belongs to a rival.",true)
 elif not sim.ending.is_empty():return
 elif tool=="expand":
  if sim.begin_expansion(id):sound.cue("order");notify(sim.expansion_message)
  elif sim.cells[id].owner==0 and int(sim.factions[0].hq)==id:show_hq_prompt()
  elif sim.cells[id].owner==0:notify("Your land. Click a building below, then click here to place it. Click your HQ to upgrade it.")
  else:notify(sim.order_error,true)
 elif tool=="contest":
  if sim.contest(0,id):sound.cue("alert");notify(sim.expansion_message)
  else:notify(sim.order_error if not sim.order_error.is_empty() else "Choose rival territory.",true)
 elif tool.begins_with("weapon:"):
  var wk=tool.substr(7)
  if map_view.aim_confirms(wk,id):
   # Second click inside the locked circle: fire.
   var at=map_view.aim
   if sim.use_weapon(0,wk,at):
    sound.cue("alert");notify(sim.events[0].text if not sim.events.is_empty() else sim.WEAPONS[wk].name+" used.")
    tool="expand";map_view.tool=tool;map_view.aim=-1;mode_label.text="Mode: Command"
   else:notify(sim.order_error if not sim.order_error.is_empty() else sim.weapon_issue(0,wk,at),true)
  else:
   # First click: lock the target and show the area, price and odds.
   var issue=sim.weapon_issue(0,wk,id)
   if issue.is_empty():
    map_view.aim=id;sound.cue("click")
    mode_label.text="Confirm: "+sim.WEAPONS[wk].name+"  ·  click inside the circle"
    notify("Target locked. Click inside the circle to fire %s ($%s), or Esc to cancel." % [sim.WEAPONS[wk].name,format_number(sim.weapon_cost(0,wk))])
   else:notify(issue,true)
  map_view.queue_redraw()
 elif sim.BUILDINGS.has(tool):
  if sim.build(0,id,tool,map_view.click_world):complete_placement(id,tool);return
  else:notify(sim.build_issue(0,id,tool),true)
 tab="sector";refresh()
func on_sector_right(id:int):
 # Right-click a nation's land to open talks with it.
 if not sim.founded or id<0:return
 var n=int(sim.cells[id].owner)
 if n>0:open_negotiation(n)
 elif n<0 and sim.tribe_at(id)>=0:notify("%s is a neutral group. Attack it to take its land." % sim.tribe_name(sim.tribe_at(id)))
# One click: send soldiers (your attack size) into the land the attacker is coming from.
func counter_target_cell(rival:int)->int:
 var edge=sim.border(0,rival)
 if edge.is_empty():return -1
 var aim=Vector2.ZERO;var found=false
 for f in sim.fronts:
  if int(f.owner)==rival and int(f.enemy)==0 and int(f.last)>=0:aim=sim.world.sectors[int(f.last)].center;found=true;break
 if not found:return int(edge[0])
 var best=-1;var best_d=INF
 for id in edge:
  var d=sim.world.sectors[id].center.distance_squared_to(aim)
  if d<best_d:best_d=d;best=id
 return best
func counter_attack():
 counter_button.visible=false
 if counter_target<0 or not sim.founded or not sim.ending.is_empty():return
 var id=counter_target_cell(counter_target)
 if id<0:notify("Their land doesn't touch yours any more.",true);return
 if sim.contest(0,id):sound.cue("alert");notify(sim.expansion_message)
 else:notify(sim.order_error if not sim.order_error.is_empty() else "Can't counter-attack right now.",true)
 sim.check_end();refresh()
func op(callback:Callable,success:String="Order accepted."):
 if not sim.founded or not sim.ending.is_empty():return
 var ok=callback.call()
 if ok:sound.cue("order")
 notify(success if ok else "Order unavailable: check resources and conditions.",not ok)
 sim.check_end();refresh()
func refresh_soldiers():
 var cap=sim.troop_capacity(0);var total=sim.total_soldiers(0)
 var rate=sim.troop_regen(0)
 troop_label.text="%s / %s" % [short_number(total),short_number(cap)]
 troop_label.tooltip_text="Soldiers you have (ready + fighting) / the most you can hold. Barracks, Bunkers and land raise the limit."
 troop_detail.text="%s  ·  Ready %s  ·  Fighting %s" % ["Full" if total>=cap else "+"+short_number(roundi(rate/DAY_DURATION))+"/s",short_number(sim.available_troops(0)),short_number(sim.committed(0))]
 troop_detail.tooltip_text="Only ready soldiers can be sent. Recruiting stops when you are full."
 troop_bar.max_value=maxi(1,cap);troop_bar.value=mini(cap,total)
 troop_bar.tooltip_text=troop_label.tooltip_text
 if commit_marker!=null:place_marker(commit_marker,float(sim.available_troops(0))*sim.commit_percent/100.0/maxf(1.0,cap))
 if attack_info_label!=null:
  var ready=sim.available_troops(0);var send=roundi(ready*sim.commit_percent/100.0)
  attack_info_label.text="Sends %s  ·  Defense %s" % [short_number(send),short_number(ready-send)]
func refresh_money():
 var f=sim.factions[0];var inc=sim.income(0)
 funds_label.text="$"+short_number(int(f.funds))
 income_label.text="+$%s/s  ·  +$%s/day" % [("%.1f" % (inc.funds/DAY_DURATION)).replace(".0",""),short_number(int(inc.funds))]
 funds_label.tooltip_text="Your dollars. Industry and River Ports raise income."
func refresh_resources():
 refresh_money()
 refresh_soldiers()
 var safe_day=sim.truce_day(1,0)
 if sim.day<=sim.OPENING_TRUCE:truce_label.text="TRUCE  ·  %d days left" % (sim.OPENING_TRUCE+1-sim.day)
 elif sim.day<=safe_day:truce_label.text="SAFE START  ·  %d days left" % (safe_day+1-sim.day)
 else:truce_label.text="BORDERS OPEN"
 truce_label.add_theme_color_override("font_color",Color("9fd8ff") if sim.day<=safe_day else Color("f2a89a"))
 var jam=int(sim.factions[0].get("jammed_until",-1))
 if jam>=sim.day:truce_label.text+="  ·  JAMMED %dd" % (jam-sim.day+1)
 player_swatch.color=Color(sim.factions[0].color)
 player_name_label.text=sim.factions[0].name
 player_share_label.text="%.2f%% of the map" % sim.territory_percent(0) if sim.territory_percent(0)<1 else "%.1f%% of the map" % sim.territory_percent(0)
 for k in build_cards:
  var card=build_cards[k]
  var issue=sim.building_unlock_issue(0,k)
  card.set_state("$"+short_number(sim.build_cost(0,k)),sim.building_count(0,k),issue.is_empty(),tool==k)
  card.text=""
  card.tooltip_text="%s · $%s\n%s · %s\n%s" % [sim.BUILDINGS[k].name,format_number(sim.build_cost(0,k)),sim.BUILDINGS[k].short,sim.BUILDINGS[k].detail,"Click it (or press %s), then click your land." % card.hotkey if issue.is_empty() else issue]
 if shop_panel!=null and shop_panel.visible:refresh_shop()
 refresh_build_info()
 refresh_orders()
 refresh_decision()
 day_label.text="DAY %02d" % sim.day
func refresh_goal():
 if goal_bar==null or not sim.founded:return
 var mine=sim.territory_percent(0);var top=sim.leader()
 goal_bar.value=mine
 goal_text_label.text="You %.1f%%" % mine
 if top==0:leader_label.text="♛ You lead the map"
 else:leader_label.text="♛ %s  %.1f%%" % [sim.factions[top].name,sim.territory_percent(top)]
 var ranked=range(sim.faction_count()).filter(func(i):return not sim.owned(i).is_empty() or i==0)
 ranked.sort_custom(func(x,y):return sim.owned(x).size()>sim.owned(y).size())
 rank_button.text="#%d  •  %.1f%%" % [ranked.find(0)+1,mine]
 if sim.last_attack_on_player!=attack_alert_shown and not sim.last_attack_on_player.is_empty():
  attack_alert_shown=sim.last_attack_on_player.duplicate()
  var a=sim.last_attack_on_player
  if a.has("weapon"):notify("⚠ %s hit you with %s!" % [sim.factions[int(a.from)].name,str(a.weapon)],true)
  else:notify("⚠ %s (%s) is attacking you!" % [sim.factions[int(a.from)].name,short_number(int(a.troops))],true)
  counter_target=int(a.from);counter_until=Time.get_ticks_msec()+12000
  counter_button.text="⚔  Counter-attack %s  (%d%%)" % [sim.factions[counter_target].name,sim.commit_percent]
  counter_button.visible=not sim.border(0,counter_target).is_empty()
 if counter_button!=null and counter_button.visible and Time.get_ticks_msec()>counter_until:counter_button.visible=false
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
 orders_panel.visible=not sim.player_fronts().is_empty() or offer_box.get_child_count()>0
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
     right_box.add_child(text_block("Click a building in the bottom bar, then click any open area you control."))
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
 create_overlay("Found a nation","Pick a name and color, then click any empty land to place your headquarters. Click land to spread, click a building then your land to build, and answer the decisions that pop up.\n\n"+sim.goal_text(),"setup")
 start_name=LineEdit.new();start_name.text="Capital Republic";start_name.max_length=32;start_name.placeholder_text="Faction name";overlay_box.add_child(start_name)
 color_choice=OptionButton.new()
 for name_text in ["Turquoise","Crimson","Royal blue","Gold","Purple","Lime","Orange","Ivory"]:color_choice.add_item(name_text)
 overlay_box.add_child(color_choice)
 difficulty_choice=OptionButton.new()
 for text in sim.DIFFICULTY_NAMES:difficulty_choice.add_item(text)
 difficulty_choice.select(1);overlay_box.add_child(difficulty_choice)
 mode_choice=OptionButton.new();mode_choice.add_item("Story campaign");mode_choice.add_item("Sandbox");overlay_box.add_child(mode_choice)
 map_choice=OptionButton.new();map_choice.add_item("New world · 5 continents, seas and islands");map_choice.add_item("Classic · Washington, D.C. region");overlay_box.add_child(map_choice)
 button(overlay_box,"Begin · choose headquarters",func():
  sim.reset(start_name.text,colors[color_choice.selected],difficulty_choice.selected,mode_choice.selected==1,Time.get_ticks_usec(),"world" if map_choice.selected==0 else "capital");accumulator=0.0;expand_accumulator=0.0;map_view.fit();selected=-1;map_view.selected=-1;tab="sector";tool="expand";map_view.tool=tool;mode_label.text="Found your nation";close_overlay();notify("Choose any vacant area to found your nation.");set_commit(sim.commit_percent);refresh())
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
 var path="user://playtest-v0.10.0.json"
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
   sim.run_queued_ai(1)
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
   KEY_COMMA:set_speed(1)
   KEY_PERIOD:set_speed(4 if speed==2 else 2)
   KEY_B:toggle_shop()
   KEY_I:set_tool("inspect")
   KEY_C:set_tool("expand")
   KEY_ESCAPE:
    if hq_panel.visible:hq_panel.visible=false
    elif map_view.aim>=0:map_view.aim=-1;mode_label.text="Aiming: "+sim.WEAPONS[tool.substr(7)].name+"  ·  Esc to cancel";notify("Target cleared. Click to aim again, or Esc to stop.");map_view.queue_redraw()
    elif tool!="expand" or shop_panel.visible:
     shop_panel.visible=false;tips_panel.visible=true;tool="expand";map_view.tool=tool;mode_label.text="Mode: Command";notify("Cancelled.");map_view.queue_redraw()
    else:stop_expansion()
   KEY_X:set_tool("contest")
   _:
    var slot=int(event.keycode)-int(KEY_1)
    if slot>=0 and slot<sim.PLAYABLE_BUILDINGS.size():set_tool(sim.PLAYABLE_BUILDINGS[slot])

func update_changed():
 if updater==null:return
 update_button.visible=updater.state in ["available","downloading","ready","installing"]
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
