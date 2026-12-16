extends SceneTree

var game
func _initialize():
	call_deferred("run")

func click(x,y):
	game.press_at(x,y)
	game.release_at(x,y)
	for j in range(90):
		game.tick(0.033)

func drag(x,y,u,v):
	game.press_at(x,y)
	game.move_hand(u,v)
	game.release_at(u,v)
	assert(game.hand == 0)

func objective():
	assert(game.mode == "map")
	click(988,580)

func hit():
	assert(game.mode == "fight")
	game.tap(150,577)
	assert(game.lock > 0)
	game.tap(341,577)
	assert(not game.charge)
	game.tick(0.7)

func clear_enemy():
	for i in range(10):
		if game.mode != "fight":
			break
		if game.turn % 3 == 2:
			click(340,576)
		hit()
	assert(game.mode == "talk")

func run():
	game = load("res://demo/Mill.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	for route in range(4):
		game.restart()
		game.move_axis(1,0,0.05)
		assert(game.px > 147)
		if route == 2:
			click(301,406)
			assert(game.chest)
		objective()
		click(350,470)
		assert(game.mode == "gear" and game.a == 0)
		drag(213,395,651,205)
		assert(game.available(1) == 1)
		drag(213,395,422,205)
		assert(game.available(1) == 0)
		click(189,580)
		game.queue_redraw()
		await process_frame
		click(930,572)
		objective()
		clear_enemy()
		click(362,470)
		objective()
		click(340,470)
		assert(game.a == 1 and game.b == 0)
		click(213,394)
		click(651,204)
		assert(game.power() == [30,0])
		click(932,572)
		objective()
		clear_enemy()
		click(339,470)
		assert(game.mode == "shop")
		game.queue_redraw()
		await process_frame
		click(833,550)
		assert(game.mode == "gear" and game.a == 1 and game.b == 1)
		drag(696,391,422,202)
		assert(game.power() == [10,10])
		drag(422,202,651,204)
		assert(game.power() == [0,20])
		drag(422,202,209,411)
		assert(game.power() == [0,10])
		click(928,580)
		objective()
		clear_enemy()
		click(470,480)
		objective()
		assert(game.enemy == 2)
		if route == 1:
			click(591,574)
			drag(692,389,421,208)
			assert(game.power() == [-10,0])
			click(928,580)
			hit()
			assert(game.witness == 22 and game.foe == 70)
			hit()
			assert(game.repeat_test)
			click(591,574)
			drag(650,208,697,385)
			click(928,580)
			click(803,576)
		clear_enemy()
		assert(game.stage == 6)
		click(462,450)
		if route == 2:
			click(365,215)
			assert(game.mode == "shop")
			click(837,459)
			assert(game.inv[4] == 1)
			click(851,544)
		objective()
		assert(game.mode == "patient")
		if route == 0:
			click(558,576)
			assert(game.coins == 18 and not game.experiment)
		elif route == 3:
			game.coins = 0
			click(781,571)
		else:
			click(331,576)
			if route == 1:
				drag(696,394,651,205)
			else:
				drag(940,388,650,205)
			click(928,580)
			click(143,587)
			click(143,587)
			assert(game.pup == 30)
			assert(game.clinic == (route == 1))
		click(422,436)
		objective()
		assert(game.mode == "end")
		game.key("f8")
		game.queue_redraw()
		await process_frame
		assert(game.mode == "report")
	print("PASS: four routes")
	quit()
