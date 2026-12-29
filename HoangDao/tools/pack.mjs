// Build a single offline HTML file from this game's local, dependency-free
// modules. Keep the module list in dependency order. Imports are single-line.
import { readFile, writeFile } from 'node:fs/promises';
import { resolve } from 'node:path';
import { sources } from '../src/render.js';

const root=new URL('../',import.meta.url);
const read=(path,encoding='utf8')=>readFile(new URL(path,root),encoding);
const data=async path=>'data:'+(path.endsWith('.woff')?'font/woff':'image/webp')+';base64,'+await read(path,'base64');
const order=['projects','world','sea','data','expedition','family','guide','game','icons','terrain','wild-art','render','audio','chapters','ui','title','main'];
let code='';
for(const module of order){
  const source=await read('src/'+module+'.js');
  code+=source.replace(/^import .*?;\s*$/gm,'').replace(/^export /gm,'')+'\n';
}
let css=await read('style.css');
for(const path of ['assets/Regular.woff','assets/Bold.woff','assets/cover.webp'])css=css.replace(path,await data(path));
const cssSheets=[];
for(const [k,path] of Object.entries(sources)){
  code=code.replace("'"+path+"'","'"+await data(path)+"'");
  const url="url('"+path+"')";
  if(css.includes(url)){
    css=css.replace(url,'var(--picture-'+k+')');
    cssSheets.push(k);
  }
}
code+="\nfor(const id of "+JSON.stringify(cssSheets)+")document.documentElement.style.setProperty('--picture-'+id,'url('+sources[id]+')');\n";
const license=(await read('assets/OFL.txt')).replaceAll('--','–');
const html=(await read('index.html'))
  .replace('<link rel="stylesheet" href="style.css">',()=>'<style>'+css+'</style>')
  .replace('<script type="module" src="src/main.js"></script>',()=>'<script type="module">'+code+'</script>')
  .replace('</body>',()=>'<!--\n'+license+'\n-->\n</body>');
const out=resolve(process.argv[2]||'Hoang-Dao-v1.html');
await writeFile(out,html);
console.log(out,Buffer.byteLength(html),'bytes');
