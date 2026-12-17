const streets={
 H:['「去石拱城的，上船喽——」姐姐还没解缆绳，正往你这边望。','磨坊开闸了。去石拱城的船得等一等。','戏班挪进谷仓排戏，孩子们扒着门缝往里瞧。','满村的床单都晒出来了。阿稔家的羊也白得晃眼。'],
 A0:['鱼市刚散。来晚的学生翻过竹筐，坐在了最后一排。','河水一退，桥脚露出一行歪字「到此学会了浮水」。','桥下挤满了躲雨的人。讲师把黑板往外搬了半步。','北冠的信使过桥，马背上挂着两个标了「易碎」的包袱。'],
 A1:['诊金箱里除了零钱，还有两颗鸡蛋。','医馆门口的长凳搬到了柳树下。等着看病的坐一头，等船的坐一头。','雨点打在棚布上。几只手从底下伸出来，托起了积水的地方。','药草摊前排起了长队。原来隔壁来了个卖糖的。'],
 A2:['上游把水让给了渡船。磨盘慢了，木匠才得空锯两根料。','三副磨盘一齐转，隔河打招呼得靠手势。','晒木场支起了雨棚，几个木匠正在棚下打牌。','停磨时，学徒的脚尖还跟着什么打了四下拍子。'],
 B0:['海船捎来了新雪盐。讲师预订的那一匣，已经送去石拱城了。','山下多送了几袋面。夜摊的炉子早早就烧上了。','大伙儿都往檐下躲，只有卖灯的，端着灯往雨里走。','卖灯的两家把摊子摆在对面。中间那家卖影子戏的，正好省了灯钱。'],
 B1:['索斗卸下面粉，回程捎上了医馆订的铜箍。','磨溪忙着碾粮。连夜送上山的木料堆到了窗沿。','小澄在门外排了三块木头，谁要替她收，她就跟谁急。','哪儿都在刨木头。连羊毛里都沾了点松香。'],
 B2:['学徒磨坏的镜片全挂在墙头。朝哪边看，都有一小块蓝天。','去北冠的包袱系了两道绳，怕颠坏了里头的镜子。','隔着雨幕，看不清对面的旗。索工改用灯号报班。','磨镜棚换了块新招牌。旧的那块，翻个面做了棋盘。']
}
function localNews(){
 const f=s.flags,k=s.k
 if(k==='H'&&phase()===3)return '一群羊挨挨挤挤过了草场，正中间偏偏空出一条路。'
 if(k==='H'&&phase()!==0&&climate()===0)return '台下头排摆了三张小凳。凳面还沾着昨天晒麦的谷壳。'
 if(k==='H'&&f.captain&&phase()===0)return '姐姐拿两根指头压了压帽檐，给你腾出船头的老位子。'
 if(k==='A0'&&f.taught)return '桥下的讲义抄到第三份，连页边那只小螃蟹也照样画了三遍。'
 if(k==='A0'&&(f.notedark||f.noteorder))return '讲台上空出半块黑板。「谁有新鲜事，借各位一支粉笔。」'
 if(k==='A1'&&f.otter&&f.sheep)return '船医刚把两张名牌摘下来，下一位病人已经衔着绳子游过来了。'
 if(k==='A2'&&f.mill&&phase()>=2)return '磨坊门口添了两双木屐。上夜班的兄弟俩到了。'
 if(k==='B0'&&f.wet)return '最经得住雨的那盏灯，挂在全街最宽的屋檐底下。'
 if(k==='B1'&&f.baffle)return '帆布终于不用天天补了。牧人把补衣针还给了裁缝。'
 if(k==='B2'&&phase()>=2)return f.ward?'索工撤下了绕路牌。最后一班车，今晚能准点走。':'巢边的灯罩上趴满了绒翼兽，远看像颗毛栗子。'
 return streets[k][climate()]
}

function streetView(){
 header(loc(s.k)+' · 街头见闻');Y+=20
 p(localNews());grid([['看看'+relics[s.k][0],()=>go('relic'),'honey']],1,55)
 hr();label('河会的账板')
 p('公仓余粉 '+s.flour+' 袋，麦饼 '+price()+' 铜。明早预计收粉 '+(heaps[(climate()+1)%4]+(s.flags.mill?1:0))+' 袋。')
 label('本地的去路')
 for(let r of roads()){
 let [cost,why]=roadCost(r)
 text(r.name,30,Y+20,F,ink,'start',650);text('往'+loc(to(r)),W*.46,Y+20,18,muted,'middle')
 text(why+' · '+cost+' 段',W-29,Y+20,18,cost===2?brown:jade,'end',650);Y+=41}
 hr();grid([['看分水牌',()=>go('bulletin')],['查行踪',()=>go('people')],['记在手札',()=>{learn('street'+localNews(),loc(s.k)+' · '+localNews());home('这条见闻已经记进手札。')}],['出发',()=>go('map'),'main']],2,58)
}

function showLesson(){
 const f=s.flags,dark=f.notedark
 if(f.taught){
  intro('留在桥下的讲义','讲义的背面多了一行歪歪扭扭的小字。\n「回家试了三遍。先生，我那盏也行。」',[['回到讲堂',()=>place(0),'main']],f.lectureText||'讲义已送到渡口。');return
 }
 if(!dark&&!f.noteorder){
  intro('半块空黑板','「我能讲的都写在左边了。右边留给诸位。」\n讲师搁下粉笔。\n「哪天发现我说错了，劳驾，来这儿写上。」',[['拿出法杖',()=>wand('home'),'main'],['回到讲堂',()=>place(0)]],'黑板边上钉着两张车票。一张去长风灯市，一张去索桥镇。');return
 }
 const sample=dark?f.darkRead:'小灯 40 刻。雪盐在前，读 100。蜜珀在前，读 90。'
 const line=dark?'「等一下。第一片过去，已经是零了。」\n前排的姑娘把粉笔按在那个零上。\n「那第二片，挡住的是什么？」':'「两片晶石，跟刚才一样。一盏灯，也没换过。」\n卖鱼的大叔把袖子往上一撸。\n「少了十刻？来来，让我自己装一回。」'
 intro('桥下讲堂 · 你的那半块黑板',line,[
 ['交给他们复试',()=>{f.taught=1;f.lectureText=sample;learn('teacher','桥下讲堂　'+sample+'　讲师把我的名字写在了题目底下。');s.coins+=3;done('渡船催了三遍。前排的人还在排着队试灯。\n收到 3 铜讲义抄写费。',1)},'main'],['再看看笔记',()=>{page=0;go('records')}]],sample)
}
const relics={
 H:['戏台的旧提词板','「马儿踏过青石桥——」\n后面空了四拍。\n有人拿小字补了句唱词，又叫班主一笔勾了。','边上另写了一行。\n「留给对岸。听不见也要等。」'],
 A0:['桥墩上的铜规','铜板上一溜十七道缺口，只有一道亮得照人。\n旁边的木匠接过你的法杖，往里一搁。严丝合缝。','铜板背面刻着一排长短不一的灯杆。\n「大水那年，十七镇送来灯杆，没两根能换着用。」'],
 A1:['医馆的借用匣','匣盖上钉着半根断杖。杖身是两色木头拼的，铜箍上并排三个印。\n一尾鱼，一把锯，一轮缺了角的月亮。','夹层里有张免过桥费的旧票。\n「领票人须常备一匣，供学徒拆用。」'],
 A2:['轮轴旁的值夜板','「初七。河浅，停磨。夜半听见铃响。」\n底下记了四道短横。\n「初八。还是四声。问过了，渡口没船。」','另一人的笔迹更浅。\n「对岸排戏吧。」'],
 B0:['灯铺的旧保修票','一张褪色的收据。\n「桥下公演。旧杖拆作零件，当场拼成两根。一归讲堂，一归柳堤。」','三家作坊在票尾各盖了一个印。\n鱼，锯，还有一轮缺了角的月亮。'],
 B1:['门背的退货单','「北关订灯座三车。装车前，先试送货签。」\n三栏都填了车钱。载货一栏，三回都是空的。','纸背是小澄的字。\n「要是从山脊上牵根索过去，得用多长的绳？」'],
 B2:['磨镜人的包袱布','摊开包袱布，里头是三张货签。目的地都填了「雪门驿院正中」。\n签收人却是裁缝、铁匠和城东的面包师。','信使的附言。\n「三面镜子都好好的。还请您亲自来一趟。」']
}
const links=[
 ['A0','A1','铜规与免票','全河的杖身都照着桥上那道缺口做。医馆那一匣零件，果然也能安在自家的旧木杖上。'],
 ['A1','B0','两根旧杖的下落','鱼，锯，缺角的月亮。三枚印记全对上了。当年在桥下拼好的那两根杖，有一根就钉在柳堤的匣盖上。'],
 ['H','A2','没唱出来的四拍','戏班在等对岸开口。对岸的磨工以为，听见的是戏班排戏。'],
 ['B1','B2','去冬的三趟空车','三张货签都送到了雪门，没一张落进驿院。要是那天传送的是三辆载人的车呢？']
]

function relicView(){
 const k=s.k,[title,desc,extra]=relics[k]
 if(!s.flags['seen'+k]){
  s.flags['seen'+k]=1
  for(let [a,b,n,t] of links)if([a,b].includes(k)&&s.flags['seen'+a]&&s.flags['seen'+b]){learn('pair'+a+b,'【'+n+'】'+t);jot('对照'+loc(a)+'和'+loc(b)+'的旧物，手札添了一则见闻。')}
 }
 header(title);Y+=25;p(desc);p(extra,brown,19);hr()
 for(let [a,b,n,t] of links)if([a,b].includes(k)){
 let other=a===k?b:a
 if(s.flags['seen'+other]){label(n+'　·　'+loc(other));p(t,green,19)}
 else p('线索　·　与'+loc(other)+'的旧物对照。',muted,18)
 }
 grid([['回街头',()=>go('street')],['翻看旧物',()=>go('relicBook'),'main']],2,57)
}
function relicBook(){
 header('手札里的旧物');Y+=15
 let known=towns.filter(k=>s.flags['seen'+k])
 p('已看过 '+known.length+' / 7　·　到各地的「街头见闻」查看旧物。相关的记录会放在一起。',green,18)
 grid(towns.map(k=>[known.includes(k)?relics[k][0]:loc(k)+' · 未看',known.includes(k)?()=>headerRelic(k):null,'base',18]),2,51)
 hr();label('合起来读')
 let lines=links.filter(([a,b])=>s.flags['seen'+a]&&s.flags['seen'+b])
 if(!lines.length)p('还没有能对得上的记录。',muted,18)
 for(let [, ,n,t] of lines)p(n+'　'+t,ink,18)
 grid([['回手札',()=>go('journal'),'main']],1,53)
}
let bookAt='H'
function headerRelic(k){bookAt=k;go('relicCopy')}
function relicCopy(){let [title,desc,extra]=relics[bookAt];header(loc(bookAt)+' · '+title);Y+=22;p(desc);p(extra,brown);grid([['回到旧物页',()=>go('relicBook'),'main']],1,57)}
