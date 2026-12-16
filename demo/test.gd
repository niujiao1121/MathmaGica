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
				for step_index in range(6):
					g.tick(0.8)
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
	assert(g.count_notes() == 0)
	g.stage = 2
	g.fight(1)
	for attempt in range(2):
		g.act(0)
		g.tick(1)
		assert((g.lead == 6) == (attempt == 1))
	g.tap(977,330)
	for i in range(6):
		g.tick(1)
	assert(g.known[2] and g.mode == "talk")
	g.tap(50,450)
	g.travel(5)
	for i in range(6):
		g.tick(1)
	g.tap(50,450)
	g.key("j")
	g.tap(510,530)
	g.tap(130,231)
	assert(g.pin == 1 and g.page == 2)
	g.queue_redraw()
	await process_frame
	g.key("j")
	g.stage = 5
	g.travel(7)
	for i in range(6):
		g.tick(1)
	g.tap(55,400)
	assert(g.mode == "study")
	g.queue_redraw()
	await process_frame
	g.tap(820,495)
	assert(not g.known[7])
	g.key("3")
	g.key("1")
	g.tap(820,495)
	assert(g.known[7])
	assert(g.apply_crystal(10,0,4) == g.apply_crystal(0,10,3))
	g.tap(44,510)
	g.fight(2)
	assert(g.power() == [10,10])
	g.act(0)
	g.tick(1)
	assert(g.lead == -1)
	g.key("4")
	g.key("0")
	for i in range(2):
		g.act(0)
		g.tick(1)
	assert(g.lead == 3)
	g.key("j")
	var old_turn = g.turn
	g.key("space")
	assert(g.mode == "fight" and g.turn == old_turn)

	g.stage = 5
	g.fight(2)
	g.hp = 1
	g.act(0)
	g.tick(1)
	assert(g.hp == 100 and g.stage == 5 and g.place == 0 and g.mode == "talk")
	print("PASS")
	quit()
