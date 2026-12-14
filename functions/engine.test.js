const test=require('node:test'),assert=require('node:assert/strict');
const {fresh,play,target,contribute,dayOf}=require('./engine');
const now=Date.parse('2026-12-13T23:00Z'),day=dayOf(now);
const hero=()=>({...fresh(),name:'Pip',day});
const act=(p,kind,data={},ms=now)=>play(p,{day,kind,...data},ms);
test('name and class allowlist',()=>{
 const p=fresh();
 assert.throws(()=>act(p,'hero',{name:'  ',role:'Scout'}));
 assert.throws(()=>act(p,'hero',{name:'Pip',role:'Admin'}));
 act(p,'hero',{name:' Pip ',role:'Keeper',xp:900});assert.equal(p.xp,0);assert.equal(p.name,'Pip');
});
test('duplicate, out of order, reset and delayed samples',()=>{
 const p=hero(),send=(raw,s,boot=1)=>act(p,'steps',{raw,at:now+s*1000,boot},now+Math.max(s,0)*1000);
 send(200,0);send(245,30);send(245,31);send(240,22);send(220,40);
 assert.equal(p.steps,45);send(0,50,2);send(10,60,2);send(300,65,1);
 assert.equal(p.steps,55);assert.throws(()=>send(1,-150));assert.throws(()=>send(9000,70,2));
});
test('exact threshold, encounter nonce, invented loot and XP',()=>{
 const p=hero();p.steps=99;move(p,'start',1);
 assert.throws(()=>act(p,'battle',{index:0,seq:1,move:'strike'}));
 p.steps++;act(p,'battle',{index:0,seq:1,move:'strike',xp:999});
 assert.throws(()=>act(p,'battle',{index:0,seq:1,move:'strike'}));assert.equal(p.xp,25);assert.equal(p.bag.Moonstone,1);
});
test('level, save roundtrip, expiry and single claim',()=>{
 let p=hero();p.steps=500;move(p,'start',1);act(p,'battle',{index:0,seq:1,move:'strike'});act(p,'claim');
 p=JSON.parse(JSON.stringify(p));assert.equal(p.power,6);assert.equal(p.level,2);
 assert.throws(()=>act(p,'claim'));
 assert.throws(()=>act(p,'claim',{},now+3600000));assert.equal(p.steps,0);assert.equal(p.bag['Dawn key'],1);
});

function move(p,move,pick){return act(p,'battle',{move,pick,index:p.wins,seq:p.seq||0});}
test('two runs, rotating foes, boss crowns and ten-win cap',()=>{
 const p=hero();p.steps=1000;
 for(let i=0;i<2;i++){
   move(p,'start',1);
   for(let k=0;k<40 && !p.run.over;k++){
     move(p,p.run.camp?(p.run.wave===4?'heal':'boost'):p.run.charge===2?'pulse':'strike');
   }
   assert.equal(p.run.over,'victory');
 }
 assert.equal(p.bag['Prism crown'],2);assert.equal(p.wins,10);
 assert.throws(()=>move(p,'start',2));
});
test('camp, roster, stale swap and invalid pulse',()=>{
 const p=hero();p.steps=500;
 assert.throws(()=>move(p,'start',3));
 move(p,'start',1);assert.throws(()=>move(p,'pulse'));
 move(p,'strike');move(p,'recruit');assert.deepEqual(p.run.team,[1,3]);
 assert.throws(()=>move(p,'heal'));assert.throws(()=>move(p,'switch',2));
 move(p,'switch',1);assert.throws(()=>act(p,'battle',{seq:3,index:1,move:'switch',pick:3}));
 move(p,'strike');move(p,'pulse');assert.equal(p.wins,2);
 move(p,'heal');assert.equal(p.run.hp,28);
});
test('defeat preserves earnings and resets party',()=>{
 const p=hero();p.steps=500;move(p,'start',2);
 for(let i=0;i<30&&!p.run.over;i++)move(p,p.run.camp?'heal':'strike');
 assert.equal(p.run.over,'defeat');const xp=p.xp;
 move(p,'start',1);assert.equal(p.xp,xp);assert.equal(p.run.wave,1);assert.equal(p.run.hp,28);
});
test('guild points are capped and bonus cannot be replayed',()=>{
 const p=hero(),q=hero(),board=[];p.steps=20000;q.steps=1000;
 contribute(p,board,'a');contribute(p,board,'a');assert.equal(contribute(q,board,'b'),120);
 assert.equal(p.xp,30);assert.equal(q.xp,30);assert.equal(board.length,2);
});
test('guild membership is exclusive',()=>{
 const p=hero();assert.throws(()=>act(p,'join',{code:'../'}));act(p,'create',{code:'MINT'});assert.throws(()=>act(p,'join',{code:'ELSE'}));
});
test('goal bounds and anomaly fallback',()=>{
 assert.equal(target([2,3,1],1).goal,100);assert.equal(target([15000,16000,17000],11).goal,8000);
 for(const bad of [-2,0,30001,1.5,null])assert.equal(target([500,600,bad],1).goal,500);
});
test('daily target locks and expires after seven days',()=>{
 const p=hero();p.history=[1,2,3].map(n=>({day:'2026-12-1'+(3-n),n:2000}));
 act(p,'refresh');assert.equal(p.goal,500);
 act(p,'refresh',{},now+86400000);assert.equal(p.goal,1800);
 act(p,'refresh',{},now+9*86400000);assert.equal(p.goal,500);
});
test('Roster rotation uses all supplied slots and resets incompatible lineups without deleting hero rewards',()=>{
 const {names,paths}=require('./run');
 assert.equal(names.length,12);
 assert.deepEqual([...new Set([0,1,2,...paths.flat()])].sort((a,b)=>a-b),Array.from({length:12},(_,i)=>i));
 const p={...hero(),run:{wave:3},seq:5,xp:25,steps:300,bag:{Moonstone:1}};
 act(p,'refresh');
 assert.equal(p.run,null);assert.equal(p.seq,6);assert.equal(p.steps,300);
 assert.equal(p.xp,25);assert.equal(p.bag.Moonstone,1);
 move(p,'start',0);assert.equal(p.run.enemy,3);
});
