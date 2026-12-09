(function(root){'use strict';
const CAMERAS=['lead','follow','deadzone','overview'];
const DEFAULTS={camera:'lead',sound:false,motion:true};
const MISSIONS=[{id:'campaign',wave:1,title:'Full operation',detail:'Five waves · complete campaign'},{id:'warden',wave:2,title:'Mixed squad drill',detail:'Wave 2 · hunters and gunners'},{id:'assault',wave:3,title:'Assault drill',detail:'Wave 3 · six hostiles'},{id:'siege',wave:4,title:'Siege drill',detail:'Wave 4 · seven hostiles'},{id:'titan',wave:5,title:'Titan showdown',detail:'Wave 5 · final boss'}];
function normalizeSettings(value){const v=value&&typeof value==='object'?value:{};return {camera:CAMERAS.includes(v.camera)?v.camera:DEFAULTS.camera,sound:typeof v.sound==='boolean'?v.sound:false,motion:typeof v.motion==='boolean'?v.motion:true};}
function loadSettings(storage){try{return normalizeSettings(JSON.parse(storage.getItem('neon.arena.settings.v1')));}catch{return normalizeSettings(null);}}
function saveSettings(storage,value){try{storage.setItem('neon.arena.settings.v1',JSON.stringify(normalizeSettings(value)));return true;}catch{return false;}}
function parseSeed(value){if(typeof value==='string'&&!/^\d+$/.test(value.trim()))return 179;const n=Number(value);return Number.isInteger(n)&&n>=0&&n<=4294967295?n:179;}
class MenuState{
 constructor(){this.screen='home';this.returnScreen='home';this.confirmReturn='pause';this.mission='campaign';}
 select(id){if(!MISSIONS.some(m=>m.id===id))return false;this.mission=id;return true;}
 get selected(){return MISSIONS.find(m=>m.id===this.mission);}
 launch(){this.screen='play';}
 home(){this.screen='home';}
 pause(){if(this.screen==='play')this.screen='pause';}
 resume(){if(this.screen==='pause')this.screen='play';}
 open(screen){if(!['settings','missions','controls','loadout'].includes(screen)||!['home','pause'].includes(this.screen))return false;this.returnScreen=this.screen;this.screen=screen;return true;}
 back(){if(['settings','missions','controls','loadout'].includes(this.screen))this.screen=this.returnScreen;else if(this.screen==='confirm')this.screen=this.confirmReturn;}
 confirm(){if(!['play','pause'].includes(this.screen))return false;this.confirmReturn=this.screen==='play'?'pause':this.screen;this.screen='confirm';return true;}
 get frozen(){return this.screen!=='play';}
}
function result(game,mission){return {outcome:game.phase==='victory'?'Victory':'Defeat',mission:mission.title,seed:game.seed,waves:Math.max(0,game.wave-mission.wave+(game.phase==='victory'?1:0)),kills:game.kills,seconds:Math.floor(game.time),accuracy:game.shots?Math.round(game.hits/game.shots*100):0,hull:Math.max(0,Math.ceil(game.p.hp)),maxHull:game.p.maxHp};}
const api={CAMERAS,DEFAULTS,MISSIONS,MenuState,normalizeSettings,loadSettings,saveSettings,parseSeed,result};if(typeof module!=='undefined')module.exports=api;else root.ArenaMenu=api;
})(globalThis);
