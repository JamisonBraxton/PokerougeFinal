const fs=require('node:fs');
const read=p=>fs.readFileSync(p,'utf8');
const data=p=>'data:image/png;base64,'+fs.readFileSync('assets/'+p+'.png').toString('base64');
let template=read('preview/play.html').replaceAll('@vale',data('vale'));
template=template.replace('@roster',JSON.stringify(require('../functions/run').names.map((_,i)=>data('roster/'+i))));
for(const name of ['engine','run'])template=template.replace('// @'+name,()=>read('functions/'+name+'.js'));
fs.writeFileSync('Pokerouge.html',template);
