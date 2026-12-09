(function(root){
  const {actions,strategies,waves,rewards,modes,cap,expeditionWaves,modules,moduleAction,moduleRewards}=typeof module!=='undefined'?require('./actions.js'):root.NeonActions;
  const clone=s=>JSON.parse(JSON.stringify(s));
  function waveList(mode){return mode==='expedition'?expeditionWaves:waves;}
  function enemy(i,mode){const w=waveList(mode)[i];return {...w,maxHp:w.hp,weaken:0,...(mode==='expedition'?{armor:0}:{})};}
  function availableActions(s){return s.mode==='expedition'&&s.module?{...actions,module:{...moduleAction,label:modules[s.module].label.split(' / ')[1],detail:modules[s.module].detail+' Cooldown: 2 turns.'}}:actions;}
  function availableRewards(s){return s.mode==='expedition'&&s.wave===0?moduleRewards:rewards;}
  function intent(s){
    const base=strategies[s.enemy.kind](s);let i={...base};
    // Adapt only to committed history; never react to the action currently being previewed.
    if(['adaptive','expedition'].includes(s.mode)&&s.tactics.streak>=2&&i.type==='attack'){
      const last=s.tactics.last;
      if(last==='strike'||last==='pulse')i={...i,damage:i.damage+2,reason:'Counterfire: repeated attacks'};
      else if(last==='charge'||last==='repair')i={...i,drain:i.drain+1,reason:'Disruptor: repeated resource actions'};
      else if(last==='guard'&&s.enemy.hp<s.enemy.maxHp)i={type:'repair',amount:3,reason:'Rebuild: repeated guarding'};
    }
    return i.type==='attack'?{...i,damage:Math.ceil(i.damage*modes[s.mode].damageScale)}:i;
  }
  function log(s,msg){s.log.unshift(msg);s.log=s.log.slice(0,8);}
  function canAct(s,id){const a=availableActions(s);return s.phase==='combat'&&Object.hasOwn(a,id)&&s.player.energy>=a[id].cost&&s.player.focus>=(a[id].focus||0)&&(id!=='module'||s.cooldown===0);}
  // Pure transaction: the displayed preview and committed turn share the same resolver.
  function resolve(s,id){if(!canAct(s,id))return null;const next=clone(s),p=next.player,e=next.enemy,a=availableActions(s)[id],i=intent(s),oldEnemyHp=e.hp;
    next.history.push({kind:'action',id});next.tactics={last:id,streak:next.tactics.last===id?Math.min(2,next.tactics.streak+1):1};
    p.energy-=a.cost;log(next,a.apply(next));
    if(next.mode==='expedition'){
      if(id!=='module')next.cooldown=Math.max(0,next.cooldown-1);
      const absorbed=Math.min(e.armor,Math.max(0,oldEnemyHp-e.hp));e.hp+=absorbed;e.armor-=absorbed;
      if(absorbed)log(next,`Enemy armor absorbed ${absorbed} damage.`);
    }
    next.totalTurns++;next.stats.actions[id]=(next.stats.actions[id]||0)+1;
    if(e.hp<=0){e.hp=0;p.shield=0;e.weaken=0;next.phase=next.wave===waveList(next.mode).length-1?'victory':'reward';next.stats.wavesCleared++;log(next,next.phase==='victory'?'Core secured. Mission complete.':'Wave cleared. Select one upgrade.');return next;}
    if(i.type==='fortify'){e.armor=Math.min(12,e.armor+i.amount);log(next,`Enemy fortifies to ${e.armor} armor.`);}
    else if(i.type==='repair'){const old=e.hp;e.hp=cap(e.hp+i.amount,e.maxHp);log(next,`Enemy repairs ${e.hp-old} hull.`);}
    else{const incoming=Math.max(0,i.damage-e.weaken),blocked=Math.min(incoming,p.shield),damage=incoming-blocked;const hullBeforeHit=p.hp;p.hp=cap(p.hp-damage,p.maxHp);next.stats.damageTaken+=hullBeforeHit-p.hp;next.stats.blocked+=blocked;if(blocked>0)p.focus=cap(p.focus+1,3);p.energy=cap(p.energy-i.drain,p.maxEnergy);log(next,`Enemy: ${damage} hull damage, ${blocked} blocked${i.drain?`; ${i.drain} energy drain attempted`:''}.`);}
    p.shield=0;e.weaken=0;next.turn++;
    if(p.hp===0){next.phase='defeat';log(next,'Hull breached. Mission failed.');}else if(!i.jam)p.energy=cap(p.energy+1,p.maxEnergy);else log(next,'Jammed: energy regeneration disabled this turn.');
    return next;
  }
  class Game{
    constructor(mode='standard'){this.listeners=new Set();this.reset(mode);}
    reset(mode=this.state?.mode||'standard'){if(!Object.hasOwn(modes,mode))return false;const m=modes[mode];this.state={mode,phase:'combat',wave:0,turn:0,totalTurns:0,history:[],tactics:{last:null,streak:0},player:{hp:m.hp,maxHp:m.hp,energy:m.energy,maxEnergy:m.energy,focus:0,shield:0},enemy:enemy(0,mode),...(mode==='expedition'?{module:null,cooldown:0}:{}),stats:{actions:{},damageTaken:0,blocked:0,wavesCleared:0,rewards:[]},log:['Incoming scout drone. Read its intent before acting.']};this.emit();return true;}
    subscribe(fn){this.listeners.add(fn);return()=>this.listeners.delete(fn);}
    emit(){for(const fn of this.listeners)fn(this.snapshot());}
    snapshot(){return clone(this.state);}
    exportReplay(){return {version:this.state.mode==='expedition'?4:3,mode:this.state.mode,commands:clone(this.state.history)};}
    loadReplay(record){let restored;try{restored=replay(record);}catch{return false;}this.state=restored.snapshot();this.emit();return true;}
    intent(){return intent(this.state);}
    actionOptions(){return availableActions(this.state);}
    rewardOptions(){return availableRewards(this.state);}
    waveCount(){return waveList(this.state.mode).length;}
    canAct(id){return canAct(this.state,id);}
    preview(id){const next=resolve(this.state,id);if(!next)return null;const {player,enemy,phase}=next;return {hp:player.hp,energy:player.energy,focus:player.focus,enemyHp:enemy.hp,phase};}
    act(id){const next=resolve(this.state,id);if(!next)return false;this.state=next;this.emit();return true;}
    choose(id){const s=this.state;const options=availableRewards(s);if(s.phase!=='reward'||!Object.hasOwn(options,id))return false;const next=clone(s);options[id].apply(s.mode==='expedition'&&s.wave===0?next:next.player);next.stats.rewards.push(id);next.history.push({kind:'reward',id});next.tactics={last:null,streak:0};next.wave++;next.turn=0;next.enemy=enemy(next.wave,next.mode);next.phase='combat';log(next,`${options[id].label} applied. ${next.enemy.name} incoming.`);this.state=next;this.emit();return true;}
  }
  function replay(record){
    if(!record||![3,4].includes(record.version)||(record.mode==='expedition')!==(record.version===4)||!Object.hasOwn(modes,record.mode)||!Array.isArray(record.commands)||record.commands.length>10000)throw Error('Invalid replay format');
    const g=new Game(record.mode);
    for(const c of record.commands){if(!c||typeof c.id!=='string'||!(c.kind==='action'?g.act(c.id):c.kind==='reward'?g.choose(c.id):false))throw Error('Illegal replay command');}
    return g;
  }
  if(typeof module!=='undefined')module.exports={Game,resolve,intent,replay};else root.NeonGame=Game;
})(globalThis);
