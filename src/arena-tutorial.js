(function(root){
'use strict';
const {Arena,W,H}=typeof module!=='undefined'?require('./arena-engine.js'):root.ArenaEngine;
const X=W/2,Y=H/2;
const LESSONS=Object.freeze([
 {title:'Flight controls',detail:'Hold D or Right Arrow to fly into the gold beacon. WASD / arrows, touch MOVE pad, or left gamepad stick move in all directions.'},
 {title:'Aim and fire',detail:'Point your mouse at the pink training drone and click or hold F. Touch AIM / FIRE or right stick + RT also work. Land a hit, not just a shot.'},
 {title:'Dash and evade',detail:'Move right and use Shift, touch Dash, or A/LB. Travel at least 70 units during the dash. The blue ring indicates brief invulnerability.'},
 {title:'EMP pulse',detail:'Use Space, touch EMP, or B/RB near the training drone. EMP damages nearby targets and removes hostile projectiles.'},
 {title:'Camera controls',detail:'Change the Camera selector to Aim lead, Dead zone or Overview. Smooth follow is the starting camera.'},
 {title:'Live combat',detail:'Defeat the moving scout using your movement, shots, dash or EMP. Retry if your hull runs out.'},
 {title:'Upgrade your ship',detail:'Choose one of the three real upgrade cards. Upgrades carry between mission waves.'}
]);
function drone(x,y,hp,speed=0){return {x,y,hp,maxHp:hp,speed,r:15,type:'scout',vx:0,vy:0,fire:1,tell:0,pattern:0,angle:0,state:'patrol'};}
class Tutorial{
 constructor(){this.game=new Arena(179);this.index=0;this.completed=false;this.setup(0);}
 get lesson(){return LESSONS[this.index]||null;}
 get marker(){return this.index===0?{x:X+180,y:Y,r:34}:null;}
 setup(index){this.index=index;this.completed=false;const g=this.game;g.reset(179);g.walls=[];g.enemies=[];g.practiceIdle=[0,2,4].includes(index);g.navTime=0;g.p.x=X;g.p.y=Y;this.dashOrigin=null;
  if(index===1)g.enemies=[drone(X+180,Y,18)];
  if(index===3)g.enemies=[drone(X+110,Y,35)];
  if(index===5)g.enemies=[drone(X+250,Y,28,145)];
  if(index===6){g.enemies=[];g.phase='reward';g.kills=1;}
 }
 retry(){if(this.completed)return false;this.setup(this.index);return true;}
 next(){this.setup(this.index+1);}
 advance(dt,input={}){if(this.completed||this.index===6||this.game.phase!=='combat')return;const index=this.index,g=this.game;
  // Restrict exercises to the intended mechanic; the live fight enables everything.
  const controls={...input,fire:index===1||index===5?input.fire:false,dash:index===2||index===5?input.dash:false,pulse:index===3||index===5?input.pulse:false};
  if(index===1||index===3||index===4)controls.x=controls.y=0;
  g.advance(dt,controls);
  if(index===0&&Math.hypot(g.p.x-(X+180),g.p.y-Y)<=34)this.next();
  else if(index===1&&g.hits>0)this.next();
  else if(index===2){const event=g.events.find(e=>e.type==='dash');if(event&&!this.dashOrigin)this.dashOrigin={x:event.x,y:event.y};if(this.dashOrigin&&Math.hypot(g.p.x-this.dashOrigin.x,g.p.y-this.dashOrigin.y)>=70)this.next();else if(this.dashOrigin&&g.p.dashLeft===0)this.dashOrigin=null;}
  else if(index===3&&g.kills>0&&g.p.pulse>0)this.next();
  else if(index===5&&g.phase==='reward')this.index=6;
 }
 cameraChanged(mode){if(this.index===4&&['lead','deadzone','overview'].includes(mode)){this.next();return true;}return false;}
 choose(id){if(this.index!==6||this.completed||!this.game.choose(id))return false;this.completed=true;this.game.bullets.clear();this.game.enemies=[];return true;}
}
const api={Tutorial,LESSONS};if(typeof module!=='undefined')module.exports=api;else root.ArenaTutorial=api;
})(globalThis);
