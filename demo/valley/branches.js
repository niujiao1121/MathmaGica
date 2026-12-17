const {make,saves}=require('./render.js'),assert=require('node:assert/strict')
let run,game
const titles=()=>[...game.innerHTML.matchAll(/aria-label="([^"]*)" class="hot" data-i="(\d+)"/g)].map(k=>k[1])
const start=(win=390)=>{for(let k in saves)delete saves[k];({run,game}=make(win))}
const has=t=>assert(game.innerHTML.replace(/<[^>]*>/g,'').includes(t),'not found '+t+'; '+game.innerHTML.replace(/<[^>]*>/g,''))
let actions=0
function tap(...names){for(let name of names){let b=titles().indexOf(name);assert(b!==-1,name+' missing from '+titles());run('call('+b+')');actions++}}
for(let w of [390,1280]){
 start(w)
 tap('歇脚','留宿至清晨','姐姐','那喊你什么？','船长，开船！')
 has('法师大人，您慢走。')
 assert(run("s.time===6 && s.k==='A0' && exchange.f===folk[0] && resident(folk[0])===s.k"))
 tap('多谢船长。','告别','手札','熟人行踪')
 has('麦穗村 → 麦穗村 → 石拱城 → 麦穗村')
 ;({run,game}=make(w))
 assert(titles().includes('姐姐'))
 tap('歇脚','等一段')
 assert(!titles().includes('姐姐')&&run("resident(folk[0])==='H'"))
 start(w);tap('歇脚','留宿至清晨','歇脚','等一段','姐姐');has('拖船还在装麦子')
 start(w);tap('出发','磨溪镇','直接前往','大水车','校准 · 50 刻')
 const now=run("s.time")
 tap('照此施法','照此施法')
 has('比目标高了 50 刻')
 assert(!/雪盐|小灯/.test(run('feed')))
 tap('找条线索');assert(!run('feed').includes('雪盐'))
 tap('再听一句');assert(!run('feed').includes('雪盐'))
 tap('查看一种解法');has('用小灯，只装一片雪盐。')
 tap('小灯 40','照此施法');has('比目标低了 10 刻')
 assert.equal(run('s.time'),now)
 tap('装入雪盐','照此施法')
 assert(run('s.flags.mill===1&&s.time===1+'+now))
 for(const k of ['otter','sheep','cable','baffle','ward','light']){
  start(w);run("tryTask('"+k+"')");tap('照此施法')
  assert(run('!s.flags.'+k+'&&hintLevel===0&&s.time===0'))
  tap('找条线索','再听一句','查看一种解法')
  assert(run('hintLevel===2&&s.time===0&&feed.length>0'))
 }
 start(w);tap('姐姐','那喊你什么？','船长，开船！');has('法师大人，您慢走。');tap('我还没上过课呢。');has('我也还没出师呀。');tap('去桥下听课');has('瘸腿');assert(run("s.flags.captain&&s.k==='A0'&&s.time===1"))
 tap('返回','出发','麦穗村','直接前往','歇脚','留宿至清晨','姐姐');has('老位子')
 start(w);tap('姐姐','那喊你什么？','姐。');has('小名');tap('告别','姐姐');has('好听的');tap('船长，开船！','多谢船长。');has('师傅听见没有')
 start(w);tap('阿稔','跟着他蹲下','它们在给谁让路？');has('老驿道');tap('告别','露天戏台','听后台排戏','替他接下一句','听下去','这四拍留给谁？');has('和声');assert(run("s.time===0"))
 tap('出发','磨溪镇','直接前往','街头见闻','看看轮轴旁的值夜板','返回','返回','出发','麦穗村','直接前往','歇脚','等一段','阿稔','磨坊那四声铃？');has('才肯回来吃草')
 start(w);tap('出发','柳堤镇','直接前往','歇脚','等一段','葵姨','伸出手');has('单手划船');tap('去医馆','取青苔晶','巡诊船','看小獭 · 治疗 10','小灯 40','装入青苔晶','照此施法');has('松开你的手指')
 tap('巡诊船','看小羊 · 治疗 25','强灯 100','照此施法','柳堤医馆','借双槽医杖','葵姨','什么时候还？');has('小徒弟')
 for(let [option,check] of [['左边的。','我爹做的'],['右边的。','当着我爹的面'],['看不出差别。','第七只']]){
  start(w);run("s.k='B1';home()");tap('小澄',option);has(check);tap('你那只没刻戳？','告别');run("s.flags.light=1;home()");tap('小澄','为什么？');has('澄」字');assert(run('s.flags.signed'))
 }
 start(w);run("s.k='A0';s.flags.notedark=1;s.flags.darkRead='100 → 0 → −25';home()");tap('桥下讲堂','演示我的发现');has('那第二片');tap('交给他们复试','桥下讲堂','看看讲义');has('我那盏也行');tap('回到讲堂','返回','姐姐','这也能抵船钱？','把讲义还给姐姐');has('航图')
 start(w);run("s.k='A0';s.flags.noteorder=1;home()");tap('桥下讲堂','演示我的发现');has('少了十刻')
}
console.log('Story interactions verified',actions)
let count=0,depth=0;start()
for(let time=0;time<16;time++)for(let index=0;index<4;index++)for(let flags of [{},{captain:1},{critique:1,light:1,flock:1,seenA2:1,otter:1,sheep:1,loan:1,wand:"loan"},{taught:1,signed:1,notedark:1,loan:1,otter:1,sheep:1,flock:1}]){
 function re(seq){run('s=fresh();s.time='+time+';s.flags='+JSON.stringify(flags)+';s.k=resident(folk['+index+']);home();speak(folk['+index+'])');for(let m of seq)run('call('+m+')')}
 function explore(seq){re(seq);assert(seq.length<7);depth=Math.max(depth,seq.length);count++;const l=titles();assert(!/undefined|NaN|PLACEHOLDER/.test(game.innerHTML));assert(l.length>1)
 for(let i=1;i<l.length;i++){re(seq);run('call('+i+')');if(run("mode==='talk'"))explore([...seq,i]);else assert(!/undefined|NaN/.test(game.innerHTML))}
 }
 explore([])
}
console.log('All branch panels',count,'max followups',depth)
