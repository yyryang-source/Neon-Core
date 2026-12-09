extends SceneTree
const Tactical=preload("res://scripts/tactical.gd")
const Arena=preload("res://scripts/arena.gd")
const Profile=preload("res://scripts/profile.gd")
var checks:=0
var failures:=0
func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+message)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var t:=Tactical.new()
	var fixtures: Array=JSON.parse_string(FileAccess.get_file_as_string("res://tests/legacy_routes.json"))
	for route in fixtures:
		check(t.reset(route.mode,int(route.seed)),"valid mode "+route.mode)
		for j in route.ids.size():
			var id: String=route.ids[j]
			var old: Dictionary=t.state.duplicate(true)
			var preview: Dictionary=t.resolve(t.state,id)
			check(t.state==old,"preview is pure")
			var ok:=t.choose(id) if t.state.phase=="reward" else t.act(id)
			check(ok,"accepted "+route.mode+" "+id)
			if not ok: break
			var s: Dictionary=t.state
			var actual: Array=[s.phase,s.wave,s.turn,s.player.hp,s.player.energy,s.player.focus,s.enemy.hp,s.enemy.armor,s.stats.wavesCleared]
			# JSON numbers are floats; compare every discrete state field exactly.
			var expected: Array=route.expected[j]
			var parity: bool=actual.size()==expected.size() and actual[0]==expected[0]
			for field in range(1,actual.size()):
				parity=parity and (expected[field] is float or expected[field] is int) and float(actual[field])==float(expected[field])
			check(parity,"legacy parity %s step %d: %s != %s" % [route.mode,j,actual,expected])
			if not preview.is_empty(): check(t.state==preview,"preview matches commit")
		var snapshot:=t.state.duplicate(true)
		check(t.load_replay(t.export_replay()),"replay accepted")
		check(t.state==snapshot,"replay exact state")
		check(not t.act("invalid"),"invalid action rejected")
	var a:=Arena.new()
	root.add_child(a)
	a.set_physics_process(false)
	a.reset(42,1,"siege","heavy")
	check(a.enemies.size()==4,"wave one count")
	check(a.player.health==140,"heavy armor")
	check(a.player is CharacterBody2D,"native player body")
	check(a.camera is Camera2D,"native camera")
	check(not a.walls.is_empty(),"seeded obstacles")
	var arena_fixtures: Array=JSON.parse_string(FileAccess.get_file_as_string("res://tests/arena_legacy.json"))
	for fixture in arena_fixtures:
		a.reset(int(fixture.seed))
		check(a.walls.size()==fixture.walls.size(),"legacy obstacle count")
		for j in range(mini(a.walls.size(),fixture.walls.size())):
			var r: Dictionary=fixture.walls[j]
			check(a.walls[j]==Rect2(r.x,r.y,r.w,r.h),"legacy obstacle position")
		check(a.rng_state==int(fixture.rng),"legacy spawn RNG state")
		for j in range(a.enemies.size()):
			var expected_enemy: Dictionary=fixture.enemy[j]
			check(a.enemies[j].kind==expected_enemy.type and a.enemies[j].position.distance_to(Vector2(expected_enemy.x,expected_enemy.y))<0.001,"legacy enemy spawn")
	a.reset(42,1,"siege","heavy")
	var saved:=a.checkpoint.duplicate(true)
	check(a.restore_checkpoint(saved),"valid checkpoint restored")
	check(a.weapon=="siege" and a.armor=="heavy" and a.seed_value==42,"checkpoint identity")
	var invalid:=saved.duplicate(true)
	invalid.wave=99
	check(not a.restore_checkpoint(invalid),"malformed checkpoint rejected")
	invalid=saved.duplicate(true)
	invalid.enemies[0].x=-100
	var before:=a.checkpoint.duplicate(true)
	check(not a.restore_checkpoint(invalid),"invalid spawn rejected before mutation")
	check(a.checkpoint==before and a.player.health==140 and a.seed_value==42,"failed restore leaves state intact")
	a.player.velocity=Vector2(10,-20)
	a.dash_cd=0.6
	a.fire_cd=0.1
	a.pulse_cd=2.5
	a.capture_checkpoint()
	check(a.restore_checkpoint(a.checkpoint.duplicate(true)),"extended wave state restored")
	check(a.player.velocity==Vector2(10,-20) and is_equal_approx(a.dash_cd,0.6) and is_equal_approx(a.fire_cd,0.1) and is_equal_approx(a.pulse_cd,2.5),"velocity and cooldown parity")
	var profile: Dictionary={}
	t.reset("endless",42)
	t.state.stats.wavesCleared=10
	t.state.stats.actions.burst=3
	t.state.campaign.gear.weapon=3
	t.state.campaign.talents.utility=2
	profile=Profile.update(profile,t.state)
	for key in ["first","endless","overdrive","gear","talent"]: check(key in profile.achievements,"profile unlock "+key)
	check(profile.best.endless.waves==10,"profile best wave record")
	check(Profile.update(profile,t.state)==profile,"profile updates idempotently")
	a.start_tutorial()
	check(a.lesson==0 and a.enemies.is_empty(),"training isolated")
	check(a.checkpoint.is_empty(),"training not checkpointed")
	for j in 130:
		await physics_frame
		a.step(1.0/120.0,Vector2.RIGHT,Vector2.RIGHT,false,false,false)
		if a.lesson==1: break
	check(a.lesson==1,"tutorial actual movement")
	if a.lesson==1:
		for j in 110:
			await physics_frame
			a.step(1.0/120.0,Vector2.ZERO,Vector2.RIGHT,true,false,false)
			if a.lesson==2: break
	check(a.lesson==2,"tutorial actual projectile hit")
	if a.lesson==2:
		for j in 30:
			await physics_frame
			a.step(1.0/120.0,Vector2.RIGHT,Vector2.RIGHT,false,j==0,false)
			if a.lesson==3: break
	check(a.lesson==3,"tutorial actual dash distance")
	if a.lesson==3:
		await physics_frame
		a.step(1.0/120.0,Vector2.ZERO,Vector2.RIGHT,false,false,true)
	check(a.lesson==4,"tutorial EMP kill")
	if a.lesson==4: a.set_camera(0)
	check(a.lesson==5,"tutorial camera selection")
	if a.lesson==5:
		for j in 240:
			await physics_frame
			a.step(1.0/120.0,Vector2.ZERO,a.enemies[0].position-a.player.position if not a.enemies.is_empty() else Vector2.RIGHT,true,false,false)
			if a.lesson==6: break
	check(a.lesson==6,"tutorial live combat")
	check(a.reward("power"),"tutorial upgrade")
	check(a.completed,"tutorial complete")
	a.reset(179)
	check(a.lesson==-1 and a.player.health==120 and a.damage_bonus==0,"fresh mission isolated")
	root.remove_child(a)
	a.queue_free()
	print("GODOT ACCEPTANCE: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
