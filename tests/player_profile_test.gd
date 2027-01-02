extends SceneTree

const PLAYER_PROFILE_SCRIPT: Script = preload("res://systems/player_profile.gd")

var failures := 0

func _initialize() -> void:
	call_deferred("run_tests")

func run_tests() -> void:
	var profile = PLAYER_PROFILE_SCRIPT.new()
	profile.reset("mateus_tavares")
	profile.character_name = "Mateus_Tavares"
	profile.gender = "Feminino"
	profile.wallet = 875
	profile.bank_balance = 4200
	profile.inventory = {"mercado:arroz": 3, "burgerpiz:refrigerante": 2}
	profile.equipped_clothes = {"top": "boutique:camiseta"}
	profile.hunger = 64.5
	profile.thirst = 31.0
	profile.health = 96.0
	profile.active_job_id = "delivery"
	profile.job_rank = 3
	profile.transaction_history = [{"id": "tx-1", "type": "compra", "wallet_delta": -25}]

	var profile_path := "user://player_profile_roundtrip_test.cfg"
	var config := ConfigFile.new()
	profile.save_to_config(config, "account_mateus_tavares", "account_mateus_tavares")
	var save_result := config.save(profile_path)
	var restored_config := ConfigFile.new()
	var load_result := restored_config.load(profile_path)
	var restored = PLAYER_PROFILE_SCRIPT.new()
	if load_result == OK:
		restored.load_from_config(restored_config, "account_mateus_tavares", "account_mateus_tavares", "mateus_tavares")
	_check(save_result == OK and load_result == OK, "perfil central salva e recarrega pelo ConfigFile")
	_check(restored.character_name == "Mateus_Tavares" and restored.gender == "Feminino", "identidade e gênero do personagem persistem")
	_check(restored.wallet == 875 and restored.bank_balance == 4200, "saldos existentes preservam seus valores")
	_check(restored.inventory.get("mercado:arroz", 0) == 3 and restored.equipped_clothes.get("top", "") == "boutique:camiseta", "inventário legado e espaço de roupas equipadas persistem")
	_check(is_equal_approx(restored.hunger, 64.5) and is_equal_approx(restored.thirst, 31.0) and is_equal_approx(restored.health, 96.0), "fome, sede e vida persistem")
	_check(restored.active_job_id == "delivery" and restored.job_rank == 3 and restored.transaction_history.size() == 1, "emprego e extrato continuam compartilhando o mesmo perfil")

	var legacy_config := ConfigFile.new()
	legacy_config.set_value("economy", "money", 1500)
	legacy_config.set_value("economy", "bank_balance", 325)
	legacy_config.set_value("inventory", "items", {"mercado:feijao": 4})
	var legacy = PLAYER_PROFILE_SCRIPT.new()
	legacy.load_from_config(legacy_config, "economy", "inventory", "perfil_legado")
	_check(legacy.wallet == 1500 and legacy.bank_balance == 325 and legacy.inventory.get("mercado:feijao", 0) == 4, "perfil antigo com seções economy/inventory continua legível")
	_check(legacy.hunger == 100.0 and legacy.thirst == 100.0 and legacy.health == 100.0, "perfil antigo recebe valores padrão seguros para atributos novos")

	var absolute_path := ProjectSettings.globalize_path(profile_path)
	if FileAccess.file_exists(absolute_path):
		DirAccess.remove_absolute(absolute_path)
	print("PLAYER_PROFILE_RESULT failures=%d" % failures)
	quit(failures)

func _check(condition: bool, description: String) -> void:
	if condition:
		return
	failures += 1
	push_error("Falha no teste PlayerProfile: " + description)
