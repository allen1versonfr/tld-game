extends RefCounted
## Geographic backdrop is generalized and political sectors are entirely fictional.
const WIDTH = 1800.0
const HEIGHT = 1140.0
const COLS = 352
const ROWS = 224
const MAP_WIDTH_KM=80.5
const LAND = Rect2(-77.58, 38.67, 0.93, 0.46)
const LEGACY_LAND = Rect2(-77.30, 38.765, 0.56, 0.27)
const RIVER = [
 Vector2(-77.58,39.132),Vector2(-77.53,39.106),Vector2(-77.49,39.085),Vector2(-77.43,39.058),Vector2(-77.38,39.034),
 Vector2(-77.30,39.008), Vector2(-77.25,38.993), Vector2(-77.21,38.968),
 Vector2(-77.17,38.961), Vector2(-77.14,38.945), Vector2(-77.12,38.934),
 Vector2(-77.11,38.92), Vector2(-77.09,38.905), Vector2(-77.068,38.897),
 Vector2(-77.059,38.881), Vector2(-77.052,38.868), Vector2(-77.044,38.853),
 Vector2(-77.052,38.839), Vector2(-77.045,38.819), Vector2(-77.057,38.799),
 Vector2(-77.044,38.782), Vector2(-77.035,38.765),Vector2(-77.047,38.741),Vector2(-77.055,38.718),Vector2(-77.079,38.694),Vector2(-77.10,38.67)
]
const ANACOSTIA = [
 Vector2(-76.938,38.947), Vector2(-76.958,38.93), Vector2(-76.968,38.909),
 Vector2(-76.967,38.892), Vector2(-76.976,38.881), Vector2(-76.991,38.867),
 Vector2(-77.009,38.865), Vector2(-77.03,38.861), Vector2(-77.044,38.853)
]
const PLACE_LABELS=[
 ["VIENNA",-77.265,38.900],["TYSONS",-77.228,38.918],["FALLS CHURCH",-77.171,38.883],
 ["ARLINGTON",-77.090,38.881],["ALEXANDRIA",-77.046,38.806],
 ["BETHESDA",-77.101,38.984],["SILVER SPRING",-77.027,38.991],
 ["COLLEGE PARK",-76.937,38.989],["BOWIE",-76.780,38.951],
 ["HYATTSVILLE",-76.946,38.955],["SEAT PLEASANT",-76.910,38.896],
 ["MERRIFIELD",-77.234,38.874],["MCLEAN",-77.177,38.934],["ANNANDALE",-77.196,38.830],
 ["FOREST GLEN",-77.046,39.015],["TAKOMA PARK",-77.007,38.978],["GREENBELT",-76.875,39.004],
 ["LANHAM",-76.861,38.968],["CAPITOL HEIGHTS",-76.916,38.885],["OXON HILL",-76.989,38.803],
 ["FORESTVILLE",-76.874,38.845],["FAIRLAND",-76.958,39.029],["LINCOLNIA",-77.144,38.819],
 ["LEESBURG",-77.563,39.115],["ASHBURN",-77.488,39.043],["STERLING",-77.429,39.006],
 ["HERNDON",-77.386,38.969],["RESTON",-77.346,38.958],["CHANTILLY",-77.431,38.894],
 ["CENTREVILLE",-77.428,38.840],["FAIRFAX",-77.306,38.846],["BURKE",-77.272,38.793],
 ["SPRINGFIELD",-77.188,38.789],["LORTON",-77.228,38.704],["MANASSAS",-77.475,38.751],
 ["ROCKVILLE",-77.153,39.084],
 ["POTOMAC",-77.209,39.019],["DERWOOD",-77.162,39.119],
 ["LAUREL",-76.848,39.099],["BURTONSVILLE",-76.935,39.112],["CROFTON",-76.687,39.001],
 ["UPPER MARLBORO",-76.750,38.815],["CLINTON",-76.898,38.765],
 ["BRANDYWINE",-76.847,38.696],["FORT WASHINGTON",-77.00,38.71]
]
static var shared_geometry:Dictionary={}
var sectors: Array = []
var boundary = PackedVector2Array()
var river = PackedVector2Array()
var anacostia = PackedVector2Array()
func geo(lon: float, lat: float) -> Vector2:
 return Vector2((lon-LAND.position.x)/LAND.size.x*WIDTH, (LAND.end.y-lat)/LAND.size.y*HEIGHT)
func lonlat(p:Vector2)->Vector2:
 return Vector2(LAND.position.x+p.x/WIDTH*LAND.size.x,LAND.end.y-p.y/HEIGHT*LAND.size.y)
func _init():
 if not shared_geometry.is_empty():
  sectors=shared_geometry.sectors;boundary=shared_geometry.boundary;river=shared_geometry.river;anacostia=shared_geometry.anacostia
  return
 # Official DC GIS simplified polygon, embedded for offline operation.
 var data = JSON.parse_string(FileAccess.get_file_as_string("res://data/dc_boundary.geojson"))
 if data is Dictionary:
  for p in data.features[0].geometry.coordinates[0]:
   boundary.append(geo(float(p[0]),float(p[1])))
 for p in RIVER: river.append(geo(p.x,p.y))
 for p in ANACOSTIA: anacostia.append(geo(p.x,p.y))
 # Invisible fine-grained simulation grid. The renderer never displays its cells.
 # Coordinates stay smooth; only national frontiers are drawn.
 var rng = RandomNumberGenerator.new()
 rng.seed = 994118
 var dx=WIDTH/COLS
 var dy=HEIGHT/ROWS
 for row in range(ROWS):
  for col in range(COLS):
   var id = row*COLS+col
   var x=col*dx
   var y=row*dy
   var center=Vector2(x+dx/2,y+dy/2)
   var region = "Maryland"
   if Geometry2D.is_point_in_polygon(center,boundary):
    region = "District of Columbia"
   else:
    var river_x = 0.0
    for i in range(river.size()-1):
     var a = river[i]
     var b = river[i+1]
     if min(a.y,b.y)<=center.y and max(a.y,b.y)>=center.y:
      river_x = lerpf(a.x,b.x,clampf((center.y-a.y)/maxf(0.001,b.y-a.y),0,1))
      break
    if center.x<river_x: region = "Northern Virginia"
   var adj = []
   if col>0: adj.append(id-1)
   if col<COLS-1: adj.append(id+1)
   if row>0: adj.append(id-COLS)
   if row<ROWS-1: adj.append(id+COLS)
   sectors.append({"id":id,"name":"Territorial point","region":region,"center":center,"neighbors":adj,"yield":rng.randi_range(1,3)})
 shared_geometry={"sectors":sectors,"boundary":boundary,"river":river,"anacostia":anacostia}
func hit(p: Vector2) -> int:
 if p.x<0 or p.y<0 or p.x>=WIDTH or p.y>=HEIGHT:return -1
 return mini(ROWS-1,int(p.y/HEIGHT*ROWS))*COLS+mini(COLS-1,int(p.x/WIDTH*COLS))
