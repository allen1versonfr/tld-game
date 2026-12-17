extends SceneTree
const Sim=preload("res://simulation.gd")
const Map=preload("res://strategy_map.gd")
func _initialize():call_deferred("run")
func run():
 var sim=Sim.new()
 sim.reset("Benchmark","63c9b1",1,true,23)
 sim.establish(0,0)
 var map=Map.new();map.sim=sim;root.add_child(map)
 map.size=Vector2(1300,600)
 var use_incremental=map.has_method("update_terrain")
 for n in range(6):
  sim.factions[n].troops=10000
  var targets=sim.border(n,-1)
  if not targets.is_empty():sim.start_front(n,targets[0],75)
 if use_incremental:map.call("update_terrain")
 else:map.call("rebuild_map")
 var times:Array[float]=[];var changes=0
 for step in range(50):
  var start=Time.get_ticks_usec()
  changes+=sim.expansion_step(3)
  if use_incremental:map.call("update_terrain")
  else:map.call("rebuild_map")
  times.append((Time.get_ticks_usec()-start)/1000.0)
 times.sort()
 print("CPU update benchmark: grid=",sim.cells.size()," points, changed=",changes,"; median=",snappedf(times[25],0.01)," ms, p95=",snappedf(times[47],0.01)," ms")
 map.queue_free()
 quit()
