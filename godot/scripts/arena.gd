extends Node2D
## Native arena. Godot physics handles ship-wall collision; AStarGrid2D handles navigation.
signal changed
signal finished(outcome: String)
signal effect(kind: String, pos: Vector2, value: int)
const Ship = preload("res://scripts/ship.gd")
const WORLD := Vector2(1920,1280)
const CENTER := WORLD/2
const WEAPONS := {"rail":[18,0.16,720.0],"rapid":[10,0.09,870.0],"siege":[33,0.34,600.0]}
const ARMORS := {"standard":[120,285.0,0.0],"light":[100,330.0,0.0],"heavy":[140,245.0,0.15]}
const TYPES := {"scout":[28,145.0,15.0],"hunter":[44,190.0,17.0],"gunner":[42,105.0,18.0],"boss":[420,85.0,34.0]}
const LESSONS := ["Move right into the gold beacon (WASD / arrows)","Aim at the pink drone and land a shot (mouse / F)","Dash right with Shift; move at least 70 units","Use Space to EMP the nearby drone","Switch camera away from Follow","Defeat the moving scout","Choose an upgrade"]
var player: Ship
var camera: Camera2D
var enemies: Array = []
var walls: Array[Rect2] = []
var wall_nodes: Array[Node] = []
var shots: Array[Dictionary] = []
var grid := AStarGrid2D.new()
var rng_state: int = 179
var particles: Array[Dictionary] = []
var shake: float = 0.0
var shake_enabled := true
func next_random() -> float:
	rng_state=(rng_state*1664525+1013904223)&0xffffffff
	return rng_state/4294967296.0
func map_layout(seed_num: int) -> Array[Rect2]:
	var result: Array[Rect2]=[]
	var state: int=seed_num
	for y in range(3,13,3):
		for x in range(3,21,4):
			if abs(x-12)<3 and abs(y-8)<3: continue
			state=(state*1664525+1013904223)&0xffffffff
			if state/4294967296.0>=0.25: result.append(Rect2(x*80+8,y*80+8,64,64))
	return result
var seed_value: int = 179
var wave: int = 1
var start_wave: int = 1
var phase: String = "idle"
var frozen: bool = false
var lesson: int = -1
var completed: bool = false
var weapon: String = "rail"
var armor: String = "standard"
var weapon_rank: int = 0
var armor_rank: int = 0
var damage_bonus: int = 0
var dash_max: float = 1.15
var dash_cd: float = 0.0
var dash_left: float = 0.0
var inv: float = 0.0
var pulse_cd: float = 0.0
var fire_cd: float = 0.0
var dash_vector := Vector2.RIGHT
var dash_origin := Vector2.ZERO
var dash_started := false
var kills: int = 0
var fired: int = 0
var hits: int = 0
var elapsed: float = 0.0
var camera_mode: int = 0
var nav_timer: float = 0.0
var paths: Dictionary = {}
var touch_move := Vector2.ZERO
var touch_aim := Vector2.ZERO
var touch_fire := false
var touch_dash := false
var touch_pulse := false
var dash_pressed := false
var pulse_pressed := false
var checkpoint: Dictionary = {}
func _ready() -> void:
	camera = Camera2D.new()
	camera.position = CENTER
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 7.0
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(WORLD.x)
	camera.limit_bottom = int(WORLD.y)
	add_child(camera)
	camera.make_current()
func clear_actors() -> void:
	if is_instance_valid(player):
		remove_child(player)
		player.queue_free()
	for e in enemies:
		remove_child(e)
		e.queue_free()
	enemies.clear()
	shots.clear()
	paths.clear()
func clear_walls() -> void:
	for n in wall_nodes:
		remove_child(n)
		n.queue_free()
	wall_nodes.clear()
	walls.clear()
func wall(rect: Rect2) -> void:
	walls.append(rect)
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = rect.get_center()
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	col.shape = shape
	body.add_child(col)
	add_child(body)
	wall_nodes.append(body)
func generate_map() -> void:
	clear_walls()
	for rect in map_layout(seed_value): wall(rect)
	grid.region = Rect2i(0,0,24,16)
	grid.cell_size = Vector2(80,80)
	grid.offset = Vector2(40,40)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	grid.update()
	for r in walls:
		grid.set_point_solid(Vector2i(r.get_center()/80))
func free_position(pos: Vector2, r: float) -> bool:
	if pos.x<r or pos.y<r or pos.x>WORLD.x-r or pos.y>WORLD.y-r: return false
	for box in walls:
		if pos.distance_squared_to(pos.clamp(box.position,box.end))<r*r: return false
	return true
func spawn_actor(kind: String,pos: Vector2,hp: int,spd: float,r: float) -> Ship:
	var a = Ship.new()
	a.kind=kind
	a.position=pos
	a.health=hp
	a.max_health=hp
	a.speed=spd
	a.radius=r
	a.tint=Color("64f8e6") if kind=="player" else Color("ff678d")
	if kind=="boss": a.tint=Color("ffba71")
	add_child(a)
	return a
func reset(seed_num: int=179, first_wave: int=1, w: String="rail", a: String="standard", notify: bool=true) -> void:
	clear_actors()
	seed_value=seed_num
	rng_state=seed_num
	particles.clear()
	shake=0.0
	touch_move=Vector2.ZERO
	touch_aim=Vector2.ZERO
	touch_fire=false
	touch_dash=false
	touch_pulse=false
	nav_timer=0
	generate_map()
	weapon=w if WEAPONS.has(w) else "rail"
	armor=a if ARMORS.has(a) else "standard"
	var hull: Array=ARMORS[armor]
	player=spawn_actor("player",CENTER,hull[0],hull[1],19)
	wave=clampi(first_wave,1,5)
	start_wave=wave
	phase="combat"
	frozen=false
	lesson=-1
	completed=false
	weapon_rank=0
	armor_rank=0
	damage_bonus=0
	dash_max=1.15
	dash_cd=0
	dash_left=0
	dash_pressed=false
	dash_vector=Vector2.RIGHT
	pulse_pressed=false
	inv=0
	pulse_cd=0
	fire_cd=0
	kills=0
	fired=0
	hits=0
	elapsed=0
	spawn_wave()
	capture_checkpoint()
	if notify: changed.emit()
func can_spawn(pos: Vector2,radius: float) -> bool:
	if not free_position(pos,radius) or pos.distance_to(player.position)<=420: return false
	for e in enemies:
		if pos.distance_to(e.position)<radius+e.radius+20: return false
	return true
func spawn_wave() -> void:
	shots.clear()
	paths.clear()
	nav_timer=0
	for i in range(1 if wave==5 else 3+wave):
		var k: String="boss" if wave==5 else ("scout" if wave==1 else ["scout","hunter","gunner"][(i+wave)%3])
		var t: Array=TYPES[k]
		var pos := Vector2(100,100)
		for attempt in range(100):
			pos=Vector2(90+next_random()*(WORLD.x-180),90+next_random()*(WORLD.y-180))
			if can_spawn(pos,t[2]): break
		if not can_spawn(pos,t[2]):
			var found:=false
			for yy in range(80,int(WORLD.y),80):
				for xx in range(80,int(WORLD.x),80):
					if can_spawn(Vector2(xx,yy),t[2]):
						pos=Vector2(xx,yy)
						found=true
						break
				if found: break
		var e = spawn_actor(k,pos,t[0],t[1],t[2])
		e.cooldown=0.7+i*0.13
		enemies.append(e)
func start_tutorial(index: int=0) -> void:
	reset(179,1,"rail","standard",false)
	clear_actors()
	clear_walls()
	grid.update()
	grid.fill_solid_region(grid.region,false)
	player=spawn_actor("player",CENTER,120,285,19)
	lesson=index
	completed=false
	checkpoint={}
	dash_started=false
	if index==1: enemies.append(spawn_actor("scout",CENTER+Vector2(180,0),18,0,15))
	if index==3: enemies.append(spawn_actor("scout",CENTER+Vector2(110,0),35,0,15))
	if index==5: enemies.append(spawn_actor("scout",CENTER+Vector2(250,0),28,145,15))
	if index==4: set_camera(1)
	if index==6: phase="reward"
	changed.emit()
func set_camera(mode: int) -> void:
	camera_mode=clampi(mode,0,3)
	if lesson==4 and mode!=1: start_tutorial(5)
func reward(id: String) -> bool:
	if phase!="reward": return false
	match id:
		"power": damage_bonus+=7
		"drive":
			player.speed+=45
			dash_max=maxf(0.55,dash_max-0.2)
		"repair":
			player.max_health+=20
			player.health=mini(player.max_health,player.health+45)
		"weaponGear":
			if lesson>=0 or weapon_rank>=2: return false
			weapon_rank+=1
		"armorGear":
			if lesson>=0 or armor_rank>=2: return false
			armor_rank+=1
		_: return false
	if lesson==6:
		completed=true
		phase="training_complete"
	else:
		wave+=1
		phase="combat"
		spawn_wave()
		capture_checkpoint()
	changed.emit()
	return true
func capture_checkpoint() -> void:
	if lesson>=0 or phase!="combat": return
	var es: Array=[]
	for e in enemies:
		es.append({"kind":e.kind,"x":e.position.x,"y":e.position.y,"hp":e.health,"fire":e.cooldown})
	checkpoint={"version":2,"seed":seed_value,"wave":wave,"start":start_wave,"weapon":weapon,"armor":armor,"wr":weapon_rank,"ar":armor_rank,"bonus":damage_bonus,"dash_max":dash_max,"vx":player.velocity.x,"vy":player.velocity.y,"facing":player.facing,"dash_cd":dash_cd,"dash_left":dash_left,"dx":dash_vector.x,"dy":dash_vector.y,"inv":inv,"pulse_cd":pulse_cd,"fire_cd":fire_cd,"hp":player.health,"max_hp":player.max_health,"speed":player.speed,"x":player.position.x,"y":player.position.y,"kills":kills,"fired":fired,"hits":hits,"elapsed":elapsed,"rng":str(rng_state),"enemies":es}
func free_on_map(pos: Vector2, r: float, map: Array[Rect2]) -> bool:
	if pos.x<r or pos.y<r or pos.x>WORLD.x-r or pos.y>WORLD.y-r: return false
	for rect in map:
		var nearest:=pos.clamp(rect.position,rect.end)
		if pos.distance_squared_to(nearest)<r*r: return false
	return true
func restore_checkpoint(data: Dictionary) -> bool:
	if data.get("version")!=2 or not WEAPONS.has(data.get("weapon")) or not ARMORS.has(data.get("armor")): return false
	for key in ["seed","wave","start","wr","ar","bonus","dash_max","hp","max_hp","speed","x","y","kills","fired","hits","elapsed","vx","vy","facing","dash_cd","dash_left","dx","dy","inv","pulse_cd","fire_cd"]:
		if not data.has(key) or not (data[key] is int or data[key] is float) or not is_finite(float(data[key])): return false
	for key in ["seed","wave","start","wr","ar","bonus","hp","max_hp","kills","fired","hits"]:
		if float(data[key])!=floor(float(data[key])): return false
	if data.seed<0 or data.seed>4294967295 or data.kills<0 or data.kills>23 or data.fired<0 or data.hits<0 or data.hits>data.fired or data.elapsed<0: return false
	if data.speed<245 or data.speed>510 or data.bonus<0 or data.bonus>28 or data.dash_max<0.55 or data.dash_max>1.15: return false
	if not data.get("rng") is String or not data.rng.is_valid_int() or int(data.rng)<0 or int(data.rng)>4294967295: return false
	if absf(data.vx)>1000 or absf(data.vy)>1000 or absf(data.dx)>1 or absf(data.dy)>1 or absf(data.facing)>PI+0.00001: return false
	if data.dash_cd<0 or data.dash_cd>1.15 or data.dash_left<0 or data.dash_left>0.16 or data.inv<0 or data.inv>0.48 or data.pulse_cd<0 or data.pulse_cd>4 or data.fire_cd<0 or data.fire_cd>0.34: return false
	var candidate_map:=map_layout(int(data.seed))
	if not free_on_map(Vector2(data.x,data.y),19,candidate_map): return false
	var w:=int(data.wave)
	if w<1 or w>5 or data.start<1 or data.start>w or data.hp<=0 or data.hp>data.max_hp or data.max_hp>240 or data.wr<0 or data.wr>2 or data.ar<0 or data.ar>2: return false
	if not data.get("enemies") is Array or data.enemies.size()!=(1 if w==5 else 3+w): return false
	var validated: Array=[]
	for e in data.enemies:
		if not e is Dictionary or not TYPES.has(e.get("kind")): return false
		for key in ["x","y","hp","fire"]:
			if not e.has(key) or not (e[key] is int or e[key] is float) or not is_finite(float(e[key])): return false
		var expected_kind: String="boss" if w==5 else ("scout" if w==1 else ["scout","hunter","gunner"][(validated.size()+w)%3])
		if e.kind!=expected_kind or e.hp!=TYPES[e.kind][0] or e.fire<0 or e.fire>2: return false
		var pos:=Vector2(e.x,e.y)
		var radius: float=TYPES[e.kind][2]
		if not free_on_map(pos,radius,candidate_map) or pos.distance_to(Vector2(data.x,data.y))<=420: return false
		for other in validated:
			if pos.distance_to(Vector2(other.x,other.y))<radius+TYPES[other.kind][2]+20: return false
		validated.append(e)
	reset(int(data.seed),w,data.weapon,data.armor,false)
	for e in enemies:
		remove_child(e)
		e.queue_free()
	enemies.clear()
	player.position=Vector2(data.x,data.y)
	player.velocity=Vector2(data.vx,data.vy)
	player.facing=float(data.facing)
	dash_cd=float(data.dash_cd)
	dash_left=float(data.dash_left)
	dash_vector=Vector2(data.dx,data.dy)
	inv=float(data.inv)
	pulse_cd=float(data.pulse_cd)
	fire_cd=float(data.fire_cd)
	player.health=int(data.hp)
	player.max_health=int(data.max_hp)
	player.speed=float(data.speed)
	start_wave=int(data.start)
	weapon_rank=int(data.wr)
	armor_rank=int(data.ar)
	damage_bonus=int(data.bonus)
	dash_max=float(data.dash_max)
	kills=int(data.kills)
	fired=int(data.fired)
	hits=int(data.hits)
	elapsed=float(data.elapsed)
	rng_state=int(data.get("rng","0"))
	for d in data.enemies:
		var t: Array=TYPES[d.kind]
		var pos:=Vector2(d.x,d.y)
		var e=spawn_actor(d.kind,pos,int(d.hp),t[1],t[2])
		e.max_health=t[0]
		e.cooldown=float(d.fire)
		enemies.append(e)
	capture_checkpoint()
	changed.emit()
	return true
func bounded(a: Ship) -> void:
	a.position=a.position.clamp(Vector2.ONE*a.radius,WORLD-Vector2.ONE*a.radius)
func visible_line(a: Vector2,b: Vector2) -> bool:
	for r in walls:
		if Geometry2D.segment_intersects_segment(a,b,r.position,Vector2(r.end.x,r.position.y))!=null: return false
		if Geometry2D.segment_intersects_segment(a,b,Vector2(r.end.x,r.position.y),r.end)!=null: return false
		if Geometry2D.segment_intersects_segment(a,b,r.end,Vector2(r.position.x,r.end.y))!=null: return false
		if Geometry2D.segment_intersects_segment(a,b,Vector2(r.position.x,r.end.y),r.position)!=null: return false
	return true
func shoot(pos: Vector2,angle: float,speed: float,damage: int,hostile: bool) -> void:
	if shots.size()>=420: return
	shots.append({"pos":pos,"vel":Vector2.from_angle(angle)*speed,"damage":damage,"hostile":hostile,"life":2.0})
func emit_effect(kind: String,pos: Vector2,value: int=0) -> void:
	effect.emit(kind,pos,value)
	if kind in ["hurt","boss","pulse","death"] and shake_enabled: shake=maxf(shake,8.0 if kind=="hurt" else 4.0)
	if not shake_enabled or kind=="shot": return
	for j in range(12 if kind=="death" else 6):
		if particles.size()>=220: break
		particles.append({"pos":pos,"vel":Vector2.from_angle(randf()*TAU)*randf_range(35,150),"life":0.4,"color":Color("ff678d") if kind=="hurt" else Color("64f8e6")})
func hurt(amount: int) -> void:
	if inv>0 or phase!="combat": return
	player.health=maxi(0,player.health-maxi(1,roundi(amount*(1.0-ARMORS[armor][2]-0.08*armor_rank))))
	inv=0.48
	emit_effect("hurt",player.position,amount)
	if player.health==0:
		phase="defeat"
		shots.clear()
		finished.emit(phase)
		changed.emit()
func hit(e: Ship,amount: int) -> void:
	if e.health<=0: return
	e.health=maxi(0,e.health-amount)
	emit_effect("hit",e.position,amount)
	if e.health==0:
		kills+=1
		emit_effect("death",e.position)
func _physics_process(dt: float) -> void:
	if not is_instance_valid(player) or frozen: return
	update_camera(dt)
	for i in range(particles.size()-1,-1,-1):
		particles[i].life-=dt
		particles[i].pos+=particles[i].vel*dt
		if particles[i].life<=0: particles.remove_at(i)
	queue_redraw()
	if phase!="combat": return
	var motion:=Vector2(float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT))-float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)),float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN))-float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP)))
	var pads:=Input.get_connected_joypads()
	var aim:=get_global_mouse_position()-player.position
	var fire:=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_physical_key_pressed(KEY_F) or touch_fire
	var dash:=Input.is_physical_key_pressed(KEY_SHIFT) or touch_dash
	var pulse:=Input.is_physical_key_pressed(KEY_SPACE) or touch_pulse
	if not pads.is_empty():
		var pad:=pads[0]
		if motion.length()<0.01: motion=Vector2(Input.get_joy_axis(pad,JOY_AXIS_LEFT_X),Input.get_joy_axis(pad,JOY_AXIS_LEFT_Y))
		var stick:=Vector2(Input.get_joy_axis(pad,JOY_AXIS_RIGHT_X),Input.get_joy_axis(pad,JOY_AXIS_RIGHT_Y))
		if stick.length()>0.18: aim=stick
		fire=fire or Input.get_joy_axis(pad,JOY_AXIS_TRIGGER_RIGHT)>0.5 or Input.is_joy_button_pressed(pad,JOY_BUTTON_X)
		dash=dash or Input.is_joy_button_pressed(pad,JOY_BUTTON_A)
		pulse=pulse or Input.is_joy_button_pressed(pad,JOY_BUTTON_B)
	if touch_move.length()>0.01: motion=touch_move
	if touch_aim.length()>0.01: aim=touch_aim
	if motion.length()<0.18: motion=Vector2.ZERO
	step(dt,motion.limit_length(),aim,fire,dash,pulse)
	touch_dash=false
	touch_pulse=false
func step(dt: float,motion: Vector2,aim: Vector2,fire: bool,dash: bool,pulse: bool) -> void:
	if phase!="combat" or frozen: return
	if lesson in [1,3,4]: motion=Vector2.ZERO
	if lesson>=0 and lesson!=5:
		fire=fire and lesson==1
		dash=dash and lesson==2
		pulse=pulse and lesson==3
	elapsed+=dt
	dash_cd=maxf(0,dash_cd-dt)
	dash_left=maxf(0,dash_left-dt)
	inv=maxf(0,inv-dt)
	pulse_cd=maxf(0,pulse_cd-dt)
	fire_cd=maxf(0,fire_cd-dt)
	if aim.length()>0.01: player.facing=aim.angle()
	if dash and not dash_pressed and dash_cd==0:
		dash_vector=motion.normalized() if motion.length()>0.01 else Vector2.from_angle(player.facing)
		dash_cd=dash_max
		dash_left=0.16
		inv=maxf(inv,0.18)
		dash_origin=player.position
		dash_started=true
		emit_effect("dash",player.position)
	dash_pressed=dash
	player.velocity=player.velocity.lerp(motion.limit_length()*player.speed,1-exp(-dt*15))
	if dash_left>0: player.velocity=dash_vector*840
	player.move_and_slide()
	bounded(player)
	if fire and fire_cd==0:
		var w: Array=WEAPONS[weapon]
		shoot(player.position+Vector2.from_angle(player.facing)*24,player.facing,w[2],roundi((18+damage_bonus)*({"rail":1.0,"rapid":0.58,"siege":1.85}[weapon])*(1+0.15*weapon_rank)),false)
		fired+=1
		emit_effect("shot",player.position)
		fire_cd=w[1]
	if pulse and not pulse_pressed and pulse_cd==0:
		pulse_cd=4
		emit_effect("pulse",player.position)
		for e in enemies:
			if e.position.distance_to(player.position)<190 and visible_line(player.position,e.position): hit(e,35)
		for i in range(shots.size()-1,-1,-1):
			if shots[i].hostile and shots[i].pos.distance_to(player.position)<190: shots.remove_at(i)
	pulse_pressed=pulse
	nav_timer-=dt
	if nav_timer<=0:
		paths.clear()
		nav_timer=0.24
	for e in enemies:
		if e.health<=0: continue
		var to_player: Vector2=player.position-e.position
		var distance:=to_player.length()
		var los:=visible_line(e.position,player.position)
		e.facing=to_player.angle()
		e.cooldown=maxf(0,e.cooldown-dt)
		var direction:=to_player.normalized()
		if not los:
			if not paths.has(e.get_instance_id()):
				var origin_cell:=Vector2i(e.position/80).clamp(Vector2i.ZERO,Vector2i(23,15))
				var dest:=Vector2i(player.position/80).clamp(Vector2i.ZERO,Vector2i(23,15))
				paths[e.get_instance_id()]=grid.get_point_path(origin_cell,dest) if not grid.is_point_solid(origin_cell) and not grid.is_point_solid(dest) else PackedVector2Array()
			var path: PackedVector2Array=paths[e.get_instance_id()]
			if path.size()>1: direction=(path[1]-e.position).normalized()
		if e.kind=="gunner" and los and distance<390:
			direction=-direction if distance<210 else direction.orthogonal()*0.45
		if distance>720 and e.kind!="boss": direction=Vector2(cos(elapsed*0.7+e.position.x*0.01),sin(elapsed*0.7+e.position.y*0.01))*0.35
		if e.kind=="boss":
			if e.tell>0:
				e.tell-=dt
				direction=Vector2.ZERO
				if e.tell<=0:
					var count:=16 if e.health<=210 else 10
					for j in count: shoot(e.position,e.locked_angle+j*TAU/count,250,12,true)
					e.cooldown=1.0 if e.health<=210 else 1.65
					emit_effect("boss",e.position)
			elif e.cooldown==0 and distance<660:
				e.tell=0.7
				e.locked_angle=e.facing
		elif e.kind=="gunner" and los and distance<550 and e.cooldown==0:
			shoot(e.position+Vector2.from_angle(e.facing)*22,e.facing,350,10,true)
			e.cooldown=1.25
		for other in enemies:
			if other==e or other.health<=0: continue
			var sep: Vector2=e.position-other.position
			if sep.length()>0 and sep.length()<e.radius+other.radius+12: direction+=sep.normalized()*0.7
		e.velocity=direction.limit_length()*e.speed
		e.move_and_slide()
		bounded(e)
		if e.position.distance_to(player.position)<e.radius+player.radius: hurt(20 if e.kind=="boss" else 9)
		if phase=="defeat": return
	for i in range(shots.size()-1,-1,-1):
		var b: Dictionary=shots[i]
		var old: Vector2=b.pos
		b.pos+=b.vel*dt
		b.life-=dt
		var gone: bool=b.life<=0 or not free_position(b.pos,4) or not visible_line(old,b.pos)
		if not gone and b.hostile and b.pos.distance_to(player.position)<player.radius+6:
			hurt(b.damage)
			gone=true
		elif not gone and not b.hostile:
			for e in enemies:
				if e.health>0 and b.pos.distance_to(e.position)<e.radius+4:
					hit(e,b.damage)
					hits+=1
					gone=true
					break
		if phase=="defeat": return
		if gone: shots.remove_at(i)
	for i in range(enemies.size()-1,-1,-1):
		if enemies[i].health<=0:
			var e: Node=enemies.pop_at(i)
			remove_child(e)
			e.queue_free()
	if lesson==0 and player.position.distance_to(CENTER+Vector2(180,0))<=34: start_tutorial(1)
	elif lesson==1 and hits>0: start_tutorial(2)
	elif lesson==2 and dash_started and player.position.distance_to(dash_origin)>=70: start_tutorial(3)
	elif lesson==3 and kills>0 and pulse_cd>0: start_tutorial(4)
	elif lesson==5 and enemies.is_empty():
		lesson=6
		phase="reward"
		changed.emit()
	elif lesson<0 and enemies.is_empty():
		phase="victory" if wave==5 else "reward"
		shots.clear()
		if phase=="victory": finished.emit(phase)
		changed.emit()
	player.queue_redraw()
	for e in enemies: e.queue_redraw()
	queue_redraw()
func update_camera(_dt: float) -> void:
	var target: Vector2=player.position
	var z:=1.0
	match camera_mode:
		0: target+=Vector2.from_angle(player.facing)*105
		2:
			var offset: Vector2=player.position-camera.position
			target=camera.position+offset-offset.clamp(Vector2(-110,-75),Vector2(110,75))
		3:
			target=CENTER
			z=minf(get_viewport_rect().size.x/WORLD.x,get_viewport_rect().size.y/WORLD.y)
	if camera_mode!=3 and dash_left>0: z=0.9
	shake=maxf(0,shake-_dt*34)
	camera.offset=Vector2(randf_range(-shake,shake),randf_range(-shake,shake)) if shake_enabled else Vector2.ZERO
	camera.position=target
	camera.zoom=camera.zoom.lerp(Vector2.ONE*z,0.06)
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,WORLD),Color("091828"))
	for x in range(0,int(WORLD.x),80): draw_line(Vector2(x,0),Vector2(x,WORLD.y),Color("142c3c"))
	for y in range(0,int(WORLD.y),80): draw_line(Vector2(0,y),Vector2(WORLD.x,y),Color("142c3c"))
	for r in walls:
		draw_rect(r,Color("24394c"))
		draw_rect(r,Color("4f768a"),false,2)
	for particle in particles:
		var color: Color=particle.color
		color.a=particle.life/0.4
		draw_circle(particle.pos,2.5,color)
	for b in shots: draw_circle(b.pos,6 if b.hostile else 4,Color("ff678d") if b.hostile else Color("64f8e6"))
	if lesson==0: draw_arc(CENTER+Vector2(180,0),34,0,TAU,48,Color("fbc76a"),4)
	if is_instance_valid(player) and inv>0: draw_arc(player.position,player.radius+7,0,TAU,32,Color("64c9ff"),2)
