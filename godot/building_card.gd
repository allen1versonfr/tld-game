extends Button
var kind=""
var display_name=""
var marker=""
var cost_text=""
func _get_drag_data(_at_position:Vector2)->Variant:
 if disabled:return null
 var preview=PanelContainer.new()
 preview.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var s=StyleBoxFlat.new();s.bg_color=Color("152d36");s.border_color=Color("9adbc7");s.set_border_width_all(2);s.set_corner_radius_all(5)
 s.content_margin_left=10;s.content_margin_right=10;s.content_margin_top=8;s.content_margin_bottom=8
 preview.add_theme_stylebox_override("panel",s)
 var l=Label.new();l.text=marker+"  "+display_name+("  "+cost_text if not cost_text.is_empty() else "");l.mouse_filter=Control.MOUSE_FILTER_IGNORE;preview.add_child(l)
 set_drag_preview(preview)
 return {"type":"building","kind":kind}
