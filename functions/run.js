'use strict';
// All state transitions are inside turn's Firestore transaction.
const names=["Chimchar", "Piplup", "Turtwig", "Larvitar", "Hisuian Zoroark", "Chandelure", "Garchomp", "Regirock", "Jirachi", "Heatran", "Rayquaza", "Eternatus"];
const types=["Fire", "Water", "Grass", "Rock / Ground", "Normal / Ghost", "Ghost / Fire", "Dragon / Ground", "Rock", "Steel / Psychic", "Fire / Steel", "Dragon / Flying", "Poison / Dragon"];
const paths=[[3, 4, 7, 9, 11], [5, 6, 8, 10, 11]];
const edges=[[4, 8], [3, 5, 7, 9], [3, 7], [4, 5, 8, 9], [7, 8], [6, 8], [8, 10, 11], [9, 10], [10, 11], [11], [11], []];
const zoom=[1.75, 2.16, 1.9, 1.28, 0.96, 1.25, 1.14, 1.16, 1.57, 1.08, 1, 1];

function battle(p,a,award) {
  const requireMove=(ok,msg)=>{if(!ok)throw Error(msg);};
  requireMove(a.index===p.wins && a.seq===(p.seq||0),'Stale turn. Refresh the trail.');
  requireMove(p.wins<10,'Daily limit reached');
  const r=p.run;
  const next=msg=>{p.seq=a.seq+1;return msg;};
  if(!r||r.over){
    requireMove(a.move==='start'&&[0,1,2].includes(a.pick),'Choose a starter');
    const seed=(p.attempt||0)%2;
    p.attempt=seed+1;
    p.run={roster:12,wave:1,seed,team:[a.pick],lead:a.pick,hp:28,enemy:paths[seed][0],left:8,charge:0,boost:0,camp:false,over:''};
    return next(names[a.pick]+' joined the party');
  }
  if(r.camp){
    if(a.move==='recruit'){
      requireMove(!r.team.includes(r.enemy)&&r.team.length<3,'Already recruited');
      r.team.push(r.enemy);r.lead=r.enemy;r.boost++;r.hp=Math.min(28,r.hp+5);
    }else if(a.move==='heal') r.hp=Math.min(28,r.hp+10);
    else if(a.move==='boost')r.boost+=2;
    else throw Error('Choose one camp reward');
    r.camp=false;r.wave++;
    r.enemy=paths[r.seed][r.wave-1];
    r.left=[8,13,17,22,35][r.wave-1];
    return next('Wave '+r.wave+' • '+names[r.enemy]);
  }
  if(a.move==='switch'){
    requireMove(r.team.includes(a.pick)&&a.pick!==r.lead,'Choose a teammate');
    r.lead=a.pick;return next(names[r.lead]+' takes the lead');
  }
  requireMove(a.move==='strike'||(a.move==='pulse'&&r.charge===2),'Move unavailable');
  requireMove(p.steps>=(p.wins+1)*100,'Walk to unlock this wave');
  const pulse=a.move==='pulse',advantage=edges[r.lead].includes(r.enemy);
  const hit=5+r.boost+(advantage?3:0)+(pulse?7:0);
  r.charge=pulse?0:Math.min(2,r.charge+1);
  r.left=Math.max(0,r.left-hit);
  if(r.left===0){
    const item=r.wave===5?'Prism crown':['Moonstone','Sun leaf','Star relic'][p.wins%3];
    const xp=20+Math.min(p.power,10);
    p.wins++;award(p,xp,item);
    if(r.wave===5){r.over='victory';p.crowns=(p.crowns||0)+1;}
    else if(p.wins===10)r.over='limit';
    else r.camp=true;
    return next('Wave cleared • +'+xp+' XP • '+item);
  }
  const counter=[3,4,5,6,8][r.wave-1];
  r.hp=Math.max(0,r.hp-counter);
  if(!r.hp){r.over='defeat';return next('Party exhausted. Start a fresh run.');}
  return next(hit+' damage • Your party lost '+counter+' HP');
}
module.exports=Object.assign(battle,{names,types,paths,edges,zoom});
