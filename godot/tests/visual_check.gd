extends SceneTree
# Optional visual verification on a real display or software OpenGL X server.
func _initialize():
 call_deferred("run")
func frames(n:int):
 for i in range(n):await process_frame
func capture(path:String):
 await RenderingServer.frame_post_draw
 var img=root.get_texture().get_image()
 if img.is_empty():
  printerr("FAIL: empty graphical frame");quit(1);return
 var output=OS.get_environment("TLD_VISUAL_OUTPUT_DIR")
 if output.is_empty():output=ProjectSettings.globalize_path("user://visual-check")
 DirAccess.make_dir_recursive_absolute(output)
 img.save_png(output.path_join(path))
 print("Captured ",path," ",img.get_size())
func run():
 var main=load("res://main.tscn").instantiate()
 root.add_child(main)
 await frames(10)
 main.close_overlay()
 var world=main.sim.world
 var hq=world.hit(world.geo(-77.185,38.89))
 main.on_sector(hq)
 main.set_speed(0)
 main.sim.factions[0].funds=1000
 var target=world.hit(world.geo(-77.13,38.90))
 main.sim.start_front(0,target,75)
 for i in range(20):main.sim.expansion_step(3)
 for kind in ["civic","industry","guard"]:
  var available=main.sim.owned(0).filter(func(id):return main.sim.can_build(0,id,kind))
  if not available.is_empty():main.sim.build(0,available[available.size()/2],kind)
 for day in range(4):
  main.sim.tick()
  for i in range(10):main.sim.expansion_step(3)
 main.refresh()
 await create_timer(0.8).timeout
 await capture("focused.png")
 main.map_view.fit()
 await create_timer(0.7).timeout
 print("Viewport=",root.size," map=",main.map_view.size," HUD=",main.troop_label.text)
 print("Content: map rect ",main.map_panel.get_global_rect()," sidebar ",main.right_panel.get_global_rect())
 print("Terrain bounds ",main.map_view.terrain.get_global_rect())
 if main.map_view.size.y<350 or main.right_panel.get_global_rect().end.x>main.size.x+1:
  printerr("FAIL: gameplay layout outside window");quit(1);return
 var bar_rect=main.command_bar.get_global_rect()
 print("Bottom bar ",bar_rect)
 if bar_rect.position.x<0 or bar_rect.end.x>main.size.x+1:
  printerr("FAIL: bottom bar wider than the window");quit(1);return
 await capture("fit.png")
 main.sim.factions[0].funds=30000
 main.toggle_shop();main.refresh()
 await create_timer(0.4).timeout
 await capture("shop.png")
 main.toggle_shop()
 main.map_view.zoom_by(2.8,main.map_view.to_screen(world.sectors[hq].center))
 await create_timer(0.8).timeout
 await capture("zoom.png")
 main.rival=2;main.right_panel.visible=true;main.set_tab("diplomacy")
 await create_timer(0.3).timeout
 main.right_scroll.scroll_vertical=320
 await create_timer(0.3).timeout
 await capture("alliances.png")
 main.right_panel.visible=false
 main.sim.day=7;main.sim.factions[0].funds=900;main.sim.tick();main.refresh()
 await create_timer(0.4).timeout
 await capture("decision.png")
 main.sim.answer_decision(false);main.refresh()
 main.open_negotiation(3)
 await create_timer(0.4).timeout
 await capture("negotiation.png")
 print("Native graphical check: PASS")
 quit()
