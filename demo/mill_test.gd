extends SceneTree

var game
func _initialize():
	call_deferred("run")

func click(x,y):
	game.tap(x,y)
	for j in range(90):
		game.tick(0.033)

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
		objective()
		clear_enemy()
		click(362,470)
		objective()
		click(340,470)
		assert(game.power() == [30,0])
		objective()
		clear_enemy()
		click(339,470)
		assert(game.mode == "shop")
		game.queue_redraw()
		await process_frame
		click(833,550)
		objective()
		clear_enemy()
		click(470,480)
		objective()
		assert(game.enemy == 2)
		if route == 1:
			click(591,574)
			click(745,320)
			assert(game.power() == [-10,0])
			click(810,541)
			hit()
			assert(game.witness == 22 and game.foe == 70)
			hit()
			assert(game.repeat_test)
			click(591,574)
			click(700,180)
			click(233,332)
			click(824,545)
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
				click(732,319)
			else:
				click(309,186)
				click(925,330)
			click(815,534)
			click(143,587)
			click(143,587)
			assert(game.pup == 30)
			assert(game.clinic == (route == 1))
		click(422,436)
		objective()
		assert(game.mode == "end")
		click(331,540)
		game.queue_redraw()
		await process_frame
		assert(game.mode == "report")
	print("PASS: four routes")
	quit()
