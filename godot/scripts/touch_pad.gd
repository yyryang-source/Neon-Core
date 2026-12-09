extends Control
signal changed(direction: Vector2)
var finger: int=-1
var direction:=Vector2.ZERO
var caption: String="MOVE"
func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
func update_direction(point: Vector2) -> void:
	direction=((point-get_global_rect().get_center())/maxf(1.0,size.x*0.38)).limit_length()
	if direction.length()<0.08: direction=Vector2.ZERO
	changed.emit(direction)
	queue_redraw()
func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and finger==-1 and get_global_rect().has_point(event.position):
			finger=event.index
			update_direction(event.position)
			get_viewport().set_input_as_handled()
		elif not event.pressed and event.index==finger:
			finger=-1
			direction=Vector2.ZERO
			changed.emit(direction)
			queue_redraw()
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and event.index==finger:
		update_direction(event.position)
		get_viewport().set_input_as_handled()
func _draw() -> void:
	var center:=size/2
	var radius:=minf(size.x,size.y)*0.45
	draw_circle(center,radius,Color(0.12,0.22,0.3,0.65))
	draw_arc(center,radius,0,TAU,48,Color("64c9ff"),2)
	draw_circle(center+direction*radius*0.7,radius*0.3,Color("64f8e6"))
	draw_string(ThemeDB.fallback_font,Vector2(5,16),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color.WHITE)
