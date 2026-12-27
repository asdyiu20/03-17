extends RefCounted
# A half-metre grid follows the city's ground-level collision volumes.
const STEP = 0.5
const RADIUS = 0.26
var grid = AStarGrid2D.new()
var city
var last_start
var last_goal
var wall_count = -1
var path = PackedVector2Array()

func build():
 grid.region = Rect2i(-174,-174,360,246)
 grid.cell_size = Vector2.ONE*STEP
 grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
 grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
 grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
 grid.update()
 grid.fill_solid_region(grid.region,false)
 # Outside the district, including the isolated interior of the depot.
 for zone in [Rect2i(-174,-174,161,65),Rect2i(14,-174,80,65),Rect2i(94,-30,92,102)]:
  grid.fill_solid_region(zone)
 for box in city.walls:
  var b = box.grow(RADIUS)
  if b.position.y>0.244 or b.end.y<0.244: continue
  var a = Vector2i((Vector2(b.position.x,b.position.z)/STEP).ceil())
  var end = Vector2i((Vector2(b.end.x,b.end.z)/STEP).floor())+Vector2i.ONE
  var r = Rect2i(a,end-a).intersection(grid.region)
  if r.has_area(): grid.fill_solid_region(r)
 wall_count = city.walls.size()

func closest(cell):
 for n in range(0,6):
  for i in range(-n,n+1):
   for offset in [Vector2i(i,n),Vector2i(i,-n),Vector2i(n,i),Vector2i(-n,i)]:
    var q = cell+offset
    if grid.is_in_boundsv(q) and not grid.is_point_solid(q): return q
 return null

func clear(a,b):
 var end = Vector3(b.x,0.244,b.y)
 return city.limit(Vector3(a.x,0.244,a.y),end,RADIUS).distance_squared_to(end)<0.00001

func find_route(district,start,goal):
 city = district
 if goal==null: return PackedVector2Array()
 var a = Vector2i((start/STEP).round())
 var b = Vector2i((Vector2(goal.x,goal.z)/STEP).round())
 if wall_count!=city.walls.size(): build()
 elif last_start==a and last_goal==b: return path
 last_start = a
 last_goal = b
 path.clear()
 a = closest(a)
 b = closest(b)
 if a==null or b==null: return path
 var points = grid.get_point_path(a,b)
 if points.is_empty(): return path
 # At a phone or doorway the character can stand closer to the wall
 # than the grid clearance. Start the line at the first walkable sample.
 if start.distance_to(points[0])<0.91 and not clear(start,points[0]):
  path.append(points[0])
 else:
  path.append(start)
 var i = 0
 while i<points.size()-1:
  var j = mini(i+32,points.size()-1)
  while j>i+1 and not clear(path[-1],points[j]):
   j = maxi(i+1,j-3)
  if not clear(path[-1],points[j]):
   if i==0 and path[0]!=points[0] and clear(start,points[0]) and clear(points[0],points[j]):
    path.append(points[0])
   else:
    path.clear()
    return path
  path.append(points[j])
  i = j
 return path
