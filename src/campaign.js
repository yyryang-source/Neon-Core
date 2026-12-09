(function(root){
  const isRun=mode=>mode==='rogue'||mode==='endless';
  const validSeed=n=>Number.isSafeInteger(n)&&n>=0&&n<=0xffffffff;
  // Stateless keyed randomness: previews and rejected commands never consume RNG.
  function roll(seed,wave,salt){let x=(seed^Math.imul(wave+1,0x9e3779b1)^Math.imul(salt+1,0x85ebca6b))>>>0;x=Math.imul(x^(x>>>16),0x7feb352d);x=Math.imul(x^(x>>>15),0x846ca68b);return (x^(x>>>16))>>>0;}
  const pool=[['drone','Scout drone',15],['warden','Aegis warden',24],['sentinel','Sentinel',23],['reaver','Void reaver',28]];
  function encounter(seed,wave,branch='neutral'){
    const boss=(wave+1)%7===0;const [kind,name,base]=wave===0?pool[0]:boss?['titan','Core titan',40]:pool[roll(seed,wave,0)%pool.length];
    const tier=Math.min(20,Math.floor(wave/3));const hp=base+Math.min(80,tier*4)+(branch==='danger'?5:0);
    return {kind,name,hp,maxHp:hp,weaken:0,armor:branch==='danger'?3:0,bonusDamage:Math.min(12,tier)+(branch==='danger'?1:0)};
  }
  const eventType=(seed,wave)=>roll(seed,wave,5)%2?'relay':'convoy';
  const start=seed=>({seed,branch:'neutral',gear:{weapon:0,plating:0},talents:{offense:0,defense:0,utility:0},events:[]});
  const rarity=n=>['None','Common','Rare','Epic'][n];
  const clamp=(n,m)=>Math.max(0,Math.min(n,m));
  function options(s){
    if(s.wave===0)throw Error('First reward is a module');
    const c=s.campaign,p=s.player;
    const option=(label,detail,apply)=>({label,detail,apply});
    if(s.wave%3===2){
      if(eventType(c.seed,s.wave)==='relay')return {
        rescue:option('Reboot relay','Restore 9 hull and 2 energy; reduce next sector damage.',n=>{n.player.hp=clamp(n.player.hp+9,n.player.maxHp);n.player.energy=clamp(n.player.energy+2,n.player.maxEnergy);n.campaign.branch='safe';n.campaign.events.push('rescue');}),
        salvage:option('Raid cache','Upgrade weapon; refill energy; lose 5 hull; reinforced next hostile.',n=>{n.player.energy=n.player.maxEnergy;n.player.hp=Math.max(1,n.player.hp-5);n.campaign.branch='danger';n.campaign.events.push('salvage');n.campaign.gear.weapon=Math.min(3,n.campaign.gear.weapon+1);}),
        bypass:option('Decode beacon','Restore 3 hull, gain 2 focus; normal next encounter.',n=>{n.player.hp=clamp(n.player.hp+3,n.player.maxHp);n.player.focus=clamp(n.player.focus+2,3);n.campaign.events.push('bypass');})
      };
      return {
        rescue:option('Rescue convoy','Restore 14 hull; next sector is safer (−2 incoming damage).',n=>{n.player.hp=clamp(n.player.hp+14,n.player.maxHp);n.campaign.branch='safe';n.campaign.events.push('rescue');}),
        salvage:option('Salvage wreck','Refill energy; take 5 hull damage (minimum 1); next sector has tougher enemies.',n=>{n.player.energy=n.player.maxEnergy;n.player.hp=Math.max(1,n.player.hp-5);n.campaign.branch='danger';n.campaign.events.push('salvage');n.campaign.gear.weapon=Math.min(3,n.campaign.gear.weapon+1);}),
        bypass:option('Bypass signal','Restore 6 hull and 3 energy; normal next encounter.',n=>{n.player.hp=clamp(n.player.hp+6,n.player.maxHp);n.player.energy=clamp(n.player.energy+3,n.player.maxEnergy);n.campaign.branch='neutral';n.campaign.events.push('bypass');})
      };
    }
    const slot=roll(c.seed,s.wave,1)%2?'weapon':'plating';const strength=1+roll(c.seed,s.wave,2)%3;
    const level=Math.max(c.gear[slot],strength);const track=['offense','defense','utility'][roll(c.seed,s.wave,3)%3];const next=Math.min(2,c.talents[track]+1);
    const details={offense:'Each rank adds 1 damage to damaging actions.',defense:'Each rank mitigates 1 incoming damage.',utility:'Rank I adds 1 regeneration; rank II adds 1 focus on a lethal hit.'};
    return {
      equipment:option(`${rarity(level)} ${slot}`,level===c.gear[slot]?'No upgrade; repair 8 hull instead.':`Equip ${rarity(level)} ${slot}: ${slot==='weapon'?'+':'−'}${level} damage.`,n=>{if(level===n.campaign.gear[slot])n.player.hp=clamp(n.player.hp+8,n.player.maxHp);n.campaign.gear[slot]=level;}),
      talent:option(`${track} rank ${next}`,c.talents[track]===2?'Track maxed; restore 8 hull instead.':details[track],n=>{if(n.campaign.talents[track]===2)n.player.hp=clamp(n.player.hp+8,n.player.maxHp);n.campaign.talents[track]=next;}),
      service:option('Service station','Restore 12 hull and refill energy.',n=>{n.player.hp=clamp(n.player.hp+12,n.player.maxHp);n.player.energy=n.player.maxEnergy;})
    };
  }
  const api={isRun,validSeed,roll,encounter,start,rarity,options,eventType};if(typeof module!=='undefined')module.exports=api;else root.NeonCampaign=api;
})(globalThis);
