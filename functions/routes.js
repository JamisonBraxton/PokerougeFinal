// Enumerate legal winning routes for a fresh party with automatic favorable switching.
// Each branch gets an independent copy so its sibling cannot inherit rewards.
const {fresh, play, dayOf} = require('./engine');
const now = Date.UTC(2026,11,13,10);
function branch(p, move, pick) {
  const copy = structuredClone(p);
  play(copy, {kind:'battle', day:dayOf(now), index:p.wins, seq:p.seq, move, pick}, now);
  return copy;
}
function visit(p, moves, result) {
  const r = p.run;
  if (r.over) {
    result.ends++;
    if (r.over === 'victory') {
      result.wins++;
      if (moves.includes('recruit')) result.withRecruit++;
      if (r.hp > result.hp) Object.assign(result,{hp:r.hp,moves});
    }
    return;
  }
  const choices = r.camp ? ['boost'] : ['strike'];
  if (r.camp && r.hp < 28) choices.push('heal');
  if (r.camp && r.team.length<3 && !r.team.includes(r.enemy)) choices.push('recruit');
  if (!r.camp && r.charge === 2) choices.push('pulse');
  if (!r.camp) {
    const strong = r.team.find(i=>require('./run').edges[i].includes(r.enemy));
    if(r.team.includes(strong) && r.lead !== strong) {
      visit(branch(p,"switch",strong),[...moves,"switch"],result);
      return;
    }
  }
  for(const m of choices) visit(branch(p,m),[...moves,m],result);
}
for(const path of [0,1])for (const [pick,name] of require('./run').names.slice(0,3).entries()) {
  const p = fresh();
  play(p,{kind:'hero',name:'Rowan',role:'Scout'},now);
  p.attempt=path;p.steps = 500; // synthetic test fixture
  const result = {wins:0,withRecruit:0,ends:0,hp:0,moves:[]};
  visit(branch(p,'start',pick),[],result);
  console.log(path,name,JSON.stringify(result));
  if(!result.withRecruit || result.wins === result.withRecruit) process.exitCode=1;
}
