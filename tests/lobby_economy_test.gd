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

	var all_catalogs_valid := true
	for kind in ["concessionaria", "eletronicos", "moveis", "materiais"]:
		var catalog: Array = lobby.call("_get_store_catalog", kind)
		if catalog.is_empty():
			all_catalogs_valid = false
		for item in catalog:
			if int(item.get("price", 0)) <= 0 or String(item.get("name", "")).is_empty() or String(item.get("description", "")).is_empty():
				all_catalogs_valid = false
	_check(all_catalogs_valid, "concessionária, eletrônicos, móveis e materiais têm produtos descritos e preços válidos")
	var bank_panel := lobby.get_node_or_null("HUD/Overlay/BankPanel") as PanelContainer
	var jobs_panel := lobby.get_node_or_null("HUD/Overlay/JobsPanel") as PanelContainer
	var job_buttons := jobs_panel.find_child("AvailableJobs", true, false).get_child_count() if jobs_panel != null and jobs_panel.find_child("AvailableJobs", true, false) != null else 0
	_check(bank_panel != null and bank_panel.find_child("BankStatement", true, false) != null and jobs_panel != null and job_buttons == 9, "painéis de banco/extrato e central com as nove vagas são construídos")

	lobby.set("_player_money", 1000)
	lobby.set("_player_bank_balance", 0)
	lobby.get("_bank_deposit_input").text = "300"
	lobby.call("_on_bank_deposit_pressed")
	_check(int(lobby.get("_player_money")) == 700 and int(lobby.get("_player_bank_balance")) == 300 and String(lobby.get("_transaction_history")[0].get("type", "")) == "depósito", "depósito transfere carteira para banco e registra movimentação")
	lobby.get("_bank_deposit_input").text = "701"
	lobby.call("_on_bank_deposit_pressed")
	_check(int(lobby.get("_player_money")) == 700 and int(lobby.get("_player_bank_balance")) == 300, "depósito acima do saldo é recusado sem criar dinheiro negativo")
	lobby.get("_bank_withdraw_input").text = "100"
	lobby.call("_on_bank_withdraw_pressed")
	_check(int(lobby.get("_player_money")) == 800 and int(lobby.get("_player_bank_balance")) == 200, "saque move fundos do banco para carteira sem alterar o patrimônio total")

	player.global_position = market.to_global(market.get_meta("cashier_local_position", Vector3.ZERO))
	lobby.get("_shopping_payment_source").select(1)
	lobby.call("_add_product_to_cart", "eletronicos", "carregador")
	lobby.call("_on_shopping_pay_pressed")
	_check(int(lobby.get("_player_bank_balance")) == 90 and int(lobby.get("_player_money")) == 800 and int(lobby.get("_player_inventory").get("eletronicos:carregador", 0)) == 1, "compra de catálogo novo pode ser paga no banco e entrega o produto ao inventário")
	_check(not lobby.get("_transaction_history").is_empty() and String(lobby.get("_transaction_history")[0].get("type", "")) == "compra", "extrato registra compras pagas pelo banco")

	lobby.set("_current_account_id", "mateus_tavares")
	lobby.set("_player_money", 500)
	lobby.set("_player_bank_balance", 200)
	lobby.set("_transaction_history", [])
	lobby.set("_processed_transaction_ids", {})
	lobby.set("_transaction_sequence", 0)
	lobby.call("_save_economy_profile")
	var profile := ConfigFile.new()
	profile.load("user://santa_rp_economy_test.cfg")
	profile.set_value("account_julia_rocha", "money", 1000)
	profile.set_value("account_julia_rocha", "bank_balance", 75)
	profile.set_value("account_julia_rocha", "transaction_history", [])
	profile.set_value("account_julia_rocha", "processed_transaction_ids", {})
	profile.save("user://santa_rp_economy_test.cfg")
	lobby.get("_bank_transfer_name_input").text = "Julia_Rocha"
	lobby.get("_bank_transfer_amount_input").text = "50"
	lobby.call("_review_bank_transfer")
	var pending_transfer: Dictionary = lobby.get("_pending_transfer")
	var reviewed := not pending_transfer.is_empty() and bool(lobby.get("_bank_transfer_confirm_button").visible)
	lobby.call("_confirm_bank_transfer")
	profile = ConfigFile.new()
	profile.load("user://santa_rp_economy_test.cfg")
	var transfer_committed := reviewed and int(profile.get_value("account_mateus_tavares", "bank_balance", 0)) == 150 and int(profile.get_value("account_julia_rocha", "bank_balance", 0)) == 125
	_check(transfer_committed, "transferência revisada debita uma conta e credita a destinatária local")
	_check(not bool(lobby.call("_commit_local_bank_transfer", String(pending_transfer.get("id", "")), "julia_rocha", "Julia_Rocha", 50)), "mesmo identificador de transferência não pode ser aplicado duas vezes")

	lobby.set("_current_account_id", "ana_rocha")
	lobby.call("_load_economy_profile")
	_check(int(lobby.get("_player_money")) == 1000 and int(lobby.get("_player_bank_balance")) == 0, "personagem novo não herda saldo da conta local de outro personagem")
	lobby.set("_current_account_id", "mateus_tavares")
	lobby.call("_load_economy_profile")
	_check(int(lobby.get("_player_bank_balance")) == 150 and String(lobby.get("_transaction_history")[0].get("type", "")) == "transferência enviada", "saldo e extrato persistem isoladamente na conta de cada personagem")

	lobby.set("_player_money", 0)
	lobby.set("_player_bank_balance", 0)
	lobby.set("_active_job_id", "")
	lobby.set("_job_experience", 80)
	lobby.set("_job_rank", 1)
	lobby.set("_job_service_count", 0)
	lobby.set("_job_service_cooldowns", {})
	lobby.call("_select_job", "bus_driver")
	lobby.call("_claim_job_service_payment")
	_check(int(lobby.get("_player_money")) == 85 and int(lobby.get("_job_rank")) == 2 and int(lobby.get("_job_service_count")) == 1, "serviço remunerado aplica cooldown, experiência e promoção de emprego")
	lobby.call("_claim_job_service_payment")
	_check(int(lobby.get("_player_money")) == 85, "cooldown impede pagamento duplicado por serviço")
	lobby.set("_game_started", true)
	lobby.call("_on_salary_timer_timeout")
	_check(int(lobby.get("_player_money")) == 647 and int(lobby.get("_salary_payments_received")) == 1, "salário automático respeita emprego e bônus de nível")
	lobby.set("_game_started", false)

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
