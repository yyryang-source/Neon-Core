(function(root){
  const cap=(v,max)=>Math.max(0,Math.min(v,max));
  const actions=Object.freeze({
    strike:{label:'Strike',cost:2,detail:'5 damage; build 1 focus.',apply:s=>{s.enemy.hp-=5;s.player.focus=cap(s.player.focus+1,3);return 'Strike: 5 damage; +1 focus.';}},
    pulse:{label:'Pulse',cost:4,detail:'9 damage; reduce incoming attack by 3.',apply:s=>{s.enemy.hp-=9;s.enemy.weaken=3;return 'Pulse: 9 damage; disruption.';}},
    guard:{label:'Guard',cost:1,detail:'Block up to 7 damage; gain focus if hit.',apply:s=>{s.player.shield=7;return 'Guard: 7 shield.';}},
    charge:{label:'Charge',cost:0,detail:'Restore 3 energy; no protection.',apply:s=>{s.player.energy=cap(s.player.energy+3,s.player.maxEnergy);return 'Charge: energy restored.';}},
    repair:{label:'Repair',cost:3,detail:'Restore up to 6 hull.',apply:s=>{s.player.hp=cap(s.player.hp+6,s.player.maxHp);return 'Repair: hull restored.';}},
    burst:{label:'Overdrive',cost:2,focus:3,detail:'14 damage; consumes 3 focus.',apply:s=>{s.player.focus-=3;s.enemy.hp-=14;return 'Overdrive: 14 damage.';}}
  });
  const hit=(damage,drain=0)=>({type:'attack',damage,drain});
  const strategies=Object.freeze({
    drone:s=>[hit(3),hit(5),hit(2)][s.turn%3],
    sentinel:s=>[hit(5),hit(8),{type:'repair',amount:4},hit(3,2)][s.turn%4],
    warden:s=>[{type:'fortify',amount:6},hit(8),hit(5,1)][s.turn%3],
    reaver:s=>[{...hit(5,1),jam:true},hit(9),{type:'repair',amount:4}][s.turn%3],
    titan:s=>s.enemy.hp<=s.enemy.maxHp/2?[hit(8),hit(12),hit(5,2)][s.turn%3]:[hit(6),hit(10),{type:'repair',amount:5},hit(4,2)][s.turn%4]
  });
  const waves=Object.freeze([{name:'Scout drone',kind:'drone',hp:15},{name:'Sentinel',kind:'sentinel',hp:23},{name:'Core titan',kind:'titan',hp:32}]);
  const rewards=Object.freeze({hull:{label:'Patch hull',detail:'Restore 10 hull and 2 energy.',apply:p=>{p.hp=cap(p.hp+10,p.maxHp);p.energy=cap(p.energy+2,p.maxEnergy);}},battery:{label:'Battery upgrade',detail:'Increase maximum energy by 2; refill.',apply:p=>{p.maxEnergy+=2;p.energy=p.maxEnergy;}},armor:{label:'Reinforce',detail:'Increase maximum hull by 5; restore 5.',apply:p=>{p.maxHp+=5;p.hp+=5;}}});
  const modes=Object.freeze({standard:{label:'Standard',hp:36,energy:7,damageScale:1},expert:{label:'Expert',hp:30,energy:6,damageScale:1.2},training:{label:'Training',hp:44,energy:8,damageScale:.8},adaptive:{label:'Adaptive',hp:42,energy:8,damageScale:1},expedition:{label:'Expedition',hp:60,energy:9,damageScale:1},rogue:{label:'Rogue Sector',hp:70,energy:10,damageScale:1},endless:{label:'Endless',hp:70,energy:10,damageScale:1}});
  const expeditionWaves=Object.freeze([waves[0],{name:'Aegis warden',kind:'warden',hp:24},waves[1],{name:'Void reaver',kind:'reaver',hp:28},{...waves[2],hp:40}]);
  const modules=Object.freeze({
    assault:{label:'Assault / Rail Lance',detail:'Deal 13 damage and build 1 focus.',apply:s=>{s.enemy.hp-=13;s.player.focus=cap(s.player.focus+1,3);}},
    engineer:{label:'Engineer / Nanite Surge',detail:'Restore 8 hull and 3 energy; deal 3 damage.',apply:s=>{const p=s.player;p.hp=cap(p.hp+8,p.maxHp);p.energy=cap(p.energy+3,p.maxEnergy);s.enemy.hp-=3;}},
    bulwark:{label:'Bulwark / Reflector',detail:'Block 12 damage and deal 6 damage.',apply:s=>{s.player.shield=12;s.enemy.hp-=6;}}
  });
  const moduleAction={label:'Module',cost:2,detail:'Activate your installed module; cooldown: 2 turns.',apply:s=>{const m=modules[s.module];m.apply(s);s.cooldown=2;return m.label+' activated.';}};
  const moduleRewards=Object.freeze(Object.fromEntries(Object.entries(modules).map(([id,m])=>[id,{label:m.label,detail:m.detail+' Installs a reusable active skill.',apply:s=>{s.module=id;s.cooldown=0;}}])));
  const api={actions,strategies,waves,rewards,modes,cap,expeditionWaves,modules,moduleAction,moduleRewards};if(typeof module!=='undefined')module.exports=api;else root.NeonActions=api;
})(globalThis);
