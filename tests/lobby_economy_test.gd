extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("run_tests")

func run_tests() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	var lobby := packed.instantiate()
	root.add_child(lobby)
	for _frame in range(4):
		await physics_frame

	lobby.set("_profile_save_path", "user://santa_rp_economy_test.cfg")
	lobby.set("_player_money", 1000)
	lobby.set("_player_level", 1)
	lobby.set("_player_experience", 0)
	lobby.set("_hotel_room_rented", false)
	lobby.set("_work_cooldowns", {})
	lobby.call("_save_economy_profile")

	var manager := lobby.get_node("MercadoSantaAurora/MarketManager") as Node3D
	var money_before := int(lobby.get("_player_money"))
	var worked := bool(lobby.call("_claim_work_shift", manager))
	_check(worked and int(lobby.get("_player_money")) == money_before + 120 and int(lobby.get("_player_experience")) == 25, "turno do mercado paga dinheiro e XP de acordo com o trabalho")
	_check(not bool(lobby.call("_claim_work_shift", manager)), "mesmo trabalhador não libera outro pagamento durante o cooldown")

	var money_after_shift := int(lobby.get("_player_money"))
	lobby.call("_load_economy_profile")
	_check(int(lobby.get("_player_money")) == money_after_shift and int(lobby.get("_player_experience")) == 25 and int(lobby.get("_work_cooldowns").get("MercadoSantaAurora/MarketManager", 0)) > 0, "saldo, experiência e cooldown sobrevivem ao recarregamento local")

	lobby.call("_add_player_experience", 100)
	_check(int(lobby.get("_player_level")) == 2 and int(lobby.get("_player_experience")) == 25 and int(lobby.get("_player_money")) >= money_after_shift + 200, "acúmulo de XP sobe level e concede bônus de nível")

	lobby.set("_hotel_room_rented", false)
	var money_before_rent := int(lobby.get("_player_money"))
	lobby.call("_on_rent_room_pressed")
	_check(bool(lobby.get("_hotel_room_rented")) and int(lobby.get("_player_money")) == money_before_rent - 250, "aluguel do quarto usa o saldo com preço informado de R$ 250")

	var absolute_profile := ProjectSettings.globalize_path("user://santa_rp_economy_test.cfg")
	if FileAccess.file_exists(absolute_profile):
		DirAccess.remove_absolute(absolute_profile)
	lobby.queue_free()
	await process_frame
	print("LOBBY_ECONOMY_RESULT failures=%d" % failures)
	quit(failures)

func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		failures += 1
		push_error("FAIL: " + description)
