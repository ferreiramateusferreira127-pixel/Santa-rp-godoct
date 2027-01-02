extends RefCounted

const DEFAULT_WALLET := 1000
const DEFAULT_STAT := 100.0

var account_id := "visitante"
var character_name := ""
var gender := "Masculino"
var wallet := DEFAULT_WALLET
var bank_balance := 0
var level := 1
var experience := 0
var inventory: Dictionary = {}
var equipped_clothes: Dictionary = {}
var hunger := DEFAULT_STAT
var thirst := DEFAULT_STAT
var health := DEFAULT_STAT
var room_rented := false
var work_cooldowns: Dictionary = {}
var active_job_id := ""
var job_experience := 0
var job_rank := 1
var job_service_count := 0
var job_service_cooldowns: Dictionary = {}
var salary_payments_received := 0
var transaction_history: Array = []
var processed_transaction_ids: Dictionary = {}
var transaction_sequence := 0

func reset(new_account_id: String = "visitante") -> void:
	account_id = new_account_id
	character_name = ""
	gender = "Masculino"
	wallet = DEFAULT_WALLET
	bank_balance = 0
	level = 1
	experience = 0
	inventory = {}
	equipped_clothes = {}
	hunger = DEFAULT_STAT
	thirst = DEFAULT_STAT
	health = DEFAULT_STAT
	room_rented = false
	work_cooldowns = {}
	active_job_id = ""
	job_experience = 0
	job_rank = 1
	job_service_count = 0
	job_service_cooldowns = {}
	salary_payments_received = 0
	transaction_history = []
	processed_transaction_ids = {}
	transaction_sequence = 0

func load_from_config(config: ConfigFile, source_section: String, inventory_section: String, new_account_id: String) -> void:
	reset(new_account_id)
	wallet = maxi(0, int(config.get_value(source_section, "money", DEFAULT_WALLET)))
	bank_balance = maxi(0, int(config.get_value(source_section, "bank_balance", 0)))
	level = maxi(1, int(config.get_value(source_section, "level", 1)))
	experience = maxi(0, int(config.get_value(source_section, "experience", 0)))
	character_name = String(config.get_value(source_section, "character_name", ""))
	var saved_gender := String(config.get_value(source_section, "gender", "Masculino"))
	gender = "Feminino" if saved_gender.to_lower().begins_with("f") else "Masculino"
	equipped_clothes = _dictionary_value(config, source_section, "equipped_clothes")
	hunger = clampf(float(config.get_value(source_section, "hunger", DEFAULT_STAT)), 0.0, 100.0)
	thirst = clampf(float(config.get_value(source_section, "thirst", DEFAULT_STAT)), 0.0, 100.0)
	health = clampf(float(config.get_value(source_section, "health", DEFAULT_STAT)), 0.0, 100.0)
	room_rented = bool(config.get_value(source_section, "room_rented", false))
	work_cooldowns = _dictionary_value(config, source_section, "work_cooldowns")
	active_job_id = String(config.get_value(source_section, "active_job_id", ""))
	job_experience = maxi(0, int(config.get_value(source_section, "job_experience", 0)))
	job_rank = maxi(1, int(config.get_value(source_section, "job_rank", 1)))
	job_service_count = maxi(0, int(config.get_value(source_section, "job_service_count", 0)))
	job_service_cooldowns = _dictionary_value(config, source_section, "job_service_cooldowns")
	salary_payments_received = maxi(0, int(config.get_value(source_section, "salary_payments_received", 0)))
	processed_transaction_ids = _dictionary_value(config, source_section, "processed_transaction_ids")
	transaction_sequence = maxi(0, int(config.get_value(source_section, "transaction_sequence", 0)))
	var stored_history: Variant = config.get_value(source_section, "transaction_history", [])
	if stored_history is Array:
		for entry in stored_history:
			if entry is Dictionary:
				transaction_history.append(entry.duplicate(true))
	inventory = _dictionary_value(config, inventory_section, "items")

func save_to_config(config: ConfigFile, section: String, inventory_section: String) -> void:
	config.set_value(section, "money", maxi(0, wallet))
	config.set_value(section, "bank_balance", maxi(0, bank_balance))
	config.set_value(section, "level", maxi(1, level))
	config.set_value(section, "experience", maxi(0, experience))
	config.set_value(section, "character_name", character_name)
	config.set_value(section, "gender", gender)
	config.set_value(section, "equipped_clothes", equipped_clothes)
	config.set_value(section, "hunger", clampf(hunger, 0.0, 100.0))
	config.set_value(section, "thirst", clampf(thirst, 0.0, 100.0))
	config.set_value(section, "health", clampf(health, 0.0, 100.0))
	config.set_value(section, "room_rented", room_rented)
	config.set_value(section, "work_cooldowns", work_cooldowns)
	config.set_value(section, "active_job_id", active_job_id)
	config.set_value(section, "job_experience", maxi(0, job_experience))
	config.set_value(section, "job_rank", maxi(1, job_rank))
	config.set_value(section, "job_service_count", maxi(0, job_service_count))
	config.set_value(section, "job_service_cooldowns", job_service_cooldowns)
	config.set_value(section, "salary_payments_received", maxi(0, salary_payments_received))
	config.set_value(section, "transaction_history", transaction_history)
	config.set_value(section, "processed_transaction_ids", processed_transaction_ids)
	config.set_value(section, "transaction_sequence", maxi(0, transaction_sequence))
	config.set_value(inventory_section, "items", inventory)

func _dictionary_value(config: ConfigFile, section: String, key: String) -> Dictionary:
	var stored: Variant = config.get_value(section, key, {})
	return stored.duplicate(true) if stored is Dictionary else {}
