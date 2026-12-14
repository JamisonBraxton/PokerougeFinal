const {target}=require('./engine');
const cases=[
 ['Starter',[],1,650],['Low',[900,1000,1100],1,950],['Steady',[3200,3600,3400],3,3400],
 ['Active',[7400,7600,8000],7,7900],['Dip',[6500,6600,2100],6,4300],
 ['Spike',[4000,4100,12000],5,3100],['Bad',[4000,-1,4200],3,700],
 ['High',[14500,14000,15500],10,11200],['Unexpected rest',[5800,6000,6100],5,5100],
 ['Sparse',[300],1,100],['Corrupt',[99999,4500,4600],2,400],
 ['Variable',[1500,3500,3900,4100,4300],4,4100]
];
console.log('case,history,level,actual,goal,fixed,guardrailLimit');
let done=0,base=0,risk=0,fixedRisk=0;
for(const [name,h,l,n] of cases){
 const {goal}=target(h,l);
 const s=[...h].sort((a,b)=>a-b);
 const limit=h.length<3||h.some(x=>x<1||x>30000)?500:Math.min(8000,Math.max(100,s[Math.floor((s.length-1)/2)]*1.1));
 done+=n>=goal;base+=n>=5000;risk+=goal>limit;fixedRisk+=5000>limit;
 console.log([name,h.join('|'),l,n,goal,5000,limit].join(','));
}
console.error({cases:cases.length,done,base,risk,fixedRisk});
