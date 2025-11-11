extends Node

const SAVE_PATH = "user://mushroom_save.dat"

func _ready():
	load_game()

func save_game() -> void:
	var save_data = {
		"unlocked_mushrooms": MushroomRegistry.unlocked_mushrooms,
		"custom_names": MushroomRegistry.custom_names,
		"care_stats": MushroomRegistry.care_stats,
		"money": GameData.money,
		"objects": GameData.objects_amount,
		"max_level": GameData.max_level,
		"stocks_mushrooms": StoreManager.stocks_mushrooms
	}
	
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_data))
		file.close()
		print("Juego guardado exitosamente")
	else:
		print("Error al guardar el juego")

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		MushroomRegistry.unlocked_mushrooms = [0]
		MushroomRegistry.custom_names = {}
		MushroomRegistry.care_stats = {}
		GameData.money = 200
		GameData.objects_amount = {
			"bags": 0,
			"headphones": 0,
			"pots": 0,
			"sponges": 0
		}
		GameData.selected_level = 1
		GameData.max_level = 1
		StoreManager.stocks_mushrooms = [6, 6, 6, 6]
		print("No se encontró archivo de guardado, usando valores por defecto")
		return
	
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var json_string = file.get_as_text()
		file.close()
		
		var json = JSON.new()
		if json.parse(json_string) == OK:
			var data = json.data
			
			# IMPORTANTE: Convertir explícitamente a Array sin tipo
			var loaded_mushrooms = data.get("unlocked_mushrooms", [2, 26, 13, 18])
			MushroomRegistry.unlocked_mushrooms = []
			for mushroom_id in loaded_mushrooms:
				MushroomRegistry.unlocked_mushrooms.append(int(mushroom_id))
			
			MushroomRegistry.custom_names = data.get("custom_names", {})
			MushroomRegistry.care_stats = data.get("care_stats", {})
			GameData.money = data.get("money", 0)
			GameData.objects_amount = data.get("objects", {
				"bags": 0,
				"headphones": 0,
				"pots": 0,
				"sponges": 0
			})
			GameData.selected_level = data.get("max_level", 1)
			GameData.max_level = GameData.selected_level
			StoreManager.stocks_mushrooms = data.get("stocks_mushrooms")
			
			print("Juego cargado exitosamente")
			print("Hongos desbloqueados: ", MushroomRegistry.unlocked_mushrooms)
		else:
			print("Error al parsear JSON del guardado")
	else:
		print("Error al abrir archivo de guardado")

func delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
		print("Guardado eliminado")
		
		# Restaurar valores por defecto
		MushroomRegistry.unlocked_mushrooms = [0]
		MushroomRegistry.custom_names = {}
		MushroomRegistry.care_stats = {}
		GameData.money = 200
		GameData.objects_amount = {
			"bags": 0,
			"headphones": 0,
			"pots": 0,
			"sponges": 0
		}
		GameData.selected_level = 1
		GameData.max_level = 1
		StoreManager.stocks_mushrooms = [6, 6, 6, 6]
