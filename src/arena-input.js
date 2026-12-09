(function(root){'use strict';
function stick(x,y,dead=.18){x=Number.isFinite(x)?x:0;y=Number.isFinite(y)?y:0;const d=Math.hypot(x,y);if(d<=dead)return [0,0];const strength=Math.min(1,(d-dead)/(1-dead));return [x/d*strength,y/d*strength];}
function gamepad(p,previous={}){if(!p||p.mapping!=='standard')return {x:0,y:0,ax:0,ay:0,fire:false,dash:false,pulse:false,pause:false,held:{}};const [x,y]=stick(p.axes?.[0],p.axes?.[1]),[ax,ay]=stick(p.axes?.[2],p.axes?.[3]);const pressed=i=>!!p.buttons?.[i]?.pressed,held={dash:pressed(0)||pressed(4),pulse:pressed(1)||pressed(5),pause:pressed(9),up:pressed(12),down:pressed(13),select:pressed(0),back:pressed(1)};return {x,y,ax,ay,fire:pressed(7)||pressed(2),dash:held.dash&&!previous.dash,pulse:held.pulse&&!previous.pulse,pause:held.pause&&!previous.pause,up:held.up&&!previous.up,down:held.down&&!previous.down,select:held.select&&!previous.select,back:held.back&&!previous.back,held};}
function merge(x,y,tx,ty,gx,gy){const a=x||y?[x,y]:tx||ty?[tx,ty]:[gx,gy];const d=Math.max(1,Math.hypot(...a));return a.map(v=>v/d);}
const api={stick,gamepad,merge};if(typeof module!=='undefined')module.exports=api;else root.ArenaInput=api;
})(globalThis);
