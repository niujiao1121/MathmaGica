extends Node2D

var font = SystemFont.new()

func _ready():
	font.font_names = PackedStringArray(["Microsoft YaHei", "PingFang SC", "Noto Sans CJK SC", "WenQuanYi Micro Hei", "Arial"])
	font.font_weight = 600

func _process(delta):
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
var mode = "map"
var stage = 0
var place = 0
var dest = 0
var target = 0
var px = 171.0
var py = 362.0
var xs = [171,382,684,477,948,176,501,938]
var ys = [362,425,315,171,191,161,306,418]
var names = ["星灯村","麦穗坡","断月桥","旧观星台","神灵之庭","猎人小屋","无名墓园","渡船工坊"]
var goals = ["与守灯人交谈","赶走麦穗坡的野猪","前往断月桥","追查桥上不灭的灯","再去看看桥上的人","进入神灵之庭","阅读手札"]
var route = [0,1,2,3,2,4,4]
var t = 0.0
var elapsed = 0.0
var notice = ""
var who = ""
var story = ""
var enemy = 0
var ex = 0
var ey = 0
var hp = 100
var sp = 4
var turn = 1
var a = 0
var b = 0
var slot = 0
var lock = 0.0
var phase = 0
var logline = ""
var crystals = ["空槽","雪盐","蜜珀","夜石","青苔晶"]
var colors = ["#7387ad",cream,gold,violet,"#95e3a2"]
var titles = ["荆棘野猪","渡桥幽灵","星轨守望者"]
var skills = ["冲撞","寒雾","星落"]

var shot = [10,0]
var before = [0,0]
var entries = ["灯芯上的盐","猎人的废杖","守墓人的值夜簿","磨坊的蜜珀","四方灯试验","渡船人的遗言","工匠的返修单","药铺的收条","倒悬的灯","渡口的灯"]
var sources = ["星灯村  /  守灯人","猎人小屋  /  老弥","无名墓园  /  值夜簿","麦穗坡  /  磨坊账册","旧观星台  /  实验册","断月桥  /  渡船人","渡船工坊  /  第七号灯","渡船工坊  /  药师来信","神灵之庭  /  石刻","神灵之庭  /  手札末页"]
var texts = [
	"光杖空着也能点亮一芯。|每添一粒雪盐，东窗就多亮一芯。|盐要干燥，湿了容易黏在杖孔里。",
	"我花半冬的皮子换来这块乌石。|鹿毛没焦一根，树后的蓝磷火倒灭了。|退货？观星台那老头子已经搬走了。",
	"初九，蓝火又从河上漂来了。|照旧把夜石压进提灯，挨个走过碑前。|每响一声铃，便少一团火。|明早记着把石头还给观星台。",
	"一芯隔着蜜珀，墙上就有两道影。|两芯隔着它，墙上就有四道。|老板说，往后灯油只领一半。",
	"空杖照东窗。垫了乌石，北窗亮了。|把第二片也垫进去，光落在西墙。|我把灯座钉死了。转的究竟是什么？",
	"我把两孔都凿浅了，半粒石头就够。|光先走过左孔，再穿过右孔。|两盏守夜灯都熄了，他才能下工。",
	"船头和桅顶各要一芯，东边金，北边青。|学徒先撒盐，再盖乌石。|桅顶亮了两芯，船头却漆黑。|零件没换，师傅只把它们换了个位置。",
	"送来的青苔晶收到了。|以前要两片乌石，才照得亮西边的药柜。|这一片就够了。省下的杖孔正好放蜜珀。",
	"火在盏上，借同色的光送它归去。|火已入水，岸上的光只会把它压得更深。|从西窗借一束光，照一照水底。",
	"东边的灯，北边的星，西边的影，南边的海。|你若走得够远，还会看见第一盏灯。"
]
var known = [false,false,false,false,false,false,false,false,false,false]
var page = 0
var pin = -1
var saved_mode = "map"
var problem = ""
var lead = -1
var misses = 0
var last_glow = 0
var trial = false
var scars = 0
var parents = [0,0,1,1,2,0,1,2]

func remember(i):
	known[i] = true
	page = i

func count_notes():
	var total = 0
	for item in known:
		if item:
			total += 1
	return total

func read_note(i):
	remember(i)
	say(sources[i],texts[i])

func book():
	if mode == "book":
		mode = saved_mode
	elif place == dest and lock <= 0:
		saved_mode = mode
		mode = "book"

func observe():
	var left = abs(ey)
	if enemy == 2:
		left += abs(ex)
	var progress = left < last_glow
	last_glow = left
	if progress:
		misses = 0
		problem = ""
		lead = -1
		return
	misses += 1
	if enemy == 1:
		scars += 1
		if misses >= 2:
			problem = "桥板快烧穿了，蓝火却没少。墓园也有这样的火。"
			lead = 6
			if known[2] and stage < 4:
				problem = "值夜簿里提到的石头，天亮后送去了哪儿？"
				lead = 3
			elif stage >= 4:
				problem = "这盏灯的颜色，像极了观星台的北窗。"
				lead = 3
			if known[2]:
				page = 2
			elif stage >= 4:
				page = 4
	elif enemy == 2 and misses >= 2:
		problem = "灯芯没变少。老船匠修过这样的双灯，去工坊看看？"
		lead = 7
		if known[6]:
			page = 6
		if ey < 0:
			problem = "蓝火沉进水里了。先撤离，去工坊试试把灯分开。"
			lead = 7
		elif ex < 0:
			problem = "灯火落进水里了。石刻提到的西窗，在观星台。"
			page = 8
			lead = 3
		elif known[6]:
			problem = "两孔里的石头没变，工匠却让光落在了两处。"
			lead = 3

func investigate():
	var spot = lead
	mode = "map"
	problem = ""
	lead = -1
	travel(spot)

func say(person,words):
	who = person
	story = words
	mode = "talk"

func hint(words):
	notice = words
	elapsed = 3.0

func travel(i):
	if mode != "map" or dest != place:
		return
	if (i == 4 or i == 7) and stage < 5:
		hint("桥上的幽灵封住了去路。")
		return
	if (i == 2 or i == 3 or i == 6) and stage < 2:
		hint("野猪堵住了山路。")
		return
	if i == 1 and stage == 0:
		hint("先问问村口的守灯人。")
		return
	target = i
	dest = target
	if place != target:
		dest = next_stop()
	if dest == place:
		arrive()

func next_stop():
	var node = target
	while node != 0:
		if parents[node] == place:
			return node
		node = parents[node]
	return parents[place]

func tick(dt):
	t += dt
	elapsed -= dt
	if lock > 0:
		lock -= dt
		if lock <= 0:
			resolve()
	if place != dest:
		var dx = xs[dest]-px
		var dy = ys[dest]-py
		var d = sqrt(dx*dx+dy*dy)
		if d <= 460*dt:
			place = dest
			px = xs[place]
			py = ys[place]
			if place == target:
				arrive()
			else:
				dest = next_stop()
		else:
			px += dx*460*dt/d
			py += dy*460*dt/d

func arrive():
	if place == 0:
		hp = 100
		sp = 4
		if stage == 0:
			stage = 1
			remember(0)
			say("守灯人   ·   雪盐短杖","我的灯一夜没灭，桥那边却再没有人回来。|我的旧法杖，杖头还嵌着一小粒雪盐。拿去吧。|先去麦穗坡，赶走堵路的野猪。")
		else:
			say("守灯人   ·   生命与魔力已恢复","小时候我们拿河边的石头串手链。|同样的几颗石头，换个次序，照出来的光就不一样。")
	elif place == 1 and stage == 1:
		fight(0)
	elif place == 2 and stage >= 2 and stage <= 4:
		fight(1)
	elif place == 3 and (stage == 2 or stage == 3):
		stage = 4
		remember(4)
		say("旧观星台   ·   拾得夜石","一块乌黑的石头躺在空灯盏里。|你把它举到月光下。手心没亮，头顶的飞蛾却惊散了。|你听见桥上传来歌声。离开前，也可以再来这里试灯。")
	elif place == 3 and stage >= 4:
		mode = "study"
		a = 3
		b = 0
		slot = 0
	elif place == 5:
		read_note(1)
	elif place == 6:
		read_note(2)
	elif place == 7:
		if not known[6]:
			read_note(6)
		else:
			mode = "study"
			a = 1
			b = 3
			slot = 0
	elif place == 4 and stage == 5:
		remember(8)
		fight(2)
	elif stage == 6:
		mode = "end"
	else:
		hint("这里已经安全了。生命与魔力可在星灯村恢复。")

func fight(kind):
	mode = "fight"
	enemy = kind
	ex = [50,0,10][kind]
	ey = [0,60,30][kind]
	turn = 1
	phase = 0
	misses = 0
	scars = 0
	problem = ""
	lead = -1
	last_glow = ex+ey
	if not trial:
		a = [1,2,1][kind]
		b = 0
	trial = false
	slot = 0
	sp = 4
	logline = ["野猪拱翻了麦筐。它正盯着你的法杖。","桥板吱呀作响，脚下却没有脚印。","「替我熄灯吧。两盏都熄了，我就能回家了。」"][kind]

func apply_crystal(x,y,c):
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
	var first = apply_crystal(10,0,a)
	return apply_crystal(first[0],first[1],b)

func dead():
	if enemy == 0:
		return ex < 1
	if enemy == 1:
		return abs(ey) < 1
	return ex*ex+ey*ey < 1

func intent():
	if turn % 3 == 0:
		return [22,25,36][enemy]
	return [7,6,9][enemy]

func act(action):
	if mode != "fight" or lock > 0:
		return
	if action == 2:
		mode = "map"
		hint("已撤离。回到星灯村可补满生命。")
		return
	if action == 1:
		sp = min(4,sp+2)
		hp = min(100,hp+8)
		logline = "护符轻轻一震。你挡住了这一击，喘了口气。"
		turn += 1
		return
	if sp == 0:
		logline = "杖头的光熄了。先用守护歇一歇。"
		return
	var dmg = power()
	shot = dmg
	before = [ex,ey]
	sp -= 1
	ex -= dmg[0]
	ey -= dmg[1]
	logline = "杖尖划过夜空。"
	lock = 0.65

func resolve():
	if enemy > 0:
		observe()
	if stage == 2:
		stage = 3
		logline = "杖光穿了过去。六团蓝火纹丝未动。远处的旧观星台亮了一下。"
		return
	if enemy == 0:
		logline = "野猪踉跄了一下。"
	elif enemy == 1:
		if before[1] == ey:
			logline = "石桥上多了一条焦痕。蓝火仍在。"
		else:
			logline = "蓝火落进河里，传来很轻的叹息。"
	else:
		if abs(ex)+abs(ey) < abs(before[0])+abs(before[1]):
			logline = "灯火暗下去，铃声渐远。"
		else:
			logline = "灯焰翻涌，铃声又急促起来。"
	if dead():
		if enemy == 0:
			stage = 2
			remember(3)
			say("麦穗坡   ·   拾得蜜珀","野猪逃进树林，留下一块蜜色的水晶。|你把它靠近烛芯。墙上多了一道同样的影子。|桥那边忽然传来了铃声。")
		elif enemy == 1:
			stage = 5
			remember(5)
			say("渡桥幽灵   ·   获得双槽法杖","谢谢你。现在桥上的灯，终于能熄灭了。|我替你在杖头又凿了个小孔。碎晶掰开，两边都能放。|庭院里那位也在等人替他熄灯。别让灯烧到另一面去。")
		elif phase == 0:
			phase = 1
			last_glow = 30
			misses = 0
			ex = -10
			ey = 20
			sp = 4
			turn = 1
			logline = "「等等……水里还亮着一盏。」神灵俯下身，望向倒影。"
		else:
			stage = 6
			remember(9)
			mode = "end"
		return
	hp -= intent()
	logline += "    ·    你受到了"+skills[enemy]+"。 "
	turn += 1
	if hp <= 0:
		hp = 100
		place = 0
		dest = 0
		px = xs[0]
		py = ys[0]
		if lead >= 0:
			say("守灯人   ·   已返回星灯村","你在灯下醒来，想起刚才的景象。|"+problem+"|不急着再去。先去"+names[lead]+"走走吧。")
		else:
			say("守灯人   ·   已返回星灯村","你在灯下醒来。水晶和法杖都还在。|下次听见风声变重，就先躲到护符后面。")

func chip_width():
	if known[7]:
		return 115
	return 144

func equip(i):
	if i == 4 and not known[7]:
		return
	if i > 1 and stage < 2:
		return
	if i == 3 and stage < 4:
		return
	if mode == "study":
		trial = true
	if slot == 0:
		a = i
	else:
		b = i
	if stage >= 5:
		slot = 1-slot

func key(k):
	if lock > 0:
		return
	if k == "j" and mode != "talk":
		book()
		return
	if mode == "book":
		if k == "escape" or k == "space" or k == "enter":
			book()
		return
	if mode == "study" and (k == "escape" or k == "space" or k == "enter"):
		mode = "map"
		return
	if mode == "fight" or mode == "study":
		if k == "1" or k == "2" or k == "3" or k == "4" or k == "0":
			equip(int(k))
		if k == "tab" and stage >= 5:
			slot = 1-slot
		if k == "space" or k == "enter":
			act(0)
		if k == "g":
			act(1)
		if k == "escape":
			act(2)
	elif k == "space" or k == "enter":
		tap(980,580)

func tap(x,y):
	if lock > 0:
		return
	if mode == "book":
		if x > 946 and y < 112:
			book()
		elif x > 40 and x < 324 and y >= 128 and y < 568:
			var idx = int((y-128)/44)
			if known[idx]:
				page = idx
		elif known[page] and x > 355 and x < 725 and y > 490 and y < 570:
			if pin >= 0:
				pin = -1
			else:
				pin = page
		return
	if mode != "talk" and x > 966 and y < 60:
		book()
		return
	if mode == "talk":
		mode = "map"
		if place == 7 and who == sources[6]:
			arrive()
	elif mode == "end":
		if y > 510 and x > 420 and x < 730:
			stage = 0
			trial = false
			for j in range(10):
				known[j] = false
			pin = -1
			page = 0
			dest = 0
			place = 0
			px = xs[0]
			py = ys[0]
			hp = 100
			sp = 4
			mode = "map"
	elif mode == "map":
		if y > 536 and x > 850:
			travel(route[stage])
		for i in range(8):
			if abs(x-xs[i]) < 78 and abs(y-ys[i]+24) < 69:
				travel(i)
				return
	elif mode == "fight" or mode == "study":
		if mode == "fight" and lead >= 0 and x > 838 and y > 305 and y < 362:
			investigate()
			return
		if mode == "study" and place == 7 and y > 470 and y < 540 and x > 660:
			var beam = power()
			if beam[0] == 10 and beam[1] == 10:
				remember(7)
				say("两盏船灯亮了   ·   拾得青苔晶","船舱里传来一声轻响。暗格里滚出一枚绿色晶石。|药师的收条上写着，原先得用两片乌石才照得亮的西窗，|现在用这一片就够了。")
			else:
				hint("船头和桅顶各要一芯。再看看工匠的返修单。")
			return
		if mode == "study" and y > 540 and x > 660:
			mode = "map"
			return
		if x >= 32 and x < 607 and y > 546 and y < 612:
			equip(int((x-32)/chip_width()))
		if y >= 477 and y < 537 and x >= 32 and x < 592 and stage >= 5:
			slot = int((x-32)/280)
		if x >= 650 and x < 1120 and y > 548 and y < 615:
			act(int((x-650)/157))

# Pixel art, drawn at integer scales in both runtimes.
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

func world():
	box(0,0,1152,648,"#183942")
	for i in range(72):
		var y = i*8
		var x = 670+sin(i*0.1)*43
		box(x-72,y,144,8,"#467477")
		box(x-63,y,126,8,"#276281")
		box(x-53,y,106,8,"#21486a")
		box(x-42+(i*53)%78+sin(t+i)*7,y,13,2,"#4a98a4")
	for i in range(430):
		var x = (i*139)%1152
		var y = (i*i*17+i*11)%547
		if abs(x-670) > 113:
			box(x,y,5+i%9,3,"#255353")
			box(x+3,y-3,3,4,"#327065")
			if i%13 == 0:
				box(x,y,3,3,gold)
	for i in range(65):
		var x = (i*127)%1152
		var y = 50+(i*43)%476
		if (x < 340 and y < 240) or (x > 816 and y > 330) or x < 65 or x > 1080 or (x > 334 and x < 570 and y > 460):
			pine(x,y,4+i%4,"#112b3c","#225052")
	for pair in [[0,1],[1,2],[1,3],[2,4],[0,5],[1,6],[2,7]]:
		var u = pair[0]
		var v = pair[1]
		for i in range(40):
			var f = i/40.0
			var x = xs[u]+(xs[v]-xs[u])*f
			var y = ys[u]+(ys[v]-ys[u])*f
			box(x-11,y-10,23,20,"#957060")
			box(x-10,y-9,21,15,"#c2986a")
			box(x-4,y-5,6,3,"#e4bb7f")
	for i in range(18):
		box(598+i*10,294,9,43,"#a15d4d")
		box(598+i*10,295,8,34,"#db985e")
	for i in [293,333]:
		box(595,i,185,5,"#523b49")
	hut(133,316)
	hut(176,157)
	hut(938,413)
	box(953,362,39,7,"#382134")
	for j in range(3):
		var gx = 459+j*39
		var gy = 287+j%2*17
		box(gx-12,gy-39,24,39,"#737697")
		box(gx-8,gy-43,16,8,dim)
		box(gx-8,gy-29,16,4,ink)
		wisp(gx,gy-54+4*sin(t*3+j),2)
	if stage < 5:
		box(898,386,80,6,ink)
	sprite(["..ggg..",".gwwwg.",".hsssh.",".hsksk.","..www..",".grrrg.","grrrrrg","rrrprrr","..p.p.."],226,360,5)
	arch(477,177)
	if stage >= 4:
		star(477,130,9+2*sin(t*3),mint)
	arch(948,195)
	if stage < 2:
		tracks(285,394,2)
		sprite(pig,382,425,4)
	if stage < 5:
		sprite(soul,684,297+sin(t*3)*5,4)
		wisp(638,275+sin(t*3)*5,2)
		wisp(731,275+cos(t*3)*5,2)
	if stage == 3:
		star(477,132,18,violet)
	if stage < 6:
		dot(948,146,46,gold)
		dot(948,146,43,"#4c355d")
		sprite(idol,948,185+sin(t*2)*4,4)
		star(882,155,12,gold)
		wisp(1015,155,2)
	for i in range(8):
		var c = dim
		if i == route[stage]:
			c = gold
			star(xs[i],ys[i]-95+5*sin(t*4),10,gold)
		box(xs[i]-61,ys[i]+11,122,32,ink)
		var name_tag = names[i]
		if i == 3 and stage >= 4:
			name_tag = "观星台 · 试灯"
		txt(name_tag,xs[i],ys[i]+34,16,c,true)
	var bob = 2
	if dest != place:
		bob = 6
	sprite(hero,px,py+sin(t*10)*bob,3)
	for i in range(22):
		star((i*241)%1152,95+(i*i*73)%403+sin(t+i)*8,2+sin(t*2+i),mint)
	box(0,0,1152,62,ink)
	star(39,31,10,gold)
	txt("MathmaGica",60,41,26,gold)
	txt("第一章    /    渡口的灯",280,39,18,cream)
	txt("生命  "+str(hp)+" / 100",770,39,18,red)

	panel(24,535,1104,90)
	txt("旅途  0"+str(stage+1)+"   /   07",50,570,15,gold)
	txt(goals[stage],50,604,23,cream)
	if elapsed > 0:
		txt(notice,397,588,17,gold)
	else:
		txt("点击地点探索   ·   返回村庄可以休息",457,588,16,dim)
	button(862,554,240,49,"前往目标   →",gold,true)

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

func water():
	box(687,346,295,62,"#1a395a")
	for j in range(16):
		var drift = sin(j*1.7+t*3)*6
		var row = idol[j]
		for i in range(len(row)):
			if row[i] != ".":
				var tint = "#42557c"
				if row[i] == "g":
					tint = "#c78a73"
				if row[i] == "m":
					tint = mint
				box(740+drift+i*10,347+j*4,10,3,tint)
	for j in range(9):
		box(690+(j*53)%212+11*sin(j+t*2),348+j*7,58,2,"#77a6bd")

func flames(x,y,n,c):
	# The reflected flame grows below the bronze cup.
	var side = -1
	if n < 0:
		side = 1
		c = violet
	line(x,0,x,y,3,"#73546b")
	box(x-25,y,50,6,gold)
	box(x-17,y+6,34,5,"#925251")
	for i in range(min(7,int(abs(n)/10))):
		var fx = x+4*sin(t*3+i)
		var fy = y+side*(21+i*22)
		dot(fx,fy,13,ink)
		if c == mint:
			wisp(fx,fy+3,2)
		else:
			star(fx,fy,11,c)
			dot(fx,fy,4,cream)
	if n == 0:
		star(x,y-8,4,dim)

func combat():
	sky()
	panel(25,18,318,82)
	txt(titles[enemy],45,54,25,cream)
	var family = ["走兽","亡灵","神灵"][enemy]
	var hue = [red,mint,gold][enemy]
	box(241,31,82,32,"#263350")
	txt(family,282,54,17,hue,true)
	var mood = ["泥地里有新鲜的蹄印","桥上没有脚印，只有冷火","两盏灯，还有水底的倒影"][enemy]
	if phase == 1:
		mood = "水面泛起一圈涟漪"
	if turn % 3 == 0:
		mood = "风声骤紧，重击将至！"
	txt(mood,45,83,16,gold)
	var offset = 0
	if lock > 0:
		offset = 0
		if lock < 0.21:
			offset = 28*sin(lock*14)
	sprite(hero,207,360,8)
	var fly = 6*sin(t*2)
	if enemy == 0:
		box(663,357,409,10,"#956456")
		tracks(858,375,3)
		for j in range(12):
			box(734+j*22,351+sin(j)*3,18,7,ink)
			if offset > 1:
				box(894+j*13,353-offset*(1+sin(j)),9,6,"#df9b62")
		sprite(pig,845+offset,361,11)
		box(745,195,200,9,ink)
		box(745,195,max(0,ex*4),9,red)
	elif enemy == 1:
		for i in range(7):
			box(678+i*64,352,61,12,"#865362")
			box(678+i*64,352,58,3,"#e2946e")
			box(680+i*64,364,9,36,"#68344a")
		if shot[1] == 0:
			offset = 0
		sprite(soul,825+offset,321+fly,11)
		for i in range(9):
			box(811+102*cos(t+i*4),225+88*sin(t+i*4),5,5,mint)
		flames(1000,241,ey,mint)
		if lock > 0 and before[1] > ey and lock < 0.25:
			wisp(998,243+390*(0.25-lock),2)
		for i in range(6):
			box(735+i*21+sin(t*4+i)*5,359+i%3*3,18,6,"#17152d")
		for i in range(min(8,scars)):
			line(724+i*25,368,704+i*25,391,7,"#080c1d")
	else:
		dot(827,223+fly,113,"#a67574")
		dot(827,223+fly,109,"#503f6d")
		sprite(idol,827+offset,322+fly,10)
		water()
		flames(652,198,ex,gold)
		flames(1000,198,ey,mint)
		for i in range(12):
			star(825+110*cos(t+i*3.2),235+101*sin(t+i*3.2),3+2*sin(t*2+i),gold)
	if lock > 0:
		var f = 1-lock/0.65
		for i in range(8):
			var progress = max(0,f-i*0.019)
			var arc = sin(progress*3.14159)
			if shot[0] != 0:
				var color = gold
				if shot[0] < 0:
					color = violet
				var reach = 570
				if enemy == 1:
					reach = 850
				star(253+progress*reach,265-arc*shot[0]*2,3+abs(shot[0])*0.3,color)
			if shot[1] != 0:
				star(253+progress*570,265-arc*(105+shot[1]),3+abs(shot[1])*0.3,mint)
		if f > 0.8 and (enemy != 1 or shot[1] != 0):
			star(820,245,35,cream)
	txt("生命  "+str(hp)+" / 100",40,399,19,cream)
	box(196,385,220,12,"#14192e")
	box(196,385,hp*2.2,12,red)
	txt("魔力",459,399,18,cream)
	for i in range(4):
		var col = "#353755"
		if i < sp:
			col = mint
		box(517+i*36,383,29,15,col)
	box(0,411,1152,237,ink)
	box(0,411,1152,2,"#707395")
	txt(logline,35,447,18,cream)
	box(32,463,1088,1,"#354460")
	var ca = dim
	var cb = dim
	if slot == 0:
		ca = gold
	else:
		cb = gold
	button(32,480,272,49,"Ⅰ    "+crystals[a],ca,false)
	var second = "Ⅱ    未解锁"
	if stage >= 5:
		second = "Ⅱ    "+crystals[b]
	button(312,480,272,49,second,cb,false)
	for i in range(int(576/chip_width())):
		var label = crystals[i]
		var color = colors[i]
		if (i == 2 and stage < 2) or (i == 3 and stage < 4):
			label = "未发现"
			color = "#667593"
		button(32+i*chip_width(),552,chip_width()-8,54,str(i)+"  "+label,color,false)
	var prompt = "杖头  ·  "+crystals[a]
	if stage >= 5:
		prompt += "   /   "+crystals[b]
	if stage == 3:
		prompt = "旧观星台的窗户亮了。可以先撤离。"
	txt(prompt,650,515,19,mint)
	button(650,552,149,54,"挥杖",gold,true)
	button(807,552,149,54,"守护",mint,false)
	button(964,552,149,54,"撤离",dim,false)
	txt("选中杖孔，再点晶石嵌入",32,635,14,dim)
	txt("空格 攻击    G 守护回血    Esc 撤离    Tab 切槽",650,635,14,dim)

func study():
	sky()
	panel(32,32,352,108)
	if place == 7:
		txt("渡船工坊   /   修灯",55,73,24,gold)
		txt("船头在东，桅顶在北。各要一芯。",55,113,17,cream)
	else:
		txt("旧观星台   /   试灯",55,73,24,gold)
		txt("风停了。四面的灯都还在。",55,113,17,cream)
	var glow = power()
	for i in range(4):
		var value = [glow[0],glow[1],-glow[0],-glow[1]][i]
		var x = [899,580,263,580][i]
		var y = [234,130,234,366][i]
		var tone = [gold,mint,violet,red][i]
		box(x-35,y,70,9,"#714451")
		box(x-28,y+9,56,7,"#432949")
		box(x-42,y-4,84,5,gold)
		txt(["东","北","西","南"][i],x+62,y,18,cream,true)
		if value > 0:
			line(580,222,x,y-22,2,tone)
			for j in range(int(value/10)):
				star(x,y-18-j*22,11+sin(t*4+j)*2,tone)
				dot(x,y-18-j*22,4,cream)
	sprite(hero,580,265,4)
	box(0,410,1152,238,ink)
	if elapsed > 0:
		txt(notice,32,450,19,gold)
	else:
		txt("你把杖尖抵在旧灯芯上。",32,450,20,cream)
	var left = gold
	var right = dim
	if slot == 1:
		left = dim
		right = gold
	button(32,480,272,49,"Ⅰ    "+crystals[a],left,false)
	var other = "Ⅱ    未解锁"
	if stage == 5:
		other = "Ⅱ    "+crystals[b]
	button(312,480,272,49,other,right,false)
	for i in range(int(576/chip_width())):
		button(32+i*chip_width(),552,chip_width()-8,54,str(i)+"  "+crystals[i],colors[i],false)
	if place == 7:
		button(680,480,408,49,"试着点亮船灯",mint,false)
	else:
		txt("换好晶石可带入下场战斗。试灯免费。",680,514,18,dim)
	button(680,552,408,54,"收起法杖，返回地图",gold,true)

func leaf(idx,x):
	box(x,129,357,351,"#f3e1b6")
	box(x+8,137,341,335,"#fff0ce")
	if idx < 0 or not known[idx]:
		txt("留一页给下一条线索",x+178,278,19,"#796448",true)
		txt("固定左页，再从目录选择另一篇。",x+178,317,15,"#796448",true)
		return
	txt(sources[idx],x+22,178,16,"#855032")
	txt(entries[idx],x+22,224,25,ink)
	box(x+22,244,310,2,"#cfa873")
	var rows = texts[idx].split("|")
	for i in range(len(rows)):
		txt(rows[i],x+22,286+36*i,16,"#383147")
	star(x+180,448,9,"#b87d43")

func journal():
	box(0,0,1152,648,"#12172d")
	panel(20,20,1112,604)
	txt("旅途见闻   "+str(count_notes())+" / 10",51,86,27,gold)
	txt("将两份记录并排，看看他们见过什么。",374,84,17,dim)
	button(952,47,152,51,"合上  J",mint,false)
	for i in range(10):
		var label = "未记录"
		var tone = "#75829d"
		if known[i]:
			label = entries[i]
			tone = cream
		if i == page:
			box(45,128+44*i,278,42,"#334261")
			tone = gold
		txt(str(i+1)+"    "+label,65,157+44*i,17,tone)
	if pin < 0:
		leaf(page,362)
		leaf(-1,733)
		button(362,504,357,49,"固定这页",gold,false)
	else:
		leaf(pin,362)
		if pin == page:
			leaf(-1,733)
		else:
			leaf(page,733)
		button(362,504,357,49,"取消固定",gold,false)
	txt("地点、对话和遗物会留下记录。战斗中翻阅不消耗回合。",362,593,16,dim)

func paint():
	if mode == "book":
		journal()
		return
	if mode == "fight":
		combat()
		if lead >= 0 and lock <= 0:
			panel(39,302,1072,60)
			txt(problem,59,340,19,cream)
			button(842,310,248,42,"去"+names[lead]+"看看",gold,true)
	elif mode == "study":
		study()
	elif mode == "end":
		sky()
		box(0,400,1152,248,ink)
		panel(210,48,732,550)
		star(576,110,23,gold)
		txt("神 灵 手 札    /    01",576,173,21,gold,true)
		txt("渡口的灯",576,245,48,cream,true)
		txt("“人们以为灯火熄灭了。",576,313,22,dim,true)
		txt("其实，它只是转向了我们看不见的方向。”",576,352,22,dim,true)
		txt("东边的灯，北边的星，西边的影，南边的海。",576,421,24,mint,true)
		txt("第一章完成     ·     旅途见闻  "+str(count_notes())+" / 10",576,477,18,cream,true)
		button(435,519,282,51,"重新踏上旅途",gold,true)
	else:
		world()
		if mode == "talk":
			box(0,0,1152,648,"#070b2099")
			panel(90,341,972,266)
			txt(who,135,398,24,gold)
			var lines = story.split("|")
			for i in range(len(lines)):
				txt(lines[i],135,448+i*38,21,cream)
			txt("点击继续    >",879,581,18,mint)
			if known[page] and place != 0:
				txt("见闻   /   "+entries[page],135,583,14,gold)
	if mode != "talk":
		button(969,10,164,41,"见闻  "+str(count_notes())+"   J",mint,false)
