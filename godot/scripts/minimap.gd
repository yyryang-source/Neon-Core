extends Control
## Read-only viewport-independent map of current Arena state.
var arena: Node2D
func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
func _process(_dt: float) -> void:
	queue_redraw()
func _draw() -> void:
	if not is_instance_valid(arena) or not is_instance_valid(arena.player): return
	var ratio:=size/Vector2(1920,1280)
	draw_rect(Rect2(Vector2.ZERO,size),Color(0.03,0.07,0.12,0.9))
	for rect in arena.walls: draw_rect(Rect2(rect.position*ratio,rect.size*ratio),Color("426278"))
	for enemy in arena.enemies: draw_circle(enemy.position*ratio,3.0,Color("ff678d"))
	draw_circle(arena.player.position*ratio,4.0,Color("64f8e6"))
	draw_rect(Rect2(Vector2.ZERO,size),Color("426278"),false,1)
