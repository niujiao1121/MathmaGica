extends SceneTree

func _initialize():
	call_deferred("play")

func play():
	var g = load("res://demo/Chapter.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	for step in ["go","close","go","cast","cast","cast","close","go","cast","leave","go","close","go","3","cast","cast","cast","rest","cast","cast","cast","close","go","3","1","cast","2","3","cast","3","3","cast","2","3","cast"]:
		match step:
			"go", "close":
				g.key("space")
				g.tick(3)
			"cast":
				assert(g.mode == "fight" and g.sp > 0)
				g.key("space")
				var mana = g.sp
				g.key("space")
				assert(g.sp == mana)
				g.tick(0.7)
			"leave":
				assert(g.ey == 60 and g.stage == 3)
				g.key("escape")
			"rest":
				g.key("g")
			_:
				g.key(step)
		g.queue_redraw()
		await process_frame
		print(step," ",g.mode," ",g.stage," ",g.hp," ",g.ex," ",g.ey)
	assert(g.mode == "end")
	g.tap(510,540)
	assert(g.stage == 0 and g.mode == "map")
	g.stage = 5
	g.fight(2)
	g.hp = 1
	g.act(0)
	g.tick(1)
	assert(g.hp == 100 and g.stage == 5 and g.place == 0 and g.mode == "talk")
	print("PASS")
	quit()
