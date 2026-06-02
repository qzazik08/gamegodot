extends Control

# --- Ссылки на кнопки ---
@export var start_button: Button
@export var exit_button: Button

# Путь к сцене самой игры
@export var game_scene_path: String = "res://main.tscn"

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	# Подключаем сигналы вручную на случай, если они отвязались в редакторе
	if start_button:
		if not start_button.pressed.is_connected(_on_start_pressed):
			start_button.pressed.connect(_on_start_pressed)
		print("Кнопка Старт успешно найдена и подключена!")
	else:
		print("ВНИМАНИЕ: Кнопка Старт НЕ назначена в Инспекторе!")
		
	if exit_button:
		if not exit_button.pressed.is_connected(_on_exit_pressed):
			exit_button.pressed.connect(_on_exit_pressed)

func _on_start_pressed():
	print("Кнопка Старт была НАЖАТА! Пытаюсь загрузить сцену...")
	
	if ResourceLoader.exists(game_scene_path):
		print("Файл сцены найден по пути: ", game_scene_path, ". Перехожу...")
		var error = get_tree().change_scene_to_file(game_scene_path)
		if error != OK:
			print("Ошибка при смене сцены! Код ошибки: ", error)
	else:
		print("КРИТИЧЕСКАЯ ОШИБКА: Сцена игры НЕ существует по пути: ", game_scene_path)

func _on_exit_pressed():
	get_tree().quit()
