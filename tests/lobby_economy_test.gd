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
	lobby.set("_shopping_cart", {})
	lobby.set("_player_inventory", {})
	lobby.call("_save_economy_profile")

	var catalog_kinds := ["burgerpiz", "boutique", "mercado", "farmacia", "armaria", "oficina"]
	var catalogs_valid := true
	for kind in catalog_kinds:
		var catalog: Array = lobby.call("_get_store_catalog", kind)
		if catalog.is_empty():
			catalogs_valid = false
		for item in catalog:
			if int(item.get("price", 0)) <= 0 or String(item.get("id", "")).is_empty() or String(item.get("name", "")).is_empty():
				catalogs_valid = false
	_check(catalogs_valid, "seis estabelecimentos têm produtos apropriados com nome, identificador e preço positivo")

	var shopping_button := lobby.get_node_or_null("HUD/Overlay/ShoppingButton") as Button
	var shopping_panel := lobby.get_node_or_null("HUD/Overlay/ShoppingPanel") as PanelContainer
	var basket := lobby.get_node_or_null("Player/ShoppingBasketVisual") as Node3D
	_check(shopping_button != null and shopping_panel != null and shopping_panel.find_child("PayAtCheckoutButton", true, false) is Button and basket != null, "HUD oferece loja/cesta, tela de compras, pagamento e cesta visual no jogador")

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

	var market := lobby.get_node("MercadoSantaAurora") as Node3D
	var player := lobby.get_node("Player") as CharacterBody3D
	player.global_position = market.to_global(Vector3(0.0, 0.0, 5.0))
	lobby.set("_selected_store", market)
	lobby.call("_add_product_to_cart", "mercado", "arroz")
	_check(int(lobby.call("_shopping_cart_count")) == 1 and bool(basket.visible) and int(basket.get_meta("basket_count", 0)) == 1, "adicionar arroz atualiza a quantidade e mostra o produto na cesta visual")
	var before_checkout_money := int(lobby.get("_player_money"))
	lobby.call("_on_shopping_pay_pressed")
	_check(int(lobby.get("_player_money")) == before_checkout_money and int(lobby.get("_player_inventory").get("mercado:arroz", 0)) == 0 and int(lobby.call("_shopping_cart_count")) == 1, "tentativa de pagar longe do caixa não debita dinheiro nem transfere itens")
	_check(String(lobby.get("_shopping_feedback_label").text).contains("caixa"), "interface explica que é preciso levar a cesta até o caixa")

	var checkout_position: Vector3 = market.to_global(market.get_meta("cashier_local_position", Vector3.ZERO))
	player.global_position = checkout_position
	lobby.set("_player_money", 5)
	lobby.call("_on_shopping_pay_pressed")
	_check(int(lobby.get("_player_money")) == 5 and int(lobby.call("_shopping_cart_count")) == 1 and int(lobby.get("_player_inventory").get("mercado:arroz", 0)) == 0, "saldo insuficiente mantém os produtos na cesta e não conclui a compra")
	lobby.set("_player_money", 1000)
	lobby.call("_on_shopping_pay_pressed")
	_check(int(lobby.get("_player_money")) == 972 and int(lobby.get("_player_inventory").get("mercado:arroz", 0)) == 1 and int(lobby.call("_shopping_cart_count")) == 0 and not basket.visible, "pagamento no caixa debita o total, transfere o arroz ao inventário e esvazia a cesta")

	var restaurant := lobby.get_node("BurgerPizRestaurant") as Node3D
	var attendant := restaurant.get_node("Attendant_01") as Node3D
	player.global_position = attendant.global_position
	_check(lobby.call("_get_nearest_store") == restaurant, "BurgerPiz é detectada para compras perto de seus atendentes")
	lobby.set("_selected_store", restaurant)
	lobby.call("_add_product_to_cart", "burgerpiz", "pizza")
	player.global_position = restaurant.to_global(restaurant.get_meta("cashier_local_position", Vector3.ZERO))
	lobby.call("_on_shopping_pay_pressed")
	_check(int(lobby.get("_player_inventory").get("burgerpiz:pizza", 0)) == 1 and int(lobby.get("_player_money")) == 934, "caixa da BurgerPiz conclui compra de pizza com preço próprio")

	lobby.call("_load_economy_profile")
	_check(int(lobby.get("_player_inventory").get("mercado:arroz", 0)) == 1 and int(lobby.get("_player_inventory").get("burgerpiz:pizza", 0)) == 1 and int(lobby.get("_player_money")) == 934, "inventário e saldo de compras de lojas diferentes persistem localmente")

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
