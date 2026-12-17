const {make,saves,html}=require('./render.js'), assert=require('node:assert/strict');
let run,game,total=0;
const boot=(win=390,reset=true)=>{if(reset)for(let key of Object.keys(saves))delete saves[key];({run,game}=make(win))};
const labels=()=>[...game.innerHTML.matchAll(/aria-label="([^"]*)" class="hot" data-i="(\d+)"/g)].map(k=>[k[1],+k[2]]);
const expect=(str,wanted=true)=>assert.deepEqual(run(str),wanted,str)
function click(...names){for(let name of names){
 let pair=labels().find(([n])=>typeof name==='string'?n===name:name.test(n))
 assert(pair,'no '+name+' in '+labels().map(e=>e[0]).join('/'))
 run('call('+pair[1]+')');total++
 assert(!game.innerHTML.includes('undefined')&&!game.innerHTML.includes('NaN'))
 expect('s.hp>0&&s.hp<=48&&s.coins>=0&&s.food>=0&&s.flour>=0&&s.flour<=8&&s.slots.length<=2&&s.stock.slice(1).every((n,i)=>avail(i+1)>=0)&&s.stock[4]+(+!!s.flags.ward)+(+!!s.flags.baffle)===(+!!s.flags.one)+(+!!s.flags.two)')
}}
function walk(t,extra=false){
 click('出发',t)
 expect('mode','way')
 let duration=run('roadCost(curRoad)[0]'),time=run('s.time')
 click(extra?run("pathScene(curRoad.name)[1]"):/直接前往/)
 if(run('mode')==='battle')click('装杖试光','强灯 100','全部卸下','返回战斗','照向空架')
 expect('s.time',time+duration);expect('loc(s.k)',t);expect('mode','home')
}
for (let win of [1280,390]){
boot(win);expect('s.slots[0]',0);expect('storage');expect('s.time',0)
click('街头见闻','记在手札','露天戏台','上台接招','撤退')
expect('s.hp===48&&s.coins===2&&s.time===0&&s.reads.length===0')
click('露天戏台','上台接招','照向空架')
expect('s.coins===4&&s.time===1&&s.flags.play===1')
walk('石拱城',true);click('桥下讲堂','领青苔晶','桥上擂台','上擂台','观察甲纹','装杖试光','装入青苔晶','返回战斗')
expect('cast().x',-25);expect('battle.turn',0);click('朝对方施法','朝对方施法','朝对方施法')
expect('s.hp===26&&s.coins===12&&s.flags.crab===1')
click('旧杖行',/买双槽杖/);expect('s.coins===4&&s.slots[0]===2&&s.slots.length===2')
click('桥上擂台','上擂台','护阵 · 三轮','治疗自己','撤退')
expect('s.hp===44&&s.coins===4')
click('桥上擂台','上擂台','装杖试光','全部卸下','返回战斗')
for(let i=0;i<6&&run('mode')==='battle';i++)click('朝对方施法')
expect('s.hp===48&&s.coins===4&&mode==="home"')
console.log(win,'arena, defeat & store OK')
boot(win);walk('柳堤镇');click('柳堤医馆','取青苔晶','巡诊船',/看小羊/,'装入青苔晶','小灯 40','照此施法')
expect('!s.flags.sheep&&s.time===1');click('强灯 100','照此施法','巡诊船',/看小獭/,'小灯 40','照此施法','柳堤医馆','借双槽医杖')
expect('s.coins===2&&s.slots.length===2&&s.flags.loan===1')
walk('麦穗村');walk('磨溪镇',true);walk('风车岭镇');click('空斗台',/校准/,'全部卸下','装入雪盐','强灯 100','照此施法','小澄工坊','改领补贴','小澄工坊')
assert(!labels().some(k=>k[0]==='改领补贴'));expect('s.coins===5&&s.slots.length===2')
console.log(win,'clinic, reverse order & second visit OK')
boot(win);walk('磨溪镇');click('大水车',/校准/,'小灯 40','装入雪盐','照此施法');expect('s.flags.mill===1&&s.flags.wood===1')
walk('风车岭镇');click('空斗台',/校准/,'强灯 100','照此施法','小澄工坊','装第二个槽');expect('s.time===4&&s.flour===5&&s.flags.craft===1&&s.coins===2&&s.slots.length===2&&!s.found.includes("A0")')
walk('长风城');click('蜜珀铺','领一片蜜珀','亮灯赌赛','上台试灯','小灯 40',/第2槽/,'装入蜜珀','试光并记录')
expect('cast().x',100);click('交换顺序','照此施法');expect('cast().x===90&&s.coins===2&&!!s.flags.noteorder')
click('交换顺序','照此施法');expect('s.coins===7&&today("lamp")')
click('亮灯赌赛');assert(!labels().some(k=>k[0]==='上台试灯'));click('返回','歇脚','留宿至清晨')
expect('rain()&&s.flags.wet&&resident(folk[2])==="B1"')
click('亮灯赌赛','上台试灯','交换顺序','照此施法');expect('s.coins',9);
walk('索桥镇');click('磨镜棚','借第一片','磨镜棚','借第二片','装杖试光','全部卸下','装入吸光石','装入吸光石','强灯 100','试光并记录')
expect('s.flags.notedark&&cast().x===-25&&cast().steps[1]===0')
click('带上法杖','巢边路灯',/试装/,'照此施法');expect('!s.flags.ward&&s.stock[4]===2')
click('全部卸下','装入吸光石','照此施法')
expect('s.flags.ward===1&&s.stock[4]===1&&roadCost(R[9])[0]===1')
click('巢边路灯','取回黑片');expect('s.stock[4]===2&&roadCost(R[9])[0]===2&&roadCost(R[8])[0]===1')
click('巢边路灯',/试装/,'装入吸光石','照此施法')
walk('风车岭镇');click('山坡牧场','遮住边灯','装入吸光石','照此施法');expect('s.flags.baffle&&s.flags.ward&&s.stock[4]===0')
let snapshot=run('JSON.stringify(s)');boot(win,false);expect('JSON.stringify(s)',snapshot)
click('山坡牧场','取回黑片');expect('!s.flags.baffle&&s.stock[4]===1')
walk('索桥镇');walk('石拱城');click('桥下讲堂','演示我的发现','交给他们复试');expect('s.flags.taught&&s.coins===12')
console.log(win,'workshop, both lamp settings, black stones checked out/returned, save and lecture OK')
boot(win);for(let i=0;i<4;i++)click('歇脚','留宿至清晨')
expect('s.time===16&&price()===4&&s.flour===2')
click('谷仓',/帮忙装粮/);expect('price()===2&&s.flour===3&&s.coins===4')
boot(win);for(let k of ['柳堤镇','石拱城','麦穗村','磨溪镇','石拱城','索桥镇','风车岭镇','长风城','索桥镇','风车岭镇','磨溪镇'])walk(k,true)
expect('s.found.length===7&&s.paths.length===10&&s.flags.survey&&s.coins===12')
walk('石拱城',true);expect('s.coins',12)
click('手札','往事','下一页','上一页','回手札','重新出发','保留进度','重新出发','清除并重开');expect('s.time===0&&s.paths.length===0&&s.coins===2')
console.log(win,'provisions, all 10 roads, journal, one-time rewards, reset OK')
for(let i=0;i<16;i++){
 run('s.time='+i)
 for(let k of run('towns')){
 run('s.k="'+k+'";home()')
 click('街头见闻','返回')
 for(let txt of run('tags[s.k]'))click(txt,'返回')
 for(let f of run('locals().map(f=>f.n)'))click('交谈 · '+f,'告别')
 click('歇脚','看河会告示','查行踪','返回')
 }
}
console.log(win,'All 21 facilities x 16 periods OK')
}
console.log('Passed button interactions:',total)
for(let order of [ ['H','A0','A1','A2','B0','B1','B2'],['B2','B1','B0','A2','A1','A0','H'] ]){
 boot()
 for(let k of order){run("s.k='"+k+"';home()");click('街头见闻',/^看看/,'翻看旧物',run('relics[s.k][0]'),'回到旧物页','回手札','返回')}
 expect('s.notes.length',4)
 expect('s.time',0);expect('s.coins',2)
 click('街头见闻',/^看看/,'回街头',/^看看/,'返回','返回');expect('s.notes.length',4)
}
console.log('7 relics, both discovery orders and repeated inspection OK. Total actions',total)

// An imported trail must neither replace a local road nor block completion.
{
 const {run}=make()
 run('s=fresh(); s.paths.push("外区支路"); s.found.push("X"); save(); s=load()')
 const travel=name=>run('arrive(R.find(r=>r.name==='+JSON.stringify(name)+'))')
 for(const name of ['河堤小路','草药滩','赶集船','磨坊坡','麦田官道','旧驿路','吊桥街','风车长坡','风车山脚','风车山脚']) travel(name)
 assert.equal(run('!s.flags.survey && s.coins===2'),true)
 run('s.found=s.found.filter(k=>k!=="X")')
 travel('风车山脚')
 assert.equal(run('!s.flags.survey && s.coins===2'),true,'foreign road counted')
 travel('风车山脚')
 travel('山腰栈道')
 assert.equal(run('s.flags.survey && s.coins===7'),true)
 run('save(); s=load()')
 travel('山腰栈道')
 assert.equal(run('s.flags.survey && s.coins===7'),true)
 console.log('Survey: foreign keys, last local road and reload OK')
}

// Verify the shared transformation behind the proposed clinic experiment.
{
 const {run}=make()
 const beam=(ids,power=100)=>Array.from(run(JSON.stringify(ids)+'.reduce(([x,y],id)=>transformCrystal(x,y,id),['+power+',0])')).map(n=>n===0?0:n)
 assert.deepEqual(beam([3]),[-25,0])
 assert.deepEqual(beam([3,4]),[0,25])
 assert.deepEqual(beam([3,4,1]),[-12.5,0])
 assert.deepEqual(beam([4,3]),[-12.5,0])
 assert.equal(beam([1],0)[0],0)
 assert.equal(beam([3,1])[0],0)
 assert.equal(beam([4,3,1])[0],0)
 console.log('Shared crystal order and hidden component OK')
}
