extends RefCounted
## Tactical progress is separate from Arena records.
const LABELS: Dictionary={"first":"First contact","victory":"Core secured","overdrive":"Overcharged","expedition":"Explorer","rogue":"Pathfinder","endless":"Survivor","gear":"Arsenal","talent":"Specialist"}
static func update(previous: Dictionary,s: Dictionary) -> Dictionary:
	var p: Dictionary=previous.duplicate(true) if previous.get("version")==1 else {"version":1,"best":{},"achievements":[]}
	if not p.get("best") is Dictionary: p.best={}
	if not p.get("achievements") is Array: p.achievements=[]
	var n: Dictionary={"waves":s.stats.wavesCleared,"turns":s.totalTurns,"hp":s.player.hp}
	var b: Dictionary=p.best.get(s.mode,{})
	if n.waves>0 and (b.is_empty() or n.waves>b.waves or (n.waves==b.waves and (n.turns<b.turns or (n.turns==b.turns and n.hp>b.hp)))): p.best[s.mode]=n
	var unlock: Array=[]
	if n.waves>0: unlock.append("first")
	if s.phase=="victory": unlock.append("victory")
	if s.stats.actions.get("burst",0)>=3: unlock.append("overdrive")
	if s.phase=="victory" and s.mode in ["expedition","rogue"]: unlock.append(s.mode)
	if s.mode=="endless" and n.waves>=10: unlock.append("endless")
	if not s.campaign.is_empty():
		if 3 in s.campaign.gear.values(): unlock.append("gear")
		if 2 in s.campaign.talents.values(): unlock.append("talent")
	for id in unlock:
		if not id in p.achievements: p.achievements.append(id)
	return p
