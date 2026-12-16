extends Node2D

var font = SystemFont.new()

var output
var playback
var sample_id = 0

func _ready():
	if DisplayServer.get_name() != "headless":
		start_sound()
	font.font_names = PackedStringArray(["Microsoft YaHei", "PingFang SC", "Noto Sans CJK SC", "WenQuanYi Micro Hei", "Arial"])
	font.font_weight = 600

func start_sound():
	output = AudioStreamPlayer.new()
	var stream = AudioStreamGenerator.new()
	stream.mix_rate = 12000
	stream.buffer_length = 0.16
	output.stream = stream
	add_child(output)
	output.play()
	playback = output.get_stream_playback()


func _exit_tree():
	if output:
		output.stop()
		playback = null
		output.stream = null

func _process(delta):
	if playback:
		var count = playback.get_frames_available()
		var block = PackedVector2Array()
		block.resize(count)
		for j in range(count):
			var sample = ambience(sample_id / 12000.0)
			block[j] = Vector2(sample,sample)
			sample_id += 1
		playback.push_buffer(block)

	move_axis(Input.get_axis("ui_left","ui_right")+int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)), Input.get_axis("ui_up","ui_down")+int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)),min(delta,0.05))
	tick(min(delta, 0.05))
	queue_redraw()

func _draw():
	paint()

func _input(e):
	if e is InputEventMouseButton and e.button_index == 1:
		if e.pressed:
			press_at(e.position.x,e.position.y)
		else:
			release_at(e.position.x,e.position.y)
	if e is InputEventMouseMotion:
		move_hand(e.position.x,e.position.y)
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

func jewel(i,x,y,z):
	if i == 0:
		return
	var base = stone_shadow[i]
	for j in range(11):
		var w = 1+min(j,10-j)
		box(x-w*z,y+(j-5)*z,w*z*2,z+1,base)
		box(x-w*z,y+(j-5)*z,w*z,z+1,hues[i])
	box(x-z,y-4*z,2*z,7*z,hues[i])
	box(x-3*z,y-z,z*2,2*z,cream)
	box(x-z,y-3*z,z,2*z,cream)

var actor = ["....hhhhh....","...hoooooh...","..hhooooohh..","..hsssssssh..","..hsksssksh..","...sssssss...","..ggwwwwwgg..",".gggwwwwwggg.",".ghgwwwwwghg.",".ssgggggggss.","...bbbbbbb...","...bb...bb...","..hhh...hhh.."]
func ambience(z):
	if muted:
		return 0.0
	seed_value = (seed_value*16807)%2147483647
	var noise = seed_value/1073741824.0-1.0
	wind += 0.025*(noise-wind)
	murmur += 0.22*(noise-murmur)
	var wet = max(0.0,1.0-abs(px-718)/316.0)
	var mill_gain = max(0.0,1.0-(abs(px-162)+abs(py-238))/290.0)
	var sound = wind*(0.09+0.035*sin(z*1.9))
	if mode == "reply":
		wet = 1.0
		mill_gain = 0.0
	if mode == "harbor":
		var swell = 0.6+0.4*sin(z*1.8)
		sound = wind*0.14+murmur*0.16*swell
		if night == 2:
			sound += wind*0.44*max(0.0,1.0-scene_time/2.0)
		if night == 3 or night == 5 or night == 7:
			for j in range(4):
				var delay = scene_time-0.38*j
				if delay > 0:
					sound += 0.045*sin(z*[1643.82,2465.73,3287.64,4142.29][j])*max(0.0,1.0-delay/5.0)
		return sound
	if mode == "bench":
		return wind*0.12+0.018*sin(691.15*z)*(1+sin(z*4))+0.009*sin(z*1036.7)
	sound += wet*murmur*(0.078+0.02*sin(z*3.1)+0.015*sin(z*6.5))
	var cycle = z*0.83-int(z*0.83)
	var spindle = max(0.0,1.0-cycle*6)
	sound += mill_gain*spindle*(sin(z*541)*0.058+noise*0.018)
	sound += mill_gain*0.014*sin(z*1440+5*sin(z*18))*max(0.0,sin(6.283*cycle))
	if walking and mode == "map":
		var foot = z*3.2-int(z*3.2)
		sound += max(0.0,1-foot*6)*murmur*0.062
	if twilight():
		sound += 0.006*sin(23870*z)*max(0.0,sin(z*25))*max(0.0,sin(z*1.6))
	if sound_time > 0:
		sound += 0.09*min(1.0,sound_time*7)*sin(sound_pitch*6.28318*z)
	return sound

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

	if x > 631 and x < 801 and (y < 261 or y > 329):
		flash("河水太深，得走石桥。")
		return
	tx = x
	ty = y
	pending = i

func tick(dt):
	t += dt
	scene_time += dt
	strike -= dt
	timer -= dt
	snap -= dt
	sound_time -= dt
	advance(dt)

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

func sheep(x,y):
	var dx = x-roamer_x()
	var dy = y-roamer_y()
	var step = max(0.0,1.0-sqrt(dx*dx+dy*dy)/62.0)
	y += 19*step
	box(x-10,y-6,20,8,"#41354c")
	box(x-5,y-5,9,7,"#5d9764")
	for k in range(3):
		dot(x-7+k*7,y-12,8,"#fff3d3")
	dot(x+12,y-12,6,"#43354b")
	dot(x+14,y-13,1,cream)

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
	mill(161,219)
	hut(360,205)
	hut(139,448)
	arch(980,202)
	for j in range(9):
		var awning = cream
		if j%2 == 0:
			awning = "#c54741"
		box(306+j*12,157,12,20,awning)
	for j in range(6):
		box(857+j*18,382,16,61,"#547b83")
		box(859+j*18,389,12,40,"#a2e3c3")
		box(860+j*18,425,10,9,"#438157")
	for j in range(8):
		box(850+j*6,382-j*5,120-12*j,6,"#354560")
		box(849+j*6,380-j*5,70-7*j,3,mint)
	shelves(488,404)
	sprite(actor,208,214,4)
	sprite(actor,388,222,4)
	sprite(actor,550,150,4)
	sheep(495,186)
	sheep(477,235)
	sheep(520,216)
	for i in range(13):
		box(693+i*12,405,11,47,"#92503f")
		box(693+i*12,405,11,39,"#de9962")
	for j in range(8):
		box(690+j*8,460+j*6,144-j*16,6,"#714253")
	if twilight():
		box(0,60,1152,476,"#17234f72")
		for lx in [132,189,335,386,623,812,874,954]:
			var ly = 195
			if lx > 600:
				ly = 248
			if lx > 850:
				ly = 412
			dot(lx,ly,18+sin(t*3), "#ffbc5044")
			star(lx,ly,7,gold)
	if show_other:
		box(0,62,1152,474,"#131636ce")
		for j in range(70):
			box(366+132*sin(j*0.09),209+60*cos(j*0.09),6,6,"#9583ae")
		other_bank()
		for j in range(7):
			var cx = 288+74*j
			var cy = 329+15*sin(j*2)
			line(cx,cy,cx,cy-130,3,"#6585a3")
			dot(cx,cy-122,40,"#284866")
			dot(cx+6,cy-134,31,"#306780")
			for k in range(5):
				star(cx+23*cos(k*5),cy-128+22*sin(k*5),3,mint)
		for i in range(9):
			box(381,354+i*10,216,8,"#494975")
		for i in range(4):
			line(402,357+i*9,580,357+i*9,2,dim)
		musician(550,403,5)
		line(532,380,571,373,7,"#cf8560")
		dot(539,381,10,gold)
		dot(539,381,4,ink)
		musician(roamer_x(),roamer_y(),3)
		musician(966,200,4)
		for i in range(44):
			star(24+i*25,130+(i*89)%380+sin(t+i)*5,2+sin(t*3+i),mint)
		for i in range(len(xs)):
			star(xs[i],ys[i]+16,5,gold)
	else:
		for i in range(len(xs)):
			box(xs[i]-56,ys[i]+10,112,30,ink)
			txt(names[i],xs[i],ys[i]+31,16,cream,true)
	if device and sensed():
		var ring = 14+int(t*23)%25
		for k in range(14):
			box(px+ring*cos(k*0.449),py-23+ring*sin(k*0.449),3,3,mint)
	var bob = 0
	if walking:
		bob = sin(t*18)*4
	sprite(hero,px,py+bob,3)
	if device:
		star(px+15,py-37+bob,5,mint)
	if show_other:
		txt("同一个地方    /    另一边",579,108,23,mint,true)

func other_bank():
	# Both towns share the river and the same interaction points.
	for j in range(18):
		box(623+11*j,275,10,35,"#596191")
		box(624+11*j,278,7,24,"#786f9f")
		if j%4 == 0:
			star(627+j*11,269,5,gold)
	for j in range(4):
		box(76+40*j,369,5,76,"#898ccd")
		box(73+40*j,361,11,8,gold)
	for j in range(10):
		box(61+j*8,363-4*j,155-16*j,5,"#4a7a9e")
		box(63+j*8,361-4*j,76-8*j,2,mint)
	box(75,432,128,19,"#485484")
	box(98,389,78,33,ink)
	for j in range(11):
		box(99+7*j,396,6,14,cream)
		if j%4 != 1:
			box(102+7*j,396,4,8,ink)
	spire(979,208,36,80)
	for j in range(5):
		box(865+j*23,396,19,46,"#3c4772")
		for k in range(3):
			star(875+23*j+5*sin(t+k),404+13*k,5,[mint,gold,violet][k])
	musician(116,238,3)
	musician(164,219,3)
	line(155,201,208,128,1,dim)
	for j in range(15):
		var w = 2*min(j,14-j)
		box(208-w,105+j*3,w*2,4,"#d19ae4")
	line(193,126,222,126,2,cream)
	spire(342,205,26,53)
	spire(390,203,19,47)

func shelves(x,y):
	box(x-71,y-93,142,84,"#cd9667")
	box(x-74,y-95,148,8,"#653d4d")
	for i in range(3):
		box(x-67,y-78+22*i,134,20,"#523846")
		for j in range(14):
			var h = 10+(j*7+i)%9
			box(x-63+j*9,y-59+i*22-h,7,h,[gold,"#bc6672",dim,"#5fa991"][(i+j)%4])
	for i in range(12):
		box(x-82+6*i,y-97-i*4,164-i*12,5,"#446287")
		box(x-82+6*i,y-97-i*4,50-i*3,3,"#81a6af")
	box(x-84,y-12,168,10,"#643c38")

func musician(x,y,z):
	sprite(["..mm.....","..ccm....",".cccccc..","mvvvvvvm.",".vccccc..",".ckcckc..","..cccc...","..vwwv...","..vmmv...","..bvvb...",".bbvvbb..","bbcvvcbb.","..b..b...","..m..m..."],x,y+sin(t*2)*2,z)
	for k in range(3):
		star(x+26+k*9,y-35-k*11+3*sin(t+k),4,mint)

# The only observer on this side reads the first component of a beam.
var t = 0.0
var clock = 0.0
var timer = 0.0
var sound_time = 0.0
var sound_pitch = 520.0
var seed_value = 327
var wind = 0.0
var murmur = 0.0
var muted = false
var mode = "map"
var saved = "map"
var notice = ""
var title_text = ""
var body_text = ""
var px = 259.0
var py = 338.0
var tx = 259.0
var ty = 338.0
var walking = false
var pending = -1
var xs = [162,365,548,489,978,906,139,717]
var ys = [241,225,152,419,202,454,461,292]
var names = ["风车工坊","石榴商行","草坡","借书亭","观星台","温室","家","旧石桥"]
var other_places = [
	"这儿没有风车。|几个孩子在草地上铺开了风筝，正忙着理线。",
	"面包店刚开门。|一个人跑了两步，替后面抱着花的人扶住了门。",
	"一条小路穿过草坡。|刚有人从羊群中间走过，羊让开了一点。",
	"她把手指放在琴弦上，等你再给她一个音。|长椅上搁着一本乐谱。你终于看清了纸上的字。|《河对岸的练习曲》    维拉，暑假第二周",
	"塔上的人正把几面镜子转向风车渡。|桌上也有一只光匣。",
	"这里还没盖温室。|花圃里立着一块小木牌，写着明年春天动工。",
	"你家院子的位置，有一座小小的露天琴房。|门口的课表上有维拉的名字。",
	"两边的桥恰好修在一处。|那边的桥窄些，钓鱼的人把篓子挂在桥外面。"
]
var stones = ["空座","吸光石","蜜珀","青苔晶","粉晶","雪盐"]
var hues = [dim,"#ad99f4",gold,mint,"#f799bc",cream]
var stone_shadow = [ink,"#41295d","#ac522d","#258878","#ac4c84","#acadbc"]
var stock = [0,0,0,0,0,1]
var sockets = [0,0,0,0]
var hand = 0
var from_socket = -1
var down_x = -1.0
var down_y = 0.0
var hx = 0.0
var hy = 0.0
var dragging = false
var snap = 0.0
var slot = 0
var quality = [0.0,0.5,0.5,0.25,0.5,0.1]
var bench_msg = ""
var records = []
var returned_light = false
var amplified = false
var root_result = false
var garden_tip = false
var device = false
var show_other = false
var seen = false
var contact = false
var answer = false
var knocks = ""
var listening = false
var elapsed = 0.0
var beat = -1
var echo_line = ""
var hint_level = 0
var spark = 0.0
var quiet = 0.0
var failed = 0
var prior_output = 0.0

func flash(s):
	notice = s
	timer = 3.5

func twilight():
	return int(clock/80.0)%2 == 1

func tone(pitch,duration):
	sound_pitch = pitch
	sound_time = duration

func roamer_x():
	return 369+132*sin(clock*0.116)

func roamer_y():
	return 212+60*cos(clock*0.116)

func transform(x,y,c):
	var eta = quality[c]
	if c == 1:
		return [-eta*y,eta*x]
	if c == 2:
		return [4*eta*x,4*eta*y]
	if c == 3:
		return [-eta*x,-eta*y]
	if c == 4:
		# Principal square root, including the negative real axis.
		var r = sqrt(x*x+y*y)
		var v = 10*eta*sqrt(max(0.0,(r-x)*0.5))
		if y < 0:
			v = -v
		return [10*eta*sqrt(max(0.0,(r+x)*0.5)),v]
	if c == 5:
		return [x+100*eta,y]
	return [x,y]

func beam(x,y):
	var z = [x,y]
	for i in sockets:
		z = transform(z[0],z[1],i)
	return z

func display_num(n):
	var units = int(round(abs(n)*100))
	if units == 0:
		return "0"
	var s = str(int(units/100))
	if units%100 > 0:
		s += "."
		if units%100 < 10:
			s += "0"
		s += str(units%100)
	if n < 0:
		return "−"+s
	return s

func trace():
	var z = [100.0,0.0]
	var trace_vals = []
	for i in sockets:
		z = transform(z[0],z[1],i)
		trace_vals.append(z[0])
	return trace_vals

func take_reading():
	measured = true
	var z = beam(100,0)
	var chain = ""
	var lost = false
	var gain = false
	var rooted = false
	var flowing = [100.0,0.0]
	for i in sockets:
		if i > 0:
			if chain != "":
				chain += " · "
			chain += stones[i]
			if i == 2 and abs(flowing[0]) < 0.001 and abs(flowing[1]) > 0.001:
				gain = true
			if i == 4 and flowing[0] < 0 and abs(flowing[1]) < 0.001:
				rooted = true
			flowing = transform(flowing[0],flowing[1],i)
			if abs(flowing[0]) < 0.001 and abs(flowing[1]) > 0.001:
				lost = true
	if chain == "":
		chain = "空槽"
	var row = chain+"     "+display_num(z[0])
	var steps = trace()
	var detail = "沿途    "+display_num(steps[0])+"   /   "+display_num(steps[1])+"   /   "+display_num(steps[2])+"   /   "+display_num(steps[3])
	if len(records) == 0 or records[len(records)-1][0] != row or records[len(records)-1][1] != detail:
		records.append([row,detail])
	bench_msg = "末端读数  "+display_num(z[0])+"    ·    已记在手记里。"
	if lost and abs(z[0]) > 0.001 and abs(z[1]) < 0.001 and not returned_light:
		returned_light = true
		bench_msg = "中间的表针明明停在零，到了末端怎么又动了？"
	if gain and abs(z[0]) > 0.001 and abs(z[1]) < 0.001:
		amplified = true
		bench_msg = "蜜珀前后都是零，最后一只表却有了读数。"
	if rooted and abs(z[0]) < 0.001:
		root_result = true
		bench_msg = "粉晶后面，表针也停在了零。"
	spark = 1.4
	tone(583,0.18)
	prior_output = z[0]
	if night == 6:
		tower_tries += 1
		if lamp_ready():
			bench_msg = "到了！把光送回海上。"
		elif abs(z[0]+12.5) < 0.001:
			bench_msg = "看得见了！还差一倍。哪片晶石能把光放大？"
		elif tower_tries > 1:
			bench_msg = "目标 −25。观灯镜里那片吸光石能派上用场。按 J 看手记。"
	elif chapter == 2 and lens_ready():
		bench_msg = "镜片装好了。带到旧石桥上，等船回港。"
	elif chapter == 2:
		bench_msg = "要挡住塔光。只垫一片吸光石，再试一次。"
	elif foe == 2:
		bench_msg = "杖尖读数 "+display_num(z[0])+"。镜甲蟹的背甲会把光再转一次方向。"

func proximity(x,y):
	var dx = px-x
	var dy = py-y
	return max(0.0,1-sqrt(dx*dx+dy*dy)/165.0)

func other_light():
	# A reader at the pavilion, a walker on the hill and a quiet tower.
	return (60.0+6.0*sin(clock*4))*proximity(489,419)+34*proximity(roamer_x(),roamer_y())+12*proximity(978,202)

func can_hear_player():
	# The musician senses only the imaginary component, even on the first visit.
	return abs(beam(100,0)[1])*proximity(489,419) >= 3

func hear_musician():
	var distance_gain = proximity(489,419)
	return device and abs(beam(0,60*distance_gain)[0]-beam(0,0)[0]) > 0.06

func meter():
	# Zero adjustment for an attached crystal that generates a bias.
	var base = beam(0,0)
	var received = beam(0,other_light())
	return received[0]-base[0]

func sensed():
	return abs(meter()) > 0.06

func tune():
	var base = beam(0,0)
	var sample = beam(0,10)
	return abs(sample[0]-base[0]) > 0.05

func toggle_device():
	if chapter < 2:
		flash("等接好桥上的灯线，小澄就把观灯镜带过来。")
		return
	device = not device
	show_other = false
	if device:
		flash("已断开试验光源。只接收周围的光。")
	else:
		flash("已收起光匣。")

func send_signal(short_note):
	if listening:
		return
	if not device:
		flash("先打开光匣的收听盖。")
		return
	if short_note:
		tone(440,0.11)
	else:
		tone(440,0.38)
	if not can_hear_player() or not hear_musician():
		failed += 1
		if sensed():
			flash("没有人回应。再找找看，有没有声音更响的地方？")
		else:
			flash("四周很静。")
		return
	if not contact:
		knocks = ""
		begin_reply()
		return
	if answer:
		tone(659,0.15)
		if not short_note:
			tone(783,0.45)
		flash("她听到了，也跟着弹了一个音。")
		return
	if short_note:
		knocks += "短"
	else:
		knocks += "长"
	if len(knocks) == 3:
		if knocks == "短短长":
			answer = true
			show_other = charted
			next_scene = ""
			mode = "reply"
			tone(880,0.6)
		else:
			failed += 1
			begin_reply()
		knocks = ""

func begin_reply():
	listening = true
	elapsed = 0
	beat = -1
	echo_line = ""
	contact = true

func advance(dt):
	spark -= dt
	quiet -= dt
	if mode != "map":
		return
	clock += dt
	if device and sensed():
		seen = true
		if quiet <= 0 and not listening and not show_other:
			var strength = min(1.0,abs(meter())/30.0)
			tone(320+strength*310,0.065)
			quiet = 1.05-0.75*strength
	if show_other and (not device or not tune()):
		show_other = false
	if listening and not hear_musician():
		listening = false
		contact = false
		echo_line = ""
		flash("听不清了。回到刚才的地方，再打个招呼吧。")
	if listening:
		elapsed += dt
		var part_idx = int(elapsed/0.52)
		if part_idx > beat:
			beat = part_idx
			if beat == 0 or beat == 1:
				echo_line += "短  "
				tone(659,0.13)
			if beat == 2:
				echo_line += "长"
				tone(659,0.4)
			if beat >= 3:
				listening = false
				quiet = 1.4

func lamp_ready():
	return measured and abs(prior_output+25) < 0.00001

func visit(i):
	timer = 0
	next_scene = ""
	mode = "talk"
	if show_other:
		title_text = names[i]+"   /   另一边"
		body_text = other_places[i]
		return
	if i == 0:
		if chapter == 0:
			talk("小澄   /   风车工坊","你来得正好。今晚你姐头一回领船，咱们早点去桥上占个位置。|我得先把这张帆放下来。那只绒翼兽抱着不肯松手。|借我搭把手？拿你的杖赶它一下就行。","puff")
		elif chapter == 1:
			talk("小澄   /   风车工坊","旧石桥上有只镜甲蟹？温室的葵姨常常要赶它们。|她应该有办法。")
		elif chapter == 2:
			talk("小澄   /   风车工坊","镜子里垫好吸光石了吗？船快到了。")
		else:
			talk("小澄   /   风车工坊","备用线上留了片青苔晶。粉晶是新换的。分开试过，都好好的。|我给你留了块同样的粉晶。能不能再试一次？|还有，夹在两片吸光石中间的蜜珀，会不会也有用？")
		if answer and charted:
			talk("小澄   /   风车工坊","你别告诉我她坐在哪儿。我想自己去找。|明天咱们再对一遍，看看听到的曲子是不是一样。")
	elif i == 1:
		title_text = "石榴商行   /   阿榴"
		body_text = "吸光石卖得挺快。做镜盒的客人一买就是十几片。|他们说垫一片，盒子一合，光就漏不出来了。|给小澄留的那两片，她说要拿去做观灯镜。"
	elif i == 2:
		title_text = "草坡   /   放羊的阿齐"
		body_text = "我家羊有时会在这里给谁让路。|就这么往旁边挪半步，再接着吃。"
	elif i == 3:
		title_text = "借书亭   /   今天的借阅簿"
		body_text = "《温室花历》已借出。|《家用光具检修》明天下午归还。|座位底下有一本落下的乐谱，纸上什么也没写。"
		if device and sensed():
			body_text = "匣子的指针抖得很厉害。|你把书挪开，它还是在响。|试着把匣子对准空座，给对面递个信号。"
	elif i == 4:
		title_text = "观星台   /   半张实验纸"
		body_text = "新灯装上了粉晶，光就稳多了。|备用线从老塔那边接过来，得等明早退潮才能一起试。"
		if charted:
			body_text = "老海图和新海图上都没有这座城。|你画的第一张图已经铺在长桌上。|两位测绘师正照着你的装法，给自己的镜架换晶石。"
	elif i == 5:
		garden_tip = true
		title_text = "温室   /   葵姨"
		body_text = "你来帮我抬一下这盆花？我想给它换个晒得到太阳的地方。|镜甲蟹总来翻我的花盆。瞧它背上那层绿，跟青苔晶一个颜色。|青苔晶会把光反过来。我往杖上装一片，它再反一次，就肯跑了。"
	elif i == 6:
		title_text = "家   /   姐姐的字条"
		body_text = "出门前忘记跟你说了，帆上破的地方我补了块蓝布。|你要是来接我，看帆就能认出来。"
		if charted:
			body_text = "桌上摊着你画的海图。|姐姐在旁边另放了一张纸。“明天我从海上看。你从桥上看。”"
	elif i == 7:
		if chapter == 0:
			talk("旧石桥","风车还没转起来。小澄在工坊那边朝你招手。")
		elif chapter == 1:
			battle(2)
		elif chapter == 2 and lens_ready():
			set_night(1)
		elif chapter == 2:
			talk("旧石桥","把吸光石装好，试到表针指着零再看塔灯。","lens")
		else:
			talk("旧石桥","白天海面上什么都没有。昨晚那些窗子一盏接一盏地亮起来。|这边的人忙着修灯。那边的人当时在做什么？")

func available(i):
	var n = stock[i]
	for item in sockets:
		if item == i:
			n -= 1
	return n

func loose():
	hand = 0
	from_socket = -1
	dragging = false
	down_x = -1.0

func bench():
	loose()
	mode = "bench"
	timer = 0
	bench_msg = "把晶石拖到铜座，或先点晶石再点铜座。拖回下方即可取下。"
	if chapter == 2 and night == 0:
		bench_msg = "把吸光石拖进任一铜座，再点灯测量。目标是零。"
	if foe == 2:
		bench_msg = "把晶石拖上铜座。试光不消耗回合。按 J 看手记。"

func socket_at(x,y):
	for i in range(4):
		if abs(x-(250+195*i)) <= 72 and abs(y-204) < 72:
			return i
	return -1

func rack_at(x,y):
	if y > 389 and y < 516 and x >= 66 and x < 1086:
		return 1+int((x-66)/204)
	return 0

func drop(x,y):
	var i = socket_at(x,y)
	if night == 6 and i >= 0 and i < 2:
		loose()
		bench_msg = "前两座焊在灯架上。后面两座可以装水晶。"
		return
	if i >= 0 or (from_socket >= 0 and rack_at(x,y) > 0):
		measured = false
	if i >= 0:
		if from_socket >= 0:
			sockets[from_socket] = sockets[i]
		sockets[i] = hand
		slot = i
		snap = 0.34
		bench_msg = "扣好了。左侧点灯，每只表会记下经过这段的光。"
	elif from_socket >= 0 and rack_at(x,y) > 0:
		sockets[from_socket] = 0
		bench_msg = "晶石已放回。"
	else:
		bench_msg = "晶石留在原处。"
	spark = 0
	loose()

func press_at(x,y):
	if mode != "bench":
		tap(x,y)
		return
	if hand > 0:
		drop(x,y)
		return
	var i = rack_at(x,y)
	var idx = socket_at(x,y)
	if i > 0:
		if available(i) == 0:
			bench_msg = "剩下的都在铜座里。"
			if stock[i] == 0:
				bench_msg = "这格还空着。"
			return
		hand = i
	elif idx >= 0:
		if night == 6 and idx < 2:
			bench_msg = "前两座焊在灯架上。后面两座可以装水晶。"
			return
		hand = sockets[idx]
		if hand == 0:
			bench_msg = "从下面拿一片晶石放进来。"
			return
		from_socket = idx
	elif (x < 179 and y > 136 and y < 278) or (x < 266 and y > 546):
		take_reading()
		return
	elif y > 546 and x < 500:
		sockets = [0,0,0,0]
		if night == 6:
			sockets = [3,4,0,0]
		measured = false
		spark = 0
		bench_msg = "能取下的晶石都已放回。"
		return
	elif y > 546:
		close_bench(x < 816)
		return
	elif x > 894 and y < 98:
		saved = "bench"
		mode = "journal"
		return
	else:
		return
	hx = x
	hy = y
	down_x = x
	down_y = y
	bench_msg = "拿起了"+stones[hand]+"。可放进铜座，也可放回匣中。"

func close_bench(primary):
	loose()
	if night == 6:
		if primary and lamp_ready():
			set_night(7)
		elif primary:
			take_reading()
		else:
			open_book()
	elif foe > 0:
		mode = "fight"
	elif chapter == 2 and primary:
		if lens_ready():
			mode = "map"
			goto_point(xs[7],ys[7],7)
		else:
			take_reading()
	else:
		mode = "map"
		if primary and chapter >= 2:
			device = true
			show_other = false
			flash("光源已断开，正在测周围的光。")

func move_hand(x,y):
	if hand > 0 and down_x >= 0:
		hx = x
		hy = y
		if abs(x-down_x)+abs(y-down_y) > 8:
			dragging = true

func release_at(x,y):
	if mode == "bench" and hand > 0 and down_x >= 0:
		move_hand(x,y)
		if dragging:
			drop(x,y)
		else:
			down_x = -1.0

func stop_walk():
	tx = px
	ty = py
	pending = -1
	walking = false

func open_book():
	if mode == "journal":
		mode = saved
	elif mode == "map" or mode == "bench":
		loose()
		stop_walk()
		saved = mode
		mode = "journal"

func key(k):
	if k == "m":
		muted = not muted
		return
	if mode == "harbor":
		if k == "space" or k == "enter" or k == "e":
			next_night()
		return
	if mode == "fight":
		if k == "1" or k == "space" or k == "enter":
			play_turn(0)
		elif k == "2":
			play_turn(1)
		elif k == "b":
			play_turn(2)
		elif k == "escape":
			play_turn(3)
		return
	if k == "j":
		open_book()
		return
	if mode == "journal":
		if k == "escape" or k == "space" or k == "enter":
			mode = saved
		return
	if mode == "talk" or mode == "reply":
		if k == "space" or k == "enter" or k == "e" or k == "escape":
			proceed()
		return
	if mode == "bench":
		if k == "b" or k == "escape":
			close_bench(false)
		elif k == "space" or k == "enter":
			if night == 6 and lamp_ready() or chapter == 2 and night == 0 and lens_ready():
				close_bench(true)
			else:
				take_reading()
		return
	if k == "b":
		stop_walk()
		bench()
	elif k == "q":
		toggle_device()
	elif k == "r" and charted and device and tune():
		show_other = not show_other
	elif k == "1" or k == "2":
		send_signal(k == "1")
	elif k == "e" or k == "space" or k == "enter":
		var i = near()
		if i >= 0:
			stop_walk()
			visit(i)
		else:
			flash("靠近地点按 E，或者直接点地名。")

func tap(x,y):
	if mode == "harbor":
		if y > 480:
			next_night()
		return
	if mode == "fight":
		if y > 513 and x >= 45 and x < 1100:
			play_turn(int((x-45)/266))
		return
	if mode == "journal":
		if y > 508 and x < 760:
			hint_level = (hint_level+1)%4
		else:
			mode = saved
		return
	if mode == "reply" or mode == "talk":
		if mode == "talk" and next_scene == "" and y > 506 and x >= 670 and x < 840:
			bench()
		else:
			proceed()
		return
	if y < 65:
		if x > 951:
			open_book()
		elif x > 754:
			stop_walk()
			bench()
		elif x > 550:
			toggle_device()
		elif x < 250:
			muted = not muted
		return
	if y > 533:
		if device and x > 831:
			send_signal(x < 987)
		elif charted and device and x > 600 and tune():
			show_other = not show_other
		elif not device and x > 850:
			if charted:
				toggle_device()
			elif chapter == 0:
				goto_point(xs[0],ys[0],0)
			elif chapter == 1 and struggled and not garden_tip:
				goto_point(xs[5],ys[5],5)
			elif chapter == 2 and not lens_ready():
				stop_walk()
				bench()
			else:
				goto_point(xs[7],ys[7],7)
		return
	for i in range(len(xs)):
		if abs(xs[i]-x)<76 and abs(y-ys[i]+22)<68:
			goto_point(xs[i],ys[i],i)
			return
	goto_point(min(1119,max(33,x)),min(511,max(92,y)),-1)

func draw_meter(x,y,val,lit):
	box(x-76,y-26,152,57,"#493646")
	box(x-73,y-23,146,50,"#f7ddb0")
	for i in range(11):
		box(x-60+12*i,y-19,2,5+4*int(i%5 == 0),"#8d5f4e")
	var offset = 0.0
	if lit:
		offset = 62*val/(abs(val)+80)
	line(x,y+5,x+offset,y-18,3,"#aa4440")
	var s = "—"
	if lit:
		s = display_num(val)
	txt(s,x,y+22,17,ink,true)

func draw_bench():
	box(0,0,1152,648,"#170f20")
	for i in range(16):
		box(0,42*i,1152,39,["#402736","#45283b","#35212c"][i%3])
		for j in range(5):
			box((i*49+j*181)%1080,i*42+6+j*4,70,2,"#562f37")
	panel(39,20,1073,353)
	var tool_name = "四座验光匣"
	var caption = "风车工坊    /    光从左往右走"
	if foe > 0 or chapter < 2:
		tool_name = "魔杖"
		caption = "从左往右试光    /    不消耗回合"
	elif night == 6:
		tool_name = "引航塔"
		caption = "备用灯   /   前两座固定，末端调到 −25"
	elif chapter == 2:
		tool_name = "观灯镜"
		caption = "试到零，带到桥上"
	txt(tool_name,74,71,27,cream)
	txt(caption,291,68,16,dim)
	button(906,38,170,44,"手记   J",mint,false)
	box(112,190,917,35,"#96573f")
	box(112,195,917,6,gold)
	box(112,212,917,8,"#643947")
	dot(109,206,49,"#a46642")
	dot(109,206,39,"#f8ac50")
	star(109,206,25,cream)
	txt("光源 100",110,286,17,gold,true)
	var values = trace()
	for j in range(4):
		var x = 250+j*195
		dot(x,207,54,"#9e5a38")
		dot(x,203,52,gold)
		dot(x,203,46,"#211932")
		var i = sockets[j]
		if i != 0 and from_socket != j:
			jewel(i,x,200,6)
		else:
			txt(str(j+1),x,212,20,dim,true)
		if hand > 0 or (snap > 0 and slot == j):
			for k in range(8):
				star(x+49*cos(t+k*0.785),203+49*sin(t+k*0.785),5,mint)
		for side in [-1,1]:
			box(x-6+side*38,195,12,22,gold)
		var label = stones[i]
		if night == 6 and j < 2:
			label += "  ·  固定"
		txt(label,x,130,17,hues[i],true)
		draw_meter(x,289,values[j],spark > 0 or measured)
		if spark > 0 and abs(values[j]) > 0.001:
			star(x+70+12*sin(t*12),204,9,gold)
	dot(1010,206,53,"#815346")
	dot(1010,206,46,"#182039")
	txt("末端",1010,126,17,dim,true)
	if measured:
		txt(display_num(values[3]),1010,213,21,mint,true)
	else:
		txt("—",1010,213,22,dim,true)
	txt(bench_msg,577,355,17,cream,true)
	panel(40,390,1072,130)
	for i in range(1,6):
		var x = 168+(i-1)*204
		box(x-95,402,190,103,"#252943")
		var count = available(i)-int(hand == i and from_socket < 0)
		for j in range(count):
			jewel(i,x+38*j-19*(count-1),427,2.8)
		if stock[i] > 0:
			txt(stones[i]+" ×"+str(count),x,473,17,hues[i],true)
			txt(["","遮住强光","放大两倍","反向四分之一","开方后放大五倍","补"+display_num(quality[5]*100)+"格"][i],x,496,14,dim,true)
		else:
			txt("空格",x,461,16,dim,true)
	var primary = "断开光源，带出去听"
	var close = "收起光匣   B"
	if foe > 0:
		primary = "装好，回到战斗"
		close = "返回   B"
	elif chapter < 2:
		primary = "装好魔杖"
	elif night == 6:
		primary = "试试灯光"
		close = "翻手记找线索   J"
		if lamp_ready():
			primary = "照亮航道"
	elif chapter == 2:
		primary = "试试镜片"
		if lens_ready():
			primary = "去旧石桥等船"
	button(51,548,205,58,"点灯测量",gold,true)
	button(274,548,209,58,"取下晶石",cream,false)
	button(501,548,295,58,primary,mint,lamp_ready() or lens_ready())
	button(816,548,282,58,close,dim,false)
	if hand > 0:
		jewel(hand,hx,hy-19,6)

var measured = false
func suggestion():
	if night == 6:
		return ["哪片晶石让你看见了塔光？","试着把吸光石放在粉晶后面，再补足亮度。","在第三座装吸光石，第四座装蜜珀，点灯。"][hint_level-1]
	if chapter == 0:
		return "去风车工坊帮忙，直接挥杖就能赶走绒翼兽。"
	if chapter == 1:
		return ["去温室问葵姨，她经常赶这种蟹。","和它背甲同色的晶石也会让光反向。","装上青苔晶和蜜珀，挥杖。"][hint_level-1]
	if chapter == 2:
		return "只装一片吸光石，点灯，然后去旧石桥。"
	if answer:
		return "切换视野，看看自己家和草坡的另一边。"
	if contact:
		return ["等对方敲完，再回过去。","按相同的长短顺序回应。","留一片吸光石，在借书亭依次点短、短、长。"][hint_level-1]
	return ["有些声音会走，有些一直留在原地。","保留一片吸光石，在西岸找最强的读数。","到借书亭，用一片吸光石收听，送一次短光。"][hint_level-1]

func draw_book():
	box(0,0,1152,648,"#252034")
	box(43,36,1066,571,"#a27953")
	box(53,45,519,548,"#fff0cc")
	box(580,45,519,548,"#f6e5bc")
	txt("暑假手记",91,99,29,ink)
	txt("验光记录",615,99,27,ink)
	txt("最近六次",950,97,16,"#7d634c")
	var lines = ["姐姐今晚第一次领船回港。","先去风车工坊帮小澄收风帆。","朝绒翼兽挥杖，试着把它赶跑。"]
	if chapter == 1:
		lines = ["去旧石桥，把灯线理好。","蜜珀能把光放大一倍。","脚下布好护阵，接下来三轮都能挡光。"]
		if garden_tip:
			lines = ["葵姨说，镜甲蟹的背甲也会把光转向。","青苔晶和它的背甲一样。蜜珀能加倍。","它抬起双钳时，记得给自己布护阵。"]
		elif struggled:
			lines = ["镜甲蟹的背甲把光转了向。","葵姨在温室也遇到过。去找她问问。","它抬起双钳时，记得给自己布护阵。"]
	if chapter == 2:
		lines = ["小澄让我替她看船。","在镜架上装一片吸光石，点灯调到零。","旧石桥上看得最清楚。"]
	if night == 6:
		lines = ["备用灯已经亮了，只是我们看不见。","刚才我从镜子里看得一清二楚。","得让大家都能看到它。引航刻度是 −25。"]
	if charted:
		lines = ["我把那座城画在了东边的海上。","带上昨晚的观灯镜，按 Q 收听，R 看另一边。","镇上有没有人能听见我？"]
		if seen:
			lines = ["没点灯，表针也在动。","找找哪里读数最强，给那边递个信号。","按 R 还可以看看另一边。"]
		if contact:
			lines = ["有谁敲了三下。","我也照着敲一遍试试。","要用能收听的那组晶石。"]
		if answer:
			lines = ["借书亭的另一边，有人在练琴。","她叫维拉。她也想知道我住在哪儿。","带上能收听的光匣，按 R 切换视野。"]
	for i in range(3):
		txt(lines[i],92,153+36*i,18,ink)
	txt("夹页   /   晶石品质",91,298,21,"#845036")
	txt("雪盐   "+display_num(quality[5]),92,339,17,ink)
	if chapter > 0:
		txt("青苔晶   0.25       蜜珀   0.5",92,373,17,ink)
	if chapter >= 2:
		txt("吸光石   0.5",92,407,17,ink)
	if night >= 6:
		txt("粉晶   0.5",92,441,17,ink)
	if charted:
		var clue = "小澄想试试把蜜珀夹在两片吸光石中间。"
		if amplified:
			clue = "表针没动的那一段，蜜珀也能把光放大。"
		txt(clue,92,488,17,ink)
	var start = max(0,len(records)-6)
	if len(records) == 0:
		txt("点灯后，末端读数会记在这里。",617,163,17,"#76573d")
	for j in range(start,len(records)):
		var y = 156+(j-start)*49
		txt(records[j][0],617,y-7,16,ink)
		txt(records[j][1],617,y+13,14,"#78503b")
		box(612,y+20,440,1,"#ceaa7a")
	if hint_level > 0:
		txt(suggestion(),612,487,16,"#7f392b")
	button(91,521,350,46,"再想想   ·   提示 "+str(hint_level)+" / 3",gold,true)
	button(805,521,246,46,"合上   J",cream,false)

func paint():
	if mode == "harbor":
		draw_harbor()
		return
	if mode == "fight":
		draw_fight()
		return
	if mode == "bench":
		draw_bench()
		return
	if mode == "journal":
		draw_book()
		return
	river()
	box(0,0,1152,65,ink)
	txt("风车渡",29,42,25,gold)
	var s = "声音   M"
	if muted:
		s = "静音   M"
	txt(s,139,41,15,dim)
	var timeword = "午后"
	if twilight():
		timeword = "傍晚"
	if charted and not twilight():
		timeword = "次日清晨"
	txt("归航夜    /    "+timeword,278,41,17,cream)
	var toggle_label = "收听   Q"
	if chapter < 2:
		toggle_label = "观灯镜  ·  未取"
	if device:
		toggle_label = "收听中   Q"
	button(555,10,181,42,toggle_label,mint,device)
	var gear_label = "光匣   B"
	if chapter < 2:
		gear_label = "魔杖   B"
	button(761,10,177,42,gear_label,gold,false)
	button(955,10,169,42,"手记   J",cream,false)
	panel(20,536,1112,94)
	if not device:
		var task = "姐姐今晚第一次领船回家。先去风车工坊帮小澄。"
		var action = "去找小澄"
		if chapter == 1:
			task = "去旧石桥看看，什么压住了灯线？"
			action = "去旧石桥"
			if struggled and not garden_tip:
				task = "葵姨在温室赶过镜甲蟹。可以去问问她。"
				action = "去温室"
			elif garden_tip:
				task = "试试葵姨的办法。按 B 给杖装晶石，再去旧石桥。"
		if chapter == 2:
			task = "装好观灯镜，去桥上接姐姐。"
			action = "装观灯镜"
			if lens_ready():
				action = "去旧石桥"
		if charted:
			task = "用昨晚的镜片，找找另一边的声音。"
			action = "打开收听"
			if answer:
				task = "归航夜   ·   你和维拉已经听到了彼此。"
		txt(task,46,575,20,cream)
		txt("点地点或用方向键移动    E 调查    J 查看记录和提示",46,609,15,dim)
		button(868,557,236,51,action,gold,true)
	else:
		txt("收听    "+display_num(meter()),44,576,19,mint)
		var l = min(18,int(abs(meter())*0.6))
		for j in range(18):
			var tone_c = "#384263"
			if j < l:
				tone_c = mint
			box(44+j*10,593,7,15,tone_c)
		var note = "光源已断开。走走看。"
		var subline = "收起收听盖，按 Q 回到行程。"
		if charted:
			note = "昨晚的城，白天也在吗？"
			subline = "带着镜片走走，找读数最强的地方。"
		if sensed():
			note = "表针在动。"
			subline = "向周围发一束光，听听看。"
		if contact:
			note = "回声    "+echo_line
			subline = "照着回一遍    "+knocks
		if listening:
			subline = "听……"
		if charted:
			if answer:
				note = "归航夜   /   初次相遇"
				subline = "维拉还在练琴。再和她合奏一段吧。"
			if tune():
				button(614,558,190,49,"切换视野   R",mint,false)
			else:
				subline = "换回能收听的晶石。"
		txt(note,273,575,20,cream)
		txt(subline,273,607,16,dim)
		button(838,557,140,50,"短光  1",gold,false)
		button(989,557,121,50,"长光  2",gold,false)
	if timer > 0 and mode == "map":
		panel(242,74,681,53)
		txt(notice,583,109,18,cream,true)
	if mode == "talk" or mode == "reply":
		box(0,0,1152,648,"#080e2555")
		panel(74,332,1004,276)
		if mode == "reply":
			title_text = "河对岸的练习曲"
			body_text = "你敲完最后一下，她停下来，把琴从长椅上抱到膝头，给你让出半个座位。|她在谱子的空白处写下自己的名字，又在旁边画了一面旗。|维拉。她画的那面旗，昨晚就飘在王宫上空。"
			if not charted:
				body_text = "你敲完最后一下，空座上响起了琴声。|你再敲一下，琴声又响了一次。|远处传来船笛。等姐姐回来，一定要带她来听。"
		txt(title_text,117,390,26,gold)
		var words = body_text.split("|")
		for i in range(len(words)):
			txt(words[i],117,439+i*36,20,cream)
		if mode == "talk" and next_scene == "":
			button(671,521,163,47,"看光匣",gold,false)
		button(851,521,178,47,"继续",mint,true)

# The village and the tower use the very same crystal chain as the wand.
var chapter = 0
var night = 0
var scene_time = 0.0
var foe = 0
var life = 80
var enemy_life = 0.0
var turn = 0
var ward = 0
var battle_note = ""
var struggled = false
var strike = 0.0
var saved_lens = []
var next_scene = ""
var tower_tries = 0
var charted = false

func talk(who,s,next = ""):
	mode = "talk"
	next_scene = next
	title_text = who
	body_text = s

func proceed():
	var action = next_scene
	next_scene = ""
	mode = "map"
	if action == "puff":
		battle(1)
	elif action == "crab":
		battle(2)
	elif action == "lens":
		bench()
	elif action == "night":
		set_night(1)

func battle(kind):
	device = false
	show_other = false
	foe = kind
	life = 80
	enemy_life = 135.0
	if foe == 2:
		enemy_life = 24.0
	turn = 0
	ward = 0
	strike = 0
	mode = "fight"
	battle_note = "它缠住了风帆。挥杖把它赶走。"
	if foe == 2:
		battle_note = "一只镜甲蟹趴在桥头的灯线上，背甲泛着绿光。"

func flee():
	foe = 0
	mode = "map"
	flash("先回去想想办法。再来时体力会恢复。")

func victory():
	foe = 0
	mode = "map"
	if chapter == 0:
		chapter = 1
		stock[2] = 1
		stock[3] = 1
		quality[5] = 0.2
		talk("小澄   /   风车工坊","好了，风帆能转了。等我接完这根线就去桥上找你。|给你一片蜜珀、一片青苔晶。我还把那块雪盐换成了成色好的。|你先到旧石桥看看，灯线好像又被什么压住了。")
	elif chapter == 1:
		chapter = 2
		stock[1] = 2
		sockets = [0,0,0,0]
		measured = false
		talk("小澄   /   旧石桥","赶上了！你姐的船该过海岬了。你替我看着，我去接灯。|我把杖上的石头收回匣子了。垫一片吸光石，别让塔光晃了眼。|点灯试一下，末端的表指到零就好。","lens")

func play_turn(action):
	if action == 2:
		bench()
		return
	if action == 3:
		flee()
		return
	var burst = foe == 2 and turn%3 == 1
	if action == 1:
		ward = 3
		battle_note = "脚下的护阵亮了。"
		tone(393,0.28)
	else:
		var out = beam(100.0,0.0)
		# Only living creatures are met before the accident.
		var hit = out[0]
		if foe == 2:
			hit *= -0.5
		enemy_life = max(0.0,enemy_life-max(0.0,hit))
		strike = 0.38
		tone(680,0.2)
		battle_note = "击中，消耗了它 "+display_num(max(0.0,hit))+" 点体力。"
		if hit <= 0 and foe == 2:
			struggled = true
			battle_note = "背甲把光转了向，它一点也没受伤。温室那边也常见这种蟹。"
		if enemy_life < 1:
			victory()
			return
	var incoming = 12
	var hits = 1
	if burst:
		incoming = 18
		hits = 4
	var absorbed = 0
	if ward > 0:
		absorbed = int(100*quality[5])
		ward -= 1
	var loss = hits*max(0,incoming-absorbed)
	life -= loss
	turn += 1
	if loss == 0:
		battle_note += "  护阵挡住了来袭的光。"
	else:
		battle_note += "  你失去 "+str(loss)+" 点体力。"
	if life < 1:
		foe = 0
		talk("小澄","没事，坐一会儿。它还趴在那儿。|它抬起钳子时会连打四下，记得先给自己布个护阵。|我看温室的人赶过它。你要不先去问问？")

func bar(x,y,w,value,cap,c):
	box(x,y,w,14,"#080d22")
	box(x+2,y+2,(w-4)*min(1.0,max(0.0,value/cap)),10,c)

func draw_fight():
	box(0,0,1152,648,"#182039")
	for j in range(13):
		box(0,30*j,1152,31,["#273e63","#31517e","#416894","#5387a5","#75abae","#91c5b5","#bee4bc","#f9db9e","#f7bc7d","#75a981","#5a986f","#497e6c","#305665"][j])
	for j in range(25):
		pine(j*52,345+8*sin(j),6+j%4,"#315769","#386c69")
	if foe == 1:
		mill(563,299)
	for i in range(36):
		box(i*33,348,32,84,"#9b5545")
		box(i*33,352,31,62,"#dea167")
		box(i*33+8,364+i%3*9,16,4,"#bf724d")
	var y = 339+sin(t*3)*8
	sprite(hero,234,365,7)
	if ward > 0:
		for j in range(16):
			star(232+87*cos(t+j*0.393),319+62*sin(t+j*0.393),6,mint)
	if foe == 1:
		var flap = 24*sin(t*12)
		for side in [-1,1]:
			dot(845+side*82,y-58+flap,46,"#ae8bc5")
			dot(845+side*86,y-65+flap,32,"#ffe5c7")
		for k in range(8):
			dot(845+39*cos(k*0.785),y-42+39*sin(k*0.785),32,cream)
		dot(845,y-42,48,"#e8ac70")
		for i in [-1,1]:
			dot(845+18*i,y-44,7,ink)
	else:
		for i in [-1,1]:
			for j in range(3):
				line(846+45*i,y-16,846+i*(66+25*j),y+25-7*j,12,"#c95f4c")
			var claw = y-53
			if turn%3 == 1:
				claw -= 61+5*sin(t*11)
			line(846+59*i,y-20,846+113*i,claw,15,"#eb8158")
			dot(846+113*i,claw,32,"#ab4248")
			dot(846+115*i,claw-5,26,"#f98762")
			box(840+115*i,claw-31,11,22,"#385869")
		dot(846,y-45,78,"#164949")
		dot(846,y-50,69,"#297f70")
		jewel(3,846,y-78,7)
		box(773,y-40,146,45,"#e3704c")
		for i in [-1,1]:
			dot(846+i*28,y-25,11,cream)
			dot(842+i*28,y-25,6,ink)
	if strike > 0:
		line(286,270,773,y-32,strike*21,gold)
		star(776,y-32,31*strike+4,cream)
	panel(25,21,340,108)
	txt("你     "+str(life)+" / 80",50,60,21,cream)
	txt("护阵  "+str(ward)+" 回合",220,59,16,mint)
	bar(49,83,290,life,80.0,mint)
	panel(707,21,416,108)
	var label = "绒翼兽"
	var cap = 135.0
	var intent = "正要扑过来   12"
	if foe == 2:
		label = "镜甲蟹"
		cap = 24.0
		intent = "举起一只钳子   12"
		if turn%3 == 1:
			intent = "双钳扬起   18 × 4   先布阵！"
	txt(label+"    "+display_num(enemy_life),730,60,22,cream)
	bar(730,81,365,enemy_life,cap,red)
	txt(intent,912,161,19,gold,true)
	panel(25,438,1100,177)
	txt(battle_note,55,478,18,cream)
	txt("下一步   "+intent,56,509,17,gold)
	button(53,531,240,58,"挥杖   1",gold,true)
	button(319,531,240,58,"布护阵   2",mint,false)
	button(585,531,240,58,"装水晶   B",cream,false)
	button(851,531,240,58,"先离开",dim,false)

func lens_ready():
	return measured and abs(prior_output) < 0.00001 and tune()

func set_night(n):
	night = n
	scene_time = 0
	quiet = 0
	listening = false
	mode = "harbor"
	timer = 0
	stop_walk()
	if n == 2:
		tone(73,1.5)
	if n == 3 or n == 5:
		tone(523,1.5)
	if n == 6:
		saved_lens = sockets
		stock[4] = 1
		sockets = [3,4,0,0]
		measured = false
		hint_level = 0
		bench()
		take_reading()
		bench_msg = "备用灯有光，表上却是零。想想你刚才是透过什么看见那座城的。"
	if n == 7:
		tone(392,1.5)
	if n == 8:
		sockets = saved_lens
		measured = false
		hint_level = 0
		device = true
		charted = true
		clock = 0
		mode = "map"
		talk("姐姐   /   返航后的清晨","还好你把灯点起来了。你看，我都没来得及把帆收好。|……你昨晚看见一座城？等一下，我把海图拿来。|你先把它画下来。这里往东，海图上什么都没有。")

func next_night():
	if night == 1 or night == 2 or night == 3 or night == 4 or night == 5 or night == 7:
		set_night(night+1)

func spire(x,y,w,h):
	box(x-w,y-h,2*w,h,"#244064")
	box(x-w,y-h,w,h,"#366689")
	box(x-w,y-h,3,h,"#92eddf")
	for j in range(10):
		var q = (11-j)*(w+6)/11.0
		box(x-q,y-h-5*j,2*q,6,"#4286a7")
		box(x-q,y-h-5*j,q,3,mint)
	for k in range(int(h/21)):
		box(x-6,y-h+10+21*k,5,11,"#fff5ac")
		box(x+5,y-h+10+21*k,4,11,"#6bcdd7")
	star(x,y-h-51,6+sin(t*2+x)*3,cream)

func kingdom():
	var rise = min(1.0,scene_time/1.8)
	if night == 5:
		rise = 1.0
	for j in range(31):
		var x = 95+j*32
		var h = 33+(j*59)%88+73*sin(j*0.1)
		if j < int(rise*34):
			box(x,322-h,32,h,"#234766")
			for k in range(5):
				box(x+10,330-h+13*k,5,7,"#78afbd")
	for j in range(11):
		if rise*12 > abs(j-5)*1.4:
			spire(548+(j-5)*74,320,20+(j%3)*4,80+18*(j%4)+int(62*cos((j-5)*0.48)))
	if rise > 0.29:
		for k in [-1,1]:
			spire(548+64*k,310,25,167)
		spire(548,309,35,207)
		line(548,58,548,29,3,cream)
		for j in range(10):
			box(550+4*j,31+3*sin(t*2+j*0.4),5,17-j,"#d595df")
		for j in range(25):
			box(232+j*27,269,27,5,mint)
			box(232+j*27,274,26,47,"#1a3157")
			box(237+j*27,282,16,33,"#30547a")
			box(241+j*27,290,7,20,"#9efeeb")
		for i in range(17):
			var xx = 174+i*48
			star(xx,251+18*sin(i*2),3+4*abs(sin(t*2-i)),gold)
	for j in range(76):
		if j/76.0 < rise:
			star(141+(j*113)%815,85+(j*j*71)%188-8*sin(t+j),2+sin(t+j),mint)

func sail(x,y,z,flag):
	var h = y+3*sin(t+x)
	for j in range(5):
		box(x-(20-j*2)*z,h+j*z,(40-4*j)*z,z+1,"#9f5360")
	box(x-18*z,h,36*z,2*z,gold)
	box(x-z,h-29*z,2*z,30*z,"#c99077")
	for j in range(11):
		box(x+z,h-z*(26-2*j),(2+j)*z,2*z,cream)
		box(x-z*(2+j),h-z*(22-2*j),(1+j)*z,2*z,"#bcaec4")
	if flag:
		box(x+4*z,h-12*z,4*z,4*z,"#4776ad")
		box(x,h-29*z,9*z,3*z,"#66cacf")
	star(x-16*z,h-3*z,z*2,gold)

func draw_harbor():
	var lens = (night == 3 or night == 5) and tune()
	var on = night == 1 or night == 7
	var storm = night != 1 and night != 7
	for j in range(32):
		box(0,j*10,1152,11,["#0c1029","#121937","#19204a","#212858","#2c356b","#404374","#65507d","#955c7d"][int(j/4)])
	dot(844,105,49,"#525275")
	dot(844,105,41,"#ffe4a5")
	for j in range(123):
		star((j*19)%1152,(j*139)%231,1+abs(sin(t+j))*1.5,dim)
	if storm:
		for k in range(29):
			dot((k*71+int(t*18))%1300-75,24+37*sin(k*3.8),58+16*cos(k), "#1a213d")
	for j in range(150):
		var h = 281+13*sin(j*0.19)+15*sin(j*0.082)
		box(j*8,h,8,323-h,"#131c39")
	if storm:
		box(0,0,1152,320,"#0a153e59")
	for j in range(6):
		var coast_x = 304+149*j
		var coast_y = 276+12*sin(j)
		box(coast_x-6,coast_y,12,320-coast_y,"#141a35")
		if on:
			star(coast_x,coast_y,8,gold)
			line(coast_x,coast_y,coast_x+67,coast_y+17,5,"#ffc47b95")
	if lens:
		kingdom()
	box(0,320,1152,168,"#102342")
	for j in range(218):
		var y = 322+(j*29)%161
		var x = (j*107)%1152+9*sin(j+t*1.4)
		var c = "#244161"
		if lens and abs(x-553)<395 and j%3 == 0:
			c = "#55979e"
		if on and abs(x-192)<82 or abs(x-840)<27:
			c = "#c59a72"
		box(x,y,4+(j*47)%31,2+j%3,c)
	for i in range(8):
		var start = 466+i*85
		if night == 7:
			start -= 48*min(4.0,scene_time)
		sail(start,347+15*sin(i*1.38),1.2+i%3*0.26,false)
	var lead = 704-13*sin(t*0.3)
	if night == 7:
		lead -= min(4.5,scene_time)*61
	sail(lead,417,3,true)
	for j in range(12):
		box(0,392+8*j,228+17*j,9,"#0c132b")
	for j in range(24):
		var w = 26+int(j/3)
		box(162-w,168+j*10,w*2,11,"#78627a")
		box(162-w,168+j*10,w,11,"#b48786")
		if j%5 == 0:
			box(154,164+j*10,12,20,ink)
	box(117,154,90,14,"#232040")
	box(131,104,62,50,"#322b4a")
	for j in range(8):
		box(119+5*j,100-j*5,86-10*j,6,"#844759")
	if night != 1:
		line(158,171,175,193,5,ink)
		line(175,193,163,206,4,ink)
		line(163,206,189,224,4,ink)
	if on or lens:
		var glow = gold
		if lens:
			glow = mint
		for j in range(31):
			box(160+j*32,126-j*2+6*sin(t),33,9+j*6,"#ffe09926")
		dot(162,128,41,"#ffde8366")
		dot(162,128,25,glow)
		star(162,128,32,cream)
	if storm:
		for k in range(136):
			var x = 1180-(k*61+int(t*162))%1210
			var y = (k*73+int(t*416))%481
			line(x,y,x-4,y+12,1,"#91bad36b")
		if night == 2 and scene_time < 0.6:
			line(347,0,239,57,6,cream)
			line(239,57,265,62,5,cream)
			line(265,62,166,112,4,cream)
			box(0,0,1152,482,"#dbd8ff44")
	if lens:
		for j in range(24):
			var w = 147-6*j
			box(0,10*j,w,11,ink)
			box(1152-w,10*j,w,11,ink)
			box(0,474-10*j,w,11,ink)
			box(1152-w,474-10*j,w,11,ink)
	sprite(hero,268,449,4)
	box(0,480,1152,168,ink)
	box(0,480,1152,3,gold)
	var head = "夏末   /   船队归港"
	var a = "领头的白帆上补了一小块蓝布。是姐姐的船。"
	var b = "桥下传来小澄的声音。“看见她了？那就点灯吧！”"
	var action = "向船队打灯"
	if night == 2:
		head = "旧石桥   /   主灯熄灭"
		a = "雷击断了主灯的支架。整条海岸的引航灯同时熄灭。"
		b = "“备用灯接上了，怎么还是黑的？你快看看船到哪儿了！”"
		action = "举起观灯镜"
	elif night == 3:
		head = "观灯镜里"
		a = "海上有一座城。城墙一直延伸到海岬后面。"
		b = "宫殿上方飘着一面你没见过的旗帜。姐姐的船正从城门下穿过。"
		action = "放下镜子"
	elif night == 4:
		head = "旧石桥   /   小澄"
		a = "“什么城？我只看得见船尾那盏小灯。”"
		b = "“她再往南走就要撞上暗礁了。你看得清塔顶吗？”"
		action = "再看一次"
	elif night == 5:
		head = "塔顶"
		a = "镜子里，备用灯亮得刺眼。放下镜子，连一点光都没有。"
		b = "小澄把桥上的检修盖掀开了。“你来调。刻度到 −25 就能引航。”"
		action = "接管备用灯"
	elif night == 7:
		head = "归航夜   /   风车渡"
		a = "灯光扫过暗礁。白帆转了向，后面的船一艘接一艘跟了过来。"
		b = "姐姐站在船头，向你挥着那块剩下的蓝布。"
		action = "去码头接她"
	txt(head,46,526,23,gold)
	txt(a,46,571,20,cream)
	txt(b,46,609,19,dim)
	button(882,539,225,62,action,mint,true)
