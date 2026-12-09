extends Node
## Native scene routing and Controls. No web view or external JavaScript.
const Arena = preload("res://scripts/arena.gd")
const Tactical = preload("res://scripts/tactical.gd")
const CHECKPOINT := "user://neon_checkpoint.json"
const PREFS := "user://neon_preferences.json"
var arena: Arena
var tactical := Tactical.new()
var layer: CanvasLayer
var ui: Control
var panel: VBoxContainer
var hud: Label
var screen := "home"
var seed_num := 179
var weapon := "rail"
var armor := "standard"
var camera_mode := 0
var mission := 1
var tactical_mode := "standard"
var forecast := true
var sound_on := false
var music_on := false
var shake_on := true
var menu_return := "home"
var audio: AudioStreamPlayer
var last_phase := ""
var prefs: Dictionary = {}
func _ready() -> void:
	layer=CanvasLayer.new()
	add_child(layer)
	ui=Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter=Control.MOUSE_FILTER_IGNORE
	layer.add_child(ui)
	var theme:=Theme.new()
	theme.default_font_size=18
	ui.theme=theme
	prefs=read_json(PREFS)
	weapon=prefs.get("weapon","rail") if Arena.WEAPONS.has(prefs.get("weapon")) else "rail"
	armor=prefs.get("armor","standard") if Arena.ARMORS.has(prefs.get("armor")) else "standard"
	camera_mode=clampi(int(prefs.get("camera",0)),0,3)
	sound_on=prefs.get("sound",false)==true
	music_on=prefs.get("music",false)==true
	shake_on=prefs.get("shake",true)==true
	audio=AudioStreamPlayer.new()
	add_child(audio)
	tactical.changed.connect(render_tactical)
	home()
func read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path): return {}
	var value: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
	return value if value is Dictionary else {}
func write_json(path: String,data: Dictionary) -> bool:
	var file:=FileAccess.open(path,FileAccess.WRITE)
	if file==null: return false
	file.store_string(JSON.stringify(data))
	return true
func save_prefs() -> void:
	write_json(PREFS,{"weapon":weapon,"armor":armor,"camera":camera_mode,"sound":sound_on,"music":music_on,"shake":shake_on})
func clear_ui() -> void:
	for node in ui.get_children():
		ui.remove_child(node)
		node.queue_free()
	panel=null
	hud=null
func box(title: String,subtitle: String="") -> void:
	clear_ui()
	var margin:=MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left","right","top","bottom"]: margin.add_theme_constant_override("margin_"+side,22)
	ui.add_child(margin)
	var center:=CenterContainer.new()
	margin.add_child(center)
	var background:=PanelContainer.new()
	var style:=StyleBoxFlat.new()
	style.bg_color=Color("102233")
	style.border_color=Color("31576a")
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]: style.set_content_margin(side,18)
	background.add_theme_stylebox_override("panel",style)
	center.add_child(background)
	var scroll:=ScrollContainer.new()
	scroll.custom_minimum_size=Vector2(minf(get_viewport().get_visible_rect().size.x-80,760),minf(get_viewport().get_visible_rect().size.y-80,620))
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	background.add_child(scroll)
	panel=VBoxContainer.new()
	panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	panel.add_theme_constant_override("separation",9)
	scroll.add_child(panel)
	label(title,30,Color("64f8e6"))
	if subtitle!="": label(subtitle,17,Color("aac1d0"))
func label(value: String,size: int=18,color: Color=Color("e8f3fa")) -> Label:
	var l:=Label.new()
	l.text=value
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",color)
	panel.add_child(l)
	return l
func button(value: String,action: Callable,disabled: bool=false) -> Button:
	var b:=Button.new()
	b.text=value
	b.custom_minimum_size.y=40
	b.disabled=disabled
	b.pressed.connect(action)
	panel.add_child(b)
	return b
func select(values: Array,selected: int,action: Callable) -> OptionButton:
	var o:=OptionButton.new()
	for v in values: o.add_item(str(v))
	o.select(selected)
	o.item_selected.connect(action)
	panel.add_child(o)
	return o
func remove_arena() -> void:
	if is_instance_valid(arena):
		remove_child(arena)
		arena.queue_free()
		arena=null
func home() -> void:
	remove_arena()
	screen="home"
	box("NEON CORE", "Native Godot migration · Arena Operations / Tactical Survival")
	button("Launch Arena · Wave %d" % mission,launch)
	button("Start Flight Training",training)
	button("Continue checkpoint",resume_checkpoint,read_json(CHECKPOINT).is_empty())
	button("Mission & loadout",loadout)
	button("Tactical Survival · seven modes",tactical_menu)
	button("Settings",func(): settings("home"))
	button("Controls",func(): controls("home"))
func loadout() -> void:
	screen="loadout"
	box("MISSION SELECT","Choose a wave drill, map seed and starting equipment.")
	select(["Full operation","Mixed squad drill","Assault drill","Siege drill","Titan showdown"],mission-1,func(i): mission=i+1)
	var seed_edit:=SpinBox.new()
	seed_edit.min_value=0
	seed_edit.max_value=4294967295
	seed_edit.value=seed_num
	seed_edit.value_changed.connect(func(v): seed_num=int(v))
	panel.add_child(seed_edit)
	select(["Rail cannon","Repeater","Siege cannon"],["rail","rapid","siege"].find(weapon),func(i): weapon=["rail","rapid","siege"][i]; save_prefs())
	select(["Standard hull","Recon plating","Aegis plating"],["standard","light","heavy"].find(armor),func(i): armor=["standard","light","heavy"][i]; save_prefs())
	button("Launch",launch)
	button("Back",home)
func new_arena() -> void:
	remove_arena()
	arena=Arena.new()
	add_child(arena)
	arena.changed.connect(arena_changed)
	arena.finished.connect(func(_outcome):
		if arena.lesson<0: clear_checkpoint())
func launch() -> void:
	screen="arena"
	new_arena()
	arena.reset(seed_num,mission,weapon,armor)
	arena.set_camera(camera_mode)
	write_json(CHECKPOINT,arena.checkpoint)
	arena_changed()
func training() -> void:
	screen="arena"
	new_arena()
	arena.start_tutorial()
	arena_changed()
func clear_checkpoint() -> bool:
	return write_json(CHECKPOINT,{})
func resume_checkpoint() -> void:
	var data:=read_json(CHECKPOINT)
	screen="arena"
	new_arena()
	if not arena.restore_checkpoint(data):
		home()
		label("Checkpoint is invalid or unavailable.",17,Color("ffb078"))
		return
	seed_num=arena.seed_value
	mission=arena.start_wave
	weapon=arena.weapon
	armor=arena.armor
	arena.set_camera(camera_mode)
	arena_changed()
func arena_changed() -> void:
	if screen!="arena" or not is_instance_valid(arena): return
	last_phase=arena.phase
	if arena.lesson<0 and arena.phase=="combat" and not arena.checkpoint.is_empty(): write_json(CHECKPOINT,arena.checkpoint)
	if arena.phase=="combat":
		clear_ui()
		var top:=PanelContainer.new()
		top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
		ui.add_child(top)
		var v:=VBoxContainer.new()
		top.add_child(v)
		hud=Label.new()
		hud.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		v.add_child(hud)
		var row:=HBoxContainer.new()
		v.add_child(row)
		var pause:=Button.new()
		pause.text="Pause"
		pause.pressed.connect(pause_menu)
		row.add_child(pause)
		var cam:=OptionButton.new()
		for title in ["Aim lead","Follow","Dead zone","Overview"]: cam.add_item(title)
		cam.select(arena.camera_mode)
		cam.item_selected.connect(func(i): camera_mode=i; arena.set_camera(i); save_prefs())
		row.add_child(cam)
		if arena.lesson>=0:
			var retry:=Button.new()
			retry.text="Retry lesson"
			retry.pressed.connect(func(): arena.start_tutorial(arena.lesson))
			row.add_child(retry)
			var skip:=Button.new()
			skip.text="Skip tutorial"
			skip.pressed.connect(launch)
			row.add_child(skip)
		if DisplayServer.is_touchscreen_available(): build_touch()
		update_hud()
	elif arena.phase=="reward":
		box("SECTOR CLEARED" if arena.lesson<0 else "FLIGHT TRAINING 7 / 7", "Select one permanent upgrade.")
		button("Rail amplifier · +7 damage",func(): arena.reward("power"))
		button("Vector thrusters · +45 speed",func(): arena.reward("drive"))
		button("Nanite repair · +20 max hull, heal 45",func(): arena.reward("repair"))
		if arena.lesson<0:
			button("Weapon calibration · +15% rank damage",func(): arena.reward("weaponGear"),arena.weapon_rank>=2)
			button("Armor weave · +8% mitigation",func(): arena.reward("armorGear"),arena.armor_rank>=2)
	elif arena.phase=="training_complete":
		box("FLIGHT TRAINING COMPLETE","All seven exercises completed. Training upgrades do not carry into the campaign.")
		button("Launch mission",launch)
		button("Repeat training",training)
		button("Main menu",home)
	else:
		box("CORE SECURED" if arena.phase=="victory" else "HULL BREACHED", "Wave %d / 5 · %d eliminations · %.1f s · %d%% accuracy · %d / %d hull · Seed %d" % [arena.wave,arena.kills,arena.elapsed,roundi(100.0*arena.hits/maxi(1,arena.fired)),arena.player.health,arena.player.max_health,arena.seed_value])
		if arena.lesson>=0: button("Retry lesson",func(): arena.start_tutorial(arena.lesson))
		else: button("Play again",launch)
		button("Main menu",home)
func build_touch() -> void:
	var bottom:=HBoxContainer.new()
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_top=-90
	ui.add_child(bottom)
	for entry in [["↑",Vector2.UP],["←",Vector2.LEFT],["↓",Vector2.DOWN],["→",Vector2.RIGHT]]:
		var b:=Button.new()
		b.text=entry[0]
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		b.button_down.connect(func(): arena.touch_move=entry[1])
		b.button_up.connect(func(): arena.touch_move=Vector2.ZERO)
		bottom.add_child(b)
	for key in ["Fire","Dash","EMP"]:
		var b:=Button.new()
		b.text=key
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		b.button_down.connect(func():
			if key=="Fire": arena.touch_fire=true
			elif key=="Dash": arena.touch_dash=true
			else: arena.touch_pulse=true)
		b.button_up.connect(func():
			if key=="Fire": arena.touch_fire=false)
		bottom.add_child(b)
func update_hud() -> void:
	if not is_instance_valid(hud) or not is_instance_valid(arena): return
	var status: String="HULL %d/%d   WAVE %d/5   KILLS %d   DASH %.1f   EMP %.1f   %s / %s" % [arena.player.health,arena.player.max_health,arena.wave,arena.kills,arena.dash_cd,arena.pulse_cd,arena.weapon,arena.armor]
	if arena.lesson>=0: status="TRAINING %d/7 · %s\n" % [arena.lesson+1,Arena.LESSONS[arena.lesson]]+status
	hud.text=status
func pause_menu() -> void:
	if not is_instance_valid(arena): return
	arena.frozen=true
	arena.touch_move=Vector2.ZERO
	arena.touch_fire=false
	screen="pause"
	box("MISSION PAUSED","Simulation is frozen.")
	button("Resume",resume_play)
	button("Settings",func(): settings("pause"))
	button("Controls",func(): controls("pause"))
	if arena.lesson<0: button("Save & return · wave checkpoint",func(): write_json(CHECKPOINT,arena.checkpoint); home())
	button("Abandon / return",confirm_exit)
func resume_play() -> void:
	screen="arena"
	arena.frozen=false
	arena_changed()
func confirm_exit() -> void:
	screen="confirm"
	box("ABANDON MISSION?","Campaign progress since launch will be lost.")
	button("Confirm exit",func():
		if arena.lesson<0: clear_checkpoint()
		home())
	button("Cancel",pause_menu)
func settings(origin: String) -> void:
	screen="settings"
	menu_return=origin
	box("SETTINGS","Preferences are stored in Godot user://.")
	select(["Aim lead","Follow","Dead zone","Overview"],camera_mode,func(i):
		camera_mode=i
		if is_instance_valid(arena): arena.set_camera(i)
		save_prefs())
	button("Restore default camera",func(): camera_mode=0; save_prefs(); settings(origin))
	button("Back",func():
		if origin=="pause": pause_menu()
		else: home())
func controls(origin: String) -> void:
	screen="controls"
	menu_return=origin
	box("FLIGHT CONTROLS","WASD / arrows move · Mouse aims · Left mouse or F fires · Shift dashes · Space EMP · Escape pause/back\nStandard gamepad: left stick moves, right stick aims, RT / X fires, A dash, B EMP.\nTactical actions: click the action buttons; forecasts show predicted hull and energy.")
	button("Back",func():
		if origin=="pause": pause_menu()
		else: home())
func tactical_menu() -> void:
	remove_arena()
	screen="tactical_menu"
	box("TACTICAL SURVIVAL","Read enemy intent, choose an action, and upgrade between waves.")
	for mode in Tactical.MODES:
		button(mode.capitalize(),func(): start_tactical(mode))
	button("Back",home)
func start_tactical(mode: String) -> void:
	screen="tactical"
	tactical_mode=mode
	tactical.reset(mode,seed_num)
func render_tactical() -> void:
	if screen!="tactical" or tactical.state.is_empty(): return
	var s: Dictionary=tactical.state
	var p: Dictionary=s.player
	var e: Dictionary=s.enemy
	box("TACTICAL · "+s.mode.to_upper(), "Wave %d / %s · Turn %d · Seed %d" % [s.wave+1,"∞" if tactical.count(s.mode)<0 else str(tactical.count(s.mode)),s.turn+1,s.seed])
	label("HULL %d/%d   ENERGY %d/%d   FOCUS %d/3" % [p.hp,p.maxHp,p.energy,p.maxEnergy,p.focus],20,Color("64f8e6"))
	label("%s · %d / %d hull · %d armor" % [e.name,e.hp,e.maxHp,e.armor],20,Color("ff8ca5"))
	if s.phase=="combat":
		var i:=tactical.intent(s)
		label("INTENT: "+(str(i.damage)+" damage / drain "+str(i.drain) if i.type=="attack" else i.type.capitalize()+" "+str(i.amount))+" "+i.get("reason",""))
		for id in Tactical.ACTION_LABELS:
			if id=="module" and s.module=="": continue
			var next:=tactical.resolve(s,id)
			var detail: String=Tactical.ACTION_LABELS[id]+" · cost "+str(Tactical.COSTS[id])
			if forecast and not next.is_empty(): detail+=" → hull %d, energy %d, enemy %d" % [next.player.hp,next.player.energy,next.enemy.hp]
			button(detail,func(): tactical.act(id),next.is_empty())
		button("Forecast: "+("on" if forecast else "off"),func(): forecast=not forecast; render_tactical())
	elif s.phase=="reward":
		label("SECTOR CLEARED — SELECT UPGRADE",22,Color("64f8e6"))
		var choices:=tactical.rewards(s)
		for id in choices: button(choices[id],func(): tactical.choose(id))
	else: label("CORE SECURED" if s.phase=="victory" else "HULL BREACHED",28,Color("64f8e6"))
	for line in s.log.slice(0,3): label(line,14,Color("aac1d0"))
	button("Export replay to user://neon_replay.json",func(): write_json("user://neon_replay.json",tactical.export_replay()))
	button("Restore replay",func(): tactical.load_replay(read_json("user://neon_replay.json")))
	button("Restart",func(): start_tactical(tactical_mode))
	button("Main menu",home)
func _process(_dt: float) -> void:
	if screen=="arena": update_hud()
func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ESCAPE:
		match screen:
			"arena": pause_menu()
			"pause": resume_play()
			"settings","controls":
				if menu_return=="pause": pause_menu()
				else: home()
			"confirm": pause_menu()
			_: home()
