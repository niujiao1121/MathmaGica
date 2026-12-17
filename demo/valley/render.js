const fs=require('fs'),vm=require('vm'),assert=require('assert/strict')
const html=fs.readFileSync(__dirname+'/../../dist/MathmaGica-Valley.html','utf8'),source=html.split('<script>')[1].split('</script>')[0],saves={}
function make(win=1200){
 let game={style:{},addEventListener(){},setAttribute(k,v){this[k]=v}}
 let ctx={document:{getElementById:k=>k==='game'?game:null},window:{innerWidth:win,innerHeight:820,addEventListener(){},scrollTo(){}},localStorage:{getItem:k=>saves[k],setItem:(k,v)=>{saves[k]=v}},console,setTimeout:(cb)=>cb()}
 vm.createContext(ctx);let run=code=>vm.runInContext(code,ctx);run(source);return {run,ctx,game}
}
module.exports={make,saves,html}
