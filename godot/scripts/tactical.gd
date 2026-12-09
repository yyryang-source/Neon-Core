extends RefCounted
## Tactical rules migrated from RC2. Pure preview/commit resolver.
signal changed
const MODES := {"training":[44,8,0.8],"standard":[36,7,1.0],"expert":[30,6,1.2],"adaptive":[42,8,1.0],"expedition":[60,9,1.0],"rogue":[70,10,1.0],"endless":[70,10,1.0]}
const COSTS := {"strike":2,"pulse":4,"guard":1,"charge":0,"repair":3,"burst":2,"module":2}
const ACTION_LABELS := {"strike":"Strike · 5 damage +1 Focus","pulse":"Pulse · 9 damage / disrupt","guard":"Guard · 7 shield","charge":"Charge · +3 energy","repair":"Repair · +6 hull","burst":"Overdrive · 14 damage","module":"Activate module"}
const ENEMIES := {"drone":["Scout drone",15],"sentinel":["Sentinel",23],"warden":["Aegis warden",24],"reaver":["Void reaver",28],"titan":["Core titan",32]}
var state: Dictionary = {}
func is_run(mode: String) -> bool: return mode in ["rogue","endless"]
func advanced(mode: String) -> bool: return mode=="expedition" or is_run(mode)
func count(mode: String) -> int: return -1 if mode=="endless" else (7 if mode=="rogue" else (5 if mode=="expedition" else 3))
func roll(seed_num: int,wave: int,salt: int) -> int:
	var x: int=(seed_num ^ ((wave+1)*0x9e3779b1) ^ ((salt+1)*0x85ebca6b)) & 0xffffffff
	x=((x ^ (x>>16))*0x7feb352d) & 0xffffffff
	x=((x ^ (x>>15))*0x846ca68b) & 0xffffffff
	return (x ^ (x>>16)) & 0xffffffff
func enemy(wave: int,mode: String,c: Dictionary) -> Dictionary:
	var kind: String
	var tier:=0
	var danger:=false
	if is_run(mode):
		kind="drone" if wave==0 else ("titan" if (wave+1)%7==0 else ["drone","warden","sentinel","reaver"][roll(c.seed,wave,0)%4])
		tier=mini(20,wave/3)
		danger=c.branch=="danger"
	else: kind=(["drone","warden","sentinel","reaver","titan"] if mode=="expedition" else ["drone","sentinel","titan"])[wave]
	var hp: int=40 if kind=="titan" and advanced(mode) else ENEMIES[kind][1]
	hp+=mini(80,tier*4)+(5 if danger else 0)
	return {"kind":kind,"name":ENEMIES[kind][0],"hp":hp,"maxHp":hp,"weaken":0,"armor":3 if danger else 0,"bonusDamage":mini(12,tier)+(1 if danger else 0)}
func reset(mode: String="standard",seed_num: int=12345) -> bool:
	if not MODES.has(mode) or seed_num<0 or seed_num>4294967295: return false
	var m: Array=MODES[mode]
	var c: Dictionary={"seed":seed_num,"branch":"neutral","gear":{"weapon":0,"plating":0},"talents":{"offense":0,"defense":0,"utility":0},"events":[]} if is_run(mode) else {}
	state={"mode":mode,"seed":seed_num,"phase":"combat","wave":0,"turn":0,"totalTurns":0,"history":[],"last":"","streak":0,"player":{"hp":m[0],"maxHp":m[0],"energy":m[1],"maxEnergy":m[1],"focus":0,"shield":0},"enemy":enemy(0,mode,c),"module":"","cooldown":0,"campaign":c,"stats":{"actions":{},"damageTaken":0,"blocked":0,"wavesCleared":0,"rewards":[]},"log":["Incoming scout. Read its intent."]}
	changed.emit()
	return true
func attack(dmg: int,drain: int=0,jam: bool=false) -> Dictionary: return {"type":"attack","damage":dmg,"drain":drain,"jam":jam}
func intent(s: Dictionary) -> Dictionary:
	var e: Dictionary=s.enemy
	var t: int=s.turn
	var options: Array=[]
	match e.kind:
		"drone": options=[attack(3),attack(5),attack(2)]
		"sentinel": options=[attack(5),attack(8),{"type":"repair","amount":4},attack(3,2)]
		"warden": options=[{"type":"fortify","amount":6},attack(8),attack(5,1)]
		"reaver": options=[attack(5,1,true),attack(9),{"type":"repair","amount":4}]
		"titan": options=[attack(8),attack(12),attack(5,2)] if e.hp<=e.maxHp/2.0 else [attack(6),attack(10),{"type":"repair","amount":5},attack(4,2)]
	var result: Dictionary=options[t%options.size()]
	if (s.mode=="adaptive" or advanced(s.mode)) and s.streak>=2 and result.type=="attack":
		if s.last in ["strike","pulse"]: result.damage+=2; result.reason="Counterfire"
		elif s.last in ["charge","repair"]: result.drain+=1; result.reason="Disruptor"
		elif s.last=="guard" and e.hp<e.maxHp: result={"type":"repair","amount":3,"reason":"Rebuild"}
	if result.type=="attack": result.damage=maxi(0,ceili(result.damage*MODES[s.mode][2])+e.bonusDamage-(2 if s.campaign.get("branch")=="safe" else 0))
	return result
func can_act(s: Dictionary,id: String) -> bool:
	return s.phase=="combat" and COSTS.has(id) and s.player.energy>=COSTS[id] and (id!="burst" or s.player.focus>=3) and (id!="module" or (s.module!="" and s.cooldown==0))
func log_line(s: Dictionary,line: String) -> void:
	s.log.push_front(line)
	if s.log.size()>8: s.log.pop_back()
func resolve(s: Dictionary,id: String) -> Dictionary:
	if not can_act(s,id): return {}
	var n: Dictionary=s.duplicate(true)
	var p: Dictionary=n.player
	var e: Dictionary=n.enemy
	var c: Dictionary=n.campaign
	var i:=intent(s)
	var old_hp: int=e.hp
	n.history.append({"kind":"action","id":id})
	n.streak=mini(2,n.streak+1) if n.last==id else 1
	n.last=id
	p.energy-=COSTS[id]
	match id:
		"strike": e.hp-=5; p.focus=mini(3,p.focus+1)
		"pulse": e.hp-=9; e.weaken=3
		"guard": p.shield=7
		"charge": p.energy=mini(p.maxEnergy,p.energy+3)
		"repair": p.hp=mini(p.maxHp,p.hp+6)
		"burst": p.focus-=3; e.hp-=14
		"module":
			match n.module:
				"assault": e.hp-=13; p.focus=mini(3,p.focus+1)
				"engineer": p.hp=mini(p.maxHp,p.hp+8); p.energy=mini(p.maxEnergy,p.energy+3); e.hp-=3
				"bulwark": p.shield=12; e.hp-=6
			n.cooldown=2
	log_line(n,ACTION_LABELS[id])
	if advanced(n.mode):
		if not c.is_empty() and e.hp<old_hp: e.hp-=c.gear.weapon+c.talents.offense
		if id!="module": n.cooldown=maxi(0,n.cooldown-1)
		var absorbed:=mini(e.armor,maxi(0,old_hp-e.hp))
		e.hp+=absorbed
		e.armor-=absorbed
	n.totalTurns+=1
	n.stats.actions[id]=n.stats.actions.get(id,0)+1
	if e.hp<=0:
		e.hp=0
		if not c.is_empty() and c.talents.utility==2: p.focus=mini(3,p.focus+1)
		p.shield=0
		e.weaken=0
		n.phase="victory" if n.wave==count(n.mode)-1 and n.mode!="endless" else "reward"
		n.stats.wavesCleared+=1
		log_line(n,"Sector cleared")
		return n
	match i.type:
		"fortify": e.armor=mini(12,e.armor+i.amount)
		"repair": e.hp=mini(e.maxHp,e.hp+i.amount)
		"attack":
			var incoming:=maxi(0,i.damage-e.weaken-(0 if c.is_empty() else c.gear.plating+c.talents.defense))
			var blocked:=mini(incoming,p.shield)
			var before: int=p.hp
			p.hp=maxi(0,p.hp-(incoming-blocked))
			n.stats.damageTaken+=before-p.hp
			n.stats.blocked+=blocked
			if blocked>0: p.focus=mini(3,p.focus+1)
			p.energy=maxi(0,p.energy-i.drain)
			log_line(n,"Enemy: %d damage, %d blocked" % [incoming-blocked,blocked])
	p.shield=0
	e.weaken=0
	n.turn+=1
	if p.hp==0: n.phase="defeat"
	elif not i.get("jam",false): p.energy=mini(p.maxEnergy,p.energy+1+(1 if not c.is_empty() and c.talents.utility>=1 else 0))
	return n
func act(id: String) -> bool:
	var next:=resolve(state,id)
	if next.is_empty(): return false
	state=next
	changed.emit()
	return true
func rewards(s: Dictionary) -> Dictionary:
	if advanced(s.mode) and s.wave==0: return {"assault":"Rail Lance: 13 damage + focus","engineer":"Nanite Surge: repair and energy","bulwark":"Reflector: shield and damage"}
	if not is_run(s.mode): return {"hull":"Patch hull +10, energy +2","battery":"Battery +2, refill","armor":"Reinforce +5 max hull"}
	var c: Dictionary=s.campaign
	if s.wave%3==2:
		return {"rescue":"Reboot relay / rescue convoy","salvage":"Salvage cache: upgrade weapon; danger","bypass":"Bypass signal: recovery"}
	var slot: String="weapon" if roll(c.seed,s.wave,1)%2 else "plating"
	var level:=maxi(c.gear[slot],1+roll(c.seed,s.wave,2)%3)
	var track: String=["offense","defense","utility"][roll(c.seed,s.wave,3)%3]
	return {"equipment":"%s %s" % [["None","Common","Rare","Epic"][level],slot],"talent":"%s rank %d" % [track,mini(2,c.talents[track]+1)],"service":"Service: +12 hull, refill"}
func choose(id: String) -> bool:
	if state.phase!="reward" or not rewards(state).has(id): return false
	var n: Dictionary=state.duplicate(true)
	var p: Dictionary=n.player
	var c: Dictionary=n.campaign
	if not c.is_empty(): c.branch="neutral"
	match id:
		"assault","engineer","bulwark": n.module=id; n.cooldown=0
		"hull": p.hp=mini(p.maxHp,p.hp+10); p.energy=mini(p.maxEnergy,p.energy+2)
		"battery": p.maxEnergy+=2; p.energy=p.maxEnergy
		"armor": p.maxHp+=5; p.hp+=5
		"service": p.hp=mini(p.maxHp,p.hp+12); p.energy=p.maxEnergy
		"equipment":
			var slot: String="weapon" if roll(c.seed,n.wave,1)%2 else "plating"
			var level:=maxi(c.gear[slot],1+roll(c.seed,n.wave,2)%3)
			if c.gear[slot]==level: p.hp=mini(p.maxHp,p.hp+8)
			c.gear[slot]=level
		"talent":
			var track: String=["offense","defense","utility"][roll(c.seed,n.wave,3)%3]
			if c.talents[track]==2: p.hp=mini(p.maxHp,p.hp+8)
			c.talents[track]=mini(2,c.talents[track]+1)
		"rescue","salvage","bypass":
			var relay:=roll(c.seed,n.wave,5)%2==1
			c.events.append(id)
			if id=="rescue":
				p.hp=mini(p.maxHp,p.hp+(9 if relay else 14))
				if relay: p.energy=mini(p.maxEnergy,p.energy+2)
				c.branch="safe"
			elif id=="salvage":
				p.energy=p.maxEnergy
				p.hp=maxi(1,p.hp-5)
				c.branch="danger"
				c.gear.weapon=mini(3,c.gear.weapon+1)
			else:
				p.hp=mini(p.maxHp,p.hp+(3 if relay else 6))
				if relay: p.focus=mini(3,p.focus+2)
				else: p.energy=mini(p.maxEnergy,p.energy+3)
	n.history.append({"kind":"reward","id":id})
	n.stats.rewards.append(id)
	n.wave+=1
	n.turn=0
	n.last=""
	n.streak=0
	n.enemy=enemy(n.wave,n.mode,c)
	n.phase="combat"
	state=n
	changed.emit()
	return true
func export_replay() -> Dictionary:
	return {"version":5 if is_run(state.mode) else (4 if state.mode=="expedition" else 3),"mode":state.mode,"seed":state.seed,"commands":state.history.duplicate(true)}
func load_replay(record: Dictionary) -> bool:
	if not MODES.has(record.get("mode")) or not record.get("commands") is Array or record.commands.size()>10000: return false
	var other=get_script().new()
	if not other.reset(record.mode,int(record.get("seed",12345))): return false
	if record.get("version")!=other.export_replay().version: return false
	for cmd in record.commands:
		if not cmd is Dictionary or not cmd.get("id") is String: return false
		if cmd.get("kind")=="action":
			if not other.act(cmd.id): return false
		elif cmd.get("kind")=="reward":
			if not other.choose(cmd.id): return false
		else: return false
	state=other.state
	changed.emit()
	return true
