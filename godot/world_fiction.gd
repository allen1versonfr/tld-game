extends RefCounted
# v0.10: an original, made-up world. Continents, islands and lakes come from a
# fixed noise recipe, so every game (and every computer) gets the same world.
# Same interface as world.gd (the classic D.C. map) so the simulation can use either.
const KIND = "world"
const COLS = 832
const ROWS = 520
const CELL = 5.0
const WIDTH = 4160.0 # COLS * CELL
const HEIGHT = 2600.0 # ROWS * CELL
const MAP_WIDTH_KM = 2080.0
const MAP_HEIGHT_KM = 1300.0
# Weapon ranges and other distances were tuned on the D.C. map (0.289 km per point).
# Multiply them by this to keep the same size in points on this world.
const DISTANCE_SCALE = (2080.0/832.0)/(124.8/432.0)
# Height map for drawing (3 pixels per simulation point) and the land rule.
const HEIGHT_W = 2496
const HEIGHT_H = 1560
const NOISE_SEED = 19
const SEA_LEVEL = 0.5
const MOUNTAIN_LEVEL = 0.8
const TRIBE_SPACING_CELLS = 39
const CONTINENT_NAMES = ["Aurelia","Veyland","Morrowmark","Solenne","Thalor","Kestrel Reach","Ostmere","Calvane","Durnhollow","Ysgard Wilds","Pellucid Coast","Norrowind"]
const ISLAND_NAMES = ["Isle of Brann","Gullrock","Saltmere","Hollow Key","Wrenna","Cinder Isle","Fallow Isle","Marrow Key","Tessel","Greywater Isle","Lantern Isle","Skerrow","Brindle Isle","Coldharbor","Elm Isle","Rookery"]
const SEA_NAMES = ["Sea of Lanterns","Glass Ocean","Mirror Sea","Gale Strait","Amber Sea","Silent Deep","Corsair Sound","Pale Ocean"]
const TRIBE_PREFIX=["Ash","Briar","Cedar","Elder","Fen","Glen","Hollow","Iron","Juniper","Kettle","Laurel","Marsh","North","Oak","Pine","Quarry","Raven","Stone","Thorn","Willow","Amber","Copper","Dusk","Ember","Frost","Gold","Heath","Ivy","Moss","Salt"]
const TRIBE_SUFFIX=["ford","wick","mere","field","haven","ridge","brook","gate","holm","stead","moor","dale","crest","bury","well","hurst"]
const TRIBE_KIND=["Militia","Commune","Cooperative","Township","Assembly","Collective","Watch","League","Free Company","Council","Clans","Confederacy"]
static var shared_geometry:Dictionary={}
var sectors:Array=[]
var tribe_of:=PackedInt32Array()
var tribes:Array=[]
var water:=PackedByteArray()
var coast_dist:=PackedByteArray()
var land_count:=0
var height_image:Image
var continents:Array=[]
var seas:Array=[]
var start_points:Array=[]
var coast_cells:=PackedInt32Array()
var piece_of:=PackedInt32Array() # which landmass each point belongs to (-1 = water)
# Kept empty so older drawing code that expects the D.C. map has nothing to draw.
var boundary=PackedVector2Array()
var river=PackedVector2Array()
var anacostia=PackedVector2Array()

static func falloff(u:float,v:float)->float:
 # Lower the land near the map edges so the world is ringed by sea.
 # The map shader uses the same formula.
 return 0.5*maxf(smoothstep(0.36,0.5,absf(u-0.5)),smoothstep(0.32,0.5,absf(v-0.5)))

static func make_noise()->FastNoiseLite:
 # Tuned on a 768-pixel-wide preview; scaled to the drawing resolution.
 var k=768.0/HEIGHT_W
 var n=FastNoiseLite.new();n.seed=NOISE_SEED;n.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
 n.frequency=0.0036*k;n.fractal_type=FastNoiseLite.FRACTAL_FBM;n.fractal_octaves=7;n.fractal_lacunarity=2.0;n.fractal_gain=0.5
 n.domain_warp_enabled=true;n.domain_warp_type=FastNoiseLite.DOMAIN_WARP_SIMPLEX;n.domain_warp_amplitude=38.0/k
 n.domain_warp_frequency=0.006*k;n.domain_warp_fractal_type=FastNoiseLite.DOMAIN_WARP_FRACTAL_PROGRESSIVE;n.domain_warp_fractal_octaves=3
 return n

func km_to_world(km:float)->float:return km/MAP_WIDTH_KM*WIDTH
func is_water(id:int)->bool:return id>=0 and id<water.size() and water[id]==1
func near_water(id:int,km:float)->bool:
 if id<0 or id>=coast_dist.size():return false
 return water[id]==1 or float(coast_dist[id])*MAP_WIDTH_KM/COLS<=km
func can_dock(id:int)->bool:
 # Ports and naval yards go on land touching the sea or a lake.
 return id>=0 and id<coast_dist.size() and water[id]==0 and coast_dist[id]<=2
func is_coast(id:int)->bool:return can_dock(id)
func region_name(id:int)->String:
 if is_water(id):return "Sea"
 return str(sectors[id].region)
func hit(p:Vector2)->int:
 if p.x<0 or p.y<0 or p.x>=WIDTH or p.y>=HEIGHT:return -1
 return mini(ROWS-1,int(p.y/CELL))*COLS+mini(COLS-1,int(p.x/CELL))

func _init():
 if not shared_geometry.is_empty():
  for key in shared_geometry:set(key,shared_geometry[key])
  return
 # The noise comes in 256 steps. Turn it into smooth decimal heights (shrink with
 # averaging, then grow back with a smooth curve) so coasts are smooth curves, not stairs.
 height_image=make_noise().get_image(HEIGHT_W,HEIGHT_H,false,false,true)
 height_image.convert(Image.FORMAT_RF)
 height_image.resize(HEIGHT_W/3,HEIGHT_H/3,Image.INTERPOLATE_TRILINEAR)
 height_image.resize(HEIGHT_W,HEIGHT_H,Image.INTERPOLATE_CUBIC)
 var heights:PackedByteArray=height_image.get_data()
 var total=COLS*ROWS
 water.resize(total);coast_dist.resize(total)
 var sx=float(HEIGHT_W)/COLS;var sy=float(HEIGHT_H)/ROWS
 var height_of:=PackedFloat32Array();height_of.resize(total)
 for row in range(ROWS):
  var py=mini(HEIGHT_H-1,int((row+0.5)*sy))
  for col in range(COLS):
   var id=row*COLS+col
   var h=heights.decode_float((py*HEIGHT_W+mini(HEIGHT_W-1,int((col+0.5)*sx)))*4)-falloff((col+0.5)/COLS,(row+0.5)/ROWS)
   height_of[id]=h
   water[id]=1 if h<SEA_LEVEL else 0
   if water[id]==0:land_count+=1
 # Distance to the nearest water, in points (capped at 255).
 coast_dist.fill(255)
 var queue:=PackedInt32Array()
 for id in range(total):
  if water[id]==1:coast_dist[id]=0;queue.append(id)
 var head=0
 while head<queue.size():
  var id=queue[head];head+=1
  var d=coast_dist[id]
  if d>=254:continue
  var col=id%COLS
  for nb in [id-COLS,id+COLS,id-1 if col>0 else -1,id+1 if col<COLS-1 else -1]:
   if nb>=0 and nb<total and coast_dist[nb]==255:coast_dist[nb]=d+1;queue.append(nb)
 # Land points only connect to land: water is a real barrier.
 sectors.resize(total)
 for row in range(ROWS):
  for col in range(COLS):
   var id=row*COLS+col
   var adj=[]
   if water[id]==0:
    if col>0 and water[id-1]==0:adj.append(id-1)
    if col<COLS-1 and water[id+1]==0:adj.append(id+1)
    if row>0 and water[id-COLS]==0:adj.append(id-COLS)
    if row<ROWS-1 and water[id+COLS]==0:adj.append(id+COLS)
   sectors[id]={"id":id,"center":Vector2((col+0.5)*CELL,(row+0.5)*CELL),"neighbors":adj,"region":"Sea","mountain":height_of[id]>=MOUNTAIN_LEVEL}
 for id in range(total):
  if water[id]==0 and coast_dist[id]<=2:coast_cells.append(id)
 name_landmasses()
 name_seas()
 pick_start_points()
 build_tribes()
 shared_geometry={"sectors":sectors,"tribe_of":tribe_of,"tribes":tribes,"water":water,"coast_dist":coast_dist,"land_count":land_count,"height_image":height_image,"continents":continents,"seas":seas,"start_points":start_points,"coast_cells":coast_cells,"piece_of":piece_of}

func name_landmasses():
 # Flood-fill each piece of land; big ones are continents, small ones islands.
 piece_of.resize(COLS*ROWS);piece_of.fill(-1)
 var pieces:Array=[]
 for start in range(COLS*ROWS):
  if water[start]==1 or piece_of[start]>=0:continue
  var index=pieces.size();var members:=PackedInt32Array([start]);piece_of[start]=index
  var head=0;var best=start
  while head<members.size():
   var id=members[head];head+=1
   if coast_dist[id]>coast_dist[best]:best=id
   for nb in sectors[id].neighbors:
    if piece_of[nb]<0:piece_of[nb]=index;members.append(nb)
  pieces.append({"members":members,"size":members.size(),"inland":best})
 var order=range(pieces.size());order.sort_custom(func(a,b):return pieces[a].size>pieces[b].size)
 var c=0;var i=0
 for k in order:
  var piece=pieces[k]
  var name=""
  if piece.size>=2500 and c<CONTINENT_NAMES.size():name=CONTINENT_NAMES[c];c+=1
  elif piece.size>=120 and i<ISLAND_NAMES.size():name=ISLAND_NAMES[i];i+=1
  else:name="Islet"
  for id in piece.members:sectors[id].region=name
  if name!="Islet":continents.append({"name":name,"cells":piece.size,"label":sectors[piece.inland].center,"island":piece.size<2500})

func name_seas():
 # Put sea names at the open-water points furthest from land.
 var candidates:Array=[]
 for row in range(ROWS/10,ROWS-ROWS/10,8):
  for col in range(COLS/12,COLS-COLS/12,8):
   var id=row*COLS+col
   if water[id]==1:candidates.append(id)
 var dist_to_land={}
 for id in candidates:
  var best=INF;var p:Vector2=sectors[id].center
  for row in range(maxi(0,id/COLS-45),mini(ROWS,id/COLS+46),3):
   for col in range(maxi(0,id%COLS-45),mini(COLS,id%COLS+46),3):
    if water[row*COLS+col]==0:best=minf(best,p.distance_squared_to(Vector2((col+0.5)*CELL,(row+0.5)*CELL)))
  dist_to_land[id]=best
 candidates.sort_custom(func(a,b):return dist_to_land[a]>dist_to_land[b])
 for id in candidates:
  if seas.size()>=6:break
  var p:Vector2=sectors[id].center
  if seas.any(func(s):return s.pos.distance_to(p)<WIDTH*0.18):continue
  seas.append({"name":SEA_NAMES[seas.size()],"pos":p})

func pick_start_points():
 # Seven rival capitals, spread far apart on the bigger landmasses, away from coasts.
 var candidates:Array=[]
 for id in range(0,COLS*ROWS,7):
  if water[id]==0 and coast_dist[id]>=5 and continents.any(func(c):return c.name==sectors[id].region and not c.island):candidates.append(id)
 if candidates.is_empty():return
 var first=candidates[0];var deepest=0
 for id in candidates:
  if coast_dist[id]>deepest:deepest=coast_dist[id];first=id
 start_points=[first]
 while start_points.size()<7:
  var best=-1;var best_d=-1.0
  for id in candidates:
   var d=INF
   for s in start_points:d=minf(d,sectors[id].center.distance_to(sectors[s].center))
   if d>best_d:best_d=d;best=id
  start_points.append(best)

func build_tribes():
 # Neutral local groups: each land point joins the nearest seed on a jittered lattice.
 var rng=RandomNumberGenerator.new();rng.seed=77310045
 var spacing=TRIBE_SPACING_CELLS*CELL
 var nx=int(ceil(WIDTH/spacing));var ny=int(ceil(HEIGHT/spacing))
 var seed_pos:Array=[];var seed_tribe:=PackedInt32Array()
 var used:={}
 for j in range(ny):
  for i in range(nx):
   var p=Vector2((i+0.5+rng.randf_range(-0.38,0.38))*spacing,(j+0.5+rng.randf_range(-0.38,0.38))*spacing)
   var name=""
   for attempt in range(30):
    name=TRIBE_PREFIX[rng.randi_range(0,TRIBE_PREFIX.size()-1)]+TRIBE_SUFFIX[rng.randi_range(0,TRIBE_SUFFIX.size()-1)]+" "+TRIBE_KIND[rng.randi_range(0,TRIBE_KIND.size()-1)]
    if not used.has(name):break
   var density=rng.randf_range(0.4,1.2)
   seed_pos.append(p)
   var id=hit(p)
   if id>=0 and water[id]==0:
    used[name]=true
    seed_tribe.append(tribes.size());tribes.append({"name":name,"density":density,"cells":0,"center":Vector2.ZERO})
   else:seed_tribe.append(-1)
 tribe_of.resize(COLS*ROWS);tribe_of.fill(-1)
 var sums:Array=[];sums.resize(tribes.size());sums.fill(Vector2.ZERO)
 var warp=spacing*0.22
 for id in range(COLS*ROWS):
  if water[id]==1:continue
  var c:Vector2=sectors[id].center
  var p=c+Vector2(sin(c.y/spacing*4.1+1.3)+0.5*sin(c.x/spacing*9.7),cos(c.x/spacing*3.7+0.4)+0.5*cos(c.y/spacing*8.3))*warp
  var ci=clampi(int(p.x/spacing),0,nx-1);var cj=clampi(int(p.y/spacing),0,ny-1)
  var best=-1;var best_d=INF
  for reach in [1,2,4]:
   for j in range(maxi(0,cj-reach),mini(ny,cj+reach+1)):
    for i in range(maxi(0,ci-reach),mini(nx,ci+reach+1)):
     var t=seed_tribe[j*nx+i]
     if t<0:continue
     var d=p.distance_squared_to(seed_pos[j*nx+i])
     if d<best_d:best_d=d;best=t
   if best>=0:break
  if best<0:best=0
  tribe_of[id]=best;tribes[best].cells+=1;sums[best]+=c
 for t in range(tribes.size()):
  if tribes[t].cells>0:tribes[t].center=sums[t]/tribes[t].cells
