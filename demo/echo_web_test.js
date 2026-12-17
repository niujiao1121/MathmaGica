const fs=require('fs'),vm=require('vm');
const script=fs.readFileSync(__dirname+'/../dist/MathmaGica-Echo.html','utf8').split('<script>')[1].split('</script>')[0];
let canvas={getContext(){return new Proxy({},{get(){return ()=>{}}})},getBoundingClientRect(){return {left:0,top:0,width:1152,height:648}},setPointerCapture(){}}
let env={document:{querySelector(){return canvas}},addEventListener(){},Image:class {decode(){return Promise.resolve()}},performance:{now:()=>0},requestAnimationFrame(){}}
vm.createContext(env)
let run=s=>vm.runInContext(s,env)
run('var onkeydown;'+script)
function pointer(x,y,type){canvas['onpointer'+type]({pointerId:1,button:0,preventDefault(){},clientX:x,clientY:y})}
function act(x,y,a=x,b=y){pointer(x,y,'down');pointer(a,b,'move');pointer(a,b,'up')}
function ticks(n){run('for(let j=0;j<'+n+';j++)tick(1/24)')}
const assert=require('node:assert/strict')
function check(code){assert.equal(run(code),true,code)}
act(162,241);ticks(126);act(945,580)
check('mode==="bench" && priming && sockets.length===1')
for(const x of [445,640,835]){
 act(984,427,x,204)
 act(984,427);act(x,204)
 check('sockets.length===1 && sockets[0]===0 && available(5)===1')
}
act(350,574);act(630,570)
check('sockets.length===1 && !measured && mode==="bench"')
act(984,427,250,204);act(987,204,1044,204);ticks(18)
run('paint()')
check('sockets[0]===5 && measured && prior_output===110 && records[0][1].trim().endsWith("110") && !records[0][1].includes("/")')
act(250,204,835,204);act(630,570)
check('mode==="fight" && foe===1')
for(let i=0;i<2;i++)env.onkeydown({key:"1",preventDefault(){}})
check('chapter===1 && sockets.join(",")==="5,0" && available(5)===0 && beam(100,0)[0]===120')
run('key("e");key("b");paint()')
act(372,427,445,204);act(154,574)
check('sockets.join(",")==="5,2" && prior_output===240 && socket_at(640,204)===-1')
console.log("Echo HTML: pointer, keyboard, reading, inventory and upgrade OK")
