// A scene is one exchange. Offer a response in the same screen as the line that prompts it.
const folk=[
 {n:'姐姐',sprite:6,stops:['H','A0','A1','H'],actor:'sister'},
 {n:'葵姨',sprite:4,stops:['A1','A0','A1','A1'],actor:'gardener'},
 {n:'小澄',sprite:3,stops:['B1','B2','B0','B1'],actor:'cheng'},
 {n:'阿稔',sprite:5,stops:['H','H','A2','H'],actor:'shepherd'}
]
let exchange=null
function converse(f,lines,options=[],stage=''){
 exchange={f,lines,options,stage};go('talk')
}
function talkView(){
 const {f,lines,options,stage}=exchange
 header(loc(s.k)+' · '+periods[phase()],options.some(o=>o[0]==='告别')?'返回':'告别')
 let h=mob?208:265
 showBg(bg[s.k],0,Y,W,h)
 spr('mage',W*.29,Y+h*.93,mob?112:153,false,'idle')
 spr(f.actor,W*.70,Y+h*.93,mob?108:151,true,'idle')
 Y+=h;rect(0,Y-3,W,3,'#bd9859');Y+=15
 rect(26,Y,Math.max(116,f.n.length*24+46),42,jade,6)
 text(f.n,26+Math.max(116,f.n.length*24+46)/2,Y+29,22,cream,'middle',700,'serif');Y+=51
 if(stage)p(stage,muted,mob?19:18)
 for(const line of lines.split('\n'))p(line,ink,mob?24:23)
 Y+=7
 grid(options.map(([title,cb,style],i)=>[title,cb,style||(i===0?'main':'base'),mob?21:20]),mob||options.length===1?1:2,mob?59:56)
}
function leaveTalk(){home()}
function toRoad(name){curRoad=roads().find(r=>r.name===name);if(curRoad)go('way');else home()}
function speak(f){
 let v=s.flags
 const say=(l,o=[],a='')=>converse(f,l,o,a)
 const bye=['告别',leaveTalk],book=['翻开手札',()=>go('journal')],map=['看看地图',()=>go('map')]
 const ship=['去渡口',()=>place(2)],course=['去桥下听课',()=>place(0)],clinic=['去医馆',()=>place(1)],boat=['上巡诊船',()=>place(0)]
 const more=(q,l,opts=[bye],a='')=>[q,()=>say(l,opts,a)]
 if(f.n==='姐姐'){
  if(v.taught&&!v.sisClass&&!(v.captain&&!v.landed&&s.k==='A0')){
   const back=()=>{v.sisClass=1;home('姐姐把那张讲义仔细卷好，塞进了装航图的竹筒。')}
   return say('今天有个客人，拿了张讲义抵船钱。\n你看看，底下签的是谁的名字？',[
    ['这也能抵船钱？',()=>say('别人不行。\n我家法师头一回给人讲课，怎么也值一趟船钱吧。',[['把讲义还给姐姐',back]])],
    ['把讲义还给姐姐',back]
   ])
  }
  if(s.k==='H'&&phase()===1)return say('拖船还在装麦子。\n你替我盯着点儿船尾。我去买两个饼，咱俩一人一个。',[ship,bye])
  if(s.k==='H'&&phase()===0){
   const board=['去看船班',()=>toRoad('赶集船')]
   if(v.captain)return say('法师大人，老位子？\n今儿船头有点儿溅水，书搁我这儿吧。',[['有劳船长。',()=>toRoad('赶集船')],map])
   if(v.tease)return say('今儿还想坐我的船？\n行。那你可得先叫声好听的。',[captain(),board])
   if(v.sisAsk)return say('快上来，给你占着座呢。',[captain(),board])
   function captain(){return ['船长，开船！',()=>{v.captain=true;v.landed=0;jot('姐姐头一回让我叫她船长。');curRoad=roads().find(r=>r.name==='赶集船');pass();if(resident(f)===s.k)speak(f)}]}
   return say('一会儿上了船，能不能别喊我姐？',[
    ['那喊你什么？',()=>{v.sisAsk=true;say('船长。\n……就从这儿到石桥底下。',[captain(),['姐。',()=>{v.tease=1;say('哎。\n……你等着。上了船我也喊你小名。',[board,bye])}]])}],board])
  }
  if(s.k==='A0'){
   if(v.captain&&!v.landed){v.landed=1;return say('石拱城到了。\n法师大人，您慢走。',[
    [v.crab||v.taught||v.heard?'这就算法师了？':'我还没上过课呢。',()=>{v.landed=1;say(v.crab||v.taught||v.heard?'你喊了我一声船长，许我也过过瘾嘛。':'我也还没出师呀。',[course,bye])}],
    ['多谢船长。',()=>{v.landed=1;say('不客气。\n……哎，刚才那声，师傅听见没有？',[course,bye])}]
   ])}
   return say('去桥底下听课，别坐头一排。',[more('听不清怎么办？','隔着两条街都听得清。\n上回讲点火，烧掉了第一排三顶帽子。',[course,bye]),course])
  }
  if(s.k==='A1'){
   if(v.untied===day())return say('算了，让它睡吧。\n我明早再来取外套。',[boat,bye])
   if(v.sheep)return say('我说怎么解不开缆绳。\n劳驾，把刚治好的那位从绳子上请下去。',[
    ['牵开小羊',()=>{v.untied=day();home('小羊换了个地方卧下。这回挑中了姐姐的外套。')}],boat])
   return say('葵姨叫我捎两个病人回去。问她要几张船票，她说等会儿再数。',[more('怎么还得数？','说是小的那只老往别人兜里钻，逮谁跟谁走。',[boat,bye]),boat])
  }
  if(s.slots.length===2)return say('别收，给我再看一眼。\n你小时候拿'+(v.wand==='craft'?'这根杖':'根树枝')+'当船桨，划了半天，船还拴在岸上呢。',[more('明早还走吗？','走。你要赶船，来敲我窗户。\n轻点儿，别又把爹也叫起来。',[ship,bye]),bye])
  return say('给你留了盏灯。\n进屋时往高了提，门槛上睡着猫呢。',[['进屋歇脚',()=>go('rest')],ship])
 }
 if(f.n==='阿稔'){
  if(s.k==='A2')return say(v.mill?'今天来晚了。人家把第三袋都给装好了。\n唉，早知道牵头驴来。':'天快黑了。看不清斗上的刻线，师傅就得停磨。',[v.mill?more('我帮你搭把手？','来，帮我把这袋扶正。\n好，松手。……慢点松！'):['去看水车',()=>place(0)],bye])
  if(phase()===1&&!v.play)return say('台上演的是《万人过岭》。\n眼下卡在头一个了。',[more('谁过不去？','挂在帘子上的那只。\n你拿杖往旁边一照试试，它见着亮就扑。',[['去戏台',()=>place(1)],bye]),['去戏台',()=>place(1)]])
  if(v.flock&&v.seenA2&&!v.bellsAsked)return say('你听见了？我还当只有羊听得见。',[
   ['磨坊那四声铃？',()=>{v.bellsAsked=1;say('嗯。头一声，它们就往两边散。\n最后一声过去，才肯回来吃草。',[book,bye])}],bye])
  if(v.flock&&phase()===3)return say('今晚上我就在这儿守着。你回去可别告诉我娘。',[more('怕她来逮你？','怕她给我送被子。\n上回送来那床，叫羊啃得只剩个被面。'),bye])
  if(v.flock)return say('今早我给那条道撒了一遍盐。',[more('结果呢？','盐全舔干净了。\n偏偏中间这一溜，谁也不肯碰。'),bye])
  return say('往我这边站点儿。\n再过来点儿。好，等着看。',[
   ['跟着他蹲下',()=>{v.flock=true;learn('flock','麦穗村的羊群走到柳树下，总要给什么东西让道。中间的空当够过一辆马车。')
   say('瞧见了吧？\n我赶它们过独木桥，都没排过这么齐。',[more('它们在给谁让路？','我也想问呢。\n我爹管这儿叫老驿道。打他记事起，就没见过车。',[book,bye]),bye],'羊群分向两边。中间的空当，刚够过一辆马车。')}],
   ['先不看了',leaveTalk]])
 }
 if(f.n==='葵姨'){
  if(s.k==='A0')return say(v.crab?'我在底下听见他们喊了。\n一群大小伙子，嚷着要拜河医为师。':'这堂课我可得听听。\n上回我给那螃蟹治伤，它差点把我的杖剪成两截。',[more('当时用的什么？','青苔晶。小羊磕破膝盖，我也用这个。\n怪了，就它一见绿光跑得比谁都快。',[course,bye]),course])
  if(v.sheep&&v.otter){
   if(v.loan&&v.wand==='loan')return say('那根杖还顺手吗？\n握着硌手就把布条拆了，底下还有一层。',[more('什么时候还？','等你带的小徒弟也该换杖了，就给人家。\n我师父当年就这么跟我说的。'),bye])
   if(v.loan)return say('往后谁问你那根杖能不能给人治伤，就请他来看看我这两个病人。',[boat,bye])
   return say('瞧，人家都会自个儿下船了。\n去柜上签个名吧，我给你留了东西。',[clinic,more('那两只呢？','小羊在船头。小獭嘛……\n先摸摸你自己的兜。',[boat,bye])])
  }
  if(v.otter)return say('小家伙肯松手了。\n你去看看那只小羊，我给它换块干布。',[boat,clinic])
  if(v.paw)return say('它倒不怕你。好，剩下的交给你。\n手先别抽，让它自己松。',[boat,clinic])
  return say('嘘。先把杖收一收。\n手背朝上，慢慢伸过去，让它闻闻。',[
   ['伸出手',()=>{v.paw=1;say('抓牢了？\n这下你知道，我怎么练成单手划船的了吧。',[boat,clinic],'小獭用两只前爪抱住了你的食指。')}],
   clinic])
 }
 if(f.n==='小澄'){
  const shop=['去工坊',()=>place(0)],stage=['去看灯赛',()=>place(1)]
  if(v.critique&&v.light&&!v.signed&&s.k!=='B2'){
   return say((({left:'上回你挑了我爹那只。我照着又磨了六回。',right:'上回你挑了我做的那只。灯市的人也挑中了它。',same:'上回你说看不出差别。我爹也没看出来。'})[v.critique]||'还记得上次那两个灯座吗？')+'\n今早他把店里的印章递给我，我没接。',[
    ['为什么？',()=>{v.signed=1;learn('signed','小澄第一次在灯座上刻下了自己的名字。');say('你翻过来看看。',[['把灯座还给她',leaveTalk]],'灯座底下，新刻了一个小小的「澄」字。')}],bye])
  }
  if(rain())return say('进来，别替我收！\n那三块木头我特地摆出去淋的。',[more('淋坏了呢？','坏在我院子里，总好过坏在半山腰。\n你看，中间那块已经裂到钉眼了。',[shop,bye]),shop])
  if(s.k==='B2')return say(v.notedark?'你说那两片叠起来，表针又动了？\n等我拿支笔。刚才先放的哪片？':'师傅肯把两片吸光石都借给你？\n怪了。我上回拿两片往一块儿比，他隔着三张桌子扑过来。',[v.notedark?book:['去磨镜棚',()=>place(0)],bye])
  if(s.k==='B0')return say(v.light?'刚才那盏是你点的？\n让我看看，你把雪盐装在哪头了？':'我押靠山那一排。\n你别跟着押，我带的钱只够输一回。',[more('看好哪家师傅？','我在看屋檐。\n等下过一场雨，你再来看看还能亮着几盏。',[stage,bye]),stage])
  if(v.critique)return say(v.signed?'爹刚才问我，那个「澄」字的水旁，能不能再刻深些。\n他大概是看了挺久。':'上回那两只，我拿去给我爹挑了。\n他也得翻过来看底。',[shop,bye])
  const answer=(n,t)=>()=>{v.critique=n;say(t,[more('你那只没刻戳？','我想先把它混进爹做的那堆里。\n等他也挑不出来了，我再刻。',[shop,bye]),shop])}
  return say('帮我挑挑。这两个灯座，哪只做得好？\n不许翻过来看底下的戳啊。',[
   ['左边的。',answer('left','那是我爹做的。\n……差在哪儿呢？让我再瞧瞧。')],
   ['右边的。',answer('right','右边？\n你等一下，这话得当着我爹的面再说一回。')],
   ['看不出差别。',answer('same','当真？\n我都做到第七只了，总算有人这么说了。')]])
 }
}
