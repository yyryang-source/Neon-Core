(function(root){'use strict';
const {Arena,WEAPONS,ARMORS,TYPES,W,H,blocked}=typeof module!=='undefined'?require('./arena-engine.js'):root.ArenaEngine;
const KEY='neon.arena.checkpoint.v1',PREF='neon.arena.loadout.v1',RECORD='neon.arena.records.v1';
const int=(v,a,b)=>Number.isInteger(v)&&v>=a&&v<=b, num=(v,a,b)=>Number.isFinite(v)&&v>=a&&v<=b, copy=x=>JSON.parse(JSON.stringify(x));
function loadout(x){return {weapon:Object.hasOwn(WEAPONS,x?.weapon)?x.weapon:'rail',armor:Object.hasOwn(ARMORS,x?.armor)?x.armor:'standard',music:x?.music===true};}
function read(storage,key){try{return JSON.parse(storage.getItem(key));}catch{return null;}}
function write(storage,key,data){try{storage.setItem(key,JSON.stringify(data));return true;}catch{return false;}}
function capture(g,mission){if(g.phase!=='combat'||g.practiceIdle||g.bullets.count||g.wave<1||g.wave>5)return null;return {version:1,mission,seed:g.seed,wave:g.wave,rng:g.rng.state(),p:copy(g.p),enemies:copy(g.enemies),time:g.time,kills:g.kills,shots:g.shots,hits:g.hits};}
const starts={campaign:1,warden:2,assault:3,siege:4,titan:5};
function restore(s){try{if(s?.version!==1||!Object.hasOwn(starts,s.mission)||!int(s.seed,0,4294967295)||!int(s.rng,0,4294967295)||!int(s.wave,starts[s.mission],5)||!num(s.time,0,1e7)||!int(s.kills,0,23)||!int(s.shots,0,1e7)||!int(s.hits,0,s.shots))return null;
const g=new Arena(s.seed),p=s.p;if(!p||!Object.hasOwn(WEAPONS,p.weapon)||!Object.hasOwn(ARMORS,p.armor)||!int(p.weaponRank,0,2)||!int(p.armorRank,0,2)||!num(p.hp,1,220)||!num(p.maxHp,p.hp,220)||!num(p.speed,245,510)||!num(p.damage,18,46)||!num(p.dashMax,.55,1.15)||p.r!==19||!num(p.x,19,W-19)||!num(p.y,19,H-19)||blocked(p.x,p.y,p.r,g.walls))return null;
const numeric={vx:1000,vy:1000,dx:1,dy:1,angle:Math.PI,dash:2,dashLeft:.16,fire:.34,inv:.48,pulse:4};for(const [k,m] of Object.entries(numeric))if(!num(p[k],['vx','vy','dx','dy','angle'].includes(k)?-m:0,m))return null;
const count=s.wave===5?1:3+s.wave;if(!Array.isArray(s.enemies)||s.enemies.length!==count)return null;
const enemies=[];for(let i=0;i<count;i++){const e=s.enemies[i],type=s.wave===5?'boss':s.wave===1?'scout':['scout','hunter','gunner'][(i+s.wave)%3],t=TYPES[type];if(!e||e.type!==type||e.hp!==t.hp||e.maxHp!==t.hp||e.r!==t.r||e.speed!==t.speed||!num(e.x,e.r,W-e.r)||!num(e.y,e.r,H-e.r)||blocked(e.x,e.y,e.r,g.walls)||Math.hypot(e.x-p.x,e.y-p.y)<=420||enemies.some(o=>Math.hypot(o.x-e.x,o.y-e.y)<o.r+e.r+20))return null;enemies.push({...t,type,x:e.x,y:e.y,maxHp:t.hp,vx:0,vy:0,fire:.7+i*.13,tell:0,pattern:0,angle:0,state:'patrol'});}
const safe={r:19,weapon:p.weapon,armor:p.armor,weaponRank:p.weaponRank,armorRank:p.armorRank};for(const k of ['x','y','hp','maxHp','speed','damage','dashMax',...Object.keys(numeric)])safe[k]=p[k];Object.assign(g,{wave:s.wave,p:safe,enemies,time:s.time,kills:s.kills,shots:s.shots,hits:s.hits,navTime:0,flow:null,acc:0,events:[]});g.rng.restore(s.rng);return {game:g,mission:s.mission};}catch{return null;}}
function save(storage,g,mission){const s=capture(g,mission);return !!s&&!!restore(s)&&write(storage,KEY,s);}
function resume(storage){return restore(read(storage,KEY));}
function clear(storage){return write(storage,KEY,null);}
function record(storage,r){const old=read(storage,RECORD),valid=old&&typeof old==='object'&&int(old.victories,0,1e7)&&int(old.bestKills,0,23)?old:{victories:0,bestKills:0};return write(storage,RECORD,{victories:valid.victories+(r.outcome==='Victory'?1:0),bestKills:Math.max(valid.bestKills,r.kills)});}
const api={KEY,PREF,RECORD,loadout,read,write,capture,restore,save,resume,clear,record};if(typeof module!=='undefined')module.exports=api;else root.ArenaPersistence=api;
})(globalThis);
