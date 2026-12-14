// Compare cloud and local play without sending sensor data or account identifiers.
const {fresh,play,dayOf}=require('./engine');
const now=Date.parse('2026-12-13T12:00:00Z');
const p={...fresh(),day:dayOf(now),name:'Rowan',steps:1000};
const events=[];
function send(move,pick){
 const command={move,index:p.wins,seq:p.seq||0};
 if(pick!==undefined)command.pick=pick;
 play(p,{kind:'battle',day:p.day,...command},now);
 const {run,bag,xp,level,wins,seq}=p;
 events.push(structuredClone({command,expected:{run,bag,xp,level,wins,seq}}));
}
send('start',1);
for(let i=0;i<40&&!p.run.over;i++){
 const r=p.run;
 if(r.camp)send(r.wave===4?'heal':'boost');
 else send(r.charge===2?'pulse':'strike');
}
if(p.run.over!=='victory')throw Error('Expected a cleared summit');
send('start',1);send('strike');send('recruit');send('switch',1);
console.log(JSON.stringify(events,null,2));
