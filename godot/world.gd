extends RefCounted
## Geographic backdrop is generalized and political sectors are entirely fictional.
const WIDTH = 1800.0
const HEIGHT = 1875.0
const COLS = 432
const ROWS = 450
const MAP_WIDTH_KM=124.8
# v0.8: Frederick to Fredericksburg, Warrenton to Baltimore and Annapolis.
const LAND = Rect2(-77.92, 38.28, 1.44, 1.17)
# v0.5.0-v0.7.0 extent (1800x1140 world units), used to migrate saves.
const MID_LAND = Rect2(-77.58, 38.67, 0.93, 0.46)
const MID_HEIGHT = 1140.0
const LEGACY_LAND = Rect2(-77.30, 38.765, 0.56, 0.27)
const RIVER = [
 Vector2(-77.92,39.335),Vector2(-77.83,39.325),Vector2(-77.74,39.322),Vector2(-77.66,39.31),Vector2(-77.58,39.29),Vector2(-77.53,39.25),Vector2(-77.52,39.19),Vector2(-77.55,39.155),
 Vector2(-77.58,39.132),Vector2(-77.53,39.106),Vector2(-77.49,39.085),Vector2(-77.43,39.058),Vector2(-77.38,39.034),
 Vector2(-77.30,39.008), Vector2(-77.25,38.993), Vector2(-77.21,38.968),
 Vector2(-77.17,38.961), Vector2(-77.14,38.945), Vector2(-77.12,38.934),
 Vector2(-77.11,38.92), Vector2(-77.09,38.905), Vector2(-77.068,38.897),
 Vector2(-77.059,38.881), Vector2(-77.052,38.868), Vector2(-77.044,38.853),
 Vector2(-77.052,38.839), Vector2(-77.045,38.819), Vector2(-77.057,38.799),
 Vector2(-77.044,38.782), Vector2(-77.035,38.765),Vector2(-77.047,38.741),Vector2(-77.055,38.718),Vector2(-77.079,38.694),Vector2(-77.10,38.67),
 Vector2(-77.13,38.65),Vector2(-77.20,38.62),Vector2(-77.25,38.58),Vector2(-77.29,38.53),Vector2(-77.30,38.48),
 Vector2(-77.27,38.43),Vector2(-77.20,38.38),Vector2(-77.12,38.36),Vector2(-77.04,38.33),Vector2(-76.97,38.30),Vector2(-76.92,38.28)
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
 ["BRANDYWINE",-76.847,38.696],["FORT WASHINGTON",-77.00,38.71],
 ["BALTIMORE",-76.612,39.290],["COLUMBIA",-76.861,39.203],["ELLICOTT CITY",-76.798,39.267],["GLEN BURNIE",-76.625,39.163],
 ["ANNAPOLIS",-76.492,38.978],["FREDERICK",-77.410,39.414],["GERMANTOWN",-77.272,39.173],["GAITHERSBURG",-77.201,39.143],
 ["DAMASCUS",-77.204,39.288],["OLNEY",-77.067,39.153],["WALDORF",-76.940,38.625],["LA PLATA",-76.975,38.529],
 ["DUMFRIES",-77.324,38.568],["WOODBRIDGE",-77.250,38.658],["STAFFORD",-77.408,38.422],["FREDERICKSBURG",-77.460,38.303],
 ["WARRENTON",-77.796,38.713],["GAINESVILLE",-77.614,38.796],["PURCELLVILLE",-77.715,39.137],["POOLESVILLE",-77.417,39.146],
 ["MOUNT AIRY",-77.155,39.376],["SYKESVILLE",-76.968,39.374],["PRINCE FREDERICK",-76.585,38.540],["CHESAPEAKE BEACH",-76.534,38.686],
 ["SEVERNA PARK",-76.545,39.070],["BRUNSWICK",-77.628,39.314]
]
const MAP_HEIGHT_KM=130.0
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
 [-76.70,39.08,2.5,0.4],[-76.82,38.92,2.0,0.35],
 [-76.61,39.29,7.0,1.0],[-76.86,39.20,4.0,0.7],[-76.80,39.27,3.0,0.55],[-76.62,39.16,3.5,0.7],[-76.49,38.98,3.0,0.7],
 [-77.41,39.41,4.0,0.8],[-77.27,39.17,3.5,0.7],[-76.93,38.62,3.5,0.65],[-77.26,38.65,3.5,0.65],[-77.33,38.57,2.0,0.45],
 [-77.41,38.42,3.0,0.5],[-77.46,38.30,3.5,0.7],[-77.79,38.71,2.0,0.45],[-77.61,38.80,2.5,0.5],[-76.55,39.07,2.5,0.5],
 [-76.98,38.53,2.0,0.4],[-77.72,39.14,1.8,0.35],[-77.63,39.31,1.5,0.35],[-76.66,39.23,3.0,0.55],[-76.73,39.21,2.0,0.4]
]
# Parks and large forests: lon, lat, half-width km, half-height km
const PARKS=[
 [-77.045,38.95,0.8,3.0],[-77.06,39.00,0.8,2.5],[-77.25,39.00,2.0,1.6],[-76.77,39.05,5.0,3.5],[-76.88,39.03,3.5,2.5],
 [-76.90,38.99,1.0,0.8],[-77.53,38.81,2.5,2.5],[-77.10,38.76,1.0,0.8],[-77.18,38.66,3.0,1.5],[-77.30,39.15,2.0,1.5],
 [-77.45,38.80,2.0,1.2],[-77.06,38.70,2.0,1.2],[-77.26,38.94,0.7,0.6],[-77.22,38.79,1.0,0.8],[-77.05,39.06,0.9,0.8],
 [-76.97,38.88,0.6,2.0],[-76.72,38.78,3.0,3.0],[-77.55,38.70,4.0,2.5],
 [-77.47,38.52,7.0,5.0],[-77.65,39.38,3.0,2.5],[-76.82,39.30,3.0,1.2],[-77.06,39.30,3.0,2.5],[-77.75,38.95,4.0,4.0],
 [-76.75,38.50,4.0,4.0],[-77.10,38.45,4.0,3.0]
]
# Lakes and reservoirs: lon, lat, half-length km, half-width km, rotation degrees
const LAKES=[
 [-77.38,38.71,4.0,0.45,25.0],[-77.07,39.21,4.0,0.4,60.0],[-76.88,39.28,3.0,0.35,-20.0],[-76.92,39.37,4.0,0.5,10.0],[-77.30,38.76,0.8,0.5,0.0],[-77.22,38.79,0.5,0.3,0.0],[-76.92,39.10,2.5,0.35,-30.0],[-77.13,39.11,0.7,0.3,20.0]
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
 ["Goose Creek",1,[[-77.62,39.05],[-77.53,39.05],[-77.48,39.08],[-77.46,39.10]]],
 ["Monocacy River",2,[[-77.38,39.45],[-77.39,39.40],[-77.41,39.34],[-77.44,39.28],[-77.48,39.22],[-77.51,39.20]]],
 ["Patapsco River",2,[[-76.98,39.38],[-76.86,39.33],[-76.79,39.27],[-76.72,39.23],[-76.66,39.23],[-76.61,39.24],[-76.56,39.23],[-76.50,39.20]]],
 ["Baltimore Harbor",2,[[-76.61,39.284],[-76.58,39.27],[-76.54,39.25],[-76.50,39.22]]],
 ["Severn River",2,[[-76.66,39.10],[-76.60,39.06],[-76.55,39.02],[-76.50,38.99]]],
 ["South River",2,[[-76.66,38.98],[-76.60,38.95],[-76.53,38.92],[-76.49,38.90]]],
 ["Patuxent River (lower)",2,[[-76.69,38.67],[-76.70,38.58],[-76.67,38.50],[-76.62,38.42],[-76.55,38.33],[-76.50,38.30]]],
 ["Rappahannock River",2,[[-77.65,38.42],[-77.55,38.36],[-77.47,38.31],[-77.43,38.28]]],
 ["Mattawoman Creek",1,[[-76.92,38.65],[-77.02,38.60],[-77.12,38.57],[-77.20,38.57]]],
 ["Quantico Creek",1,[[-77.45,38.60],[-77.36,38.57],[-77.29,38.55]]],
 ["Cedar Run",1,[[-77.78,38.73],[-77.66,38.66],[-77.55,38.62],[-77.47,38.62]]]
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
 ["VA-7",2,[[-77.17,38.88],[-77.23,38.93],[-77.35,39.00],[-77.45,39.04],[-77.56,39.11],[-77.72,39.14],[-77.92,39.15]]],
 ["I-95",1,[[-76.84,39.13],[-76.78,39.19],[-76.72,39.24],[-76.66,39.27],[-76.62,39.30],[-76.56,39.34],[-76.48,39.39]]],
 ["I-95",1,[[-77.26,38.67],[-77.30,38.60],[-77.33,38.53],[-77.39,38.45],[-77.44,38.37],[-77.48,38.28]]],
 ["I-270",1,[[-77.23,39.13],[-77.28,39.19],[-77.34,39.27],[-77.40,39.36],[-77.42,39.45]]],
 ["I-97",1,[[-76.62,39.20],[-76.62,39.12],[-76.60,39.04],[-76.55,38.99]]],
 ["BW Pkwy",1,[[-76.80,39.12],[-76.74,39.18],[-76.68,39.24],[-76.63,39.28]]],
 ["I-66",1,[[-77.58,38.79],[-77.68,38.80],[-77.80,38.85],[-77.92,38.88]]],
 ["US-301",2,[[-76.85,38.67],[-76.90,38.60],[-76.98,38.53],[-77.00,38.42],[-77.02,38.33]]],
 ["US-29",2,[[-77.48,38.79],[-77.62,38.77],[-77.75,38.72],[-77.92,38.66]]],
 ["US-15",2,[[-77.56,39.11],[-77.52,39.20],[-77.47,39.30],[-77.42,39.40]]],
 ["MD-4",2,[[-76.80,38.84],[-76.72,38.75],[-76.65,38.64],[-76.59,38.54],[-76.52,38.40]]],
 ["US-50",1,[[-76.65,38.99],[-76.56,38.99],[-76.48,38.99]]],
 ["I-70",1,[[-76.80,39.30],[-76.95,39.33],[-77.10,39.36],[-77.25,39.39],[-77.40,39.40],[-77.55,39.43],[-77.70,39.45]]],
 ["I-695",1,[[-76.75,39.32],[-76.72,39.25],[-76.65,39.21],[-76.56,39.21],[-76.50,39.25]]]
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
# Neutral land is split into small fictional local groups ("tribes") that
# defend their ground. Names are generated; none refer to real groups.
const TRIBE_SPACING_KM=13.0
const TRIBE_PREFIX=["Ash","Briar","Cedar","Elder","Fen","Glen","Hollow","Iron","Juniper","Kettle","Laurel","Marsh","North","Oak","Pine","Quarry","Reed","Stone","Thorn","Willow","Amber","Bramble","Copper","Dun","Ember","Flint","Gray","Hazel","Lark","Mill","Otter","Rook","Sable","Tallow","Vale","Wren"]
const TRIBE_SUFFIX=["ford","wick","mere","field","haven","ridge","brook","gate","holm","stead","moor","dale","crest","bury","well","hurst"]
const TRIBE_KIND=["Militia","Commune","Cooperative","Township","Assembly","Collective","Watch","League","Free Company","Council"]
# v0.10: the classic D.C. map. Same functions as world_fiction.gd.
const KIND = "capital"
const DISTANCE_SCALE = 1.0
var land_count:int = COLS*ROWS
var start_points:Array = []
var coast_cells:=PackedInt32Array()
var piece_of:=PackedInt32Array()
var continents:Array = []
var seas:Array = []
func is_water(_id:int)->bool:return false
func can_dock(id:int)->bool:return near_water(id,2.5)
func is_coast(id:int)->bool:return can_dock(id)
func region_name(id:int)->String:return str(sectors[id].region) if id>=0 and id<sectors.size() else ""
static var shared_geometry:Dictionary={}
var tribe_of:=PackedInt32Array()
var tribes:Array=[]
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
  tribe_of=shared_geometry.tribe_of;tribes=shared_geometry.tribes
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
 build_tribes()
 shared_geometry={"sectors":sectors,"boundary":boundary,"river":river,"anacostia":anacostia,"tribe_of":tribe_of,"tribes":tribes}
func build_tribes():
 # Jittered lattice of seed points; each point of land joins the nearest seed
 # after a gentle warp, which gives organic, irregular borders.
 var rng=RandomNumberGenerator.new();rng.seed=55120731
 var spacing=km_to_world(TRIBE_SPACING_KM)
 var nx=int(ceil(WIDTH/spacing));var ny=int(ceil(HEIGHT/spacing))
 var seeds:Array=[]
 var used:={}
 for j in range(ny):
  for i in range(nx):
   seeds.append(Vector2((i+0.5+rng.randf_range(-0.38,0.38))*spacing,(j+0.5+rng.randf_range(-0.38,0.38))*spacing))
   var name=""
   for attempt in range(20):
    name=TRIBE_PREFIX[rng.randi_range(0,TRIBE_PREFIX.size()-1)]+TRIBE_SUFFIX[rng.randi_range(0,TRIBE_SUFFIX.size()-1)]+" "+TRIBE_KIND[rng.randi_range(0,TRIBE_KIND.size()-1)]
    if not used.has(name):break
   used[name]=true
   tribes.append({"name":name,"density":rng.randf_range(0.4,1.2),"cells":0,"center":Vector2.ZERO})
 tribe_of.resize(sectors.size())
 var sums:Array=[];sums.resize(tribes.size());sums.fill(Vector2.ZERO)
 var warp=spacing*0.22
 for id in range(sectors.size()):
  var c:Vector2=sectors[id].center
  var p=c+Vector2(sin(c.y/spacing*4.1+1.3)+0.5*sin(c.x/spacing*9.7),cos(c.x/spacing*3.7+0.4)+0.5*cos(c.y/spacing*8.3))*warp
  var ci=clampi(int(p.x/spacing),0,nx-1);var cj=clampi(int(p.y/spacing),0,ny-1)
  var best=-1;var best_d=INF
  for j in range(maxi(0,cj-1),mini(ny,cj+2)):
   for i in range(maxi(0,ci-1),mini(nx,ci+2)):
    var d=p.distance_squared_to(seeds[j*nx+i])
    if d<best_d:best_d=d;best=j*nx+i
  tribe_of[id]=best;tribes[best].cells+=1;sums[best]+=c
 for t in range(tribes.size()):
  if tribes[t].cells>0:tribes[t].center=sums[t]/tribes[t].cells
# Big water: the Potomac, the larger tidal rivers and the bay along the east edge.
const BIG_WATER=["Patapsco River","Baltimore Harbor","Severn River","South River","Patuxent River (lower)","Rappahannock River","Occoquan River","Anacostia"]
func near_water(id:int,km:float)->bool:
 if id<0 or id>=sectors.size():return false
 var p:Vector2=sectors[id].center
 var limit=km_to_world(km)
 if WIDTH-p.x<=limit and lonlat(p).y<39.25:return true
 for i in range(river.size()-1):
  if Geometry2D.get_closest_point_to_segment(p,river[i],river[i+1]).distance_to(p)<=limit:return true
 for i in range(anacostia.size()-1):
  if Geometry2D.get_closest_point_to_segment(p,anacostia[i],anacostia[i+1]).distance_to(p)<=limit:return true
 for stream in STREAMS:
  if not BIG_WATER.has(stream[0]):continue
  var pts=geo_path(stream[2])
  for i in range(pts.size()-1):
   if Geometry2D.get_closest_point_to_segment(p,pts[i],pts[i+1]).distance_to(p)<=limit:return true
 return false
func hit(p: Vector2) -> int:
 if p.x<0 or p.y<0 or p.x>=WIDTH or p.y>=HEIGHT:return -1
 return mini(ROWS-1,int(p.y/HEIGHT*ROWS))*COLS+mini(COLS-1,int(p.x/WIDTH*COLS))
