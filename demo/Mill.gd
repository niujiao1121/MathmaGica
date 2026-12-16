extends Node2D

var font = SystemFont.new()

func _ready():
	font.font_names = PackedStringArray(["Microsoft YaHei", "PingFang SC", "Noto Sans CJK SC", "WenQuanYi Micro Hei", "Arial"])
	font.font_weight = 600

func _process(delta):
	move_axis(Input.get_axis("ui_left","ui_right")+int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)), Input.get_axis("ui_up","ui_down")+int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)),min(delta,0.05))
	tick(min(delta, 0.05))
	queue_redraw()

func _draw():
	paint()

func _input(e):
	if e is InputEventMouseButton and e.pressed and e.button_index == 1:
		tap(e.position.x, e.position.y)
	if e is InputEventKey and e.pressed and not e.echo:
		key(OS.get_keycode_string(e.keycode).to_lower())

func box(x,y,w,h,c):
	draw_rect(Rect2(round(x),round(y),w,h), Color(c))
func dot(x,y,r,c):
	draw_circle(Vector2(x,y),r,Color(c))
func line(x,y,u,v,w,c):
	draw_line(Vector2(x,y),Vector2(u,v),Color(c),w)
func txt(s,x,y,size,c,center=false):
	var left = x
	if center:
		left -= font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x / 2
	draw_string(font,Vector2(round(left),round(y)),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(c))

# PORTABLE
var ink = "#10162d"
var cream = "#fff2cc"
var gold = "#ffce6a"
var mint = "#68f1d1"
var dim = "#acbdd8"
var red = "#ff897d"
var violet = "#c1a3ff"
var hero = [".......gg.......","......gvv.......",".....gvvpp......",".....vvppp......","....vvbpppp.....","...vvvvggggp....","..bbbbbbbbbbb...","ppppppppppppppp.","....phhsssss....","....phhskssks...",".....phsssss....","rr...rrrrrr.....",".orrrrooorr..g..","....bvvvpb..gmg.","...bvvpvpp..ggg.","...sspvvpss..w..","....pgggpp...w..","...bvvppppp..w..","..bvvppppppp.w..","....kk..kk...w..","...www..www..w.."]
var pig = ["...p.......p.....","...ph.....ph.....","...prhhhhhhrh....","..phhooooohhhhp..",".phhoooohhhhhhhp.","phhhhhhhhhhhhhhhp","phgkhhhkghhhwhhhp","phhhhhhwhhhwwhhhp","wwrrrrrrwhwwhhhhh","wwrkrkrrowwhhhhpp",".poooooowhhhppp..","..pppppppppppp...","...pp..pp...pp...","...kk..kk...kk..."]
var soul = ["......mmm......","....mcccccm....","...mcccccpcm...","..mccbbbbbbcm..","..mcbpppppbcm..",".mcbpkmkmpbbcm.",".mcbpkmkmpbbcm.","mccbbpppppbbccm","mcccbgggggbcccm","m.cmcccgcccm.cm","..mccccccccc...","..mcccbbbccc...","..mccbbbbbccm..","..mcbbbcbbbcmm.","..mbbcm.bcc..m.","..mc.m...cc....",".mm.......m...."]
var idol = ["g.......g.......g",".g.....ggg.....g.",".gg...ggmgg...gg.","..gg.ggmwmgg.gg..","...gggwwwwwggg...","...gvvvvvvvvvg...","..gvpppppppppvg..","..gvpgmmmmmgpvg..","...gpggmmmggpg...","....gpggmggpg....","..ggggpppppgggg..",".ggvvvgggggvvvgg.","ggvvpppgmgpppvvgg","gvvpppgmmmgpppvvg","gvpppppgmgpppppvg","gpppppppgpppppppg","...pvpgggggpvp...","..ppvgggmgggvpp..",".pppgggmwmgggppp.","...ggg.....ggg...","....g.......g...."]
var palette = { "g":"#ffcb62","m":"#70ffdd","c":"#46c9d0","b":"#4268a7","v":"#8e85ed","p":"#302653","k":"#10142c","s":"#ffd5a3","w":"#fff7d0","h":"#8c4850","r":"#f05857","o":"#ff9162" }

func sprite(rows,x,y,z):
	var base = x-len(rows[0])*z/2
	for j in range(len(rows)):
		for i in range(len(rows[j])):
			var c = rows[j][i]
			if c != ".":
				box(base+i*z,y+(j-len(rows))*z,z,z,palette[c])

func panel(x,y,w,h):
	box(x,y+5,w,h,"#090e23")
	box(x,y,w,h,"#465577")
	box(x+2,y+2,w-4,h-4,ink)
	box(x+3,y+3,w-6,2,"#273651")

func button(x,y,w,h,s,c,on):
	var bg = "#24314e"
	var fg = c
	if on:
		bg = c
		fg = ink
	box(x,y+4,w,h,"#080d20")
	box(x,y,w,h,c)
	box(x+2,y+2,w-4,h-4,bg)
	txt(s,x+w/2,y+h/2+7,18,fg,true)

func star(x,y,z,c):
	box(x-z,y-1,2*z,2,c)
	box(x-1,y-z,2,2*z,c)
	box(x-2,y-2,4,4,c)

func pine(x,y,z,c,d):
	box(x-z,y-10*z,z*2,10*z,"#372a40")
	for i in range(10):
		var w = (2+i+int(i/4)*-2)*z
		box(x-w,y-(13-i)*z,w*2,2*z,c)
		box(x-w,y-(13-i)*z,w,1*z,d)

func sky():
	for i in range(16):
		box(0,i*28,1152,29,["#101631","#161d42","#1d2451","#27295a","#363269","#513c79","#714780","#955782","#bc6881","#dd817c","#ffa97c","#ffbe85","#fdc683","#937694","#645481","#383755"][i])
	for i in range(92):
		var x = (i*211+35)%1152
		var y = (i*i*73+11)%219
		if i%9 == 0:
			star(x,y,4+sin(t*2+i)*2,cream)
		else:
			box(x,y,2,2,dim)
	dot(573,148,63,"#f8ae8c")
	dot(573,148,57,"#ffe5ae")
	for i in range(19):
		box((i*293)%1152,155+(i*31)%104,28+(i*43)%115,4,"#e69895")
	for i in range(145):
		var h = 191+57*sin(i*0.082)+30*sin(i*0.19)+6*sin(i*0.9)
		box(i*8,h,8,380-h,"#514375")
		box(i*8,h,8,7,"#89628e")
		h = 258+28*sin(i*0.15)+38*sin(i*0.064)
		box(i*8,h,8,385-h,"#30305a")
	for i in range(40):
		pine(i*30,363,3+i%5,"#191f41","#252a4b")
	box(0,359,1152,92,"#202343")
	box(0,359,1152,6,"#8a7184")
	for i in range(40):
		box(i*31,367+(i*29)%37,12+i%20,3,"#434062")

func hut(x,y):
	box(x-44,y-60,88,60,"#ac6a54")
	box(x-39,y-54,78,54,"#edaf6b")
	box(x+18,y-93,14,46,"#80465a")
	for i in range(12):
		box(x-6-i*5,y-107+i*5,12+i*10,6,"#753650")
		box(x-6-i*5,y-107+i*5,8+i*6,4,"#de6051")
	box(x-52,y-49,104,6,"#402d47")
	box(x-11,y-34,22,34,"#583947")
	for i in [-28,28]:
		box(x+i-9,y-34,18,21,"#733e48")
		box(x+i-6,y-31,12,14,gold)
		box(x+i-1,y-31,2,14,"#a2594f")
	star(x+5,y-14,3,cream)

func arch(x,y):
	for i in [-1,1]:
		for j in range(5):
			box(x+i*43-10,y-17*j-16,20,15,"#474562")
			box(x+i*43-10,y-17*j-16,6,15,"#8d82a8")
		box(x+i*43-16,y-91,32,9,"#ac94aa")
	box(x-60,y-103,120,12,"#63587a")
	box(x-60,y-103,120,4,"#c2a7af")
	star(x,y-96,11,gold)

func wisp(x,y,z):
	var bend = sin(t*5+x*0.07)*z
	box(x-4*z,y-3*z,8*z,5*z,"#1682ae")
	box(x-3*z,y-5*z,6*z,8*z,"#28d4db")
	box(x-2*z+bend,y-7*z,3*z,4*z,mint)
	box(x+bend,y-9*z,2*z,4*z,mint)
	box(x-2*z,y-2*z,4*z,5*z,mint)
	box(x-z,y-3*z,2*z,5*z,cream)

func tracks(x,y,z):
	for i in range(4):
		var u = x+i*13*z
		var v = y+i%2*5*z
		box(u,v,3*z,5*z,"#582f36")
		box(u+4*z,v,3*z,5*z,"#582f36")

# A single set of rules for the field, the shop bench and both patients.
var mode = "map"
var stage = 0
var t = 0.0
var lock = 0.0
var px = 147.0
var py = 358.0
var tx = 147.0
var ty = 358.0
var pending = -1
var walking = false
var xs = [162,495,364,718,980,906,139,548,301]
var ys = [238,427,216,287,199,458,473,154,406]
var names = ["风车磨坊","麦田","石榴商行","旧石桥","河神祠","末班渡船","鹿角旅店","猎人营地","小木箱"]
var goals = [0,1,0,2,3,4,5,5]
var tasks = ["问问磨坊主有什么活","赶走麦田里的野猪","回磨坊领工钱","到商行领取驱灵石","赶走堵桥的游魂","去河神祠找摆渡人","赶到渡口，看看船上的伤员","搭上末班船"]
var coins = 6
var hp = 90
var potions = 1
var a = 1
var b = 0
var slot = 0
var inv = [2,1,0,0,0]
var stones = ["空孔","雪盐","蜜珀","夜石","青苔晶"]
var hues = [dim,cream,gold,violet,mint]
var lore = ["取下晶石","攻击力 +10","攻击力翻倍","驱散亡灵","治疗伤口"]
var ambush = true
var chest = false
var topic = ""
var msg = ""
var resume = "map"
var notice = ""
var timer = 0.0
var enemy = 0
var foe = 0
var cap = 0
var turn = 1
var charge = false
var witness = 12
var pup = 10
var healed = 0
var dealt = 0
var shot = [0,0]
var info = ""
var result = ""
var prev = "map"
var outcome = ""
var records = []
var first_change = ""
var experiment = false
var repeat_test = false
var clinic = false
var actor = ["....hhhhh....","...hoooooh...","..hhooooohh..","..hsssssssh..","..hsksssksh..","...sssssss...","..ggwwwwwgg..",".gggwwwwwggg.",".ghgwwwwwghg.",".ssgggggggss.","...bbbbbbb...","...bb...bb...","..hhh...hhh.."]
var dog = ["h.....h........","hh...hh........","hooohoh......o.","osoooso.....oo.","okosoko....oo..","osskssoooooo...","..rrrrsssoooo..","..oossssooooh..","..os....so..h..","..ww....ww..w.."]

func log_event(s):
	records.append(str(int(t))+"s   "+s)

func hint(s):
	notice = s
	timer = 3.0

func talk(title,body,after="map"):
	mode = "talk"
	topic = title
	msg = body
	resume = after

func apply(x,y,c):
	if c == 1:
		return [x+10,y]
	if c == 2:
		return [2*x,2*y]
	if c == 3:
		return [-y,x]
	if c == 4:
		return [-x,-y]
	return [x,y]

func power():
	var first = apply(10,0,a)
	return apply(first[0],first[1],b)

func health(current,limit,amount):
	return min(limit,max(0,current-amount))

func gear():
	if b == 0:
		return stones[a]
	return stones[a]+"  ·  "+stones[b]

func equip(i):
	if stage < 3:
		slot = 0
	var other = a
	if slot == 0:
		other = b
	if i != 0 and inv[i] <= int(other == i):
		hint("包里没有多余的"+stones[i]+"。")
		return
	if slot == 0:
		a = i
	else:
		b = i
	if stage >= 3:
		slot = 1-slot
	info = ""
	timer = 0

func near():
	var idx = -1
	var distance = 96.0
	for i in range(len(xs)):
		var d = sqrt((px-xs[i])*(px-xs[i])+(py-ys[i])*(py-ys[i]))
		if d < distance:
			distance = d
			idx = i
	return idx

func walk(x,y):
	var u = min(1119,max(33,x))
	var v = min(511,max(92,y))
	if (u > 631 and u < 801) and (v < 261 or v > 329):
		return
	if stage < 5 and u > 733:
		return
	px = u
	py = v

func move_axis(dx,dy,dt):
	if mode != "map":
		return
	var d = sqrt(dx*dx+dy*dy)
	if d > 0:
		pending = -1
		var amount = dt*260/d
		walk(px+dx*amount,py)
		walk(px,py+dy*amount)
		tx = px
		ty = py
		walking = true
	else:
		walking = false

func goto_point(x,y,i):
	if x > 733 and stage < 5:
		hint("石桥还没通，先向村里打听。")
		return
	if x > 631 and x < 801 and (y < 261 or y > 329):
		hint("河水太深，得走石桥。")
		return
	tx = x
	ty = y
	pending = i

func tick(dt):
	t += dt
	timer -= dt
	if lock > 0:
		lock -= dt
		if lock <= 0:
			resolve()
	if mode != "map":
		return
	var u = tx
	var v = ty
	if (px <= 631 and tx > 631) or (px >= 801 and tx < 801):
		if px <= 631:
			u = 627
		else:
			u = 805
		v = 294
		if abs(py-v) < 3:
			u = tx
	if abs(px-tx)+abs(py-ty) < 0.01 and pending < 0:
		return
	if px > 631 and px < 801:
		v = 294
		if tx > 631 and tx < 801:
			v = ty
	var dx = u-px
	var dy = v-py
	var d = sqrt(dx*dx+dy*dy)
	if d > 0.01:
		var step = min(d,335*dt)
		walk(px+step*dx/d,py+step*dy/d)
		walking = true
	if abs(px-tx)+abs(py-ty) < 0.1 and pending >= 0:
		var i = pending
		pending = -1
		visit(i)

func visit(i):
	timer = 0
	if i == 0:
		if stage == 0:
			stage = 1
			talk("磨坊主  ·  一袋新麦","有头野猪钻进了麦田，再这么下去今晚就没面包了。|帮我把它赶走吧，二十四枚银币。|看它低头刨土，你就先护住自己。")
		elif stage == 2:
			coins += 24
			stage = 3
			inv[1] = 2
			a = 1
			b = 1
			talk("工钱到账   +24 银币   ·   双孔杖","这是说好的工钱，再搭一根旧杖。两个孔都装了雪盐。|你要赶末班船？桥上闹鬼，去商行领块夜石吧。|我替你付过钱了。")
		else:
			talk("磨坊主","麦子要赶在落日之前磨完。|旅店的炖汤还热着，累了就去坐坐。")
	elif i == 1:
		if stage == 1:
			battle(0)
		elif stage == 0:
			hint("磨坊主正到处找人帮忙。")
		else:
			hint("麦穗在风里沙沙作响。")
	elif i == 2:
		if stage == 3 and ambush:
			battle(0)
		elif stage == 3:
			stage = 4
			inv[3] = 1
			a = 3
			b = 0
			talk("商人阿榴   ·   夜石已装好","赶鬼的夜石，三枚一块。磨坊主替你买了。|我装在左孔了，右孔还空着。两孔镶同种石头也行。|过桥前要不要再添点东西？","shop")
		else:
			mode = "shop"
	elif i == 3:
		if stage == 4:
			battle(1)
		elif stage < 4:
			hint("桥头的告示写着，商行有驱灵石。")
		else:
			hint("桥下的水又清了。")
	elif i == 4:
		if stage == 5:
			battle(2)
		else:
			talk("水边的石阶","摆渡人留下一件干外套。|口袋里有一张皱巴巴的船票。")
	elif i == 5:
		if stage == 6:
			mode = "patient"
			info = "小麦的后腿还在发抖。伤口至少要恢复到 30，才能走上跳板。"
		elif stage == 7:
			finish()
		else:
			talk("渡口","船在，摆渡人却没回来。|远处的河神祠传来急促的铃声。")
	elif i == 6:
		hp = 90
		talk("鹿角旅店   ·   体力已恢复","这碗汤算磨坊主账上。|药铺的一粒青苔晶就敢卖四十银币。|听说以前的行脚医生，背个装碎石的小袋子就敢出门。")
	elif i == 7:
		log_event("拜访猎人")
		if stage >= 5:
			talk("猎人   ·   旧账","我见过一个给牲口治病的老头，袋里全是驱鬼的石头。|他还嫌我的单孔杖不中用。|我当他在说笑呢。")
		else:
			talk("猎人","上回借了守墓人的夜石去打野猪。|猪毛没伤一根，旁边一团鬼火倒是灭了。")
	elif i == 8:
		if not chest:
			chest = true
			coins += 12
			potions += 1
			hint("找到旧钱袋！银币 +12，药水 +1。")
		else:
			hint("箱子已经空了。")

func buy(i):
	if i == 3 and stage < 4:
		hint("夜石给过桥的人留着，磨坊主能帮你预订。")
		return
	var cost = [5,4,12,3,40][i]
	if coins < cost:
		hint("钱不够。")
		return
	if i > 0 and inv[i] >= 2:
		hint("这种晶石已经够装满两孔了。")
		return
	coins -= cost
	if i == 0:
		potions += 1
		hint("药水 +1")
	else:
		inv[i] += 1
		hint("买下了"+stones[i]+"，打开法杖即可镶嵌。")
		log_event("购买"+stones[i])

func battle(i):
	mode = "fight"
	enemy = i
	cap = [65,30,70][i]
	if stage == 3:
		cap = 60
	foe = cap
	turn = 1
	charge = false
	witness = 12
	healed = 0
	dealt = 0
	info = ["它把麦筐拱翻了。","夜石能驱散这些游魂。","黑雾缠住了摆渡人。杖光会同时扫过两者。"][i]

	if stage == 3:
		info = "野猪又在拱商行的货箱！新杖上嵌了两粒雪盐。"

func attack():
	if lock > 0:
		return
	shot = power()
	if charge:
		shot = [shot[0]*2,shot[1]*2]
	charge = false
	lock = 0.58
	info = "杖光掠过草叶。"
	log_event(["麦田","石桥","河神祠"][enemy]+"挥杖   "+gear())

func resolve():
	var old = foe
	var amount = shot[0]
	if enemy > 0:
		amount = shot[1]
	foe = health(foe,cap,amount)
	dealt = old-foe
	healed = 0
	info = "命中，造成 "+str(dealt)+" 点伤害。"
	if dealt == 0:
		info = "杖光穿了过去，对方毫发无伤。"
	if dealt < 0:
		info = "野猪的伤口竟然合上了。"
	if enemy == 2:
		var was = witness
		witness = health(witness,60,shot[0])
		healed = witness-was
		if healed > 0:
			if experiment:
				repeat_test = true
			experiment = true
			if first_change == "":
				first_change = gear()
			log_event("摆渡人恢复 "+str(healed))
			info = "游魂还在。摆渡人却睁开了眼，手臂上的血止住了。"
			if repeat_test:
				info = "摆渡人恢复了 "+str(healed)+" 点生命。游魂还在，试试桥上用过的配装。"
		elif healed < 0:
			info = "杖光也擦伤了摆渡人！他还剩 "+str(witness)+" 点生命。"
	if foe <= 0 or (enemy == 2 and witness == 0):
		if enemy == 2 and witness == 0:
			talk("摆渡人倒下了","你拖着他躲到石门后，替他重新包扎。|他的身体也会挨到这道光。换个装法再试。")
			return
		if enemy == 0 and stage == 3:
			ambush = false
			visit(2)
		elif enemy == 0:
			stage = 2
			talk("野猪逃回了林子","麦田保住了。回磨坊领工钱去。")
		elif enemy == 1:
			stage = 5
			hp = 90
			var parcel = "又一块夜石！现在有两块了。"
			if inv[3] == 2:
				parcel = "包裹里有封没送出去的家书。"
			inv[3] = 2
			coins += 6
			talk("桥边小憩   ·   生命已恢复   ·   银币 +6",parcel+"|桥对面传来一声呼救，河神祠上空的黑雾比这里浓得多。|可以先调整法杖，再赶过去。")
		else:
			stage = 6
			talk("摆渡人   ·   归途","谢谢……我能走。快回渡口吧。|小麦为了护着我，腿给咬伤了。|它平时跑得比谁都快，今天却一直趴在码头。")
		return
	if enemy > 0 and dealt == 0 and healed == 0 and turn >= 2:
		info = "商人说过，单独一块夜石就能驱鬼。可从法杖里取下多余的晶石。"
	hp -= threat()
	turn += 1
	if hp <= 0:
		hp = 90
		px = 139
		py = 473
		tx = px
		ty = py
		talk("鹿角旅店","猎人把你背了回来。行李和钱还在。|敌人蓄力时用守护，下一次挥杖会更有力。")

func threat():
	if turn % 3 == 2:
		return [28,22,32][enemy]
	return [8,6,9][enemy]

func finish():
	mode = "end"
	log_event("离港   "+outcome)

func treat(i):
	if i == 0:
		var ray = power()
		var was = pup
		pup = health(pup,40,ray[0])
		log_event("给小麦试杖   "+gear())
		if pup > was:
			info = "小麦的伤口在愈合。生命 +"+str(pup-was)+"。"
			if a == 3 and b == 3 and experiment:
				clinic = true
				log_event("小麦的伤口愈合")
		elif pup == was:
			info = "只有一阵凉风吹过。"
		else:
			pup = was
			info = "船医拦住了灼热的杖尖。先拿旁边的药草试试。"
		if pup >= 30:
			outcome = "你用"+gear()+"治好了小麦。"
	elif i == 1:
		if coins < 18:
			hint("还差一点钱。船医愿意陪你等下一班。")
			return
		coins -= 18
		outcome = "船医替小麦包扎，你们赶上了船。"
	else:
		outcome = "你陪小麦守了一夜，坐上了清晨的船。"
	if outcome != "":
		stage = 7
		talk("摆渡人","小麦试探着踩了踩跳板，忽然朝船头跑去。|"+outcome+"|点一下渡船，就出发吧。")

func toggle():
	if mode == "gear":
		log_event("装配   "+gear())
		mode = prev
		timer = 0
		if mode == "patient":
			info = "小麦抬起头，轻轻嗅了嗅杖尖。"
	elif mode == "map" or mode == "fight" or mode == "patient":
		prev = mode
		mode = "gear"
		slot = 0
		if stage >= 3 and a != 0 and b == 0:
			slot = 1
		timer = 0

func stop_walk():
	pending = -1
	tx = px
	ty = py

func key(k):
	if lock > 0:
		return
	if k == "b":
		toggle()
	elif k == "escape":
		if mode == "gear":
			toggle()
		elif mode == "shop" or mode == "patient" or mode == "fight":
			mode = "map"
		elif mode == "report":
			mode = "end"
	elif k == "space" or k == "enter" or k == "e":
		if mode == "talk":
			mode = resume
		elif mode == "map":
			var i = near()
			if i >= 0:
				stop_walk()
				visit(i)
			else:
				hint("靠近有名字的地点再调查，或直接点击地点。")
		elif mode == "fight":
			attack()
		elif mode == "gear":
			toggle()

func tap(x,y):
	if lock > 0:
		return
	if mode == "talk":
		mode = resume
	elif mode == "map":
		if x > 960 and y < 66:
			stop_walk()
			toggle()
			return
		if y > 537 and x > 855:
			var g = goals[stage]
			goto_point(xs[g],ys[g],g)
			return
		if y > 61 and y < 534:
			for i in range(len(xs)):
				if abs(xs[i]-x) < 69 and abs(ys[i]-y-22) < 66:
					goto_point(xs[i],ys[i],i)
					return
			goto_point(min(1119,max(33,x)),min(511,max(92,y)),-1)
	elif mode == "shop":
		if y > 510:
			mode = "map"
			timer = 0
		elif y >= 167 and y < 497 and x >= 758 and x < 975:
			buy(int((y-167)/66))
	elif mode == "gear":
		if y >= 149 and y < 228 and x >= 200 and x < 950:
			slot = 0
			if x >= 576 and stage >= 3:
				slot = 1
		elif y >= 266 and y < 414 and x >= 156 and x < 996:
			equip(int((x-156)/168))
		elif y > 500:
			toggle()
	elif mode == "fight" and y >= 531 and y < 618:
		if x < 253:
			attack()
		elif x < 480:
			charge = true
			turn += 1
			healed = 0
			dealt = 0
			info = "抵挡了这一击。下次挥杖威力翻倍。"
		elif x < 700:
			toggle()
		elif x < 923:
			if potions > 0 and hp < 90:
				hp = min(90,hp+40)
				potions -= 1
				dealt = 0
				healed = 0
				info = "喝下药水。"
			else:
				info = "现在用不了药水。"
		else:
			mode = "map"
	elif mode == "patient":
		if y > 535:
			if x < 250:
				treat(0)
			elif x < 455:
				toggle()
			elif x < 711:
				treat(1)
			elif x < 928:
				treat(2)
			else:
				mode = "map"
		elif x > 839 and y > 300 and y < 430:
			var leaf = power()
			log_event("药草试杖   "+gear())
			info = "叶子轻轻晃了晃。"
			if leaf[0] < 0:
				info = "干枯的叶尖又冒出了新芽。"
			if leaf[0] > 0:
				info = "叶边焦了一小块。"
	elif mode == "end" and y > 475 and y < 580:
		if x < 577:
			mode = "report"
		else:
			restart()
	elif mode == "report":
		mode = "end"

func restart():
	stage = 0
	px = 147
	py = 358
	stop_walk()
	coins = 6
	hp = 90
	potions = 1
	a = 1
	b = 0
	slot = 0
	inv = [2,1,0,0,0]
	ambush = true
	chest = false
	pup = 10
	first_change = ""
	experiment = false
	repeat_test = false
	clinic = false
	outcome = ""
	t = 0
	timer = 0
	records = []
	mode = "map"

func road(x,y,u,v):
	for i in range(72):
		var f = i/72.0
		var xx = x+(u-x)*f
		var yy = y+(v-y)*f
		box(xx-18,yy-12,36,26,"#c7905d")
		box(xx-17,yy-10,33,21,"#e7bb79")
		if i%4 == 0:
			box(xx-10,yy-8,6,3,"#bd834f")

func mill(x,y):
	hut(x,y)
	for i in range(4):
		var r = i*1.570796+t*0.42
		line(x,y-79,x+cos(r)*63,y-79+sin(r)*63,6,"#703847")
		for j in range(8):
			var n = j*5+24
			box(x+cos(r)*n-6,y-85+sin(r)*n,13,13,cream)
	dot(x,y-79,9,"#85364a")
	dot(x,y-79,4,gold)

func river():
	box(0,0,1152,648,"#5d9764")
	box(629,0,175,535,"#d5b573")
	box(636,0,161,535,"#82d9bb")
	box(643,0,147,535,"#367e92")
	box(661,0,110,535,"#29668c")
	for j in range(60):
		box(647+(j*47)%114+sin(t*1.5+j)*7,(j*43+int(t*18))%529,11+j%20,3,"#65baba")
	for i in range(520):
		var x = (i*139)%1152
		var y = (i*i*17+i*11)%537
		if x < 621 or x > 809:
			box(x,y,7+i%6,4,"#45855c")
			box(x+2,y-4,4,5,"#8bbb61")
			if i%5 == 0:
				box(x,y-6,5,5,cream)
	for i in range(54):
		pine(i*23,86+16*sin(i),4+i%3,"#245750","#377557")
	for i in range(10):
		pine(i%2*1091+27,135+i*42,5,"#25514c","#36765a")
	road(150,248,364,227)
	road(364,227,558,289)
	road(558,289,714,289)
	road(150,248,139,473)
	road(139,473,495,427)
	road(495,427,558,289)
	road(536,155,558,289)
	road(817,287,980,199)
	road(817,287,906,458)
	for i in range(20):
		box(620+i*10,259,9,72,"#90534a")
		box(620+i*10,261,8,62,"#dd9e66")
	for y in [251,326]:
		box(615,y,212,7,"#673941")
		for i in range(8):
			box(614+i*29,y-10,9,22,"#743f38")
			box(614+i*29,y-10,9,5,"#ffcb81")
	for i in range(7):
		for j in range(8):
			var x = 431+i*20
			var y = 343+j*14
			line(x,y,x+sin(t+i)*3,y-16,3,"#986040")
			box(x-4+sin(t+i)*3,y-19,9,11,gold)
	mill(161,219)
	hut(360,205)
	for j in range(9):
		var awning = cream
		if j%2 == 0:
			awning = "#c54741"
		box(306+j*12,157,12,20,awning)
	hut(139,448)
	sprite(actor,548,150,4)
	arch(980,202)
	if stage <= 1:
		sprite(pig,495,426,5)
	if stage < 5:
		sprite(soul,718,286+3*sin(t*3),4)
	if stage < 6:
		wisp(980,153+4*sin(t*3),3)
	for i in range(11):
		box(752+i*13,426,12,48,"#845142")
		box(752+i*13,426,11,41,"#c58b57")
	box(674,412,69,72,"#663c43")
	box(681,419,55,56,"#bb7951")
	box(704,353,5,83,"#532f42")
	for i in range(12):
		box(710,355+i*5,4+i*4,5,cream)
	sprite(dog,907,453,4)
	if not chest:
		box(282,374,39,28,"#774245")
		box(285,377,33,11,gold)
		box(297,387,8,9,cream)
	for i in range(len(xs)):
		if i != 8 or not chest:
			var tone = cream
			if i == goals[stage]:
				tone = gold
				star(xs[i]+60,ys[i]-52+4*sin(t*4),11,gold)
			box(xs[i]-55,ys[i]+10,110,28,ink)
			txt(names[i],xs[i],ys[i]+31,15,tone,true)
	var bob = 0
	if walking:
		bob = 4*sin(t*17)
	sprite(hero,px,py+bob,3)
	box(0,0,1152,64,ink)
	txt("风车渡",32,42,26,gold)
	txt("生命  "+str(hp)+" / 90",220,40,18,cream)
	txt("银币  "+str(coins),435,40,18,gold)
	txt("药水  "+str(potions),595,40,18,mint)
	txt(gear(),814,40,17,cream,true)
	button(965,10,160,42,"法杖   B",gold,false)
	panel(19,539,1114,90)
	txt("今日委托",42,571,16,gold)
	txt(tasks[stage],42,607,23,cream)
	txt("点击地点或方向键移动   ·   E 交谈",493,594,17,dim)
	button(868,558,240,49,"前往"+names[goals[stage]],gold,true)

func panel_shop():
	panel(121,55,910,538)
	txt("石榴商行",166,112,32,gold)
	txt("银币  "+str(coins),821,109,22,cream)
	txt("买下的晶石放进背包，在法杖里更换。",166,146,17,dim)
	for i in range(5):
		var n = ["红浆药水","雪盐","蜜珀","夜石","青苔晶"][i]
		var note = ["恢复 40 生命","攻击力 +10","攻击力翻倍","驱散亡灵","行医用的治疗晶石"][i]
		box(164,167+i*66,815,59,"#202a47")
		star(194,195+i*66,10,hues[i])
		txt(n,220,203+i*66,20,cream)
		txt(note,430,203+i*66,18,dim)
		button(762,175+i*66,208,42,str([5,4,12,3,40][i])+" 银币   买入",gold,false)
	button(757,521,218,46,"返回村子",mint,true)

func panel_gear():
	panel(115,62,922,526)
	txt("旅行法杖",160,120,29,cream)
	txt("选杖孔，再点晶石。取下不消耗晶石。",547,117,17,dim)
	for i in range(2):
		var c = dim
		if i == slot:
			c = gold
		var n = stones[[a,b][i]]
		if stage < 3 and i == 1:
			n = "未开孔"
		button(204+i*377,159,363,60,["左孔    ","右孔    "][i]+n,c,false)
	for i in range(5):
		var x = 156+i*168
		var hue = hues[i]
		if inv[i] == 0:
			hue = "#778197"
		box(x,266,157,145,"#24304c")
		box(x,266,157,4,hue)
		star(x+78,301,13,hue)
		var n = stones[i]
		if i > 0:
			n += " ×"+str(inv[i])
		txt(n,x+78,353,18,hue,true)
		txt(lore[i],x+78,386,16,dim,true)
	var p = power()
	var label = "攻击力  "+str(p[0])
	if p[1] != 0:
		label = "驱灵  "+str(p[1])
		if p[0] > 0:
			label += "     攻击力  "+str(p[0])
	elif p[0] < 0:
		label = "杖尖泛起微光"
	txt(label,187,473,23,mint)
	txt("已装上的晶石也计入数量。",185,546,16,dim)
	button(669,509,325,53,"确认装配    B",gold,true)

func fight_view():
	sky()
	sprite(hero,179,356,8)
	if enemy == 0:
		tracks(806,370,3)
		sprite(pig,831,360,11)
	else:
		sprite(soul,840,325+sin(t*3)*6,10)
		wisp(945,227+sin(t*3)*6,3)
	if enemy == 2:
		sprite(actor,625,357,8)
		box(514,174,208,51,ink)
		txt("摆渡人    "+str(witness)+" / 60",618,207,19,cream,true)
		box(515,225,witness*3.4,8,mint)
		if healed > 0 and lock <= 0:
			txt("+"+str(healed),620,149,35,mint,true)
		if healed < 0 and lock <= 0:
			txt(str(healed),620,149,35,red,true)
	if lock > 0:
		var f = 1-lock/0.58
		for i in range(9):
			var u = max(0,f-i*0.023)
			var color = gold
			if shot[1] > 0:
				color = violet
			elif shot[0] < 0:
				color = mint
			star(214+u*684,272-87*sin(u*3.1416),15-i,color)
	panel(27,24,371,109)
	txt("冒险者     "+str(hp)+" / 90",54,65,22,cream)
	box(55,87,315,12,"#302945")
	box(55,87,hp*3.5,12,red)
	panel(770,24,355,108)
	txt(["荆棘野猪","桥头游魂","祠堂怨灵"][enemy],796,66,23,cream)
	txt(str(foe)+" / "+str(cap),992,66,18,gold)
	box(796,86,300,12,"#302945")
	box(796,86,300.0*foe/cap,12,mint)
	if lock <= 0 and dealt > 0:
		txt("−"+str(dealt),830,166,23,red,true)
	if turn%3 == 2:
		box(434,46,289,45,ink)
		txt("敌人正在蓄力    ·    "+str(threat())+" 伤害",578,76,18,gold,true)
	box(0,405,1152,243,ink)
	txt(info,36,452,20,cream)
	txt("回合 "+str(turn)+"     /     "+gear(),36,502,18,dim)
	var guard = "守护可以格挡并强化下次挥杖"
	if charge:
		guard = "已蓄力    ·    下次挥杖威力翻倍"
	txt(guard,755,503,18,mint)
	for i in range(5):
		button(35+i*220,547,202,60,["挥杖","守护","调整法杖","药水 ×"+str(potions),"撤离"][i],gold,i==0)

func patient_view():
	sky()
	sprite(hero,229,364,8)
	sprite(dog,580,359,11)
	sprite(actor,803,357,8)
	panel(379,55,412,105)
	txt("小麦     生命 "+str(pup)+" / 40",584,99,23,cream,true)
	box(413,120,340,12,"#29223e")
	box(413,120,pup*8.5,12,mint)
	button(871,334,234,53,"拿药草试杖",mint,false)
	box(0,415,1152,233,ink)
	txt(info,38,459,20,cream)
	txt("法杖   "+gear()+"       /       银币   "+str(coins),38,506,18,gold)
	txt("船医愿意替你包扎，也可以留下来照顾它。",660,505,17,dim)
	for i in range(5):
		button([30,251,459,714,930][i],549,[206,190,240,200,192][i],62,["用法杖","换晶石","请船医  −18 银币","守夜照料","离开"][i],cream,false)

func paint():
	if mode == "fight":
		fight_view()
	elif mode == "patient":
		patient_view()
	elif mode == "end":
		sky()
		panel(170,73,812,504)
		star(576,136,21,gold)
		txt("风车渡的末班船",576,215,42,cream,true)
		txt(outcome,576,289,23,mint,true)
		txt("小麦蜷在船头，尾巴跟着船桨一下下敲着木板。",576,347,19,cream,true)
		txt("旅途结束     /     剩余 "+str(coins)+" 银币",576,422,18,dim,true)
		button(229,494,317,54,"回看行程",mint,false)
		button(601,494,319,54,"重新出发",gold,true)
	elif mode == "report":
		box(0,0,1152,648,ink)
		txt("行程回顾",53,69,30,gold)
		txt("点击返回    ·    最近 24 条操作",801,66,17,dim)
		var milestone = "末班船上的旅人"
		if experiment:
			milestone = "首次恢复   "+first_change
		if repeat_test:
			milestone += "  ·  再次恢复"
		if clinic:
			milestone += "  ·  用于小麦"
		txt(milestone,246,67,16,mint)
		var start = max(0,len(records)-24)
		for i in range(start,len(records)):
			var j = i-start
			txt(records[i],57+int(j/12)*548,123+j%12*42,17,cream)
	else:
		river()
		if mode != "map":
			box(0,0,1152,648,"#060a1db0")
		if mode == "shop":
			panel_shop()
		elif mode == "gear":
			panel_gear()
		elif mode == "talk":
			panel(73,335,1006,273)
			txt(topic,120,395,25,gold)
			var lines = msg.split("|")
			for i in range(len(lines)):
				txt(lines[i],120,448+i*40,21,cream)
			txt("点击继续    >",882,576,17,mint)
	if timer > 0 and mode != "talk":
		panel(254,73,644,57)
		txt(notice,576,110,18,cream,true)
