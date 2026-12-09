(function(root){
  const key='neon-core.profile.v1';
  const modes=['training','standard','expert','adaptive','expedition','rogue','endless'];
  const labels={first:'First contact — clear a wave',victory:'Core secured — win a mission',overdrive:'Overcharged — use Overdrive three times',expedition:'Explorer — finish Expedition',rogue:'Pathfinder — finish Rogue Sector',endless:'Survivor — clear ten Endless waves',gear:'Arsenal — equip Epic gear',talent:'Specialist — reach rank II'};
  const empty=()=>({version:1,best:{},achievements:[]});
  function normalize(x){const p=empty();if(x?.version!==1)return p;for(const mode of modes){const b=x.best?.[mode];if(b&&Number.isSafeInteger(b.waves)&&b.waves>=0&&Number.isSafeInteger(b.turns)&&b.turns>=0&&Number.isSafeInteger(b.hp)&&b.hp>=0)p.best[mode]={waves:b.waves,turns:b.turns,hp:b.hp};}if(Array.isArray(x.achievements))p.achievements=Object.keys(labels).filter(k=>x.achievements.includes(k));return p;}
  function update(old,s){const p=normalize(old),b=p.best[s.mode],n={waves:s.stats.wavesCleared,turns:s.totalTurns,hp:s.player.hp};if(n.waves>0&&(!b||n.waves>b.waves||(n.waves===b.waves&&(n.turns<b.turns||(n.turns===b.turns&&n.hp>b.hp)))))p.best[s.mode]=n;
    const unlock=[];if(n.waves>0)unlock.push('first');if(s.phase==='victory')unlock.push('victory');if((s.stats.actions.burst||0)>=3)unlock.push('overdrive');if(s.phase==='victory'&&s.mode==='expedition')unlock.push('expedition');if(s.phase==='victory'&&s.mode==='rogue')unlock.push('rogue');if(s.mode==='endless'&&n.waves>=10)unlock.push('endless');if(s.campaign&&Object.values(s.campaign.gear).includes(3))unlock.push('gear');if(s.campaign&&Object.values(s.campaign.talents).includes(2))unlock.push('talent');p.achievements=Object.keys(labels).filter(k=>p.achievements.includes(k)||unlock.includes(k));return p;
  }
  function load(storage){try{return normalize(JSON.parse(storage.getItem(key)));}catch{return empty();}}
  function save(storage,p){try{storage.setItem(key,JSON.stringify(normalize(p)));return true;}catch{return false;}}
  const api={key,labels,empty,normalize,update,load,save};if(typeof module!=='undefined')module.exports=api;else root.NeonProfile=api;
})(globalThis);
