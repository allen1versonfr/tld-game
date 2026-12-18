extends RefCounted
# Original flat vector icons for the bottom bar and the shop.
# Every icon is drawn in a 0..1 box, then scaled into the slot.

static func _p(r:Rect2,x:float,y:float)->Vector2:
 return r.position+Vector2(x*r.size.x,y*r.size.y)
static func _poly(ci:CanvasItem,r:Rect2,pts:Array,c:Color):
 var out=PackedVector2Array()
 for p in pts:out.append(_p(r,p[0],p[1]))
 ci.draw_colored_polygon(out,c)
static func _box(ci:CanvasItem,r:Rect2,x:float,y:float,w:float,h:float,c:Color):
 ci.draw_rect(Rect2(_p(r,x,y),Vector2(w*r.size.x,h*r.size.y)),c)
static func _line(ci:CanvasItem,r:Rect2,a:Array,b:Array,c:Color,w:float=0.06):
 ci.draw_line(_p(r,a[0],a[1]),_p(r,b[0],b[1]),c,maxf(1.5,w*r.size.x),true)
static func _dot(ci:CanvasItem,r:Rect2,x:float,y:float,rad:float,c:Color):
 ci.draw_circle(_p(r,x,y),rad*r.size.x,c,true,-1.0,true)
static func _arc(ci:CanvasItem,r:Rect2,x:float,y:float,rad:float,a0:float,a1:float,c:Color,w:float=0.06):
 ci.draw_arc(_p(r,x,y),rad*r.size.x,a0,a1,24,c,maxf(1.5,w*r.size.x),true)

static func draw(ci:CanvasItem,kind:String,r:Rect2,c:Color):
 var dark=c.darkened(0.45)
 match kind:
  "civic": # Barracks: a tent with a flag.
   _poly(ci,r,[[0.1,0.85],[0.5,0.38],[0.9,0.85]],c)
   _poly(ci,r,[[0.42,0.85],[0.5,0.6],[0.58,0.85]],dark)
   _line(ci,r,[0.5,0.38],[0.5,0.1],c,0.05)
   _poly(ci,r,[[0.5,0.1],[0.75,0.17],[0.5,0.24]],c)
  "industry": # Factory with saw-tooth roof and a chimney.
   _poly(ci,r,[[0.08,0.88],[0.08,0.5],[0.3,0.36],[0.3,0.5],[0.52,0.36],[0.52,0.5],[0.74,0.36],[0.74,0.88]],c)
   _box(ci,r,0.76,0.18,0.12,0.7,c)
   for i in range(3):_box(ci,r,0.15+i*0.2,0.62,0.1,0.1,dark)
  "port": # Anchor.
   _dot(ci,r,0.5,0.17,0.08,c);_dot(ci,r,0.5,0.17,0.035,dark)
   _line(ci,r,[0.5,0.24],[0.5,0.86],c,0.08)
   _line(ci,r,[0.3,0.38],[0.7,0.38],c,0.07)
   _arc(ci,r,0.5,0.56,0.32,0.35,PI-0.35,c,0.08)
   _poly(ci,r,[[0.12,0.62],[0.24,0.6],[0.16,0.72]],c);_poly(ci,r,[[0.88,0.62],[0.76,0.6],[0.84,0.72]],c)
  "guard": # Fort wall with battlements.
   _box(ci,r,0.12,0.42,0.76,0.46,c)
   for i in range(4):_box(ci,r,0.12+i*0.22,0.26,0.1,0.18,c)
   _poly(ci,r,[[0.4,0.88],[0.4,0.62],[0.5,0.54],[0.6,0.62],[0.6,0.88]],dark)
  "bunker": # Dome bunker with a slit.
   _poly(ci,r,[[0.06,0.82],[0.94,0.82],[0.94,0.86],[0.06,0.86]],c)
   var dome=PackedVector2Array()
   for i in range(17):
    var a=PI+PI*i/16.0
    dome.append(_p(r,0.5+0.38*cos(a),0.82+0.5*sin(a)))
   ci.draw_colored_polygon(dome,c)
   _box(ci,r,0.3,0.56,0.4,0.07,dark)
  "battery": # Truck with tilted rocket tubes.
   _box(ci,r,0.06,0.6,0.88,0.16,c)
   _dot(ci,r,0.22,0.8,0.08,c);_dot(ci,r,0.5,0.8,0.08,c);_dot(ci,r,0.78,0.8,0.08,c)
   _poly(ci,r,[[0.2,0.58],[0.74,0.2],[0.84,0.32],[0.3,0.6]],c)
   _line(ci,r,[0.26,0.52],[0.76,0.27],dark,0.025)
  "airdefense": # Radar dish on a mast.
   _arc(ci,r,0.48,0.4,0.3,PI*0.15,PI*1.05,c,0.09)
   _line(ci,r,[0.48,0.4],[0.7,0.2],c,0.05);_dot(ci,r,0.72,0.18,0.05,c)
   _line(ci,r,[0.48,0.5],[0.48,0.84],c,0.07)
   _poly(ci,r,[[0.26,0.88],[0.7,0.88],[0.6,0.78],[0.36,0.78]],c)
  "airfield": # Runway with a small plane.
   _poly(ci,r,[[0.3,0.92],[0.7,0.92],[0.58,0.46],[0.42,0.46]],dark.lerp(c,0.35))
   for i in range(3):_box(ci,r,0.48,0.55+i*0.12,0.04,0.07,c)
   _plane(ci,r,Rect2(0.2,0.04,0.6,0.42),c)
  "shipyard","naval": # Warship hull with a bridge.
   _poly(ci,r,[[0.04,0.6],[0.96,0.6],[0.82,0.8],[0.14,0.8]],c)
   _box(ci,r,0.36,0.42,0.26,0.18,c);_box(ci,r,0.46,0.28,0.06,0.14,c)
   _line(ci,r,[0.62,0.5],[0.86,0.44],c,0.04)
   if kind=="shipyard":_line(ci,r,[0.1,0.9],[0.9,0.9],c,0.04)
  "jammer": # Antenna sending crossed-out waves.
   _line(ci,r,[0.5,0.42],[0.5,0.88],c,0.07);_poly(ci,r,[[0.36,0.88],[0.64,0.88],[0.5,0.7]],c)
   _dot(ci,r,0.5,0.38,0.06,c)
   _arc(ci,r,0.5,0.38,0.18,-PI*0.85,-PI*0.15,c,0.05);_arc(ci,r,0.5,0.38,0.32,-PI*0.85,-PI*0.15,c,0.05)
   _line(ci,r,[0.14,0.12],[0.86,0.7],Color("ff8f7a"),0.06)
  "salvo": # Three small rockets.
   for i in range(3):_rocket(ci,r,Rect2(0.08+i*0.3,0.12+(i%2)*0.1,0.24,0.72),c)
  "reinforce": # Soldier silhouette with a plus.
   _dot(ci,r,0.4,0.26,0.13,c)
   _poly(ci,r,[[0.14,0.9],[0.18,0.56],[0.4,0.44],[0.62,0.56],[0.66,0.9]],c)
   _box(ci,r,0.66,0.3,0.26,0.08,Color("8ff0b0"));_box(ci,r,0.75,0.21,0.08,0.26,Color("8ff0b0"))
  "artillery": # Cannon on wheels.
   _poly(ci,r,[[0.18,0.62],[0.86,0.22],[0.9,0.3],[0.26,0.72]],c)
   _dot(ci,r,0.3,0.74,0.15,c);_dot(ci,r,0.3,0.74,0.06,dark)
   _line(ci,r,[0.3,0.74],[0.08,0.9],c,0.06)
  "airstrike": # Jet.
   _plane(ci,r,Rect2(0.06,0.06,0.88,0.88),c)
  "satellite": # Satellite with panels and a beam.
   _box(ci,r,0.04,0.3,0.28,0.18,c);_box(ci,r,0.68,0.3,0.28,0.18,c)
   _line(ci,r,[0.32,0.39],[0.68,0.39],c,0.03)
   _box(ci,r,0.4,0.26,0.2,0.26,c)
   _poly(ci,r,[[0.46,0.52],[0.54,0.52],[0.66,0.94],[0.34,0.94]],Color(c.r,c.g,c.b,0.45))
  "kinetic": # Falling rod with a streak.
   _poly(ci,r,[[0.62,0.08],[0.74,0.14],[0.42,0.78],[0.32,0.72]],c)
   _poly(ci,r,[[0.32,0.72],[0.42,0.78],[0.3,0.92]],Color("ffd27a"))
   _line(ci,r,[0.78,0.04],[0.94,0.0],Color(c.r,c.g,c.b,0.5),0.04)
   _arc(ci,r,0.3,0.92,0.16,PI*1.05,PI*1.95,Color("ffd27a"),0.04)
  "shop": # Tank for the shop button.
   _poly(ci,r,[[0.08,0.62],[0.92,0.62],[0.84,0.84],[0.16,0.84]],c)
   _poly(ci,r,[[0.26,0.62],[0.32,0.42],[0.66,0.42],[0.72,0.62]],c)
   _line(ci,r,[0.6,0.5],[0.96,0.4],c,0.07)
   for i in range(4):_dot(ci,r,0.24+i*0.17,0.73,0.05,dark)
  _:
   _dot(ci,r,0.5,0.5,0.3,c)

static func _plane(ci:CanvasItem,r:Rect2,b:Rect2,c:Color):
 var s=Rect2(r.position+b.position*r.size,b.size*r.size)
 _poly(ci,s,[[0.46,0.0],[0.54,0.0],[0.58,0.36],[0.98,0.6],[0.98,0.7],[0.58,0.58],[0.56,0.84],[0.72,0.96],[0.72,1.0],[0.28,1.0],[0.28,0.96],[0.44,0.84],[0.42,0.58],[0.02,0.7],[0.02,0.6],[0.42,0.36]],c)
static func _rocket(ci:CanvasItem,r:Rect2,b:Rect2,c:Color):
 var s=Rect2(r.position+b.position*r.size,b.size*r.size)
 _poly(ci,s,[[0.5,0.0],[0.75,0.22],[0.75,0.82],[1.0,1.0],[0.0,1.0],[0.25,0.82],[0.25,0.22]],c)
