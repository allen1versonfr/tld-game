extends Control
signal sector_clicked(id: int)
signal building_placed(id:int,kind:String)
signal sector_right_clicked(id:int)
var strike_flashes:Array=[]
var strike_seen:Dictionary={}
var sim
var selected=-1
var tool="expand"
var zoom=1.0
var zoom_target=1.0
var pan=Vector2.ZERO
var pan_target=Vector2.ZERO
var dragging=false
var press=Vector2.ZERO
var moved=false
var hovered=-1
var font=ThemeDB.fallback_font
var hint_request:Dictionary={}
var land_texture:ImageTexture
var previous_texture:ImageTexture
var land_image:Image
var terrain:TextureRect
var terrain_material:ShaderMaterial
var texture_revision=-1
var loaded_epoch=-1
var transition=1.0
var palette:Array=[]
var front_positions:Dictionary={}
var drawn_label_rects:Array[Rect2]=[]
var drop_position=Vector2.INF
var drop_type=""
var drop_valid=false
var height_texture:ImageTexture
var height_world=null
var backdrop:ColorRect
var day_fraction=0.0
var building_drag_active=false
const HudIcon=preload("res://hud_icon.gd")
var mouse_world=Vector2.INF # where the cursor is on the map
var click_world=Vector2.INF # where the last left click landed on the map
var aim=-1 # weapons: the spot locked in by the first click, waiting for a confirm click
func _ready():
 mouse_filter=Control.MOUSE_FILTER_STOP
 mouse_exited.connect(func():hovered=-1;queue_redraw())
 clip_contents=true
 backdrop=ColorRect.new();backdrop.color=Color("0c202b");backdrop.mouse_filter=Control.MOUSE_FILTER_IGNORE
 backdrop.show_behind_parent=true;add_child(backdrop);backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 terrain=TextureRect.new();terrain.mouse_filter=Control.MOUSE_FILTER_IGNORE
 terrain.show_behind_parent=true;terrain.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 terrain.stretch_mode=TextureRect.STRETCH_SCALE;terrain.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 terrain_material=ShaderMaterial.new();terrain_material.shader=preload("res://terrain.gdshader")
 terrain.material=terrain_material;add_child(terrain)
 resized.connect(func():update_camera();queue_redraw())
func world_size()->Vector2:
 return Vector2(sim.world.WIDTH,sim.world.HEIGHT) if sim!=null else Vector2(1800,1140)
func fit_scale()->float:
 var world=world_size()
 return maxf(0.1,minf(size.x/world.x,size.y/world.y)*0.99)
func view_scale()->float:return fit_scale()*zoom
func origin()->Vector2:return size/2-world_size()*view_scale()/2+pan
func to_world(p:Vector2)->Vector2:return (p-origin())/view_scale()
func to_screen(p:Vector2)->Vector2:return origin()+p*view_scale()
func clamp_pan(value:Vector2,z:float)->Vector2:
 var span=world_size()*fit_scale()*z
 var limit=Vector2(maxf(0,(span.x-size.x)/2+size.x*0.18),maxf(0,(span.y-size.y)/2+size.y*0.18))
 return value.clamp(-limit,limit)
func fit():
 zoom_target=1.0;pan_target=Vector2.ZERO
func focus_on(point:Vector2):
 # Fill more of the map panel while retaining the original geographical aspect.
 zoom_target=clampf(size.x/(world_size().x*fit_scale())*3.2,4.0,7.0)
 var span=world_size()*fit_scale()*zoom_target
 var limit=Vector2(maxf(0,(span.x-size.x)/2),maxf(0,(span.y-size.y)/2))
 pan_target=((world_size()/2-point)*fit_scale()*zoom_target).clamp(-limit,limit)
func zoom_by(amount:float,anchor:Vector2):
 var old=zoom_target
 zoom_target=clampf(old*amount,0.6,24.0)
 pan_target=clamp_pan(anchor-size/2-(anchor-size/2-pan_target)*(zoom_target/old),zoom_target)
func update_camera():
 if terrain==null:return
 terrain.position=origin();terrain.size=world_size()*view_scale()
 terrain_material.set_shader_parameter("display_size",terrain.size)
func _process(delta:float):
 if sim==null or sim.cells.is_empty():return
 var redraw=false
 if loaded_epoch!=sim.terrain_epoch or texture_revision!=sim.territory_revision:
  update_terrain();redraw=true
 if transition<1.0:
  transition=minf(1.0,transition+delta/0.075)
  terrain_material.set_shader_parameter("transition",transition)
 var blend=1.0-exp(-delta*22.0)
 if absf(zoom-zoom_target)>0.001 or pan.distance_to(pan_target)>0.15:
  zoom=lerpf(zoom,zoom_target,blend);pan=pan.lerp(pan_target,blend)
  update_camera();redraw=true
  if not dragging and Rect2(Vector2.ZERO,size).has_point(get_local_mouse_position()):hovered=sim.world.hit(to_world(get_local_mouse_position()))
 var alive={}
 for f in sim.fronts:
  var fid=int(f.id);alive[fid]=true
  var point:Vector2=sim.world.sectors[int(f.last) if int(f.last)>=0 else int(f.anchor)].center
  if not front_positions.has(fid):front_positions[fid]=point
  var prior:Vector2=front_positions[fid]
  if prior.distance_to(point)>0.12:
   front_positions[fid]=prior.lerp(point,1.0-exp(-delta*16.0));redraw=true
 for fid in front_positions.keys():
  if not alive.has(fid):front_positions.erase(fid);redraw=true
 if redraw:queue_redraw()
func _gui_input(event):
 if event is InputEventMouseButton:
  if event.button_index==MOUSE_BUTTON_WHEEL_UP and event.pressed:zoom_by(1.13,event.position);accept_event()
  if event.button_index==MOUSE_BUTTON_WHEEL_DOWN and event.pressed:zoom_by(1/1.13,event.position);accept_event()
  if event.button_index in [MOUSE_BUTTON_RIGHT,MOUSE_BUTTON_MIDDLE]:
   if not event.pressed and dragging and not moved and event.button_index==MOUSE_BUTTON_RIGHT and sim!=null:
    var rid=sim.world.hit(to_world(event.position))
    if rid>=0:sector_right_clicked.emit(rid)
   dragging=event.pressed
   if event.pressed:press=event.position;moved=false
   accept_event()
  elif event.button_index==MOUSE_BUTTON_LEFT and event.pressed and sim!=null and not building_drag_active:
   click_world=to_world(event.position)
   var id=sim.world.hit(click_world)
   if id>=0:sector_clicked.emit(id)
   accept_event()
 elif event is InputEventMouseMotion and sim!=null:
  if dragging:
   pan_target=clamp_pan(pan_target+event.relative,zoom_target)
   if event.position.distance_to(press)>4:moved=true
  else:
   mouse_world=to_world(event.position)
   hovered=sim.world.hit(mouse_world);queue_redraw()
func _can_drop_data(at_position:Vector2,data:Variant)->bool:
 if sim==null or not data is Dictionary or data.get("type","")!="building":return false
 drop_type=str(data.get("kind",""));drop_position=to_world(at_position)
 var id=sim.world.hit(drop_position)
 drop_valid=sim.founded and sim.ending.is_empty() and sim.can_build(0,id,drop_type)
 queue_redraw()
 return drop_valid
func _drop_data(at_position:Vector2,data:Variant):
 if not _can_drop_data(at_position,data):return
 var p=to_world(at_position)
 var id=sim.world.hit(p)
 if sim.build(0,id,drop_type,p):building_placed.emit(id,drop_type)
 drop_position=Vector2.INF;drop_type="";queue_redraw()
func _notification(what:int):
 if what==NOTIFICATION_DRAG_BEGIN:building_drag_active=true
 if what==NOTIFICATION_DRAG_END:
  building_drag_active=false;drop_position=Vector2.INF;drop_type="";queue_redraw()
func polygon(poly:PackedVector2Array)->PackedVector2Array:
 var out=PackedVector2Array()
 for p in poly:out.append(to_screen(p))
 return out
func dot(p:Vector2,r:float,c:Color):draw_circle(to_screen(p),r,c)
func short_text(value:int)->String:
 var v=absi(value);var sign_text="-" if value<0 else ""
 if v<1000:return sign_text+str(v)
 if v<100000:return sign_text+("%.1fK" % (v/1000.0)).replace(".0K","K")
 if v<1000000:return sign_text+"%dK" % (v/1000)
 return sign_text+("%.1fM" % (v/1000000.0)).replace(".0M","M")
func count_text(value:int)->String:
 var raw=str(value);var out=""
 for i in range(raw.length()):
  if i>0 and (raw.length()-i)%3==0:out+=","
  out+=raw[i]
 return out
func label_at(txt:String,p:Vector2,col:Color=Color("e6f3ef"),fsize:int=14,avoid_overlap:bool=false):
 var screen=to_screen(p)
 var width=font.get_string_size(txt,HORIZONTAL_ALIGNMENT_LEFT,-1,fsize).x
 var area=Rect2(screen-Vector2(width/2,fsize*0.65),Vector2(width,fsize+5))
 if not Rect2(Vector2.ZERO,size).intersects(area):return
 if avoid_overlap:
  if not Rect2(Vector2.ZERO,size).encloses(area.grow(3)):return
  for occupied in drawn_label_rects:
   if occupied.intersects(area.grow(5)):return
  drawn_label_rects.append(area)
 var baseline=screen-Vector2(width/2,-fsize/3)
 draw_string_outline(font,baseline,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,fsize,4,Color("13272d"))
 draw_string(font,baseline,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,fsize,col)
func tribe_tone(t:int)->Color:
 # A unique invisible code per neutral group (alpha 0) so the shader can
 # draw soft borders between groups.
 return Color(float((t*37+11)%251)/255.0,float((t*91+29)%241)/255.0,float((t*53+7)%239)/255.0,0.0)
func cell_tone(id:int)->Color:
 var cell=sim.cells[id];var n=int(cell.owner)
 if sim.world.is_water(id):return Color(1,1,1,0) # The shader draws the sea itself.
 if n<0:return tribe_tone(sim.world.tribe_of[id])
 var tone:Color=palette[n+1]
 if n>=0 and int(cell.settle_until)>sim.day:tone=tone.lerp(Color("d3b77d"),0.24)
 return tone
func set_backdrop_detail():
 var w=sim.world
 if w.KIND=="world":
  # Sharp world map: coasts, hills and sea are drawn from the height map by the GPU.
  if height_world!=w.height_image:
   # Half-float keeps the smooth heights and can be filtered on every graphics card.
   var img:Image=w.height_image.duplicate();img.convert(Image.FORMAT_RH);img.generate_mipmaps()
   height_texture=ImageTexture.create_from_image(img);height_world=w.height_image
  terrain_material.set_shader_parameter("map_mode",1)
  terrain_material.set_shader_parameter("height_map",height_texture)
  terrain_material.set_shader_parameter("height_size",Vector2(w.HEIGHT_W,w.HEIGHT_H))
  terrain_material.set_shader_parameter("sea_level",w.SEA_LEVEL)
  terrain_material.set_shader_parameter("mountain_level",w.MOUNTAIN_LEVEL)
  terrain_material.set_shader_parameter("tint",0.66)
  terrain_material.set_shader_parameter("town_count",0);terrain_material.set_shader_parameter("park_count",0)
  terrain_material.set_shader_parameter("map_km",Vector2(w.MAP_WIDTH_KM,w.MAP_HEIGHT_KM))
  backdrop.color=Color(0.30,0.49,0.66)
  return
 terrain_material.set_shader_parameter("map_mode",0);terrain_material.set_shader_parameter("tint",0.7)
 backdrop.color=Color("0c202b")
 var towns=PackedVector4Array();var parks=PackedVector4Array()
 for t in w.URBAN:
  var p=w.geo(float(t[0]),float(t[1]))
  towns.append(Vector4(p.x/w.WIDTH,p.y/w.HEIGHT,float(t[2]),float(t[3])))
 for t in w.PARKS:
  var p=w.geo(float(t[0]),float(t[1]))
  parks.append(Vector4(p.x/w.WIDTH,p.y/w.HEIGHT,float(t[2]),float(t[3])))
 terrain_material.set_shader_parameter("towns",towns);terrain_material.set_shader_parameter("town_count",towns.size())
 terrain_material.set_shader_parameter("parks",parks);terrain_material.set_shader_parameter("park_count",parks.size())
 terrain_material.set_shader_parameter("map_km",Vector2(w.MAP_WIDTH_KM,w.MAP_HEIGHT_KM))
func update_terrain():
 var w=sim.world
 var full=loaded_epoch!=sim.terrain_epoch or land_image==null
 if full:
  palette=[Color(0.3,0.3,0.3,0.0)]
  for f in sim.factions:palette.append(Color(f.color))
  land_image=Image.create_empty(w.COLS,w.ROWS,false,Image.FORMAT_RGBA8)
  for id in range(sim.cells.size()):land_image.set_pixel(id%w.COLS,id/w.COLS,cell_tone(id))
  land_texture=ImageTexture.create_from_image(land_image)
  previous_texture=ImageTexture.create_from_image(land_image)
  terrain.texture=land_texture;terrain_material.set_shader_parameter("previous_map",previous_texture)
  terrain_material.set_shader_parameter("grid_size",Vector2(w.COLS,w.ROWS))
  set_backdrop_detail()
  transition=1.0;front_positions.clear();update_camera()
 else:
  # No resizing, polygon extraction or full map scan on a growth pulse.
  previous_texture.update(land_image)
  for id in sim.terrain_dirty:land_image.set_pixel(int(id)%w.COLS,int(id)/w.COLS,cell_tone(id))
  land_texture.update(land_image);transition=0.0
 terrain_material.set_shader_parameter("transition",transition)
 loaded_epoch=sim.terrain_epoch;texture_revision=sim.territory_revision;sim.terrain_dirty.clear()
func building_marker(kind:String,point:Vector2,n:int,under_construction:bool=false,progress:float=0.0):
 var screen=to_screen(point)
 var radius=11.0
 drawn_label_rects.append(Rect2(screen-Vector2(16,16),Vector2(32,32)))
 var fill=Color("182d35") if not under_construction else Color("705332")
 var edge=Color(sim.factions[n].color) if n>=0 else Color("e4c78e")
 # A small rounded badge with the same drawn icon as the bottom bar.
 var badge=StyleBoxFlat.new();badge.bg_color=fill;badge.border_color=edge;badge.set_border_width_all(2);badge.set_corner_radius_all(6);badge.anti_aliasing=true;badge.corner_detail=6
 badge.shadow_color=Color(0,0,0,0.35);badge.shadow_size=3
 var box=Rect2(screen-Vector2(radius+2,radius+2),Vector2(radius*2+4,radius*2+4))
 draw_style_box(badge,box)
 HudIcon.draw(self,kind,box.grow(-4.5),Color("f3ebd4") if not under_construction else Color("ffe0a0"))
 if under_construction:
  draw_arc(screen,15,0,TAU,32,Color("574c39"),2,true)
  draw_arc(screen,15,-PI/2,-PI/2+TAU*maxf(0.02,progress),32,Color("ffe0a0"),2,true)
func map_hint(lines:Array,point:Vector2,valid:bool=true):
 var width=0.0
 for line in lines:width=maxf(width,font.get_string_size(str(line),HORIZONTAL_ALIGNMENT_LEFT,-1,14).x)
 width+=24
 var height=lines.size()*21+14
 var p=point+Vector2(16,-height-10)
 p.x=clampf(p.x,4,maxf(4,size.x-width-4));p.y=clampf(p.y,4,maxf(4,size.y-height-4))
 hint_request={"lines":lines,"rect":Rect2(p,Vector2(width,height)),"valid":valid}
 drawn_label_rects.append(Rect2(p,Vector2(width,height)).grow(6))
func draw_hint():
 if hint_request.is_empty():return
 var r:Rect2=hint_request.rect;var valid:bool=hint_request.valid
 # Soft shadow, rounded card, then the text.
 var shadow=StyleBoxFlat.new();shadow.bg_color=Color(0,0,0,0.0);shadow.shadow_color=Color(0,0,0,0.45);shadow.shadow_size=10;shadow.set_corner_radius_all(8)
 draw_style_box(shadow,r)
 var card=StyleBoxFlat.new();card.bg_color=Color("101c24f2");card.set_corner_radius_all(8);card.set_border_width_all(1)
 card.border_color=Color("5f8c84") if valid else Color("b27470");card.anti_aliasing=true
 draw_style_box(card,r)
 var lines:Array=hint_request.lines
 for i in range(lines.size()):
  var col=Color("f3ead6") if i==0 else (Color("a8e0ce") if valid else Color("fac1b3")) if i==lines.size()-1 else Color("c3d3cf")
  draw_string(font,r.position+Vector2(12,21+i*21),str(lines[i]),HORIZONTAL_ALIGNMENT_LEFT,-1,14,col)
func ellipse_points(center:Vector2,rx:float,ry:float,degrees:float)->PackedVector2Array:
 var out=PackedVector2Array()
 for i in range(28):
  var a=TAU*i/28.0
  out.append(to_screen(center+Vector2(cos(a)*rx,sin(a)*ry).rotated(deg_to_rad(-degrees))))
 return out
func draw_world_labels(_sc:float):
 # Continent and sea names, like a classic atlas. They fade out as you zoom in.
 var w=sim.world
 if zoom<3.2:
  for c in w.continents:
   var big=not bool(c.island)
   if not big and zoom<1.4:continue
   var col=Color(0.98,0.96,0.88,0.82 if zoom<2.2 else 0.55)
   label_at(str(c.name).to_upper() if big else str(c.name),c.label,col,(22 if zoom<1.6 else 18) if big else 13,true)
 for sea in w.seas:
  label_at(str(sea.name),sea.pos,Color(0.86,0.94,1.0,0.85),16 if zoom<2 else 14,true)
func draw_water_and_roads(sc:float):
 var w=sim.world
 var water=Color("3f7385");var bank=Color("17323d")
 # The Potomac widens into a tidal estuary south of Alexandria.
 var river_screen=polygon(w.river)
 for i in range(river_screen.size()-1):
  var lat=w.lonlat(w.river[i]).y
  var widen=1.0+clampf((38.80-lat)/0.13,0.0,1.0)*2.4
  draw_line(river_screen[i],river_screen[i+1],bank,maxf(5,13*sc*widen),true)
 for i in range(river_screen.size()-1):
  var lat=w.lonlat(w.river[i]).y
  var widen=1.0+clampf((38.80-lat)/0.13,0.0,1.0)*2.4
  draw_line(river_screen[i],river_screen[i+1],water,maxf(2,8*sc*widen),true)
  draw_circle(river_screen[i+1],maxf(1,4*sc*widen),water)
 draw_polyline(polygon(w.anacostia),water,maxf(3,6.0*sc),true)
 for stream in w.STREAMS:
  var width=(2.4 if int(stream[1])==2 else 1.3)*maxf(1.0,sc*1.6)
  draw_polyline(polygon(w.geo_path(stream[2])),Color(water,0.9),width,true)
 for lake in w.LAKES:
  var c=w.geo(float(lake[0]),float(lake[1]))
  draw_colored_polygon(ellipse_points(c,w.km_to_world(float(lake[2])),w.km_to_world(float(lake[3])),float(lake[4])),water)
 # Highways: interstates always, other routes when zoomed in.
 for road in w.ROADS:
  var major=int(road[1])==1
  if not major and zoom<1.6:continue
  var line=polygon(w.geo_path(road[2]))
  var width=clampf((1.1 if major else 0.7)+sc*(1.6 if major else 1.0),1.0,6.0)
  draw_polyline(line,Color(0.08,0.08,0.07,0.45),width+1.6,true)
  draw_polyline(line,Color(0.94,0.86,0.62,0.75) if major else Color(0.9,0.88,0.8,0.55),width,true)
  if major and zoom>2.6 and line.size()>2:
   var mid=line[line.size()/2]
   label_at(str(road[0]),to_world(mid),Color("f5e6b8"),11,true)
func _draw():
 if sim==null or sim.cells.is_empty():return
 var w=sim.world;var sc=view_scale()
 var bounds=Rect2(to_screen(Vector2.ZERO),world_size()*sc)
 drawn_label_rects.clear()
 # Work out the hover card first so map labels make room for it.
 hint_request={}
 prepare_hint()
 # Keep room for your own attack markers and their soldier counts.
 for f in sim.fronts:
  if int(f.owner)!=0:continue
  var source_id=int(f.last) if int(f.last)>=0 else int(f.anchor)
  if source_id<0 or source_id>=w.sectors.size():continue
  drawn_label_rects.append(Rect2(to_screen(front_positions.get(int(f.id),w.sectors[source_id].center))-Vector2(30,34),Vector2(60,46)))
 # Geographic outlines remain readable atop the continuous faction colors.
 if w.boundary.size()>2:
  var border=polygon(w.boundary);draw_polyline(border,Color("23393e"),3,true);draw_polyline(border,Color(0.86,0.9,0.84,0.65),1.4,true)
 if w.KIND=="capital":draw_water_and_roads(sc)
 # Scale bar: a round distance about one eighth of the visible width.
 var visible_km=size.x/sc/w.WIDTH*w.MAP_WIDTH_KM
 var km=1.0
 for step in [1.0,2.0,5.0,10.0,20.0,50.0,100.0,200.0,500.0]:
  if step<=visible_km/7.0:km=step
 var width_km=w.WIDTH/w.MAP_WIDTH_KM*km*sc
 var scale_origin=Vector2(maxf(12,size.x-width_km-18),size.y-150)
 draw_rect(Rect2(scale_origin-Vector2(8,17),Vector2(width_km+16,25)),Color("14252c"))
 draw_line(scale_origin,scale_origin+Vector2(width_km,0),Color("d9e5dd"),2)
 for r in [0.0,1.0]:draw_line(scale_origin+Vector2(width_km*r,-4),scale_origin+Vector2(width_km*r,4),Color("d9e5dd"),1.5)
 draw_string(font,scale_origin+Vector2(0,-5),"%d km" % int(km),HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("e8f4eb"))
 # Facility list and cached centroids avoid looping over every owned point each frame.
 var visible_area=Rect2(Vector2.ZERO,size).grow(24)
 for id in sim.facility_points:
  var c=sim.cells[id];var sector=w.sectors[id];var n=int(c.owner)
  if n<0 or not visible_area.has_point(to_screen(sector.center)):continue
  if int(sim.factions[n].hq)==id:
   var p=to_screen(sector.center)
   drawn_label_rects.append(Rect2(p-Vector2(16,16),Vector2(32,32)))
   draw_circle(p,13,Color("172d35"));draw_arc(p,13,0,TAU,30,Color("f4d093"),2,true)
   label_at("HQ%d" % sim.hq_level(n),sector.center,Color("ffe3ae"),13)
  elif zoom>=1.65:
   for i in range(c.buildings.size()):
    var pos=c.positions[i] if i<c.positions.size() else [sector.center.x,sector.center.y]
    building_marker(c.buildings[i],Vector2(pos[0],pos[1]),n)
  if zoom>=1.65 and not c.job.is_empty():
   var pos=c.job.position;building_marker(c.job.kind,Vector2(pos[0],pos[1]),n,true,sim.building_progress(id,day_fraction))
  if not c.contest.is_empty():draw_circle(to_screen(sector.center),5,Color("fa6879"))
 # Faction labels are primary; prioritize the player's label and suppress
 # nearby lower-priority town labels rather than hiding the player's numbers.
 for n in range(sim.faction_count()):
  if sim.owned(n).size()<100:continue
  var center=sim.territory_center(n)
  # Try nearby positions for the two-line label as a single group.
  var title=sim.factions[n].name.to_upper().left(24)
  var total=short_text(sim.total_soldiers(n))
  # Bigger nations get bigger names, so the map reads at a glance.
  var big=clampi(roundi(15+sqrt(sim.territory_percent(n))*4.5),17,40)
  var small=clampi(roundi(big*0.72),14,28)
  var width=maxf(font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,big).x,font.get_string_size(total,HORIZONTAL_ALIGNMENT_LEFT,-1,small).x)
  var placed=false
  for offset in [Vector2(0,-60),Vector2(0,45),Vector2(0,-92),Vector2(0,75),Vector2(-100,-62),Vector2(100,-62),Vector2(-100,45),Vector2(100,45),Vector2.ZERO]:
   var screen=to_screen(center)+offset
   var area=Rect2(screen-Vector2(width/2+5,big*0.9),Vector2(width+10,big*2.6))
   if not Rect2(Vector2.ZERO,size).encloses(area):continue
   if drawn_label_rects.any(func(rect):return rect.intersects(area.grow(4))):continue
   drawn_label_rects.append(area)
   label_at(title,to_world(screen),Color(sim.factions[n].color).lightened(0.37),big)
   label_at(total,to_world(screen+Vector2(0,big*1.3)),Color("e0f6ed"),small)
   placed=true;break
  if not placed and n==0 and Rect2(Vector2.ZERO,size).has_point(to_screen(center)):
   # The player must retain a readable label even in dense, busy territory.
   var screen=(to_screen(center)+Vector2(0,-68)).clamp(Vector2(width/2+7,20),Vector2(maxf(width/2+7,size.x-width/2-7),maxf(20,size.y-50)))
   var area=Rect2(screen-Vector2(width/2+5,15),Vector2(width+10,52))
   draw_rect(area,Color("13272dcc"));drawn_label_rects.append(area)
   label_at(title,to_world(screen),Color(sim.factions[n].color).lightened(0.37),big)
   label_at(total,to_world(screen+Vector2(0,big*1.3)),Color("e0f6ed"),small)
 if w.KIND=="world":draw_world_labels(sc)
 if w.KIND=="capital" and zoom<2.5:
  label_at("MARYLAND",w.geo(-76.84,39.019),Color("e5efe5"),17,true)
  label_at("NORTHERN VIRGINIA",w.geo(-77.225,38.797),Color("e5efe5"),17,true)
  label_at("WASHINGTON, D.C.",w.geo(-77.017,38.961),Color("fff1db"),16,true)
 if w.KIND=="capital" and zoom>1.05:
  label_at("Potomac River",w.geo(-77.15,38.905),Color("c5f1fa"),14,true)
  label_at("Anacostia River",w.geo(-76.91,38.855),Color("c5f1fa"),14,true)
 # Neutral local groups: name and defenders, where there is room.
 if zoom>(1.15 if w.KIND=="world" else 1.6):
  for t in range(sim.tribes.size()):
   if int(sim.tribes[t].cells)<=0:continue
   var center:Vector2=w.tribes[t].center
   if sim.tribe_at(w.hit(center))!=t:continue
   if not Rect2(Vector2.ZERO,size).grow(-20).has_point(to_screen(center)):continue
   var tsize=13 if zoom<3.5 else 15
   var name_rect=Rect2(to_screen(center)-Vector2(80,tsize),Vector2(160,tsize*2+14))
   if drawn_label_rects.any(func(r):return r.intersects(name_rect)):continue
   label_at(sim.tribe_name(t),center,Color("ece6d3"),tsize)
   label_at(short_text(int(sim.tribes[t].troops)),center+Vector2(0,(tsize+4)/sc),Color("c9c2ad"),tsize-2)
   drawn_label_rects.append(name_rect)
 if w.KIND=="capital" and zoom>1.35:
  for town in w.PLACE_LABELS+(w.MORE_LABELS if zoom>2.2 else []):
   var point=w.geo(float(town[1]),float(town[2]))
   if not Rect2(Vector2.ZERO,size).grow(20).has_point(to_screen(point)):continue
   dot(point,2.2,Color("e2e1d0"))
   label_at(town[0],point+Vector2(0,12/sc),Color("ebede0"),13,true)
 if w.KIND=="capital" and zoom>4.5:
  for place in w.NEIGHBORHOODS:
   label_at(place[0],w.geo(float(place[1]),float(place[2])),Color("f3e4c4"),13,true)
 for f in sim.fronts:
  var n=int(f.owner);var enemy=int(f.enemy)
  var col=Color("d6eeaf") if n==0 and enemy<0 else Color("ef9b89") if n==0 else Color(sim.factions[n].color)
  var source_id=int(f.last) if int(f.last)>=0 else int(f.anchor)
  var source=to_screen(front_positions.get(int(f.id),w.sectors[source_id].center))
  if n==0:
   draw_arc(source,11,0,TAU,32,Color(col,0.25),1.5,true)
   draw_circle(source,7,Color("132b32"));draw_arc(source,7,0,TAU,24,col,1.6,true)
   label_at(str(int(f.troops)),to_world(source)+Vector2(0,-18/sc),col,14)
  else:draw_circle(source,3,Color(col,.75))
 if selected>=0 and selected<w.sectors.size() and tool=="inspect":
  draw_arc(to_screen(w.sectors[selected].center),10,0,TAU,24,Color("fff0bf"),1.5,true)
 draw_strikes()
 draw_hint()
 draw_rect(bounds,Color("6b877e"),false,1.5)
func draw_strikes():
 # Expanding rings where a shop strike landed (or was shot down).
 if sim.last_strike!=strike_seen and not sim.last_strike.is_empty():
  strike_seen=sim.last_strike.duplicate()
  strike_flashes.append({"at":int(strike_seen.at),"kind":str(strike_seen.kind),"hit":bool(strike_seen.get("hit",true)),"t":Time.get_ticks_msec()})
 var now=Time.get_ticks_msec()
 strike_flashes=strike_flashes.filter(func(f):return now-int(f.t)<2200)
 for f in strike_flashes:
  if int(f.at)<0 or int(f.at)>=sim.world.sectors.size():continue
  var age=(now-int(f.t))/2200.0
  var pos=to_screen(sim.world.sectors[int(f.at)].center)
  var rad=sim.km(float(sim.WEAPONS.get(f.kind,{}).get("radius",3.0)))/sim.world.MAP_WIDTH_KM*sim.world.WIDTH*view_scale()
  var col=Color("ffb46a") if f.hit else Color("9fd8ff")
  draw_circle(pos,rad*(0.4+age*0.6),Color(col,0.25*(1.0-age)))
  draw_arc(pos,rad*(0.3+age*0.9),0,TAU,48,Color(col,1.0-age),3,true)
 if not strike_flashes.is_empty():queue_redraw()
func weapon_radius_world(kind:String)->float:
 return sim.km(float(sim.WEAPONS[kind].get("radius",1.0)))/sim.world.MAP_WIDTH_KM*sim.world.WIDTH
func aim_confirms(kind:String,id:int)->bool:
 # A second click inside the locked circle (or very near its center) fires.
 if aim<0 or id<0:return false
 var reach=maxf(weapon_radius_world(kind),12.0/view_scale())
 return sim.world.sectors[id].center.distance_to(sim.world.sectors[aim].center)<=reach
func prepare_hint():
 var w=sim.world
 # Preview precise drop validity, both for drag-and-drop and click placement.
 var preview_kind=drop_type if building_drag_active else tool
 var preview_pos=drop_position if building_drag_active else (mouse_world if sim.BUILDINGS.has(tool) and mouse_world.is_finite() else w.sectors[hovered].center if hovered>=0 else Vector2.INF)
 if sim.founded and tool.begins_with("weapon:") and (hovered>=0 or aim>=0) and not building_drag_active:
  var kind=tool.substr(7);var wpn=sim.WEAPONS[kind]
  var rad=maxf(10.0,weapon_radius_world(kind)*view_scale())
  if aim>=0:
   # Locked target: solid circle, full details and a confirm prompt.
   var issue=sim.weapon_issue(0,kind,aim);var valid=issue.is_empty()
   var pos=to_screen(w.sectors[aim].center)
   var col=Color("ffb070") if valid else Color("f08383")
   var pulse=0.5+0.5*sin(Time.get_ticks_msec()/180.0)
   draw_circle(pos,rad,Color(col,0.16+0.08*pulse));draw_arc(pos,rad,0,TAU,64,col,3,true)
   draw_arc(pos,rad+5+3*pulse,0,TAU,64,Color(col,0.45),1.5,true)
   draw_line(pos-Vector2(12,0),pos+Vector2(12,0),col,2,true);draw_line(pos-Vector2(0,12),pos+Vector2(0,12),col,2,true)
   var target=int(sim.cells[aim].owner)
   var lines=["%s · $%s" % [wpn.name,short_text(sim.weapon_cost(0,kind))]]
   if target>=0:lines.append("Target: %s" % sim.factions[target].name)
   lines.append(wpn.short if valid else issue)
   if valid and wpn.get("air",false) and target>0:
    var chance=sim.intercept_chance(target,aim)
    if chance>0:lines.append("%d%% chance it is shot down" % roundi(chance*100))
   lines.append("Click inside the circle to FIRE · Esc to cancel" if valid else "Esc to cancel")
   map_hint(lines,pos+Vector2(rad*0.7,-rad*0.7),valid)
   queue_redraw()
  if hovered>=0 and (aim<0 or w.sectors[hovered].center.distance_to(w.sectors[aim].center)>weapon_radius_world(kind)):
   # Free aiming: a light preview circle that follows the cursor.
   var issue=sim.weapon_issue(0,kind,hovered);var valid=issue.is_empty()
   var pos=to_screen(w.sectors[hovered].center)
   var col=Color("ffb070") if valid else Color("f08383")
   draw_circle(pos,rad,Color(col,0.07));draw_arc(pos,rad,0,TAU,48,Color(col,0.7),1.5,true)
   draw_line(pos-Vector2(9,0),pos+Vector2(9,0),col,1.5,true);draw_line(pos-Vector2(0,9),pos+Vector2(0,9),col,1.5,true)
   if aim<0:map_hint(["%s · $%s" % [wpn.name,short_text(sim.weapon_cost(0,kind))],wpn.short if valid else issue,"Click to aim · Esc to cancel" if valid else "Esc to cancel"],pos,valid)
 elif sim.founded and sim.BUILDINGS.has(preview_kind) and preview_pos.is_finite():
  var id=w.hit(preview_pos);var issue=sim.build_issue(0,id,preview_kind)
  var valid=issue.is_empty()
  var pos=to_screen(preview_pos)
  var col=Color("77e6b8") if valid else Color("f08383")
  draw_circle(pos,18,Color(col,0.15));draw_arc(pos,18,0,TAU,32,col,2,true)
  HudIcon.draw(self,preview_kind,Rect2(pos-Vector2(11,11),Vector2(22,22)),Color(col,0.9))
  map_hint(["%s · $%d · %dd" % [sim.BUILDINGS[preview_kind].name,sim.build_cost(0,preview_kind),int(sim.BUILDINGS[preview_kind].days)],"Release to build" if building_drag_active and valid else "Click to place it here · Esc to cancel" if valid else issue],pos,valid)
 elif sim.founded and hovered>=0 and hovered<w.sectors.size() and not building_drag_active and w.is_water(hovered):
  map_hint(["Open water","Land can't spread across it.","Build a Port on your coast to cross by boat."],to_screen(w.sectors[hovered].center),false)
 elif sim.founded and hovered>=0 and hovered<w.sectors.size() and not building_drag_active:
  var c=sim.cells[hovered];var n=int(c.owner);var pos=to_screen(w.sectors[hovered].center)
  if tool=="expand" and n!=0:
   var available=roundi(sim.available_troops(0)*sim.commit_percent/100.0)
   var hint=("Expand with %s" % short_text(available)) if n<0 else ("Attack %s with %s" % [sim.factions[n].name,short_text(available)])
   var valid=true
   if n>=0 and sim.day<=sim.OPENING_TRUCE:hint="Opening truce";valid=false
   elif n>=0 and sim.relations[0][n].status=="accord":hint="Your ally";valid=false
   elif available<sim.neutral_soldier_cost(0)*3:hint="Not enough soldiers";valid=false
   elif w.KIND=="world" and not sim.on_my_landmass(0,hovered):
    var boat=sim.landing_issue(0,hovered)
    if boat.is_empty():hint="Land by boat with %s" % short_text(available)
    else:hint=boat;valid=false
   if n>0:
    # Nation card: who they are, how strong, and what a click does.
    var status={"war":"AT WAR","accord":"ALLY"}.get(str(sim.relations[0][n].status),"NEUTRAL")
    map_hint(["%s · %s" % [sim.factions[n].name,status],"Soldiers %s · Land %.1f%%" % [short_text(sim.total_soldiers(n)),sim.territory_percent(n)],("Click: "+hint) if valid else hint,"Right-click: talk to them"],pos,valid)
   else:
    var t=sim.tribe_at(hovered)
    if t>=0:map_hint(["%s · NEUTRAL" % sim.tribe_name(t),"Defenders %s · +%d per point" % [short_text(int(sim.tribes[t].troops)),sim.tribe_defense(t)],("Click: "+hint) if valid else hint],pos,valid)
    else:map_hint([hint],pos,valid)
  elif not c.job.is_empty():
   map_hint([sim.BUILDINGS[c.job.kind].name+" · constructing","%d days left" % maxi(0,int(c.job.end)-sim.day)],pos)
  elif n>=0 and sim.factions[n].hq==hovered:
   map_hint(["Headquarters · Level %d" % sim.hq_level(n),"Provides income and recruiting bonuses"],pos)
  elif not c.buildings.is_empty() and n>=0:
   var kind=str(c.buildings[0])
   map_hint(["HQ · "+sim.BUILDINGS[kind].name if sim.factions[n].hq==hovered else sim.BUILDINGS[kind].name,sim.BUILDINGS[kind].short],pos)

