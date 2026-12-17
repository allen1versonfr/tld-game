extends Control
signal sector_clicked(id: int)
signal building_placed(id:int,kind:String)
var sim
var selected=-1
var tool="expand"
var zoom=1.0
var pan=Vector2.ZERO
var dragging=false
var press=Vector2.ZERO
var moved=false
var hovered=-1
var font=ThemeDB.fallback_font
var land_texture:ImageTexture
var texture_revision=-1
var frontier_lines:Array=[]
var drop_position=Vector2.INF
var drop_type=""
var drop_valid=false
var day_fraction=0.0
var building_drag_active=false
const EDGE_CASES = [
 [],[3,0],[0,1],[3,1],[1,2],[3,0,1,2],[0,2],[3,2],
 [2,3],[0,2],[0,1,2,3],[1,2],[1,3],[0,1],[3,0],[]
]
func _ready():
 mouse_filter=Control.MOUSE_FILTER_STOP
 mouse_exited.connect(func():hovered=-1;queue_redraw())
 clip_contents=true
 texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 resized.connect(queue_redraw)
func view_scale()->float:
 return maxf(0.1,minf(size.x/1080.0,size.y/670.0)*0.98)*zoom
func origin()->Vector2:
 return size/2-Vector2(1080,670)*view_scale()/2+pan
func to_world(p:Vector2)->Vector2:return (p-origin())/view_scale()
func to_screen(p:Vector2)->Vector2:return origin()+p*view_scale()
func fit():
 zoom=1;pan=Vector2.ZERO;queue_redraw()
func zoom_by(amount:float,anchor:Vector2):
 var point=to_world(anchor)
 zoom=clampf(zoom*amount,0.9,4.5)
 pan+=anchor-to_screen(point)
 queue_redraw()
func _gui_input(event):
 if event is InputEventMouseButton:
  if event.button_index==MOUSE_BUTTON_WHEEL_UP and event.pressed:zoom_by(1.13,event.position);accept_event()
  if event.button_index==MOUSE_BUTTON_WHEEL_DOWN and event.pressed:zoom_by(1/1.13,event.position);accept_event()
  if event.button_index in [MOUSE_BUTTON_RIGHT,MOUSE_BUTTON_MIDDLE]:
   dragging=event.pressed;press=event.position;moved=false;accept_event()
  elif event.button_index==MOUSE_BUTTON_LEFT and event.pressed and sim!=null and not building_drag_active:
   var id=sim.world.hit(to_world(event.position))
   if id>=0:sector_clicked.emit(id)
   accept_event()
 elif event is InputEventMouseMotion and sim!=null:
  if dragging:
   pan+=event.relative;queue_redraw()
  else:
   hovered=sim.world.hit(to_world(event.position));queue_redraw()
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
func label_at(txt:String,p:Vector2,col:Color=Color("d3e6e6"),fsize:int=12):
 var width=font.get_string_size(txt,HORIZONTAL_ALIGNMENT_LEFT,-1,fsize).x
 draw_string(font,to_screen(p)-Vector2(width/2,-fsize/3),txt,HORIZONTAL_ALIGNMENT_LEFT,-1,fsize,col)
func rebuild_map():
 var w=sim.world
 var img=Image.create_empty(w.COLS,w.ROWS,false,Image.FORMAT_RGBA8)
 var palette=[Color("465950")]
 for f in sim.factions:palette.append(Color(f.color).darkened(0.24))
 for y in range(w.ROWS):
  for x in range(w.COLS):
   var n=int(sim.cells[y*w.COLS+x].owner)
   var tone=palette[n+1]
   if n>=0 and int(sim.cells[y*w.COLS+x].settle_until)>sim.day:tone=tone.lerp(Color("d3b77d"),0.32)
   if n<0:
    var shade=sin(x*0.23+y*0.18)*0.025+cos(x*0.11-y*0.29)*0.025
    tone=tone.lightened(shade) if shade>0 else tone.darkened(-shade)
   img.set_pixel(x,y,tone)
 # Smooth the ownership colors into continuous terrain, not visible cell shapes.
 img.resize(w.COLS*5,w.ROWS*5,Image.INTERPOLATE_CUBIC)
 if land_texture==null:land_texture=ImageTexture.create_from_image(img)
 else:land_texture.update(img)
 # Marching-squares contour: only draw national frontiers, never interior cells.
 frontier_lines=[]
 for n in range(6):
  var arr=PackedVector2Array()
  var dx=w.WIDTH/w.COLS
  var dy=w.HEIGHT/w.ROWS
  for y in range(w.ROWS-1):
   for x in range(w.COLS-1):
    var i=y*w.COLS+x
    var code=0
    if sim.cells[i].owner==n:code|=1
    if sim.cells[i+1].owner==n:code|=2
    if sim.cells[i+1+w.COLS].owner==n:code|=4
    if sim.cells[i+w.COLS].owner==n:code|=8
    if code==0 or code==15:continue
    var points=[Vector2((x+1)*dx,(y+0.5)*dy),Vector2((x+1.5)*dx,(y+1)*dy),Vector2((x+1)*dx,(y+1.5)*dy),Vector2((x+0.5)*dx,(y+1)*dy)]
    for e in EDGE_CASES[code]:arr.append(points[e])
  frontier_lines.append(arr)
 texture_revision=sim.territory_revision
func building_marker(kind:String,point:Vector2,n:int,under_construction:bool=false,progress:float=0.0):
 var screen=to_screen(point)
 var radius=9.0
 var fill=Color("182d35") if not under_construction else Color("705332")
 var edge=Color(sim.factions[n].color) if n>=0 else Color("e4c78e")
 draw_rect(Rect2(screen-Vector2(radius,radius),Vector2(radius*2,radius*2)),fill)
 draw_rect(Rect2(screen-Vector2(radius,radius),Vector2(radius*2,radius*2)),edge,false,1.6)
 label_at(sim.BUILDINGS[kind].icon,point,Color("f3ebd4"),11)
 if under_construction:
  draw_arc(screen,13,0,TAU,32,Color("574c39"),2,true)
  draw_arc(screen,13,-PI/2,-PI/2+TAU*maxf(0.02,progress),32,Color("ffe0a0"),2,true)
func map_hint(lines:Array,point:Vector2,valid:bool=true):
 var width=0.0
 for line in lines:width=maxf(width,font.get_string_size(str(line),HORIZONTAL_ALIGNMENT_LEFT,-1,12).x)
 width+=18
 var height=lines.size()*18+8
 var p=point+Vector2(14,-height-8)
 p.x=clampf(p.x,3,maxf(3,size.x-width-3));p.y=clampf(p.y,3,maxf(3,size.y-height-3))
 var col=Color("a8e0ce") if valid else Color("fac1b3")
 draw_rect(Rect2(p,Vector2(width,height)),Color("13272d"))
 draw_rect(Rect2(p,Vector2(width,height)),Color("597d79") if valid else Color("b27470"),false,1)
 for i in range(lines.size()):
  draw_string(font,p+Vector2(9,17+i*18),str(lines[i]),HORIZONTAL_ALIGNMENT_LEFT,-1,12,col)
func _draw():
 draw_rect(Rect2(Vector2.ZERO,size),Color("0c202b"))
 if sim==null:return
 var w=sim.world;var sc=view_scale()
 var bounds=Rect2(to_screen(Vector2.ZERO),Vector2(1080,670)*sc)
 if texture_revision!=sim.territory_revision or land_texture==null:rebuild_map()
 draw_texture_rect(land_texture,bounds,false)
 for n in range(frontier_lines.size()):
  var arr=frontier_lines[n]
  if arr.size()>=2:draw_multiline(polygon(arr),Color(sim.factions[n].color).lightened(0.21),1.35,true)
 # Geographic outlines remain readable atop the continuous faction colors.
 if w.boundary.size()>2:
  var border=polygon(w.boundary);draw_polyline(border,Color("23393e"),3,true);draw_polyline(border,Color(0.86,0.9,0.84,0.65),1.4,true)
 draw_polyline(polygon(w.river),Color("183745"),maxf(5,13*sc),true)
 draw_polyline(polygon(w.river),Color("548697"),maxf(2,7.0*sc),true)
 draw_polyline(polygon(w.anacostia),Color("365e70"),maxf(3,6.0*sc),true)
 label_at("MARYLAND",w.geo(-76.84,39.019),Color("d5e1d6"),15)
 label_at("NORTHERN VIRGINIA",w.geo(-77.225,38.797),Color("d5e1d6"),15)
 label_at("WASHINGTON, D.C.",w.geo(-77.017,38.961),Color("eceddc"),13)
 label_at("Potomac River",w.geo(-77.15,38.905),Color("a5d7e5"),10)
 label_at("Anacostia River",w.geo(-76.91,38.855),Color("a5d7e5"),10)
 if zoom>1.15:
  for town in w.PLACE_LABELS:
   var point=w.geo(float(town[1]),float(town[2]))
   dot(point,2.2,Color("c0c4b9"))
   label_at(town[0],point+Vector2(0,10/view_scale()),Color("c1c8bd"),10)
 # Scale bar represents the width of the generalized geographic extent.
 var km=5.0 if zoom<2 else 2.0
 var width_km=w.WIDTH/w.MAP_WIDTH_KM*km*sc
 var scale_origin=Vector2(maxf(12,size.x-width_km-18),size.y-22)
 draw_rect(Rect2(scale_origin-Vector2(8,17),Vector2(width_km+16,25)),Color("14252c"))
 draw_line(scale_origin,scale_origin+Vector2(width_km,0),Color("d9e5dd"),2)
 for r in [0.0,1.0]:draw_line(scale_origin+Vector2(width_km*r,-4),scale_origin+Vector2(width_km*r,4),Color("d9e5dd"),1.5)
 draw_string(font,scale_origin+Vector2(0,-5),"%d km" % int(km),HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("d9e5dd"))
 # Structures are rendered at the precise fictional drop location.
 for n in range(6):
  for id in sim.owned(n):
   var c=sim.cells[id];var s=w.sectors[id]
   if sim.factions[n].hq==id:
    var p=to_screen(s.center)
    draw_circle(p,11,Color("172d35"));draw_arc(p,11,0,TAU,30,Color("f4d093"),2,true)
    label_at("HQ",s.center,Color("f4d093"),10)
   else:
    for i in range(c.buildings.size()):
     var pos=c.positions[i] if i<c.positions.size() else [s.center.x,s.center.y]
     building_marker(c.buildings[i],Vector2(pos[0],pos[1]),n)
   if not c.job.is_empty():
    var pos=c.job.position;building_marker(c.job.kind,Vector2(pos[0],pos[1]),n,true,sim.building_progress(id,day_fraction))
   if not c.contest.is_empty():draw_circle(to_screen(s.center),5,Color("fa6879"))
  var land=sim.owned(n)
  if land.size()>60 and zoom<3.2:
   var center=Vector2.ZERO
   for id in land:center+=w.sectors[id].center
   center/=land.size()
   label_at(sim.factions[n].name.to_upper().left(22),center+Vector2(0,-20),Color("f9efdb"),13)
   label_at(str(sim.available_troops(n))+" soldiers",center+Vector2(0,-20+15/view_scale()),Color("c4d8d5"),10)
 for f in sim.fronts:
  var n=int(f.owner);var enemy=int(f.enemy)
  var col=Color("d6eeaf") if n==0 and enemy<0 else Color("ef9b89") if n==0 else Color(sim.factions[n].color)
  var source_id=int(f.last) if int(f.last)>=0 else int(f.anchor)
  var source=to_screen(w.sectors[source_id].center)
  var origin_pos=to_screen(w.sectors[int(f.anchor)].center)
  var radius=(6.0+sqrt(float(maxi(0,int(f.progress))))*1.75)*w.WIDTH/w.COLS*sc
  if n==0:
   draw_arc(origin_pos,radius,0,TAU,48,Color(col,0.30),1.3,true)
   draw_circle(source,7,Color("132b32"));draw_arc(source,7,0,TAU,24,col,1.6,true)
   label_at(str(int(f.troops)),w.sectors[source_id].center+Vector2(0,-14/view_scale()),col,11)
  else:draw_circle(source,3,Color(col,.75))
 if selected>=0 and selected<w.sectors.size() and tool=="inspect":
  draw_arc(to_screen(w.sectors[selected].center),10,0,TAU,24,Color("fff0bf"),1.5,true)
 # Preview precise drop validity, both for drag-and-drop and click placement.
 var preview_kind=drop_type if building_drag_active else tool
 var preview_pos=drop_position if building_drag_active else w.sectors[hovered].center if hovered>=0 else Vector2.INF
 if sim.founded and sim.BUILDINGS.has(preview_kind) and preview_pos.is_finite():
  var id=w.hit(preview_pos);var issue=sim.build_issue(0,id,preview_kind)
  var valid=issue.is_empty()
  var pos=to_screen(preview_pos)
  var col=Color("77e6b8") if valid else Color("f08383")
  draw_circle(pos,18,Color(col,0.15));draw_arc(pos,18,0,TAU,32,col,2,true)
  map_hint(["%s · $%d · %dd" % [sim.BUILDINGS[preview_kind].name,sim.build_cost(0,preview_kind),int(sim.BUILDINGS[preview_kind].days)],"Release to build" if building_drag_active and valid else "Click to build" if valid else issue],pos,valid)
 elif sim.founded and hovered>=0 and hovered<w.sectors.size() and not building_drag_active:
  var c=sim.cells[hovered];var n=int(c.owner);var pos=to_screen(w.sectors[hovered].center)
  if tool=="expand" and n!=0:
   var available=roundi(sim.available_troops(0)*sim.commit_percent/100.0)
   var hint="Spread with %d soldiers" % available
   var valid=true
   if n>=0 and sim.day<=sim.OPENING_TRUCE:hint="Opening truce";valid=false
   elif n>=0 and sim.relations[0][n].status=="accord":hint="Allied territory";valid=false
   elif available<sim.neutral_soldier_cost(0)*3:hint="Not enough soldiers";valid=false
   map_hint([hint],pos,valid)
  elif not c.job.is_empty():
   map_hint([sim.BUILDINGS[c.job.kind].name+" · constructing","%d days left" % maxi(0,int(c.job.end)-sim.day)],pos)
  elif not c.buildings.is_empty() and n>=0:
   var kind=str(c.buildings[0])
   map_hint(["HQ · "+sim.BUILDINGS[kind].name if sim.factions[n].hq==hovered else sim.BUILDINGS[kind].name,sim.BUILDINGS[kind].short],pos)
 draw_rect(bounds,Color("6b877e"),false,1.5)
