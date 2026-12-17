const dark='#183b38',jade='#255b4c',green='#306151',ink='#293d35',brown='#884728',muted='#5c6858',gold='#f6d785',paper='#fbf4df',cream='#fff8e6'
let W=1024,H=692,mob=false,F=20,Y=0,arr=[],callbacks=[],pressed=null,noise=0,previousScene='',tipTimer=0
const esc=a=>String(a).replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;').replaceAll('"','&quot;')
function out(a){arr.push(a)}
function rect(x,y,w,h,c,r=0,st='none',sw=1){out('<rect x="'+x+'" y="'+y+'" width="'+w+'" height="'+h+'" rx="'+r+'" fill="'+c+'" stroke="'+st+'" stroke-width="'+sw+'"/>')}
function circle(x,y,r,c,st='none',sw=1){out('<circle cx="'+x+'" cy="'+y+'" r="'+r+'" fill="'+c+'" stroke="'+st+'" stroke-width="'+sw+'"/>')}
function line(x,y,a,b,c,w=1,dash=''){out('<path d="M'+x+' '+y+'L'+a+' '+b+'" fill="none" stroke="'+c+'" stroke-width="'+w+'" stroke-linecap="round" stroke-dasharray="'+(dash||'none')+'"/>')}
function width(str,size){return [...String(str)].reduce((k,c)=>k+(/[\x00-\x7F]/.test(c)?.57:1),0)*size}
function text(t,x,y,size=F,c=ink,align='start',bold=500,fam='',mw=0){if(mw&&width(t,size)>mw)size=Math.max(12,size*mw/width(t,size));out('<text x="'+x+'" y="'+y+'" fill="'+c+'" text-anchor="'+align+'" font-size="'+size+'" font-weight="'+bold+'" class="'+fam+'">'+esc(t)+'</text>')}
function wrap(t,x,y,w,size=F,c=ink,max=20){
 let rows=[],row='';for(let ch of t){if(ch==='\n'||(width(row+ch,size)>w&&!('，。？！、：；）”》'.includes(ch)))){rows.push(row);row=''}if(ch!=='\n')row+=ch}
 if(row)rows.push(row);for(let [i,l] of rows.slice(0,max).entries())text(l,x,y+i*(size+10),size,c)
 return y+Math.min(max,rows.length)*(size+10)
}
function begin(name,fn){if(!fn)return;let i=callbacks.push(fn)-1;out('<g role="button" tabindex="0" aria-label="'+esc(name)+'" class="hot" data-i="'+i+'">')}
function end(fn){if(fn)out('</g>')}
function btn(x,y,w,h,label,fn,style='base',size=F){
 const colors=style==='main'?[jade,'#123f34',cream]:style==='nav'?['#2c534d','#618377',cream]:style==='red'?['#8f452b','#70341d',cream]:style==='pale'?['#e5ecda','#a2b195',jade]:style==='honey'?['#f4dc9e','#bd8c40','#633b1c']:['#fffdf2','#cfbe9a',dark]
 if(!fn)out('<g opacity=".53">')
 begin(label,fn);rect(x,y,w,h,colors[0],9,colors[1],1.4)
 text(label,x+w/2,y+h/2+size*.345,size,colors[2],'middle',650,'',w-16)
 end(fn);if(!fn)out('</g>')
}
function grid(items,cols=2,h=54,gap=10,x=28,full=W-56){
 if(!items.length)return
 let w=(full-gap*(cols-1))/cols
 items.forEach(([name,fn,sty,sz],i)=>btn(x+(i%cols)*(w+gap),Y+Math.floor(i/cols)*(h+gap),w,h,name,fn,sty,sz||F))
 Y+=Math.ceil(items.length/cols)*(h+gap)
}
function p(t,color=ink,size=F){Y=wrap(t,30,Y+size,W-62,size,color)+7}
function label(t){text(t,30,Y+18,17,brown,'start',700);Y+=33}
function hr(){line(30,Y+2,W-30,Y+2,'#d7c69e');Y+=19}
function spr(id,x,base,size,flip=false,anim=''){
 let [sx,sy,sw,sh]=CAST[id],sc=size/Math.max(sw,sh),w=sc*sw,h=sc*sh
 out('<g transform="translate('+x+' '+base+') scale('+(flip?-1:1)+' 1)"><ellipse cx="0" cy="-2" rx="'+w*.34+'" ry="'+size*.06+'" fill="#302514" opacity=".23"/><g class="'+anim+'"><svg x="'+(-w/2)+'" y="'+(-h)+'" width="'+w+'" height="'+h+'" viewBox="'+[sx,sy,sw,sh].join(' ')+'" overflow="hidden"><use href="#cast"/></svg></g></g>')
}
function showBg(id,x,y,w,h){
 out('<svg x="'+x+'" y="'+y+'" width="'+w+'" height="'+h+'" viewBox="2 3 1020 378" preserveAspectRatio="xMidYMax slice" overflow="hidden"><use href="#art'+id+'"/></svg>')
 let color=phase()===3?'#0a1b49':phase()===2?'#9c3816':rain()?'#183951':'#f7c268'
 out('<rect x="'+x+'" y="'+y+'" width="'+w+'" height="'+h+'" fill="'+color+'" opacity="'+(phase()===3?.57:phase()===2?.22:rain()?.28:.025)+'"/>')
 if(phase()>=2)for(let j=0;j<8;j++)out('<circle cx="'+(x+w*(.082+j*.12))+'" cy="'+(y+h*(.47+.06*Math.sin(j*5)))+'" r="'+(w*.025)+'" fill="url(#lamp)" class="glow"/>')
 if(rain())out('<svg x="'+x+'" y="'+y+'" width="'+w+'" height="'+h+'" overflow="hidden"><g class="rain">'+Array.from({length:90},(_,i)=>'<path d="M'+((i*193)%w)+' '+((i*127)%(h+80)-80)+'l-6 18" stroke="#daf3ff" stroke-width="1.5" opacity=".5"/>').join('')+'</g></svg>')
}
function ping(f=520){if(s.muted)return;try{ctxAudio=ctxAudio||new (window.AudioContext||window.webkitAudioContext)();if(ctxAudio.state==='suspended')ctxAudio.resume();let o=ctxAudio.createOscillator(),a=ctxAudio.createGain(),t=ctxAudio.currentTime;o.frequency.value=f;a.gain.setValueAtTime(.047,t);a.gain.exponentialRampToValueAtTime(.0001,t+.25);o.connect(a);a.connect(ctxAudio.destination);o.start();o.stop(t+.26)}catch(e){}}
function visit(i){
 if(locked)return
 poi=i;let aim=pos()[i],prev=heroX;heroX=aim
 let g=$('hero');if(!g||Math.abs(aim-prev)<3){openPlace();return}
 locked=true;let ms=Math.min(530,Math.abs(aim-prev)*12+150)
 g.style.transition='transform '+ms+'ms linear';g.style.transform='translateX('+((aim-prev)*W/100)+'px)';g.classList.add('step')
 setTimeout(()=>{locked=false;openPlace()},ms)
}
function pos(){return {H:[18,55,86],A0:[18,50,82],A1:[15,51,85],A2:[23,55,85],B0:[16,50,84],B1:[19,51,84],B2:[19,50,84]}[s.k]}
function go(m){mode=m;feed='';draw()}
function home(t=''){mode='home';feed=t;target=null;curRoad=null;battle=null;draw()}
function done(msg,cost=0){if(cost)advance(cost);jot(msg);home(msg);ping(784)}
function intro(title,desc,actions,sub=''){panelData={title,desc,actions,sub};go('detail')}
function leave(){if(mode==='home')return;if(mode==='relic'){go('street');return}if(mode==='relicCopy'){go('relicBook');return}if(mode==='relicBook'){go('journal');return}if(mode==='wand'){go(prevPage);return}if(mode==='battle'){finishBattle('flee');return}if(mode==='way'){go('map');return}if(mode==='confirm'){go('journal');return}home()}
function header(title='',back='返回'){
 rect(0,0,W,72,dark);rect(0,69,W,3,'#c8a75e')
 if(mode==='home'){
 text(loc(s.k),22,44,mob?29:32,cream,'start',800,'serif')
 if(!mob)text(T[s.k].region==='A'?'麦河平原':'风车高地',175,43,17,gold,'start',600)
 text('第'+day()+'日　'+periods[phase()]+' · '+days[climate()],mob?W-22:W/2,43,mob?20:21,'#fff4cf',mob?'end':'middle',600)
 if(!mob)text('体力 '+num(s.hp)+' / 48　　'+s.coins+' 铜　　麦饼 '+s.food, W-23,43,19,cream,'end',600)
 }else{
 text(title,24,45,mob?27:29,cream,'start',700,'serif',W-178)
 if(!mob)text((mode==='talk'?'第 '+day()+' 日 · '+days[climate()]:loc(s.k)+'   /   '+timeName())+'   ·   '+s.coins+' 铜',W-170,43,17,gold,'end',600)
 btn(W-135,12,114,46,back,leave,'nav',19)
 }
 Y=72
}
function homeView(){
 header()
 let h=mob?214:382,base=Y+h*.921;showBg(bg[s.k],0,Y,W,h)
 if(s.k==='H'&&!s.flags.play||s.k==='B1'&&!s.flags.baffle||s.k==='B2'&&!s.flags.ward)spr('puff_flying',W*.69,Y+h*.53,mob?45:70,false,'float')
 if(s.k==='A0')spr('crab',W*.91,base-10,mob?58:89,true,'idle')
 let people=locals();people.forEach((f,i)=>{let x=W*(i===0?.74:.275),sz=mob?64:102,cb=()=>speak(f);begin(f.n,cb);spr(['cheng','gardener','shepherd','sister'][f.sprite-3],x,base-(mob?6:14),sz,!i,'idle');circle(x,base-sz-(mob?14:26),mob?11:14,'#fff4cd',brown);text('···',x,base-sz-(mob?9:21),16,ink,'middle',900);end(cb)})
 out('<g id="hero">');spr('mage',heroX*W/100,base+1,mob?76:120,false,'idle');out('</g>')
 pos().forEach((n,i)=>{const x=W*n/100,y=Y+h*(mob?.21:.27);let caption=tags[s.k][i],w=caption.length*(mob?18:20)+34,cb=()=>visit(i)
 begin(caption,cb);rect(x-w/2,y-21,w,39,'#132e2bed',9,'#f6dc98',1.7);text(caption,x,y+6,mob?18:19,'#fff7da','middle',700);out('<path d="M'+(x-7)+' '+(y+18)+'h14l-7 8Z" fill="#ffe29c"/>');rect(x-(mob?62:110),y+25,mob?124:220,h*.29,'transparent');end(cb)})
 Y+=h;rect(0,Y-2,W,3,'#bc9456');Y+=10
 if(mob){text('体力 '+num(s.hp)+' / 48　　 '+s.coins+' 铜　　麦饼 '+s.food,W/2,Y+22,19,green,'middle',650);Y+=38}
 let start=Y;Y=wrap(feed||message(s.k),28,Y+F,W-56,F,feed?brown:ink,6)+3;Y=Math.max(Y,start+(mob?80:62))
 let news=()=>go('street');let bar=mob?92:49;begin('街头见闻',news);rect(28,Y,W-56,bar,'#f4e7c5',9,'#d8bd7b');text('街头见闻  ›',43,Y+(mob?25:31),17,brown,'start',700);if(mob){text(T[s.k].region==='A'?'麦河平原':'风车高地',W-42,Y+25,17,green,'end',600);wrap(localNews(),43,Y+54,W-90,17,ink,2)}else text(localNews(),158,Y+31,18,ink,'start',500,'',W-205);end(news);Y+=bar+10;
 if(people.length){grid(people.map(f=>['交谈 · '+f.n,()=>speak(f),'pale',mob?20:18]),people.length,mob?53:41)}
 else {grid([['看看谁在附近',()=>go('people'),'pale',18]],1,mob?53:41)}
 grid([['出发',()=>go('map'),'main'],['装杖试光',()=>wand('home')],['歇脚',()=>go('rest')],['手札',()=>go('journal')]],mob?2:4,mob?64:54)
 if(mob){text('点招牌或人物互动，点「出发」选路。',W/2,Y+20,18,muted,'middle');Y+=36}
 else{text('点击招牌或人物　 ·　 ← → 走动　 E 互动　 M 出发　 B 装杖　 J 手札',W/2,Y+14,15,muted,'middle');Y+=28}
}
function place(i){poi=i;heroX=pos()[i];openPlace()}
function openPlace(){actions()}
function detail(){
 const d=panelData;header(d.title);let h=mob?183:250;showBg(bg[s.k],0,Y,W,h)
 if(d.title==='桥上擂台'||d.title==='桥下讲堂')spr('crab',W*.72,Y+h*.91,mob?84:104,true,'idle')
 if(['晒谷场的戏台','坡顶牧场','巢边路灯'].includes(d.title)&&!(d.title==='巢边路灯'&&s.flags.ward)&&!(d.title==='坡顶牧场'&&s.flags.baffle))spr('puff_flying',W*.69,Y+h*.74,mob?76:92,true,'float')
 if(d.who==='小澄')spr('cheng',W*.68,Y+h*.92,mob?102:139,true,'idle')
 Y+=h+16
 if(d.who){text(d.who,30,Y+22,20,jade,'start',750);Y+=34}
 p(d.desc,ink,mob?22:21)
 if(d.sub){hr();p(d.sub,brown,F-1)}
 grid(d.actions,mob?2:Math.min(d.actions.length===4?2:3,d.actions.length),mob?61:55)
}
const targets={mill:'水车校准灯 · 目标 50',cable:'空斗信号 · 目标 110',otter:'小獭 · 治疗 10（表读 −10）',sheep:'小羊 · 治疗 25（表读 −25）',baffle:'牧场边灯 · 遮光至 0',ward:'巢边灯 · 遮光至 0',light:'灯赛 · 小灯、雪盐与蜜珀'}
let hintLevel=0
function tryTask(k){hintLevel=0;target=k;wand('detail')}
function wand(from){if(from!=='detail')target=null;prevPage=from;focusSlot=0;go('wand')}
function chooseStone(i){if(equip(i,focusSlot)){feed='';if(i&&s.slots[1]===0&&focusSlot===0)focusSlot=1;ping(550+80*i)}else feed='这片已经在杖上了。先点已装的槽，再取下。';draw()}
function testWand(){
 let value=cast().x
 if(!target){measure();feed='已记下读数 '+num(value)+'。';ping(590);draw();return}
 let answer=task(target)
 if(answer){done(answer,1);return}
 const delta=value-goal(target)
 if(delta)feed='读数 '+num(value)+'，比目标'+(delta>0?'高':'低')+'了 '+num(Math.abs(delta))+' 刻。'
 else feed=target==='light'?'刻度对了。司灯人要看的是小灯、雪盐和蜜珀。':'刻度对了。还得留一片吸光石在灯座里。'
 draw()
}
function requestHint(){
 const dark=['灯得亮着，表针却得指零。','索桥镇的磨镜棚里，有种晶片常拿来护眼。','去磨镜棚借吸光石，卸下其他晶片，只装这一片。']
 const heal=['治伤时，表针该在零的哪一边？','柳堤医馆有种晶片，能把光反过来。',target==='sheep'?'用强灯，只装一片青苔晶。':'用小灯，只装一片青苔晶。']
 const hints={
  mill:['先把晶片取下。哪盏灯离五十刻更近？','从四十刻起步，还差多少？','用小灯，只装一片雪盐。'],
  cable:['先看两盏灯各能照到哪一刻。','从一百刻起步，还差多少？','用强灯，只装一片雪盐。'],
  otter:heal,sheep:heal,baffle:dark,ward:dark,
  light:['盯着第一槽后面的读数看。','雪盐添的十刻，经过蜜珀也会翻倍。',s.flags.light?'用小灯，先装蜜珀，再装雪盐。':'用小灯，先装雪盐，再装蜜珀。']
 }
 feed=hints[target][hintLevel]
 hintLevel=Math.min(2,hintLevel+1)
 draw()
}
function bench(){
 header(target?targets[target]:'随身试光台',prevPage==='battle'?'回战斗':'返回')
 Y+=15;grid([['小灯 40',()=>{s.power=40;feed='';draw()},s.power===40?'main':'base'],['强灯 100',()=>{s.power=100;feed='';draw()},s.power===100?'main':'base']],2,46)
 const h=mob?143:156,trace=cast();rect(26,Y,W-52,h,'#203d39',12,'#ad8745',2)
 text(s.slots.length===1?'单槽木杖':'双槽木杖',48,Y+29,17,gold,'start',650)
 text('光源 → 槽位 → 验光表',W-47,Y+29,16,'#dedac2','end')
 let mid=Y+h*.57
 line(65,mid,W-74,mid,'#8f6234',13);line(65,mid-3,W-74,mid-3,'#cd9a50',3);circle(66,mid,16,gold,'#7a532b',4)
 text(s.power,65,mid+5,14,ink,'middle',700)
 let places=s.slots.length===1?[W*.45]:[W*.32,W*.58]
 s.slots.forEach((c,j)=>{
 let x=places[j],fn=()=>{focusSlot=j;feed='';draw()}
 begin('第'+(j+1)+'槽 '+stones[c].name,fn);circle(x,mid,38,focusSlot===j?'#fbda88':'#987447',focusSlot===j?'#fff0c3':'#6e492e',3);circle(x,mid,30,'#1d2b32','#88612d',2)
 crystalArt(c,x,mid,49);text(stones[c].name,x,mid+56,17,cream,'middle',600);end(fn)})
 rect(W-154,mid-31,105,62,'#fff3cb',12,'#cea461',3);text(num(trace.x),W-101,mid+8,26,brown,'middle',800)
 Y+=h+12
 text('逐片读数　'+trace.steps.map(num).join('   →   '),30,Y+21,20,ink,'start',700)
 text('槽 '+(focusSlot+1)+' 已选',W-31,Y+20,17,brown,'end',600);Y+=38
 let list=stones.map((v,i)=>i).filter(i=>i>0&&s.stock[i]>0),cols=mob?2:4,w=(W-56-10*(cols-1))/cols
 list.forEach((i,j)=>{let x=28+(j%cols)*(w+10),y=Y+Math.floor(j/cols)*80,fn=()=>chooseStone(i)
 begin('装入'+stones[i].name,fn);rect(x,y,w,70,avail(i)>0?'#fffcef':'#ece5cc',9,'#c9b993');crystalArt(i,x+34,y+33,45)
 text(stones[i].name+'  '+(avail(i)?'×'+avail(i):'在杖上'),x+66,y+27,18,stones[i].ink,'start',700)
 text(stones[i].op,x+66,y+51,16,muted);end(fn)})
 Y+=Math.ceil(list.length/cols)*80
 grid([['取下',()=>chooseStone(0)],['交换顺序',s.slots.length>1?()=>{s.slots.reverse();focusSlot=0;feed='';draw()}:null],['全部卸下',()=>{s.slots.fill(0);focusSlot=0;feed='';draw()}]],3,49)
 let hint=target==='light'?'这次用小灯，目标 '+(s.flags.light?90:100)+' 刻。':(target==='ward'||target==='baffle')?'黑片会留在灯座里，随时可以取回。':'先点槽，再点晶片。试光不耗时间，装好的杖可直接带走。'
 p(feed||hint,feed?brown:muted,18)
 grid([['试光并记录',()=>{let v=measure();feed=(s.slots.every(c=>c===4)&&s.slots.length===2?'第一片挡住了光。第二片装上去，表针却往回走了。':s.flags.noteorder&&s.slots.includes(1)&&s.slots.includes(3)&&s.power===40?'同一盏灯，只换了次序就差了十刻。带去桥下给大伙儿看看？':'已记入手札。读数 '+num(v)+'。');draw()}],[target?'照此施法':prevPage==='battle'?'返回战斗':'带上法杖',target?testWand:leave,'main']],2,57)
 if(target)grid([[['找条线索','再听一句','查看一种解法'][hintLevel],requestHint]],1,46)
}
function crystalArt(i,x,y,z){if(i>1)spr(['','','moss','amber','obsidian'][i],x,y+z/2,z);else if(i===0)text('＋',x,y+10,30,'#fee7b6','middle');else out('<g transform="translate('+x+' '+y+') scale('+(z/52)+')"><path d="M0 -23L16 -9L12 11L-1 23L-15 7L-13 -12Z" fill="#bcddeb" stroke="#6d8caa" stroke-width="2"/><path d="M0 -22L3 -1L-14 6L-13 -12Z" fill="#fdfbf3"/><path d="M0 -22L16 -9L3 -1Z" fill="#ddfcff"/><path d="M3 -1L12 11L-1 22Z" fill="#7395b4"/></g>')}
const dots={B0:[.43,.105],B1:[.156,.327],B2:[.75,.284],A2:[.15,.57],A0:[.636,.555],H:[.28,.851],A1:[.806,.85]}
function mapView(){
 header('麦河与风车高地');let hh=mob?358:307
 rect(0,Y,W,hh,'#e9e2bd')
 let points=k=>[W*dots[k][0],Y+hh*dots[k][1]]
 out('<path d="M0 '+(Y+hh*.53)+' q'+(W*.42)+' '+(hh*.13)+' '+(W*.36)+' '+(hh*.35)+' T'+W+' '+(Y+hh*.75)+'" stroke="#a6cbd1" stroke-width="18" fill="none"/>')
 let valid=roads().map(to)
 for(let r of R){let here=[r.a,r.b].includes(s.k),used=s.paths.includes(r.name)
 line(...points(r.a),...points(r.b),here?'#b46237':used?'#437658':'#968c6d',here?5:3,used?'':'8 6')}
 for(let k of towns){
 let [x,y]=points(k),here=k===s.k,ready=valid.includes(k),fn=()=>{if(here)home();else if(ready){curRoad=roads().find(r=>to(r)===k);go('way')}else{feed=loc(k)+'不与此处直通。先经'+R.filter(r=>[r.a,r.b].includes(k)).map(r=>loc(r.a===k?r.b:r.a)).join('、')+'。';draw()}}
 begin(loc(k),fn)
 circle(x,y,here?17:12,here?brown:ready?jade:'#786e58',cream,3)
 if(s.found.includes(k))circle(x,y,4,gold)
 let ww=loc(k).length*19+20;rect(x-ww/2,y+12,ww,30,here?brown:ready?jade:'#fdf6db',6)
 text(loc(k),x,y+34,19,here||ready?cream:ink,'middle',650);end(fn)
 }
 Y+=hh+12
 p(feed||'你在'+loc(s.k)+'。橙色道路可以直接走，虚线还没走过。',ink,18)
 grid(roads().map(r=>[loc(to(r))+' · '+roadCost(r)[0]+' 段'+(roadCost(r)[1]==='通畅'?'':' / '+roadCost(r)[1]),()=>{curRoad=r;go('way')},'main',19]),2,mob?61:51)
 text('聚落 '+visitedTowns()+' / '+surveyTowns.length+'　　　　道路 '+visitedRoads()+' / '+surveyRoads.length,W/2,Y+17,18,muted,'middle');Y+=36
}
function fight(type,where='place'){if(s.hp<=0)s.hp=maxHP;startBattle(type,where);go('battle')}
function finishBattle(a){
 let r=combat(a);ping(a==='guard'?384:290)
 if(!r.end){draw();return}
 if(r.win&&curRoad){pass(r.text);return}
 if(r.win)advance()
 jot(r.text);home(r.text)
}
function battleView(){
 let b=battle,c=b.type==='crab',name=c?'镜甲蟹':'绒翼兽',h=mob?195:236
 header((b.turn+1)+' 回合　'+name,'撤退')
 showBg(b.where==='road'?7:bg[s.k],0,Y,W,h)
 spr('mage_cast',W*.25,Y+h*.93,mob?115:145)
 spr(c?'crab_raised':'puff_flying',W*.75,Y+h*(c?.94:.78),mob?116:146,true,'float')
 for(let [i,desc,val,mx] of [[0,'体力',s.hp,maxHP],[1,name,b.hp,b.max]]){
 let x=W*(i?.75:.25),ww=mob?208:278
 rect(x-ww/2,Y+9,ww,49,'#172c2aec',9);text(desc+'　'+num(val)+' / '+mx,x,Y+33,18,cream,'middle',600);rect(x-ww/2+11,Y+41,ww-22,8,'#756348',4);rect(x-ww/2+11,Y+41,(ww-22)*val/mx,8,i?'#eeaa69':'#8ed4a6',4)}
 Y+=h+17;p(b.log);p('下次攻击 '+enemyPower()+'　护阵余 '+b.guard+' 轮　杖光 '+num(cast().x),brown,19)
 grid([['朝对方施法',()=>finishBattle('hit'),'main'],['护阵 · 三轮',()=>finishBattle('guard')],['装杖试光',()=>wand('battle')],['治疗自己',cast().x<0?()=>finishBattle('self'):null],['麦饼 × '+s.food,s.food?()=>finishBattle('food'):null],c?['观察甲纹',()=>{battle.log='绿甲会把光反过来，强度减到四分之一。给它治伤，结果会怎样？';draw()}]:['照向空架',()=>finishBattle('lure'),'honey']],mob?2:3,57)
 p('护阵每轮抵消 10。换装和观察不耗回合。',muted,17)
}
function rest(){
 header('歇脚与补给')
 Y+=22;p(timeName()+'　'+days[climate()]+'　·　随身 '+s.coins+' 铜')
 p('体力 '+num(s.hp)+' / '+maxHP+'　　麦饼 '+s.food+' 张。休息和赶路会让时间过去，闲聊与试光不会。')
 hr();grid([['等一段',()=>{advance();home(timeName()+'。'+message(s.k))},'main'],['留宿至清晨',()=>{advance(4-phase());s.hp=maxHP;home('睡足一觉，体力恢复。'+s.log[0])},'main'],['麦饼 · '+price()+' 铜',s.coins>=price()?()=>{s.coins-=price();s.food++;draw()}:null],['吃一张 · 恢复 24',s.food&&s.hp<maxHP?()=>{s.food--;s.hp=Math.min(maxHP,s.hp+24);draw()}:null],['看河会告示',()=>go('bulletin')],['找人',()=>go('people')]],2,64)
 p('今天公仓还剩 '+s.flour+' 袋面粉。少于三袋，麦饼从两铜涨到四铜。住处由各地的学会提供。',muted,18)
}
function bulletin(){
 header('河会告示');Y+=18;p(timeName()+'　'+days[climate()]+'。明天是'+days[(climate()+1)%4]+'。');p('公仓存粉 '+s.flour+' 袋，麦饼 '+price()+' 铜。明早用去两袋后，送入 '+(heaps[(climate()+1)%4]+(s.flags.mill?1:0))+' 袋。'+(s.flags.mill?'磨溪夜班已开。':'水磨校准灯待修。'))
 hr();label('今天走哪一条路')
 for(let n of ['赶集船','风车山脚','山腰栈道','吊桥街']){let [cost,why]=roadCost({name:n});let x=R.find(r=>r.name===n)
 text(n,30,Y+20,F,ink,'start',650);text(loc(x.a)+' ↔ '+loc(x.b),W*.45,Y+20,17,muted,'middle');text(why+' · '+cost+' 段',W-29,Y+20,18,cost===2?brown:jade,'end',650);Y+=40}
 hr();p('磨谷日和入夜渡船需等拖船。雨天山脚泥泞。黄昏以后，翼兽围灯会耽搁山路。',muted,18)
 grid([['查行踪',()=>go('people')],['出发',()=>go('map'),'main']],2)
}
function peopleView(){
 header('熟人行踪');Y+=18
 for(let f of folk){let isHere=resident(f)===s.k
 spr(['cheng','gardener','shepherd','sister'][f.sprite-3],62,Y+74,70)
 text(f.n+'　·　'+loc(resident(f)),116,Y+25,21,ink,'start',700)
 text(rain()&&f.n==='小澄'?'雨天在工坊试灯':itinerary(f).map(loc).join(' → '),116,Y+60,17,muted,'start',500,'',W-138)
 if(isHere)btn(W-143,Y-5,112,44,'交谈',()=>speak(f),'main',18)
 Y+=98;hr()}
 p('从左到右依次为早市、午间、黄昏和入夜。他们出门时，店里也有人值班。',muted,18)
}
function journal(){
 header('旅行手札');Y+=16
 p('走过 '+visitedTowns()+' 处聚落、'+visitedRoads()+' 条路　·　'+(s.flags.survey?'测绘印已入册':s.slots.length+' 槽木杖')+(s.flags.wood?'　·　杖坯在袋中':''),jade,19)
 grid([['见闻',()=>{page=0;go('notes')}],['试光记录',()=>{page=0;go('records')}],['往事',()=>{page=0;go('log')}],['熟人行踪',()=>go('people')],['本地告示',()=>go('bulletin')],['走过的路',()=>go('map')],['旧物',()=>go('relicBook'),'honey'],['街头见闻',()=>go('street')]],mob?2:4,54)
 hr();label('旅人须知')
 p('想装第二片晶石？石拱城有旧杖行，柳堤医馆肯借杖，风车岭的工坊能改装。',ink,19)
 p('先点杖上的槽，再选晶片。光从左向右通过。战斗中换装不耗回合。走遍本区道路可得测绘印。',ink,19)
 grid([[s.muted?'打开音效':'关闭音效',()=>{s.muted=!s.muted;ping();draw()}],['重新出发',()=>go('confirm')]],2)
 p(storage?'行囊、体力和旅程保存在当前浏览器。重开页面回到聚落，对局从头开始。':'当前环境不能自动存档，关闭页面后进度会丢失。',muted,17)
}
function listView(){
 const items=mode==='notes'?s.notes:mode==='log'?s.log:s.reads
 header(mode==='notes'?'见闻':mode==='log'?'往事':'试光记录');Y+=20
 let cnt=mob?4:5
 if(!items.length)p(mode==='records'?'在试光台按下「试光并记录」，这里会留下水晶顺序和每一段读数。':'首页还是空的。去路上看看吧。')
 for(let value of items.slice(page*cnt,(page+1)*cnt)){p(value,ink,19);hr()}
 grid([['上一页',page>0?()=>{page--;draw()}:null],['回手札',()=>go('journal'),'main'],['下一页',(page+1)*cnt<items.length?()=>{page++;draw()}:null]],3)
}
function confirmReset(){header('重新出发');Y+=40;p('将清除这个浏览器里本次旅行的行囊、手札与道路记录，回到第一天的麦穗村。');grid([['保留进度',()=>go('journal'),'main'],['清除并重开',()=>{s=fresh();exchange=null;heroX=40;home()},'red']],2)}
function draw(){
 arr=[];callbacks=[]
 mob=window.innerWidth<700&&window.innerHeight>window.innerWidth;W=mob?556:1024;F=mob?21:20
 const views={talk:talkView,home:homeView,street:streetView,relic:relicView,relicBook,relicCopy,detail,map:mapView,way:wayView,wand:bench,battle:battleView,rest,bulletin,people:peopleView,journal,notes:listView,log:listView,records:listView,confirm:confirmReset}
 views[mode]();H=Math.max(mob?682:610,Y+10)
 const stage=$('game');stage.setAttribute('viewBox','0 0 '+W+' '+H)
 stage.style.aspectRatio=W+' / '+H;stage.style.height='auto';stage.style.maxWidth=mob?'100%':'min(1220px, max(740px, '+(W/H*98)+'dvh))'
 stage.innerHTML='<rect width="'+W+'" height="'+H+'" fill="'+paper+'"/>'+arr.join('')
 if(mode!==previousScene){window.scrollTo(0,0);previousScene=mode}
 save()
}
function call(i){if(locked||!callbacks[i])return;ping();callbacks[i]()}
$('game').addEventListener('click',e=>{
 let hit=e.target.closest('[data-i]');if(hit){call(+hit.dataset.i);return}
 if(mode==='home'&&!locked){let pt=$('game').createSVGPoint();pt.x=e.clientX;pt.y=e.clientY;pt=pt.matrixTransform($('game').getScreenCTM().inverse());if(pt.y>140&&pt.y<(mob?286:454)){heroX=Math.max(6,Math.min(94,pt.x/W*100));draw()}}
})
window.addEventListener('keydown',e=>{
 if(locked||e.ctrlKey||e.metaKey||e.altKey)return
 let k=e.key.toLowerCase();let hit=e.target.closest?.('[data-i]')
 if(hit&&(k==='enter'||k===' ')){e.preventDefault();call(+hit.dataset.i);return}
 if(k==='escape'){leave();return}
 if(mode!=='home')return
 if(k==='m')go('map');if(k==='j')go('journal');if(k==='b')wand('home')
 if(k==='arrowleft'||k==='arrowright'||k==='a'||k==='d'){e.preventDefault();heroX=Math.max(6,Math.min(94,heroX+((k==='arrowleft'||k==='a')?-4:4)));draw()}
 if(k==='e'||k==='enter'){let places=pos(),dist=places.map(x=>Math.abs(x-heroX));visit(dist.indexOf(Math.min(...dist)))}
})
window.addEventListener('resize',()=>{if(!locked)draw()})
draw()
