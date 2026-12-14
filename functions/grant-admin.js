// Run only in a trusted administrative environment, never on an Android client.
const {initializeApp}=require('firebase-admin/app');
const {getAuth}=require('firebase-admin/auth');
const [projectId,uid,mode]=process.argv.slice(2);
if(!projectId||!uid|| (mode && mode!=='remove'))throw Error('Expected PROJECT_ID UID [remove]');
initializeApp({projectId});
(async()=>{
 const auth=getAuth();
 const user=await auth.getUser(uid);
 const claims={...user.customClaims};
 if(mode==='remove')delete claims.admin;
 else claims.admin=true;
 await auth.setCustomUserClaims(uid,claims);
 console.log('Claims updated. Sign in again.');
})().catch(e=>{console.error(e.message);process.exitCode=1;});
