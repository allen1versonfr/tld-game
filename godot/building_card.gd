extends Button
# A bottom-bar slot (or, with wide=true, a shop card).
# Draws its own icon, hotkey number, owned count and price.
const HudIcon = preload("res://hud_icon.gd")
var kind=""
var item_type="building" # "building" or "weapon"
var display_name=""
var marker=""
var cost_text=""
var hotkey=""
var count=-1
var short_text=""
var available=true
var selected=false
var wide=false
var accent=Color("9adbc7")
var font_bold:Font

func _ready():
 flat=true
 focus_mode=Control.FOCUS_NONE
 mouse_entered.connect(queue_redraw);mouse_exited.connect(queue_redraw)

func set_state(price:String,owned:int,ok:bool,is_selected:bool):
 if price==cost_text and owned==count and ok==available and is_selected==selected:return
 cost_text=price;count=owned;available=ok;selected=is_selected
 queue_redraw()

func _draw():
 var hover=is_hovered() and not disabled
 var bg=Color("16242d") if not hover else Color("1f3440")
 if selected:bg=Color("2a3b2a")
 var border=Color("e7bd78") if selected else (accent if hover else Color("2c3f49"))
 var box=StyleBoxFlat.new();box.bg_color=bg;box.border_color=border;box.set_border_width_all(2 if selected or hover else 1)
 box.set_corner_radius_all(8);box.anti_aliasing=true;box.corner_detail=8
 draw_style_box(box,Rect2(Vector2.ZERO,size))
 var f=font_bold if font_bold!=null else get_theme_default_font()
 var icon_col=accent if available else Color("64747b")
 var price_col=Color("f0cd84") if available else Color("c28a7a")
 if wide:
  var square=Rect2(Vector2(10,10),Vector2(size.y-20,size.y-20))
  var sq=StyleBoxFlat.new();sq.bg_color=accent.darkened(0.62) if available else Color("1d2a31");sq.set_corner_radius_all(7);sq.anti_aliasing=true
  draw_style_box(sq,square)
  HudIcon.draw(self,kind,square.grow(-8),icon_col.lightened(0.15))
  var x=square.end.x+12
  draw_string(f,Vector2(x,28),display_name,HORIZONTAL_ALIGNMENT_LEFT,size.x-x-10,16,Color("eef3ef"))
  draw_string(f,Vector2(x,50),short_text,HORIZONTAL_ALIGNMENT_LEFT,size.x-x-10,12,Color("a9bfc0") if available else Color("7b8a90"))
  draw_string(f,Vector2(x,size.y-14),cost_text,HORIZONTAL_ALIGNMENT_LEFT,size.x-x-10,17,price_col)
  if count>0:draw_string(f,Vector2(size.x-60,28),"×%d" % count,HORIZONTAL_ALIGNMENT_RIGHT,50,13,Color("b9cfd0"))
  return
 if not hotkey.is_empty():draw_string(f,Vector2(6,15),hotkey,HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("8fa3a8"))
 if count>=0:draw_string(f,Vector2(size.x-46,15),"×%d" % count,HORIZONTAL_ALIGNMENT_RIGHT,40,12,Color("b9cfd0") if count>0 else Color("6f8188"))
 var s=minf(size.x-20,size.y-34)
 HudIcon.draw(self,kind,Rect2(Vector2((size.x-s)/2,17),Vector2(s,s)),icon_col)
 draw_string(f,Vector2(0,size.y-7),cost_text,HORIZONTAL_ALIGNMENT_CENTER,size.x,13,price_col)

func _get_drag_data(_at_position:Vector2)->Variant:
 # Buildings are placed with clicks now (click the slot, then click your land).
 return null
func _old_drag_data()->Variant:
 if disabled or item_type!="building":return null
 var preview=PanelContainer.new()
 preview.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var s=StyleBoxFlat.new();s.bg_color=Color("152d36");s.border_color=Color("9adbc7");s.set_border_width_all(2);s.set_corner_radius_all(5)
 s.content_margin_left=10;s.content_margin_right=10;s.content_margin_top=8;s.content_margin_bottom=8
 preview.add_theme_stylebox_override("panel",s)
 var l=Label.new();l.text=display_name+("  "+cost_text if not cost_text.is_empty() else "");l.mouse_filter=Control.MOUSE_FILTER_IGNORE;preview.add_child(l)
 set_drag_preview(preview)
 return {"type":"building","kind":kind}
