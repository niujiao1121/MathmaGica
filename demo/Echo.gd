extends Node2D

var font = SystemFont.new()

var output
var playback
var sample_id = 0

func _ready():
	load_atlas()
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

var atlas = []

func load_atlas():
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	for id in ["town","coast","workshop","cast"]:
		var path = "res://demo/art/"+id+".webp"
		if ResourceLoader.exists(path):
			atlas.append(load(path))
		else:
			var source = Image.load_from_file(path)
			assert(source != null, "Missing artwork at "+path)
			atlas.append(ImageTexture.create_from_image(source))

func pic(idx,sx,sy,sw,sh,x,y,w,h):
	draw_texture_rect_region(atlas[idx],Rect2(round(x),round(y),w,h),Rect2(sx,sy,sw,sh))


# PORTABLE
var ink = "#10162d"
var cream = "#fff2cc"
var gold = "#ffce6a"
var mint = "#68f1d1"
var dim = "#acbdd8"
var red = "#ff897d"
var violet = "#c1a3ff"
func panel(x,y,w,h):
	box(x+2,y+6,w-4,h,"#0a0e1c99")
	box(x,y,w,h,"#39262b")
	box(x+2,y+2,w-4,h-4,"#b78250")
	box(x+3,y+3,w-6,h-6,"#122237")
	box(x+6,y+6,w-12,2,"#33454f")
	for u in [x+5,x+w-5]:
		for v in [y+5,y+h-5]:
			dot(u,v,3,"#cea468")
			dot(u-1,v-1,1,cream)

func button(x,y,w,h,s,c,on):
	var bg = "#162d3c"
	var fg = c
	var edge = "#bd925b"
	if on:
		bg = "#f5d08a"
		fg = "#3b2330"
		edge = "#ffefbd"
	box(x,y+4,w,h,"#1b101c")
	box(x,y,w,h,"#583438")
	box(x+1,y+1,w-2,h-2,edge)
	box(x+3,y+3,w-6,h-6,bg)
	if on:
		box(x+4,y+4,w-8,3,"#ffeab4")
		box(x+4,y+h-8,w-8,4,"#d4914c")
	for i in [x+8,x+w-8]:
		dot(i,y+h/2,2,edge)
	txt(s,x+w/2,y+h/2+7,18,fg,true)

func star(x,y,z,c):
	box(x-z,y-1,2*z,2,c)
	box(x-1,y-z,2,2*z,c)
	box(x-2,y-2,4,4,c)

func bloom(x,y,z):
	for k in range(4):
		dot(x,y,z*(4-k)/4,"#ffc64f1a")
	star(x,y,min(8,z/3),cream)

func rim(x,y,r):
	dot(x,y+4,r+1,"#140f1d")
	dot(x,y,r,"#633526")
	dot(x,y-1,r-2,"#c57c38")
	dot(x,y-2,r-4,"#ffdf93")
	dot(x,y,r-6,"#854c2d")
	dot(x,y,r-9,"#261c27")
	dot(x,y,r-11,"#112637")
	for j in range(8):
		var a = j*0.7854
		dot(x+(r-6)*cos(a),y+(r-6)*sin(a),2,cream)

func jewel(i,x,y,z):
	if i == 0:
		return
	if i <= 4:
		cast_pic(11+i,x,y+z*6.1,z*12.2)
		return
	for j in range(17):
		var w = (9-abs(j-8))*z*0.65
		box(x-w,y+(j-8)*z*0.7,2*w,z*0.8,dim)
		box(x-w,y+(j-8)*z*0.7,w,z*0.8,"#fff6e3")
		box(x+0.35*w,y+(j-8)*z*0.7,w*0.41,z*0.8,"#8098c0")
		box(x-w*0.3,y+(j-8)*z*0.7,w*0.37,z*0.8,"#cceeff")
	line(x-4.7*z,y,x,y-1.8*z,2,"#a6b9dc")
	line(x,y-1.8*z,x+4.7*z,y,2,cream)
	star(x-1.3*z,y-2*z,z*1.45,cream)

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
		sound = wind*0.08+0.012*sin(691.15*z)*(1+sin(z*4))+0.008*sin(z*1036.7)
		if snap > 0:
			sound += 0.18*snap*(sin(z*6.28318*(524+slot*85))+0.45*sin(z*7901))
		if latch_sound >= 0:
			var tap_time = latch_sound
			if latch_sound > 0.12:
				tap_time -= 0.12
			sound += max(0.0,1.0-tap_time*22)*(noise*0.22+sin(z*1231)*0.13)
		if measured and spark > 0.7:
			var phase = int(max(0.0,1.4-spark)/0.14)
			sound += 0.035*sin(z*6.28318*[392,493.88,587.33,783.99,987.77,1174.66][min(5,phase)])*max(0.0,spark-0.7)
		return sound
	if mode == "map" and not device:
		var beat_time = z*1.55
		var index = int(beat_time)%16
		var pitch = [293.66,440.0,587.33,659.26,0,493.88,440.0,369.99,329.63,0,493.88,587.33,440.0,392.0,329.63,0][index]
		var decay = 1.0-(beat_time-int(beat_time))
		sound += 0.025*decay*decay*(sin(z*pitch*6.28318)+0.24*sin(z*pitch*12.56636))
		if abs(fixtures[7]) > 0.0 and wet > 0.0:
			sound += 0.012*wet*sin(z*4134.9)*max(0.0,sin(6.28318*z))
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
	if i == 5:
		tx = 841
	pending = i

func tick(dt):
	t += dt
	tick_craft(dt)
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

# Sprite pivots at the soles, not the middle of the transparent cell.
func cast_pic(id,x,y,size):
	var sx = [16,329,642,963,19,339,637,942,4,320,630,943,38,359,659,948][id]
	var sy = [4,4,4,4,317,316,316,316,685,644,696,666,964,962,964,960][id]
	var w = [266,265,309,259,270,262,258,310,309,300,297,299,233,215,249,291][id]
	var h = [306,306,306,306,310,309,309,311,225,266,211,245,261,266,265,274][id]
	var scale = size/max(w,h)
	pic(3,sx,sy,w,h,x-w*scale/2,y-h*scale,w*scale,h*scale)

var aiming = false
var shot_time = -1.0
var focus = -1
var sent = 0.0
var fixtures = [30.0,0.0,0.0,0.0,0.0,80.0,0.0,0.0]
var activators = [0,3,5,7]
var fx = [206,0,0,414,0,947,0,612]
var fy = [189,0,0,337,0,400,0,233]
var garden_done = false
var applied = false
var reel = 0.0
var flower_angle = 0.0
var last_contact = -1
var offered_help = false
var return_aim = false
var last_foe = 0
var last_beam = 0.0

func raise_wand():
	if device:
		device = false
		show_other = false
	stop_walk()
	timer = 0
	aiming = not aiming

func is_device(i):
	return i == 0 or i == 3 or i == 5 or i == 7

func direct_light(i):
	stop_walk()
	aiming = false
	focus = i
	shot_time = 0.0
	sent = beam(100,0)[0]
	applied = false
	tone(475,0.15)

func at_fixture():
	# Each object's moving parts and the player's observations read the same signal.
	applied = true
	fixtures[focus] = sent
	if abs(sent) < 0.01:
		flash("接光的铜片暗了。")
		tone(190,0.22)
		return
	if sent < 0:
		tone(349,0.43)
	else:
		tone(659,0.35)
	if focus == 5:
		if sent < 0:
			garden_done = true
			flash("镜子朝里转了。那排背阴的花也晒到了太阳。")
		else:
			flash("镜子朝外。试试把青苔晶装上杖，再照一次。")
	elif focus == 3:
		if abs(sent) > 150:
			flash("连书架最上层也照亮了。有人在梁上刻了几个音符。")
		else:
			flash("桌上的阅读灯亮了。灯下摊着一本旧乐谱。")
	elif focus == 0:
		if sent < 0:
			flash("小澄的线轴倒转，放出一长截金线。")
		else:
			flash("金线一圈圈绕回了轴上。")
	else:
		if sent < 0:
			flash("一盏接一盏，灯火从东岸传了回来。")
		else:
			flash("石桥上的灯从西向东依次亮起。")

func tick_craft(dt):
	if not latch_hand:
		if clasped:
			collar = min(1.0,collar+dt*5)
		else:
			collar = max(0.0,collar-dt*6)
	if latch_sound >= 0:
		latch_sound += dt
		if latch_sound > 0.5:
			latch_sound = -1.0
	reel += dt*fixtures[0]*0.025
	var desired = 0.0
	if fixtures[5] < 0:
		desired = -1.0
	elif fixtures[5] > 0:
		desired = 1.0
	flower_angle += (desired-flower_angle)*min(1.0,dt*4.0)
	if shot_time >= 0.0:
		shot_time += dt
		if shot_time >= 0.54 and not applied:
			at_fixture()
		if shot_time >= 1.24:
			shot_time = -1.0

func draw_field(x,y,rad,c):
	for i in range(32):
		var a = 0.19635*i+t*0.61
		line(x+rad*cos(a),y+rad*0.36*sin(a),x+rad*cos(a+0.19),y+rad*0.36*sin(a+0.19),2,c)
		if i%4 == 0:
			line(x+rad*cos(a),y+rad*0.36*sin(a),x+rad*cos(a+2.356),y+rad*0.36*sin(a+2.356),2,c)
			star(x+rad*cos(a),y+rad*0.36*sin(a),4,c)

func light_path(x,y,u,v,p,c):
	var reach = min(1.0,p*2)
	for j in range(24):
		var f = reach*j/24.0
		var g = reach*(j+1)/24.0
		var a = x+(u-x)*f
		var b = y+(v-y)*f-61*sin(f*3.14159)
		var ex = x+(u-x)*g
		var ey = y+(v-y)*g-61*sin(g*3.14159)
		if p < 0.55+f*0.45:
			line(a,b,ex,ey,5,"#fffbd04d")
			line(a,b,ex,ey,2,c)
			if j%3 == 0:
				star(ex,ey,3+sin(5*t+j),c)
		if j == 23:
			bloom(ex,ey,22+5*sin(t*7))

func apparatus():
	# A small powered winder in front of the workshop.
	var x = fx[0]
	var y = fy[0]
	line(x,y,x-18,y+26,5,"#6a3331")
	line(x,y,x+18,y+26,5,"#6a3331")
	rim(x,y,17)
	for k in range(6):
		line(x,y,x+13*cos(reel+k*1.047),y+13*sin(reel+k*1.047),2,gold)
	if abs(fixtures[0]) > 0:
		star(x+12*cos(reel),y+12*sin(reel),5,cream)
	if abs(fixtures[3]) > 0:
		var strength = min(68,6+abs(fixtures[3])*0.26)
		bloom(fx[3],fy[3],strength)
		for k in range(5):
			star(fx[3]+20*cos(t+k),fy[3]-8*k,2,cream)
		if strength > 45:
			txt("♪  ♫",462,308,19,gold,true)
	if abs(fixtures[7]) > 0:
		var signum = 1
		if fixtures[7] < 0:
			signum = -1
		for i in range(11):
			var lit = max(0.0,sin(4*t-signum*i*0.46))
			bloom(613+i*21,241-13*sin(i*0.314),4+15*lit)
	x = fx[5]
	y = fy[5]
	line(x,y,x,y+23,4,"#45223a")
	dot(x,y,13,"#825233")
	dot(x,y,10,gold)
	line(x-9,y-flower_angle*9,x+9,y+flower_angle*9,5,cream)
	if abs(fixtures[5]) > 0:
		var to = x+flower_angle*56
		line(x,y,to,y+35,10,"#ffdf7244")
		line(x,y,to,y+35,2,"#fff3b6")
		bloom(to,y+35,18+sin(t*5)*6)
		for i in range(5):
			star(to-20+i*10,y+42+5*sin(t*2+i),4,cream)
	if garden_tip or chapter > 1:
		jewel(3,1001,420,2.1)
		if int(clock)%10 < 1 and not garden_done and focus != 5:
			light_path(1000,420,x,y,clock-int(clock),mint)
			if clock-int(clock) > 0.55:
				line(x,y,x-55,y+34,5,"#fffcacac")
				bloom(x-55,y+34,22)
	if garden_done:
		for j in range(6):
			star(868+10*j,403+20*sin(t+j*6),3,"#ffdf93")

func river():
	if show_other:
		pic(0,0,569,1386,566,0,63,1152,476)
	else:
		pic(0,0,0,1386,566,0,63,1152,476)
	if twilight() and not show_other:
		box(0,62,1152,476,"#18235380")
		for lx in [165,344,430,610,819,930,965]:
			bloom(lx,237,18+6*sin(t*3+lx))
	for j in range(25):
		var y = 78+(j*59+int(t*16))%453
		if y < 235 or y > 308 and y < 398 or y > 470:
			star(659+(j*31)%117,y,1+2*abs(sin(t*2+j)),cream)
	if show_other:
		cast_pic(7,536,411+sin(t*2)*4,95)
		cast_pic(7,roamer_x(),roamer_y(),54)
		cast_pic(7,986,210,60)
		for j in range(58):
			star(23+j*19,125+(j*89)%380+sin(t+j)*6,2+sin(t*3+j),mint)
		for i in range(len(xs)):
			star(xs[i],ys[i]+12,5,gold)
	else:
		apparatus()
		cast_pic(3,245+13*sin(clock*0.66),229,68)
		cast_pic(5,544+21*sin(clock*0.36),200,64)
		cast_pic(4,1001+5*sin(clock),455,73)
		if charted:
			cast_pic(6,816,389,68)
		sheep(492,211)
		sheep(470,230)
		sheep(518,223)
		if chapter == 0:
			cast_pic(8+int(t*4)%2,154,152+3*sin(t*4),62)
		if chapter == 1:
			cast_pic(10+int(t*0.9)%2,726,294,76)
		for i in range(8):
			var y = ys[i]+13
			var w = 71
			if len(names[i]) > 3:
				w = 87
			box(xs[i]-w/2,y,w,25,"#142335e6")
			box(xs[i]-w/2+2,y+24,w-4,1,"#f0bd74")
			txt(names[i],xs[i],y+18,15,cream,true)
	if device and sensed():
		draw_field(px,py-4,25+int(t*22)%21,mint)
	var bob = 0.0
	var pose = 0
	if walking:
		bob = -abs(sin(t*12))*5
		pose = int(t*8)%2
	if aiming or shot_time >= 0.0:
		pose = 2
	box(px-18,py-4,36,7,"#2323417a")
	cast_pic(pose,px,py+bob,84)
	if pose == 0 and not device:
		for j in range(4):
			if sockets[j] > 0:
				dot(px+19+j*2,py-29-j*5,3,hues[sockets[j]])
	if device:
		bloom(px+28,py-44+bob,17)
	if aiming:
		var terms = ["卷线轴","","","阅读灯","","转镜","","桥灯"]
		for i in activators:
			var x = fx[i]
			var y = fy[i]
			draw_field(x,y,35+3*sin(t*3),cream)
			star(x,y,8,gold)
			box(x-39,y-50,78,26,ink)
			txt(terms[i],x,y-31,16,gold,true)
	if shot_time >= 0:
		var c = gold
		if sent < 0:
			c = mint
		if abs(sent) > 0.001:
			light_path(px+35,py-55,fx[focus],fy[focus],shot_time,c)
		else:
			star(px+36,py-56,7,mint)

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
	if priming and available(5) > 0:
		bench_msg = "先把白色的雪盐装到杖身的铜座上。"
		return
	secure()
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
	elif priming:
		bench_msg = "杖尖亮了。拿起它，试着把风帆上的绒翼兽赶走。"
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
	last_contact = i
	aiming = false
	timer = 0
	next_scene = ""
	mode = "talk"
	if show_other:
		title_text = names[i]+"   /   另一边"
		body_text = other_places[i]
		return
	if i == 0:
		if chapter == 0:
			talk("小澄   /   风车工坊","你来得正好。今晚你姐头一回领船，咱们早点去桥上占个位置。|我得先把这张帆放下来。那只绒翼兽抱着不肯松手。|你的杖我刚缠好握把。把雪盐装回去，帮我赶它一下？","puff")
		elif chapter == 1:
			talk("小澄   /   风车工坊","刚才有只镜甲蟹往桥上爬。葵姨常常要赶它们，你去温室问问她？")
			if fixtures[0] < 0:
				body_text = "啊，别收回去！我正好要放线。|你帮我省了不少劲。温室的葵姨也是这么调镜子的。"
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
		if abs(fixtures[3]) > 150:
			body_text = "灯照到了房梁上。有人在木头上刻下了三个音符。|头两个短，第三个拖得很长。|你在空椅子上找到一本没有字的乐谱。"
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
		body_text = "你来得正好。能替我把窗边那面镜子转过来吗？里面这排花晒不到太阳。|看，我换一片青苔晶，光就往回走。你也试试，举杖照这面镜子。|桥上的蟹背上也长着这层绿。它跟我的镜子一样，爱把光往回送。"
		if garden_done:
			body_text = "这下好了，靠墙那几盆我就不用再往外搬了。|那只蟹还在桥上吗？下回试试用刚才转镜子的那一手。"
			if chapter >= 2:
				body_text = "靠墙那几盆也晒上太阳了。|等第一朵开，我剪下来给你姐带上船。她小时候最喜欢这花。"
		elif chapter == 0:
			body_text = "小澄还在修那张风帆吗？她跟你姐约好一起去码头的。|这几盆花先放我这儿，等船到了再拿。"
		elif chapter >= 1 and not offered_help:
			next_scene = "mirror"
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
	latch_hand = false
	hand = 0
	from_socket = -1
	dragging = false
	down_x = -1.0

func bench():
	return_aim = aiming
	aiming = false
	loose()
	mode = "bench"
	timer = 0
	bench_msg = "把晶石拖到铜座，或先点晶石再点铜座。拖回下方即可取下。"
	if chapter == 2 and night == 0:
		bench_msg = "把吸光石拖进任一铜座，再点灯测量。目标是零。"
	if foe == 2:
		bench_msg = "把晶石拖上铜座。试光不消耗回合。按 J 看手记。"
	if priming:
		bench_msg = "拿起右下角的雪盐，嵌进任意一只圆座。再向右推铜箍，或者点左下角试光。"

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
		unlatch()
	if i >= 0:
		if from_socket >= 0:
			sockets[from_socket] = sockets[i]
		sockets[i] = hand
		slot = i
		snap = 0.34
		bench_msg = "放稳了。向右推杖梢的铜箍，或点左下角扣紧试光。"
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
	if x >= 940 and x < 1090 and y > 146 and y < 273:
		latch_hand = true
		latch_start = x
		latch_moved = false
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
		unlatch()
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
	if priming:
		if not primary:
			secure()
			priming = false
			mode = "map"
		elif not measured or not clasped or available(5) > 0:
			take_reading()
		else:
			priming = false
			battle(1)
		return
	if night != 6:
		secure()
	if return_aim:
		mode = "map"
		aiming = true
		return_aim = false
		return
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
	if latch_hand:
		if abs(latch_start-x) > 6:
			latch_moved = true
			collar = min(1.0,max(0.0,(x-987)/50.0))
		return
	if hand > 0 and down_x >= 0:
		hx = x
		hy = y
		if abs(x-down_x)+abs(y-down_y) > 8:
			dragging = true

func release_at(x,y):
	if mode == "bench" and latch_hand:
		move_hand(x,y)
		latch_hand = false
		if not latch_moved:
			operate_latch()
		elif collar >= 0.66:
			take_reading()
		else:
			unlatch()
			bench_msg = "铜箍已松开，可以换晶石。"
		return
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
			if night == 6 and lamp_ready() or chapter == 2 and night == 0 and lens_ready() or priming and measured:
				close_bench(true)
			else:
				take_reading()
		return
	if k == "f":
		raise_wand()
		return
	if aiming and k == "escape":
		aiming = false
		return
	if k == "b":
		stop_walk()
		bench()
	elif k == "q":
		aiming = false
		toggle_device()
	elif k == "r" and charted and device and tune():
		show_other = not show_other
	elif k == "1" or k == "2":
		send_signal(k == "1")
	elif k == "e" or k == "space" or k == "enter":
		var i = near()
		if aiming and is_device(i):
			direct_light(i)
		elif i >= 0:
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
		if next_scene == "mirror" and y > 506 and x >= 650 and x < 840:
			next_scene = ""
			mode = "map"
		elif mode == "talk" and next_scene == "" and y > 506 and x >= 670 and x < 840:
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
			aiming = false
			toggle_device()
		elif x > 389:
			raise_wand()
		elif x < 250:
			muted = not muted
		return
	if aiming:
		for i in activators:
			if abs(x-fx[i]) < 68 and abs(y-fy[i]+12) < 67 or abs(x-xs[i]) < 73 and abs(y-ys[i]) < 64:
				direct_light(i)
				return
		aiming = false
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

var priming = false
var clasped = true
var collar = 1.0
var latch_hand = false
var latch_start = 0.0
var latch_moved = false
var latch_sound = -1.0

func unlatch():
	clasped = false
	measured = false
	spark = 0
	latch_sound = -1.0
	tone(235,0.09)

func secure():
	if not clasped:
		clasped = true
		latch_sound = 0.0

func operate_latch():
	if priming and available(5) > 0:
		bench_msg = "把右下角的雪盐嵌进杖身。四个位置都能放。"
		return
	if clasped and measured:
		unlatch()
		bench_msg = "铜箍松开了。现在能换下晶石。"
	else:
		take_reading()

func draw_meter(x,y,val,lit):
	box(x-61,y-23,122,53,"#503023")
	box(x-59,y-22,118,48,"#d19851")
	box(x-56,y-19,112,42,"#ffe4a8")
	for k in range(11):
		box(x-50+10*k,y-17,2,4+4*int(k%5 == 0),"#8d5f4e")
	var offset = 0.0
	var s = "·"
	if lit:
		offset = 51*val/(abs(val)+60)
		s = display_num(val)
	line(x,y+1,x+offset,y-15,3,"#b33630")
	dot(x,y,3,"#815044")
	txt(s,x,y+18,16,ink,true)

func draw_bench():
	pic(2,0,0,1672,941,0,0,1152,648)
	var tool_name = "随身光匣"
	var caption = "轻按左侧的杖芯试光"
	if foe > 0 or chapter < 2:
		tool_name = "白榆木杖"
		caption = "把晶石嵌进杖身，向右推铜箍"
	elif night == 6:
		tool_name = "引航塔  ·  备用灯"
		caption = "前两座固定    航道刻度 −25"
	elif chapter == 2:
		tool_name = "观灯镜"
		caption = "试到零，带到桥上"
	panel(230,18,624,60)
	txt(tool_name,254,57,23,cream)
	txt(caption,630,55,17,gold,true)
	button(920,27,166,44,"手记   J",cream,false)
	var values = trace()
	var elapsed_light = 1.42-spark
	# Brass and willow body, with a separate physical latch at the tip.
	for j in range(7):
		box(101,184+j*7,895,8,["#331c21","#82462c","#e49c56","#8b4b31","#603425","#3c2121","#0e1b21"][j])
	for k in range(43):
		var x = 135+k*19
		line(x,206,x+20,203+3*sin(k),2,"#52232b")
	for j in range(5):
		var x = 170+195*j
		box(x,178,15,50,"#473029")
		box(x+2,180,11,45,"#c3904f")
		box(x+4,180,4,42,cream)
	var value = 100.0
	for j in range(5):
		var u = 250+195*(j-1)
		var end = u+195
		if j == 0:
			u = 110
		if j == 4:
			end = 1000
		if abs(value) > 0.001 and measured and elapsed_light > 0.14*j:
			var c = gold
			if value < 0:
				c = mint
			line(u,203,end,203,7,c)
			line(u,203,end,203,2,cream)
			var f = t*1.5-int(t*1.5)
			if value < 0:
				f = 1.0-f
			star(u+(end-u)*f,203,6,cream)
		if j < 4:
			value = values[j]
	rim(109,204,43)
	if measured:
		dot(109,204,30,"#ffac39")
	else:
		dot(109,204,27,"#99552f")
	bloom(109,204,26+sin(t*3)*6)
	txt("杖芯",109,278,16,gold,true)
	for i in range(5):
		line(71+i*4,171-i*5,111,151,3,"#dea65d")
		line(71+i*4,237+i*5,111,257,3,"#dea65d")
	star(110,151,5,cream)
	star(110,257,5,cream)
	for j in range(4):
		var x = 250+j*195
		var i = sockets[j]
		rim(x,204,48)
		if i > 0 and from_socket != j:
			jewel(i,x,204,5.3)
		else:
			dot(x,204,19,"#061521")
			star(x,204,5+sin(t*3),dim)
		var fastened = collar
		var label = stones[i]
		if night == 6 and j < 2:
			fastened = 1
			label += "  ·  固定"
		else:
			if hand > 0 or (snap > 0 and slot == j):
				for k in range(8):
					star(x+52*cos(t+k*0.785),204+52*sin(t+k*0.785),5,mint)
		for side in [-1,1]:
			var claw = x+side*(53-fastened*23)
			box(claw-6,190,12,28,"#65312b")
			box(claw-5,190,10,22,"#d4984f")
			box(claw-4,192,8,5,cream)
		txt(label,x,137,17,hues[i],true)
		draw_meter(x,293,values[j],measured and elapsed_light > 0.14*(j+1))
	rim(1012,204,56)
	box(972,195,80,18,"#080f23")
	line(980,204,1044,204,3,"#945d3e")
	var latch_x = 987+50*collar
	dot(latch_x,204,23,"#75362c")
	dot(latch_x,201,20,"#e99743")
	dot(latch_x,198,16,"#ffdb88")
	for k in range(3):
		box(latch_x-8+k*7,190,3,17,"#92513b")
	if not clasped:
		txt("推紧铜箍  →",1011,134,17,gold,true)
		star(1045,204,6+3*sin(t*6),cream)
	else:
		txt("铜箍已扣",1011,134,17,dim,true)
	var reading = "末端   —"
	if measured and elapsed_light > 0.6:
		reading = "末端   "+display_num(values[3])
	txt(reading,1012,300,18,cream,true)
	txt(bench_msg,576,361,18,cream,true)
	for i in range(1,6):
		var x = 168+(i-1)*204
		var count = available(i)-int(hand == i and from_socket < 0)
		if stock[i] > 0:
			box(x-88,390,176,112,"#734325")
			box(x-86,392,172,108,"#c7955d")
			box(x-83,395,166,102,"#212238")
			for k in range(stock[i]):
				var q = x+62*k-31*(stock[i]-1)
				dot(q,426,27,"#0a1121")
				if k < count:
					jewel(i,q,426,4.2)
			txt(stones[i]+"   "+str(count),x,470,17,hues[i],true)
			txt(["","遮住强光","光加倍","转向，减弱","稳定强光","添亮"][i],x,490,14,dim,true)
			if priming and i == 5 and count > 0:
				star(x+45,422,7+4*sin(t*4),gold)
	var primary = "断开光源，带出去听"
	var close = "收起光匣   B"
	if priming:
		primary = "拿起魔杖"
		close = "收起魔杖   B"
	elif foe > 0:
		primary = "拿起魔杖"
		close = "返回   B"
	elif chapter < 2:
		primary = "带上魔杖"
		close = "收起魔杖   B"
	elif night == 6:
		primary = "试试灯光"
		close = "翻手记找线索   J"
		if lamp_ready():
			primary = "照亮航道"
	elif chapter == 2:
		primary = "试试镜片"
		if lens_ready():
			primary = "去旧石桥等船"
	var test_label = "点亮杖芯"
	if not clasped:
		test_label = "扣紧铜箍并试光"
	button(51,548,205,58,test_label,gold, not measured)
	button(274,548,209,58,"取下晶石",cream,false)
	button(501,548,295,58,primary,mint,measured)
	button(816,548,282,58,close,dim,false)
	if hand > 0:
		jewel(hand,hx,hy-26,6)


var measured = false
func suggestion():
	if night == 6:
		return ["哪片晶石让你看见了塔光？","试着把吸光石放在粉晶后面，再补足亮度。","在第三座装吸光石，第四座装蜜珀，点灯。"][hint_level-1]
	if chapter == 0:
		return "把雪盐拖入圆座，扣紧试光，拿起魔杖。"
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
	pic(2,0,0,1672,941,0,0,1152,648)
	box(43,36,1066,571,"#a27953")
	box(53,45,519,548,"#fff0cc")
	box(580,45,519,548,"#f6e5bc")
	txt("暑假手记",91,99,29,ink)
	txt("验光记录",615,99,27,ink)
	txt("最近六次",950,97,16,"#7d634c")
	var lines = ["姐姐今晚第一次领船回港。","先去风车工坊帮小澄收风帆。","朝绒翼兽挥杖，试着把它赶跑。"]
	if priming:
		lines = ["给魔杖装回雪盐。","把右下角的白色晶石拖到圆座上。","再推紧右边的铜箍，试过光就能拿起来了。"]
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
	if mode == "talk" and strike > 0 and enemy_life < 1 and last_foe > 0:
		draw_fight()
		return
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
	txt("归航夜  /  "+timeword,229,41,16,cream)
	var act_label = "举杖   F"
	if aiming:
		act_label = "收杖   F"
	button(395,10,149,42,act_label,gold,aiming)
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
			elif garden_done:
				task = "刚才镜子转过来了。带这根杖再去试试桥上的蟹。"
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
		if aiming:
			task = "选一处试光。线轴、转镜、阅读灯、桥灯都能接住杖光。"
			action = "收起魔杖"
		txt(task,46,575,20,cream)
		txt("点地点移动    E 调查    F 举杖试光    J 翻手记",46,609,15,dim)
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
		var person = -1
		if last_contact == 0 or last_contact == 7 and not charted:
			person = 3
		if last_contact == 5:
			person = 4
		if last_contact == 2:
			person = 5
		if mode == "reply" and charted or show_other and last_contact == 3:
			person = 7
		elif charted and last_contact == 7:
			person = 6
		elif show_other:
			person = -1
		if person >= 0:
			cast_pic(person,939,338,223)
		txt(title_text,117,390,26,gold)
		var words = body_text.split("|")
		for i in range(len(words)):
			txt(words[i],117,439+i*36,20,cream)
		if mode == "talk" and next_scene == "":
			button(671,521,163,47,"看光匣",gold,false)
		var continued = "继续"
		if next_scene == "mirror":
			button(660,521,168,47,"等会儿再来",cream,false)
			continued = "举杖试一试"
		if next_scene == "puff":
			continued = "接过魔杖"
		button(851,521,178,47,continued,mint,true)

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
	strike = 0
	var action = next_scene
	next_scene = ""
	mode = "map"
	if action == "puff":
		if available(5) == 0 and measured and clasped:
			battle(1)
		else:
			priming = true
			unlatch()
			bench()
	elif action == "mirror":
		offered_help = true
		raise_wand()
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
	last_foe = foe
	foe = 0
	mode = "map"
	if chapter == 0:
		chapter = 1
		stock[2] = 1
		stock[3] = 1
		quality[5] = 0.2
		measured = false
		hint_level = 0
		talk("小澄   /   风车工坊","好了，风帆能转了。等我接完这根线就去桥上找你。|给你一片蜜珀、一片青苔晶。我还把那块雪盐换成了成色好的。|你先到旧石桥看看，灯线好像又被什么压住了。")
	elif chapter == 1:
		chapter = 2
		stock[1] = 2
		hint_level = 0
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
		last_beam = out[0]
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
	pic(1,0,946,1145,428,0,0,1152,440)
	box(0,440,1152,208,"#0c1a2b")
	var pose = 0
	if strike > 0:
		pose = 2
	if ward > 0:
		draw_field(224,357,123,mint)
	cast_pic(pose,229,367+sin(t*2)*2,183)
	for j in range(4):
		if sockets[j] > 0:
			if pose == 0:
				jewel(sockets[j],268+3*j,303-9*j+sin(t*2)*2,0.92)
			else:
				jewel(sockets[j],279+j*6,265-j*4,0.89)
	var y = 335+sin(t*3.2)*9
	var kind = foe
	if kind == 0:
		kind = last_foe
	if kind == 1:
		cast_pic(8+int(t*4)%2,845,y,199)
	else:
		var lifted = int(turn%3 == 1)
		cast_pic(10+lifted,846,365+sin(t*3)*2,231)
		star(837,233,6+4*sin(t*4),cream)
	if strike > 0:
		var c = gold
		if last_beam < 0:
			c = mint
		light_path(305,244,795,270,1.0-strike/0.38,c)
	if ward > 0:
		for j in range(8):
			star(235+104*cos(t+j*0.785),286+sin(t+j*0.785)*76,4,mint)
	panel(25,21,340,108)
	txt("你     "+str(life)+" / 80",50,60,21,cream)
	txt("护阵  "+str(ward)+" 回合",220,59,16,mint)
	bar(49,83,290,life,80.0,mint)
	panel(707,21,416,108)
	var label = "绒翼兽"
	var cap = 135.0
	var intent = "正要扑过来   12"
	if kind == 2:
		label = "镜甲蟹"
		cap = 24.0
		intent = "举起一只钳子   12"
		if turn%3 == 1:
			intent = "双钳扬起   18 × 4   先布阵！"
	txt(label+"    "+display_num(enemy_life),730,60,22,cream)
	bar(730,81,365,enemy_life,cap,red)
	box(775,139,276,32,"#141c33ec")
	txt(intent,912,161,17,gold,true)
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
		last_contact = 7
		mode = "map"
		talk("姐姐   /   返航后的清晨","还好你把灯点起来了。你看，我都没来得及把帆收好。|……你昨晚看见一座城？等一下，我把海图拿来。|你先把它画下来。这里往东，海图上什么都没有。")

func next_night():
	if night == 1 or night == 2 or night == 3 or night == 4 or night == 5 or night == 7:
		set_night(night+1)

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
	if lens:
		pic(1,0,473,1145,470,0,0,1152,481)
		for j in range(57):
			star(257+j*15,96+(j*j*7)%226,1+2*abs(sin(t*2+j)),cream)
	else:
		pic(1,0,0,1145,471,0,0,1152,481)
	for j in range(77):
		var y = 323+(j*29)%153
		var x = 300+(j*91)%882+9*sin(j+t*1.4)
		box(x,y,3+j%15,1,"#bce8ff70")
	for i in range(8):
		var start = 466+i*85
		if night == 7:
			start -= 48*min(4.0,scene_time)
		sail(start,347+15*sin(i*1.38),1.2+i%3*0.26,false)
	var lead = 704-13*sin(t*0.3)
	if night == 7:
		lead -= min(4.5,scene_time)*61
	sail(lead,417,3,true)
	if on or lens:
		bloom(156,125,48+3*sin(3*t))
		star(156,125,21,cream)
		for j in range(52):
			box(161+j*19,124-j+6*sin(t),20,6+j*4,"#fff39a1a")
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
		for j in range(22):
			var w = 6*j
			box(0,206-9*j,w,10,"#0a1028dc")
			box(1152-w,206-9*j,w,10,"#0a1028dc")
			box(0,276+9*j,w,10,"#0a1028dc")
			box(1152-w,276+9*j,w,10,"#0a1028dc")
			box(w,206-9*j,3,9,gold)
			box(1152-w,206-9*j,3,9,gold)
	else:
		cast_pic(0,205,410,82)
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
