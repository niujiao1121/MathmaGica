'use strict'
const $=id=>document.getElementById(id), N=__VALLEY__, T=N.towns, R=N.roads
const towns=Object.keys(T), loc=k=>T[k].name
const periods=['早市','午间','黄昏','入夜'],days=['行船日','磨谷日','雨日','风晴日'], heaps=[1,3,2,1]
const bg={H:0,A1:1,A2:2,A0:3,B1:4,B2:5,B0:6}, tags={
 H:['谷仓','露天戏台','渡口'],A1:['巡诊船','柳堤医馆','药草摊'],A2:['大水车','磨坊','晒木场'],A0:['桥下讲堂','旧杖行','桥上擂台'],B1:['小澄工坊','空斗台','山坡牧场'],B2:['磨镜棚','巢边路灯','索道房'],B0:['蜜珀铺','亮灯赌赛','工坊夜摊']
}
const stones=[{name:'空槽',ink:'#716554',op:'原光'},{name:'雪盐',ink:'#4b7184',op:'加 10'},{name:'青苔晶',ink:'#29754a',op:'反向，取四分之一'},{name:'蜜珀',ink:'#9e580f',op:'放大一倍'},{name:'吸光石',ink:'#59477e',op:'挡住可见光'}]
const SAVE='mathmagica.rivervalley.1', maxHP=48
function fresh(){return {v:1,k:'H',time:0,coins:2,hp:maxHP,food:1,flour:3,stock:[0,1,0,0,0],slots:[0],power:100,flags:{},found:['H'],paths:[],log:['麦穗村出发。单槽木杖一根，雪盐一片，麦饼一张。'],notes:[],reads:[],beaten:0,muted:false,stamps:{}}}
let storage=true
function load(){try{let raw=JSON.parse(localStorage.getItem(SAVE)||'null');if(raw&&raw.v===1&&T[raw.k]&&Array.isArray(raw.slots))return raw}catch(e){storage=false}return fresh()}
let s=load(), mode='home',prevPage='home',battle=null,curRoad=null,poi=0,page=0,target=null,focusSlot=0,feed='',heroX=40,locked=false,keys={},panelData=null,ctxAudio=null
function save(){try{localStorage.setItem(SAVE,JSON.stringify(s))}catch(e){storage=false}}
const phase=()=>s.time%4, day=()=>Math.floor(s.time/4)+1, climate=()=> (day()-1)%4, rain=()=>climate()===2, price=()=>s.flour<3?4:2
function jot(t){s.log.unshift(t);s.log.length=Math.min(s.log.length,32)}
function learn(k,t){if(s.flags['note'+k])return;s.flags['note'+k]=true;s.notes.unshift(t)}
function timeName(){return '第 '+day()+' 日 · '+periods[phase()]}
function advance(n=1){
 for(let i=0;i<n;i++){s.time++;if(!phase()){
   let freshBags=heaps[climate()]+(s.flags.mill?1:0)
   s.flour=Math.min(8,Math.max(0,s.flour-2)+freshBags)
   jot('第'+day()+'日，'+days[climate()]+'。公仓收粉'+freshBags+'袋，余'+s.flour+'袋。麦饼卖'+price()+'铜。')
   if(rain()&&s.flags.light) s.flags.wet=true
 }}
}
function itinerary(f){
 if(rain()&&f.n==='小澄')return ['B1','B1','B1','B1']
 if(climate()===1&&f.n==='姐姐')return ['H','H','A0','H']
 return f.stops
}
function resident(f){return itinerary(f)[phase()]}
function locals(){return folk.filter(f=>resident(f)===s.k)}
function roadCost(r){if(r.name==='赶集船'&&(phase()===3||climate()===1))return [2,'等拖船'];if(r.name==='风车山脚'&&rain()&&!s.flags.baffle)return [2,'山泥湿滑'];if(['吊桥街','山腰栈道'].includes(r.name)&&phase()>=2&&!s.flags.ward&&!(s.flags.cable&&r.name==='吊桥街'))return [2,'翼兽绕行'];return [1,'通畅']}
function roads(){return R.filter(r=>[r.a,r.b].includes(s.k))}
function to(r){return r.a===s.k?r.b:r.a}
// Keep the original save keys. Only roads inside the surveyed regions count.
const surveyTowns=towns.filter(k=>['A','B'].includes(T[k].region))
const surveyRoads=R.filter(r=>surveyTowns.includes(r.a)&&surveyTowns.includes(r.b))
const visitedTowns=()=>surveyTowns.filter(k=>s.found.includes(k)).length
const visitedRoads=()=>surveyRoads.filter(r=>s.paths.includes(r.name)).length
function arrive(r){
 let k=to(r),[cost,reason]=roadCost(r);if(![r.a,r.b].includes(s.k))return
 advance(cost);s.k=k;heroX=r.b===k?15:84;if(!s.found.includes(k))s.found.push(k);if(!s.paths.includes(r.name))s.paths.push(r.name)
 if(!s.flags.survey&&visitedTowns()===surveyTowns.length&&visitedRoads()===surveyRoads.length){s.flags.survey=true;learn('survey','麦河到风车岭，沿途的路都走遍了。地图右下角多了一枚测绘印。');s.coins+=5;jot('走遍麦河与风车岭的道路，获得测绘印与五枚铜币。')}
 jot('经'+r.name+'抵达'+loc(k)+'。'+(cost>1?reason+'，多花了一段。':''));curRoad=null
}
__TRANSFORM__
// Empty, salt, moss, amber, obsidian. Save IDs remain unchanged.
const crystalIds=[0,5,3,2,1]
function cast(slots=s.slots,power=s.power){
 let x=power,y=0,steps=[power]
 for(const c of slots){
  [x,y]=transformCrystal(x,y,crystalIds[c])
  steps.push(x)
 }
 return {x,y,steps}
}
const num=n=>Object.is(n,-0)?'0':String(Math.round(n*100)/100)
function avail(i){return s.stock[i]-s.slots.filter(c=>c===i).length}
function equip(i,j){if(j<0||j>=s.slots.length||i<0||i>4)return false;if(i===0||avail(i)>0||s.slots[j]===i){s.slots[j]=i;return true}return false}
function measure(){
 const v=cast(),line=s.slots.map(c=>stones[c].name).join('、')+'　'+v.steps.map(num).join(' → ')
 if(s.reads[0]!==line)s.reads.unshift(line);s.reads.length=Math.min(16,s.reads.length)
 if(s.slots.filter(c=>c===4).length===2){s.flags.darkRead='连用两片吸光石，读数 '+v.steps.map(num).join(' → ')+'。';learn('dark',s.flags.darkRead+'一片读零，两片却能用来治伤。为什么？')}
 if(s.power===40&&s.slots.includes(3)&&s.slots.includes(1)){s.flags['order'+s.slots[0]]=1;if(s.flags.order1&&s.flags.order3)learn('order','同样是雪盐和蜜珀，先加再翻倍，多出的十也跟着翻倍。可以带去桥下演示。')}
 return v.x
}
function crystal(i,n=1){if(s.stock[i]<n){s.stock[i]=n;return '取得'+stones[i].name+'。'}return '已有'+stones[i].name+'，照常可用。'}
function upgrade(source){
 if(s.flags[source])return '已经领过了。'
 s.flags[source]=1
 if(s.slots.length===1){s.slots.push(0);s.flags.wand=source;return {loan:'借到双槽医杖。借用簿上，「归还日期」那一栏画着一道长横。',bought:'买下双槽木杖。掌柜把旧杖上的晶片也一并换了过来。',craft:'旧木杖添了一道铜箍。现在能并排装下两片晶石了。'}[source]}
 s.coins+=3;return '已经有双槽杖。改领 3 铜。'
}
function today(k){return s.stamps[k]===day()}
function daily(k){s.stamps[k]=day()}
function goal(id){
 return {mill:50,cable:110,otter:-10,sheep:-25,baffle:0,ward:0,light:s.flags.light?90:100}[id]
}
function task(id){
 if(measure()!==goal(id))return false
 switch(id){
 case 'mill':s.flags.mill=1;s.flags.wood=1;learn('mill','水磨的标尺在 50。夜班能看清料斗以后，清早公仓多收一袋面粉。');return '刻线清清楚楚。今晚起，磨坊每天多磨一袋粉。木匠送了你一块杖坯。'
 case 'otter':case 'sheep':s.flags[id]=1;learn('green','青苔晶把光反过来，强度剩四分之一。40 刻读 −10，100 刻读 −25。');return (id==='otter'?(s.flags.paw?'小獭松开你的手指，试着用左爪挠了挠耳朵。':'小獭把受伤的左爪伸进水里，啪地溅了你一脸。'):'小羊站稳了。它试着跳了一步，接着又跳了两步。')+(s.flags.otter&&s.flags.sheep?'　诊单已填满，交回医馆吧。':'')
 case 'cable':s.flags.cable=1;return '对面连闪两下，索斗缓缓滑进了站。　吊桥街夜路已通，可以回工坊改杖。'
 case 'baffle':case 'ward':if(!s.slots.includes(4))return false;s.flags[id]=1;s.stock[4]--;s.slots[s.slots.indexOf(4)]=0;if(id==='baffle')return '绒翼兽追着灯光飞出了羊圈。牧人答应，雨天路过就捎你一程。';return '黑片留在巢灯上。山腰栈道与吊桥街入夜都不用绕行，路灯照常亮。'
 case 'light':if(!s.slots.includes(3)||!s.slots.includes(1)||s.power!==40)return false
 let first=!s.flags.light;s.flags.light=1;s.coins+=first?5:2;daily('lamp');return first?'「一百整！」司灯人把灯高高举过头顶。　赢得 5 铜。':'「九十，分毫不差。」看热闹的人都凑了上来，想看你怎么装的。　赢得 2 铜。'
 }
 return false
}
function startBattle(type,where='place'){
 const crab=type==='crab'
 battle={type,where,hp:crab?18:140,max:crab?18:140,turn:0,guard:0,log:crab?'蟹背绿纹与医馆的晶片是同一色。':'它正抱着帆布扑翅，眼睛追着杖尖的光。'}
}
function enemyPower(){return (battle.type==='crab'?[8,14,8]:[7,12,5])[battle.turn%3]}
function combat(a){
 const b=battle;let v=(a==='hit'||a==='lure'||a==='self')?measure():cast().x,crab=b.type==='crab',line=''
 if(a==='flee'){battle=null;return {end:true,win:false,text:crab?'你走下擂台。裁判把下一个名字念得震天响。':'你收起法杖，退开几步。'}}
 if(a==='hit'){
  const output=crab?-.25*v:v
  b.hp=Math.min(b.max,b.hp-output);line=output>0?(crab?'绿甲翻了个面。镜甲蟹':'绒翼兽')+'受伤 '+num(output)+'。':output<0?(crab?'绿甲反转了杖光。这一击对它有治疗效果。':'绒翼兽恢复了体力。'):'表针停在零。没有效果。'
  if(crab)learn('shell','镜甲蟹的甲壳和青苔晶有同样的作用。给它治伤，反倒能伤它。')
 }
 if(a==='guard'){b.guard=3;line='护阵立起，三轮内每次抵消 10。'}
 if(a==='self'){let before=s.hp;s.hp=Math.min(maxHP,s.hp-v);line=v<0?'体力恢复 '+num(s.hp-before)+'。':'这束光没有治疗效果。'}
 if(a==='food'){if(s.food<=0)return {end:false};s.food--;s.hp=Math.min(maxHP,s.hp+24);line='吃下麦饼。'}
 if(a==='lure'&&!crab){
   if(v>=100){b.hp=0;line='它去追空架上的亮光了。'}else line='空架不够亮，它没松爪。'
 }
 if(b.hp<=0){
   let prize=crab?(s.flags.crab?3:8):2;s.coins+=prize;s.beaten++
   if(crab)s.flags.crab=1
   else{if(s.k==='H'&&b.where==='place')s.flags.play=1;learn('wings','绒翼兽会扑向更明亮的地方。空灯架上亮到 100，就能引它过去。')}
   battle=null;return {end:true,win:true,text:(crab?'镜甲蟹扑通一声掉进水里。桥底下先响起了掌声。':s.k==='H'&&b.where==='place'?'幕布总算拉开了。小演员没来得及躲，慌忙朝台下鞠了一躬。':a==='lure'?line:'绒翼兽拍拍翅膀飞回树上。')+'　获得 '+prize+' 铜。'}
 }
 const loss=Math.max(0,enemyPower()-(b.guard>0?10:0));s.hp-=loss;b.turn++;b.guard=Math.max(0,b.guard-1)
 b.log=line+(loss?' 你受了 '+num(loss)+' 点伤。':' 护阵挡下了这一击。')
 if(s.hp<=0){s.hp=maxHP;advance();battle=null;return {end:true,win:false,text:'醒来时，行囊和杖都在手边。过去一段时间，体力已恢复。'}}
 return {end:false}
}
