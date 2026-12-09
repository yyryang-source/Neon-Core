extends CharacterBody2D
## Native Godot actor: physics body, collision shape and procedural rendering.
var radius: float = 19.0
var tint: Color = Color("64f8e6")
var health: int = 120
var max_health: int = 120
var speed: float = 285.0
var kind: String = "player"
var cooldown: float = 0.0
var tell: float = 0.0
var locked_angle: float = 0.0
var facing: float = 0.0
func _ready() -> void:
	var shape := CircleShape2D.new()
	shape.radius = radius
	var col := CollisionShape2D.new()
	col.shape = shape
	add_child(col)
	collision_layer = 2
	collision_mask = 1
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
func _draw() -> void:
	var points := PackedVector2Array([Vector2(radius+6,0),Vector2(-radius,radius*0.75),Vector2(-radius*0.5,0),Vector2(-radius,-radius*0.75)])
	for i in points.size():
		points[i] = points[i].rotated(facing)
	draw_colored_polygon(points,tint)
	if tell > 0:
		draw_arc(Vector2.ZERO,radius+16,0,TAU,48,Color("ffba71"),3)
	draw_rect(Rect2(-radius,-radius-11,radius*2,4),Color("25374c"))
	draw_rect(Rect2(-radius,-radius-11,radius*2*float(health)/max_health,4),tint)
