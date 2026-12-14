'use strict';
const dayOf = ms => new Date(ms).toISOString().slice(0,10);
const levels = xp => Math.floor(xp / 100) + 1;
function check(ok, message) {
  if (!ok) throw Error(message);
}
function target(history, level) {
  const valid = history.filter(n=>Number.isInteger(n) && n>=1 && n<=30000);
  if(valid.length !== history.length || valid.length<3)
    return {goal:500, reason:'Low confidence • missing or unusual activity. Optional starter quest.'};
  const sorted = [...valid].sort((a,b)=>a-b);
  const median = sorted[Math.floor((sorted.length-1)/2)];
  const tired = valid.at(-1) < median*0.6 || valid.at(-1)>median*1.6;
  const ratio = tired ? 0.65 : Math.min(1.05,0.9+0.025*(level-1));
  const goal = Math.max(100,Math.min(8000,Math.floor(median*ratio/50)*50));
  return {goal, reason: (tired?'Lighter day':'Steady pace')+' • '+Math.round(ratio*100)+'% of '+median+' median steps, rounded and bounded.'};
}
function fresh() {
  return {name:'',role:'Scout',xp:0,level:1,power:5,bag:{},guild:'',history:[],day:'',wins:0,steps:0,claimed:false,goal:500,reason:'',avatar:false};
}
function rollover(p, day) {
  if(p.run && p.run.roster!==12){p.run=null;p.attempt=0;p.seq=(p.seq||0)+1;}
  if(p.day===day)return;
  if(p.day && p.steps>0)p.history.push({day:p.day,n:p.steps});
  p.history=p.history.filter(e=>Date.parse(day)-Date.parse(e.day)<=7*86400000).slice(-7);
  Object.assign(p,{day,steps:0,wins:0,run:null,seq:0,attempt:0,claimed:false,reading:null,points:0},
    target(p.history.map(e=>e.n),p.level));
}
function earn(p,xp,item) {
  p.xp+=xp;
  p.level=levels(p.xp);
  p.power=4+p.level;
  p.bag[item]=(p.bag[item]||0)+1;
}
function play(p,a,now) {
  const day=dayOf(now);
  rollover(p,day);
  if(a.kind==='refresh')return 'Journey synced';
  if(a.kind==='hero'){
    check(typeof a.name==='string' && /^[a-zA-Z0-9 _-]{3,18}$/.test(a.name.trim()),'Use 3–18 letters, digits, spaces, _ or -');
    check(['Scout','Mage','Keeper'].includes(a.role),'Unknown class');
    p.name=a.name.trim();p.role=a.role;
    return 'Hero saved';
  }
  check(p.name,'Create a hero first');
  check(a.day===day,'New UTC day. Refresh first.');
  switch(a.kind){
    case 'avatar': p.avatar=true;return 'Portrait saved';
    case 'steps': {
      const {raw,at,boot}=a, prev=p.reading;
      check(Number.isSafeInteger(raw)&&raw>=0&&raw<=100000000 && Number.isSafeInteger(at)&&dayOf(at)===day && at<=now+5000 && at>=now-120000 && Number.isInteger(boot)&&boot>=0,'Stale or invalid reading');
      if(prev && at<=prev.at)return 'Old reading ignored';
      if(prev && boot<prev.boot)return 'Previous boot ignored';
      if(!prev || boot!==prev.boot){
        p.reading={raw,at,boot};return 'Counter connected. Walk to begin.';
      }
      if(raw<=prev.raw)return 'Duplicate or lower count ignored';
      const delta=raw-prev.raw;
      check(delta<=Math.floor((at-prev.at)/1000*4)+5,'Unusual pace. Wait for a new reading.');
      p.reading={raw,at,boot};
      p.steps=Math.min(30000,p.steps+delta);
      return 'Activity synced';
    }
    case 'battle': return require('./run')(p,a,earn);
    case 'claim':
      check(!p.claimed && p.steps>=p.goal,'Quest incomplete or already claimed');
      p.claimed=true;earn(p,75,'Dawn key');return '+75 XP • Dawn key';
    case 'create':case 'join':
      check(!p.guild && /^[A-Z0-9]{4,12}$/.test(a.code)&&typeof a.code==='string','Choose a unique 4–12 character guild code');
      p.guild=a.code;return 'Guild joined';
    default:throw Error('Unknown action');
  }
}
// One score per member per UTC day. The reward is personal and atomic.
function contribute(p,board,uid){
  const points=Math.min(100,Math.floor(p.steps/50));
  const prior=board.find(e=>e.uid===uid);
  if(prior)Object.assign(prior,{points,name:p.name});
  else {check(board.length<50,'Guild full');board.push({uid,points,name:p.name});}
  if(points>=20 && p.bonusDay!==p.day){
    earn(p,30,'Guild seal');p.bonusDay=p.day;
  }
  board.sort((a,b)=>b.points-a.points||a.name.localeCompare(b.name));
  return board.reduce((sum,m)=>sum+m.points,0);
}
module.exports={dayOf,fresh,play,target,contribute};
