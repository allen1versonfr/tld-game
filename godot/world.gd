extends RefCounted
## Geographic backdrop is generalized and political sectors are entirely fictional.
const WIDTH = 1800.0
const HEIGHT = 1140.0
const COLS = 448
const ROWS = 284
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
const MAP_HEIGHT_KM=51.0
# Generalized backdrop detail, hand-placed from public geography at a coarse level.
# Not survey data: positions are approximate and only shape the look of the map.
# Built-up areas: lon, lat, radius km, density 0..1
const URBAN=[
 [-77.03,38.90,7.0,1.0],[-77.10,38.88,4.0,0.9],[-77.07,38.81,4.0,0.85],[-77.10,38.98,4.0,0.8],[-77.03,38.99,4.0,0.85],
 [-76.95,38.95,4.0,0.75],[-77.23,38.92,3.0,0.8],[-77.35,38.96,3.0,0.65],[-77.39,38.97,2.5,0.6],[-77.30,38.85,3.0,0.6],
 [-77.20,38.83,3.0,0.6],[-77.19,38.79,3.0,0.6],[-77.15,39.08,4.0,0.7],[-77.20,39.14,4.0,0.65],[-77.05,39.04,3.0,0.7],
 [-76.94,38.99,3.0,0.65],[-76.88,39.00,2.5,0.55],[-76.78,38.95,3.0,0.5],[-76.85,39.10,3.0,0.55],[-76.83,38.90,3.0,0.55],
 [-76.92,38.86,4.0,0.65],[-76.98,38.80,3.0,0.55],[-76.90,38.76,2.5,0.4],[-77.49,39.04,3.5,0.55],[-77.42,39.00,3.5,0.6],
 [-77.56,39.11,3.0,0.5],[-77.43,38.89,3.0,0.55],[-77.43,38.84,3.0,0.55],[-77.47,38.75,3.5,0.55],[-77.27,38.79,3.0,0.5],
 [-77.26,38.90,2.5,0.55],[-77.18,38.93,2.5,0.4],[-77.17,38.88,2.5,0.7],[-77.23,38.70,2.5,0.35],[-76.75,38.82,2.0,0.3],
 [-76.69,39.00,2.0,0.35],[-77.07,39.15,2.5,0.4],[-77.21,39.02,3.0,0.25],[-76.93,39.11,2.0,0.35],[-77.00,38.72,2.5,0.3],
 [-76.70,39.08,2.5,0.4],[-76.82,38.92,2.0,0.35]
]
# Parks and large forests: lon, lat, half-width km, half-height km
const PARKS=[
 [-77.045,38.95,0.8,3.0],[-77.06,39.00,0.8,2.5],[-77.25,39.00,2.0,1.6],[-76.77,39.05,5.0,3.5],[-76.88,39.03,3.5,2.5],
 [-76.90,38.99,1.0,0.8],[-77.53,38.81,2.5,2.5],[-77.10,38.76,1.0,0.8],[-77.18,38.66,3.0,1.5],[-77.30,39.15,2.0,1.5],
 [-77.45,38.80,2.0,1.2],[-77.06,38.70,2.0,1.2],[-77.26,38.94,0.7,0.6],[-77.22,38.79,1.0,0.8],[-77.05,39.06,0.9,0.8],
 [-76.97,38.88,0.6,2.0],[-76.72,38.78,3.0,3.0],[-77.55,38.70,4.0,2.5]
]
# Lakes and reservoirs: lon, lat, half-length km, half-width km, rotation degrees
const LAKES=[
 [-77.38,38.71,4.0,0.45,25.0],[-77.30,38.76,0.8,0.5,0.0],[-77.22,38.79,0.5,0.3,0.0],[-76.92,39.10,2.5,0.35,-30.0],[-77.13,39.11,0.7,0.3,20.0]
]
# Smaller rivers and creeks: name, width class (1 narrow, 2 medium), points (lon, lat)
const STREAMS=[
 ["Occoquan River",2,[[-77.52,38.74],[-77.47,38.74],[-77.42,38.72],[-77.34,38.70],[-77.27,38.68],[-77.25,38.67]]],
 ["Bull Run",1,[[-77.58,38.86],[-77.52,38.83],[-77.46,38.80],[-77.42,38.76],[-77.38,38.72]]],
 ["Patuxent River",2,[[-76.96,39.13],[-76.88,39.10],[-76.80,39.06],[-76.72,39.02],[-76.70,38.95],[-76.71,38.85],[-76.70,38.75],[-76.69,38.67]]],
 ["Rock Creek",1,[[-77.11,39.10],[-77.08,39.03],[-77.05,38.98],[-77.045,38.94],[-77.055,38.905]]],
 ["Accotink Creek",1,[[-77.28,38.86],[-77.22,38.80],[-77.18,38.74],[-77.17,38.70]]],
 ["Piscataway Creek",1,[[-76.88,38.80],[-76.95,38.74],[-77.02,38.70]]],
 ["Northwest Branch",1,[[-77.02,39.10],[-76.99,39.03],[-76.96,38.96],[-76.94,38.94]]],
 ["Seneca Creek",1,[[-77.22,39.16],[-77.28,39.10],[-77.34,39.07]]],
 ["Goose Creek",1,[[-77.62,39.05],[-77.53,39.05],[-77.48,39.08],[-77.46,39.10]]]
]
# Main roads: label, class (1 interstate / beltway, 2 major route), points (lon, lat)
const ROADS=[
 ["I-495",1,[[-77.195,38.995],[-77.15,39.02],[-77.10,39.02],[-77.04,39.02],[-76.99,39.02],[-76.93,39.01],[-76.88,38.99],[-76.86,38.95],[-76.86,38.90],[-76.88,38.85],[-76.92,38.81],[-76.98,38.79],[-77.04,38.79],[-77.10,38.79],[-77.17,38.80],[-77.21,38.83],[-77.23,38.87],[-77.23,38.91],[-77.21,38.96],[-77.195,38.995]]],
 ["I-95",1,[[-77.17,38.80],[-77.20,38.76],[-77.23,38.71],[-77.26,38.67]]],
 ["I-95",1,[[-76.93,39.01],[-76.90,39.06],[-76.87,39.10],[-76.84,39.13]]],
 ["I-395",1,[[-77.03,38.88],[-77.06,38.86],[-77.11,38.83],[-77.17,38.80]]],
 ["I-66",1,[[-77.04,38.89],[-77.09,38.88],[-77.17,38.89],[-77.23,38.88],[-77.30,38.87],[-77.40,38.84],[-77.47,38.80],[-77.58,38.79]]],
 ["I-270",1,[[-77.15,39.02],[-77.17,39.06],[-77.20,39.10],[-77.23,39.13]]],
 ["Toll Road",1,[[-77.19,38.92],[-77.26,38.93],[-77.34,38.95],[-77.44,38.96],[-77.50,39.00],[-77.56,39.08]]],
 ["US-50",1,[[-77.00,38.91],[-76.93,38.92],[-76.85,38.94],[-76.76,38.96],[-76.65,38.99]]],
 ["Parkway",2,[[-77.00,38.87],[-76.95,38.92],[-76.90,38.98],[-76.84,39.05],[-76.80,39.12]]],
 ["MD-5",2,[[-76.93,38.83],[-76.88,38.77],[-76.86,38.70],[-76.85,38.67]]],
 ["MD-200",2,[[-77.16,39.11],[-77.08,39.10],[-77.00,39.09],[-76.93,39.08],[-76.86,39.07]]],
 ["US-29",2,[[-77.03,38.99],[-76.98,39.04],[-76.93,39.10]]],
 ["VA-28",2,[[-77.45,38.75],[-77.44,38.85],[-77.44,38.95],[-77.43,39.03]]],
 ["County Pkwy",2,[[-77.37,38.97],[-77.33,38.87],[-77.27,38.78],[-77.20,38.73]]],
 ["VA-7",2,[[-77.17,38.88],[-77.23,38.93],[-77.35,39.00],[-77.45,39.04],[-77.56,39.11]]]
]
const MORE_LABELS=[
 ["WHEATON",-77.055,39.040],["KENSINGTON",-77.076,39.026],["CHEVY CHASE",-77.070,38.968],["ASPEN HILL",-77.073,39.080],
 ["BELTSVILLE",-76.907,39.035],["LARGO",-76.830,38.897],["SUITLAND",-76.924,38.849],["DISTRICT HEIGHTS",-76.889,38.858],
 ["TEMPLE HILLS",-76.945,38.814],["MITCHELLVILLE",-76.823,38.925],["GLENN DALE",-76.820,38.988],["ODENTON",-76.700,39.084],
 ["DULLES",-77.448,38.953],["OAKTON",-77.301,38.881],["GREAT FALLS",-77.288,39.000],["CLIFTON",-77.387,38.780],
 ["MOUNT VERNON",-77.088,38.719],["BAILEY'S CROSSROADS",-77.130,38.850],["LANSDOWNE",-77.495,39.085],["SOUTH RIDING",-77.505,38.920]
]
# Shown only when zoomed far in.
const NEIGHBORHOODS=[
 ["Georgetown",-77.065,38.909],["Capitol Hill",-76.995,38.889],["Adams Morgan",-77.042,38.921],["Brookland",-76.990,38.933],
 ["Anacostia",-76.985,38.862],["Foggy Bottom",-77.050,38.900],["Petworth",-77.025,38.940],["Tenleytown",-77.080,38.948],
 ["Old Town",-77.045,38.805],["Clarendon",-77.095,38.887]
]
static var shared_geometry:Dictionary={}
var sectors: Array = []
var boundary = PackedVector2Array()
var river = PackedVector2Array()
var anacostia = PackedVector2Array()
func geo(lon: float, lat: float) -> Vector2:
 return Vector2((lon-LAND.position.x)/LAND.size.x*WIDTH, (LAND.end.y-lat)/LAND.size.y*HEIGHT)
func geo_path(points:Array)->PackedVector2Array:
 var out=PackedVector2Array()
 for p in points:out.append(geo(float(p[0]),float(p[1])))
 return out
func km_to_world(km:float)->float:return km/MAP_WIDTH_KM*WIDTH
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
