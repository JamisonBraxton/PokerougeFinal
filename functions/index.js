const {initializeApp}=require('firebase-admin/app');
const {getFirestore,FieldValue}=require('firebase-admin/firestore');
const {getMessaging}=require('firebase-admin/messaging');
const {onCall,HttpsError}=require('firebase-functions/v2/https');
const {onDocumentCreated}=require('firebase-functions/v2/firestore');
const {fresh,play,contribute}=require('./engine');
initializeApp();
const db=getFirestore();
exports.turn=onCall(async req=>{
  if(!req.auth)throw new HttpsError('unauthenticated','Sign in first');
  const uid=req.auth.uid,a=req.data||{}, ref=db.collection('heroes').doc(uid);
  return db.runTransaction(async tx=>{
    const p=(await tx.get(ref)).data() || fresh();
    const before=p.level;
    let message;
    try{ message=play(p,a,Date.now()); }
    catch(e){throw new HttpsError('failed-precondition',e.message);}
    if(p.guild && ['create','join','steps','hero','refresh'].includes(a.kind)){
      const g=db.collection('guilds').doc(p.guild);
      const old=(await tx.get(g)).data();
      if(a.kind==='create' && old) throw new HttpsError('already-exists','Code taken');
      if(!old && a.kind!=='create')throw new HttpsError('not-found','Guild not found');
      const members=old?.members||[];
      if(!members.includes(uid)){
        if(members.length>=50)throw new HttpsError('resource-exhausted','Guild full');
        members.push(uid);
      }
      const board=old?.day===p.day ? old.board : [];
      const total=contribute(p,board,uid);
      tx.set(g,{day:p.day,members,board,total});
    }
    tx.set(ref,p);
    if(p.level>before)tx.create(ref.collection('levels').doc(String(p.level)),{level:p.level});
    return message;
  });
});
// The trigger writes to a stable ID, even on delivery retries.
exports.chronicle=onDocumentCreated('heroes/{uid}/levels/{level}',async event=>{
  const {uid,level}=event.params;
  await db.doc('heroes/'+uid+'/journal/'+level).set({level:Number(level),text:'Reached level '+level,when:event.time});
});
exports.broadcast=onDocumentCreated('news/{id}',async event=>{
  const {title}=event.data.data();
  await getMessaging().send({topic:'trails',notification:{title:'Pokerouge',body:title},
    data:{route:'quest',id:event.params.id}});
});
