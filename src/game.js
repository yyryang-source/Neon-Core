(function(root){
  const {actions,strategies,waves,rewards,modes,cap}=typeof module!=='undefined'?require('./actions.js'):root.NeonActions;
  const clone=s=>JSON.parse(JSON.stringify(s));
  function enemy(i){const w=waves[i];return {...w,maxHp:w.hp,weaken:0};}
  function intent(s){const i=strategies[s.enemy.kind](s);return i.type==='attack'?{...i,damage:Math.ceil(i.damage*modes[s.mode].damageScale)}:{...i};}
  function log(s,msg){s.log.unshift(msg);s.log=s.log.slice(0,8);}
  function canAct(s,id){return s.phase==='combat'&&Object.hasOwn(actions,id)&&s.player.energy>=actions[id].cost&&s.player.focus>=(actions[id].focus||0);}
  // Pure transaction: the displayed preview and committed turn share the same resolver.
  function resolve(s,id){if(!canAct(s,id))return null;const next=clone(s),p=next.player,e=next.enemy,a=actions[id],i=intent(s);
    p.energy-=a.cost;log(next,a.apply(next));next.totalTurns++;next.stats.actions[id]=(next.stats.actions[id]||0)+1;
    if(e.hp<=0){e.hp=0;p.shield=0;e.weaken=0;next.phase=next.wave===waves.length-1?'victory':'reward';next.stats.wavesCleared++;log(next,next.phase==='victory'?'Core secured. Mission complete.':'Wave cleared. Select one upgrade.');return next;}
    if(i.type==='repair'){const old=e.hp;e.hp=cap(e.hp+i.amount,e.maxHp);log(next,`Enemy repairs ${e.hp-old} hull.`);}
    else{const incoming=Math.max(0,i.damage-e.weaken),blocked=Math.min(incoming,p.shield),damage=incoming-blocked;const hullBeforeHit=p.hp;p.hp=cap(p.hp-damage,p.maxHp);next.stats.damageTaken+=hullBeforeHit-p.hp;next.stats.blocked+=blocked;if(blocked>0)p.focus=cap(p.focus+1,3);p.energy=cap(p.energy-i.drain,p.maxEnergy);log(next,`Enemy: ${damage} hull damage, ${blocked} blocked${i.drain?`; ${i.drain} energy drain attempted`:''}.`);}
    p.shield=0;e.weaken=0;next.turn++;
    if(p.hp===0){next.phase='defeat';log(next,'Hull breached. Mission failed.');}else p.energy=cap(p.energy+1,p.maxEnergy);
    return next;
  }
  class Game{
    constructor(mode='standard'){this.listeners=new Set();this.reset(mode);}
    reset(mode=this.state?.mode||'standard'){if(!Object.hasOwn(modes,mode))return false;const m=modes[mode];this.state={mode,phase:'combat',wave:0,turn:0,totalTurns:0,player:{hp:m.hp,maxHp:m.hp,energy:m.energy,maxEnergy:m.energy,focus:0,shield:0},enemy:enemy(0),stats:{actions:{},damageTaken:0,blocked:0,wavesCleared:0,rewards:[]},log:['Incoming scout drone. Read its intent before acting.']};this.emit();return true;}
    subscribe(fn){this.listeners.add(fn);return()=>this.listeners.delete(fn);}
    emit(){for(const fn of this.listeners)fn(this.snapshot());}
    snapshot(){return clone(this.state);}
    intent(){return intent(this.state);}
    canAct(id){return canAct(this.state,id);}
    preview(id){const next=resolve(this.state,id);if(!next)return null;const {player,enemy,phase}=next;return {hp:player.hp,energy:player.energy,focus:player.focus,enemyHp:enemy.hp,phase};}
    act(id){const next=resolve(this.state,id);if(!next)return false;this.state=next;this.emit();return true;}
    choose(id){const s=this.state;if(s.phase!=='reward'||!Object.hasOwn(rewards,id))return false;const next=clone(s);rewards[id].apply(next.player);next.stats.rewards.push(id);next.wave++;next.turn=0;next.enemy=enemy(next.wave);next.phase='combat';log(next,`${rewards[id].label} applied. ${next.enemy.name} incoming.`);this.state=next;this.emit();return true;}
  }
  if(typeof module!=='undefined')module.exports={Game,resolve,intent};else root.NeonGame=Game;
})(globalThis);
