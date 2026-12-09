extends Node
## Native scene routing and Controls. No web view or external JavaScript.
const Arena = preload("res://scripts/arena.gd")
const Tactical = preload("res://scripts/tactical.gd")
const CHECKPOINT := "user://neon_checkpoint.json"
const Profile = preload("res://scripts/profile.gd")
const Minimap = preload("res://scripts/minimap.gd")
const TouchPad = preload("res://scripts/touch_pad.gd")
const PROFILE_PATH := "user://neon_tactical_profile.json"
const ARENA_RECORD := "user://neon_arena_record.json"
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
var music: AudioStreamPlayer
var tones: Dictionary={}
var profile: Dictionary={}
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
	music=AudioStreamPlayer.new()
	music.volume_db=-26
	add_child(music)
	for key in ["shot","hit","hurt","dash","pulse","boss","death"]:
		tones[key]=make_tone(float({"shot":680,"hit":440,"hurt":130,"dash":310,"pulse":190,"boss":90,"death":250}[key]),0.12)
	profile=read_json(PROFILE_PATH)
	refresh_music()
	tactical.changed.connect(render_tactical)
	home()
func make_tone(frequency: float,duration: float,loop: bool=false) -> AudioStreamWAV:
	var stream:=AudioStreamWAV.new()
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate=22050
	var count:=int(duration*stream.mix_rate)
	var samples:=PackedByteArray()
	samples.resize(count*2)
	for i in range(count):
		var t:=float(i)/stream.mix_rate
		var envelope:=minf(1.0,t*60.0)*maxf(0.0,1.0-t/duration)
		var value:=int(7000*envelope*(sin(TAU*frequency*t)+0.18*sin(TAU*frequency*2*t)))
		samples.encode_s16(i*2,value)
	stream.data=samples
	if loop:
		stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin=0
		stream.loop_end=count
	return stream
func refresh_music() -> void:
	if music_on:
		if music.stream==null: music.stream=make_tone(55.0,4.0,true)
		if not music.playing: music.play()
	else: music.stop()
func on_effect(kind: String,_pos: Vector2,_value: int) -> void:
	if sound_on and tones.has(kind):
		audio.stream=tones[kind]
		audio.play()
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
	if not disabled and get_viewport().gui_get_focus_owner()==null: b.call_deferred("grab_focus")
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
	var record:=read_json(ARENA_RECORD)
	label("Arena records · %d victories / %d best kills" % [record.get("victories",0),record.get("bestKills",0)],16)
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
	arena.effect.connect(on_effect)
	arena.shake_enabled=shake_on
	arena.finished.connect(func(_outcome):
		if arena.lesson<0:
			clear_checkpoint()
			var record:=read_json(ARENA_RECORD)
			write_json(ARENA_RECORD,{"victories":int(record.get("victories",0))+(1 if _outcome=="victory" else 0),"bestKills":maxi(int(record.get("bestKills",0)),arena.kills)}))
func launch() -> void:
	screen="arena"
	new_arena()
	arena.reset(seed_num,mission,weapon,armor)
	arena.set_camera(camera_mode)
	write_json(CHECKPOINT,arena.checkpoint)
	arena_changed()
func launch_from_training() -> void:
	mission=1
	launch()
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
			skip.pressed.connect(launch_from_training)
			row.add_child(skip)
		var mini:=Minimap.new()
		mini.arena=arena
		mini.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		mini.offset_left=-174
		mini.offset_right=-12
		mini.offset_top=104
		mini.offset_bottom=212
		ui.add_child(mini)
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
		button("Launch mission",launch_from_training)
		button("Repeat training",training)
		button("Main menu",home)
	else:
		box("CORE SECURED" if arena.phase=="victory" else "HULL BREACHED", "Wave %d / 5 · %d eliminations · %.1f s · %d%% accuracy · %d / %d hull · Seed %d" % [arena.wave,arena.kills,arena.elapsed,roundi(100.0*arena.hits/maxi(1,arena.fired)),arena.player.health,arena.player.max_health,arena.seed_value])
		if arena.lesson>=0: button("Retry lesson",func(): arena.start_tutorial(arena.lesson))
		else: button("Play again",launch)
		button("Main menu",home)
func build_touch() -> void:
	for i in range(2):
		var pad:=TouchPad.new()
		pad.caption="MOVE" if i==0 else "AIM / FIRE"
		pad.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT if i==0 else Control.PRESET_BOTTOM_RIGHT)
		pad.offset_left=12 if i==0 else -156
		pad.offset_right=156 if i==0 else -12
		pad.offset_top=-156
		pad.offset_bottom=-12
		if i==0: pad.changed.connect(func(v): arena.touch_move=v)
		else: pad.changed.connect(func(v): arena.touch_aim=v; arena.touch_fire=v.length()>0.01)
		ui.add_child(pad)
	var bottom:=HBoxContainer.new()
	bottom.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	bottom.offset_left=-110
	bottom.offset_right=110
	bottom.offset_top=-72
	bottom.offset_bottom=-12
	ui.add_child(bottom)
	for key in ["Dash","EMP"]:
		var b:=Button.new()
		b.text=key
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		b.button_down.connect(func():
			if key=="Dash": arena.touch_dash=true
			else: arena.touch_pulse=true)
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
	arena.touch_aim=Vector2.ZERO
	arena.touch_fire=false
	arena.touch_dash=false
	arena.touch_pulse=false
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
	button("Sound effects: "+("on" if sound_on else "off"),func(): sound_on=not sound_on; save_prefs(); settings(origin))
	button("Ambient music: "+("on" if music_on else "off"),func(): music_on=not music_on; refresh_music(); save_prefs(); settings(origin))
	button("Camera shake and particles: "+("on" if shake_on else "off"),func():
		shake_on=not shake_on
		if is_instance_valid(arena): arena.shake_enabled=shake_on
		save_prefs()
		settings(origin))
	button("Restore defaults",func():
		camera_mode=0
		sound_on=false
		music_on=false
		shake_on=true
		if is_instance_valid(arena): arena.set_camera(camera_mode); arena.shake_enabled=true
		refresh_music()
		save_prefs()
		settings(origin))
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
	var seed_edit:=SpinBox.new()
	seed_edit.min_value=0
	seed_edit.max_value=4294967295
	seed_edit.value=seed_num
	seed_edit.value_changed.connect(func(v): seed_num=int(v))
	panel.add_child(seed_edit)
	button("New sector seed",func(): seed_num=randi(); tactical_menu())
	label("Achievements · %d / 8" % profile.get("achievements",[]).size())
	for id in profile.get("achievements",[]):
		if Profile.LABELS.has(id): label(Profile.LABELS[id],14)
	for mode in Tactical.MODES:
		var best: Dictionary=profile.get("best",{}).get(mode,{})
		button(mode.capitalize()+(" · best %d waves" % best.waves if not best.is_empty() else ""),func(): start_tactical(mode))
	button("Back",home)
func start_tactical(mode: String) -> void:
	screen="tactical"
	tactical_mode=mode
	tactical.reset(mode,seed_num)
func render_tactical() -> void:
	if screen!="tactical" or tactical.state.is_empty(): return
	var s: Dictionary=tactical.state
	profile=Profile.update(profile,s)
	write_json(PROFILE_PATH,profile)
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
var pad_start_held := false
func _process(_dt: float) -> void:
	if screen=="arena": update_hud()
	var pads:=Input.get_connected_joypads()
	var pressed: bool=not pads.is_empty() and Input.is_joy_button_pressed(pads[0],JOY_BUTTON_START)
	if pressed and not pad_start_held:
		if screen=="arena": pause_menu()
		elif screen=="pause": resume_play()
	pad_start_held=pressed
func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and screen=="tactical":
		if event.keycode==KEY_R:
			start_tactical(tactical_mode)
			return
		var index: int=event.keycode-KEY_1
		if index>=0 and index<7:
			if tactical.state.phase=="combat": tactical.act(Tactical.ACTION_LABELS.keys()[index])
			elif tactical.state.phase=="reward":
				var options:=tactical.rewards(tactical.state).keys()
				if index<options.size(): tactical.choose(options[index])
			return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ESCAPE:
		match screen:
			"arena": pause_menu()
			"pause": resume_play()
			"settings","controls":
				if menu_return=="pause": pause_menu()
				else: home()
			"confirm": pause_menu()
			_: home()
