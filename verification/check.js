const {initializeTestEnvironment,assertFails,assertSucceeds}=require('@firebase/rules-unit-testing');
const {doc,getDoc,setDoc,serverTimestamp}=require('firebase/firestore');
const {ref,uploadBytes,getBytes}=require('firebase/storage');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const projectId='demo-stepquest';
if(!process.env.FIRESTORE_EMULATOR_HOST)throw Error('Use emulators:exec');
process.env.GCLOUD_PROJECT=projectId;
const {turn}=require('../functions');
const {getFirestore}=require(require('module').createRequire(require.resolve('../functions')) .resolve('firebase-admin/firestore'));
async function run(){
 const env=await initializeTestEnvironment({projectId,firestore:{rules:fs.readFileSync('firestore.rules','utf8')},storage:{rules:fs.readFileSync('storage.rules','utf8')}});
 try{
 await env.clearFirestore();
 const a=env.authenticatedContext('a'),b=env.authenticatedContext('b'),guest=env.unauthenticatedContext();
 const call=(uid,data)=>turn.run({auth:uid?{uid}:null,data:{day:new Date().toISOString().slice(0,10),...data}});
 await assert.rejects(call(null,{kind:'refresh'}),e=>e.code==='unauthenticated');
 await call('a',{kind:'hero',name:'Mina',role:'Scout',xp:5000});
 const db=a.firestore(),other=b.firestore();
 const own=doc(db,'heroes/a');
 assert.equal((await getDoc(own)).data().xp,0);
 await assertFails(getDoc(doc(other,'heroes/a')));
 await assertFails(getDoc(doc(guest.firestore(),'heroes/a')));
 await assertFails(setDoc(own,{xp:999}));
 console.log('PASS identity, anonymous, foreign reads and direct XP tampering');
 await call('a',{kind:'create',code:'LUNA'});
 await assertFails(getDoc(doc(other,'guilds/LUNA')));
 await call('b',{kind:'hero',name:'Noah',role:'Mage'});
 await assert.rejects(call('b',{kind:'create',code:'LUNA'}));
 await call('b',{kind:'join',code:'LUNA'});
 await assertSucceeds(getDoc(doc(other,'guilds/LUNA')));
 const now=Date.now();
 await call('a',{kind:'steps',raw:100,boot:1,at:now-80000});
 await call('a',{kind:'steps',raw:300,boot:1,at:now});
 await call('a',{kind:'steps',raw:300,boot:1,at:now});
 assert.equal((await getDoc(doc(db,'guilds/LUNA'))).data().total,4);
 console.log('PASS guild access, collision, join and deduplication');
 await call('a',{kind:'battle',index:0,move:'start',seq:0,pick:1});
 for(const act of [{kind:'battle',index:0,seq:1,move:'strike'},{kind:'claim'}]){
  if(act.kind==='claim')await getFirestore().doc('heroes/a').update({steps:500});
  const results=await Promise.allSettled([call('a',act),call('a',act)]);
  assert.equal(results.filter(r=>r.status==='fulfilled').length,1);
 }
 assert.equal((await getDoc(own)).data().xp,100);
 console.log('PASS concurrent battle and quest rewards exactly once');
 const news={title:'A new trail awaits you',created:serverTimestamp()};
 await assertFails(setDoc(doc(db,'news/n1'),news));
 await assertSucceeds(setDoc(doc(env.authenticatedContext('admin',{admin:true}).firestore(),'news/n2'),news));
 console.log('PASS custom admin claim');
 const path='portraits/a/hero.jpg',r=ref(a.storage(),path);
 await assertSucceeds(uploadBytes(r,new Uint8Array([255,216,255,217]),{contentType:'image/jpeg'}));
 await assertSucceeds(getBytes(r));
 await assertFails(getBytes(ref(b.storage(),path)));
 await assertFails(uploadBytes(r,new Uint8Array(4),{contentType:'text/plain'}));
 await assertFails(uploadBytes(r,new Uint8Array(2097152),{contentType:'image/jpeg'}));
 console.log('PASS Storage owner read, foreign denial, MIME and size boundary');
 }finally{await env.cleanup();}
}
run().then(()=>process.exit(0)).catch(e=>{console.error(e);process.exit(1);});
