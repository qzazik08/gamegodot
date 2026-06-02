extends Node3D

# --- Ссылки (Назначь их в Инспекторе справа!) ---
@export_group("Интерфейс")
@export var energy_label: Label
@export var time_label: Label
@export var camera_menu: Control
@export var screamer_ui: TextureRect
@export var springy_screamer_ui: TextureRect 

@export_group("Камеры")
@export var player_cam: Camera3D
@export var cam_1_burger: Camera3D
@export var cam_2_corridor: Camera3D
@export var cam_3_room: Camera3D 
@export var cam_4_kidroom: Camera3D

@export_group("Канжо (Медведь — слева)")
@export var kanjo_mesh: Node3D 
@export var pos_burger: Marker3D
@export var pos_corridor: Marker3D
@export var pos_office: Marker3D

@export_group("Спринги (Все 6 позиций из списка)")
@export var springy_mesh: Node3D 
@export var pos_0_springy: Marker3D      
@export var pos_1_kid_room: Marker3D     
@export var pos_2_corridor: Marker3D     
@export var pos_3_corridor2: Marker3D    
@export var pos_4_corridor3: Marker3D    
@export var pos_5_office: Marker3D       

@export_group("Двери (МОЩНЫЙ ПОДЪЕМ ВВЕРХ)")
@export var door_left_mesh: Node3D
@export var door_right_mesh: Node3D
@export var door_move_distance: float = 90.0 

@export_group("Подсветка дверей (OMNILIGHT3D)")
@export var light_left: OmniLight3D   
@export var light_right: OmniLight3D  

@export_group("Звуки и Атмосфера")
@export var screamer_sound: AudioStreamPlayer 
@export var door_sound: AudioStreamPlayer        
@export var tablet_sound: AudioStreamPlayer      
@export var kanjo_step_sound: AudioStreamPlayer  

@export_group("Настройки обзора (360 Градусов)")
@export var mouse_sensitivity: float = 0.15   # Чувствительность мыши

# --- Внутренние переменные ---
var energy: float = 100.0
var is_left_door_closed: bool = false
var is_right_door_closed: bool = false
var is_tablet_open: bool = false

var kanjo_current_position: int = 0   
var springy_current_position: int = 0 

var is_left_light_on: bool = false
var is_right_light_on: bool = false

var door_left_closed_y: float = 0.0
var door_right_closed_y: float = 0.0

var menu_scene_path = "res://main_menu.tscn"

func _ready():
	if screamer_ui: screamer_ui.visible = false
	if springy_screamer_ui: springy_screamer_ui.visible = false
	if camera_menu: camera_menu.visible = false
	if light_left: light_left.visible = false
	if light_right: light_right.visible = false
	
	# Фиксируем мышь в центре экрана
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED) 
	
	if door_left_mesh:
		door_left_closed_y = door_left_mesh.position.y
	if door_right_mesh:
		door_right_closed_y = door_right_mesh.position.y
		
	if door_left_mesh: door_left_mesh.position.y = door_left_closed_y + door_move_distance
	if door_right_mesh: door_right_mesh.position.y = door_right_closed_y + door_move_distance
	
	if player_cam:
		switch_camera(player_cam)
	
	if has_node("WinTimer"):
		$WinTimer.start()

func _process(delta):
	if energy > 0:
		var drain = 0.05 
		if is_tablet_open: drain += 0.2
		if is_left_door_closed or is_right_door_closed: drain += 0.4
		if is_left_light_on or is_right_light_on: drain += 0.15 
		
		energy -= drain * delta
		if energy_label: 
			energy_label.text = "Заряд: " + str(int(energy)) + "%"
	else:
		_handle_blackout()

	if has_node("WinTimer") and time_label:
		_update_time_display()

func _update_time_display():
	var p = $WinTimer.time_left / $WinTimer.wait_time
	if p > 0.83: time_label.text = "12 AM"
	elif p > 0.66: time_label.text = "1 AM"
	elif p > 0.5: time_label.text = "2 AM"
	elif p > 0.33: time_label.text = "3 AM"
	elif p > 0.16: time_label.text = "4 AM"
	else: time_label.text = "5 AM"

# --- ОБНОВЛЕННЫЙ ОБЗОР НА 360 ГРАДУСОВ ---
func _input(event):
	# Если двигаем мышь, планшет закрыт и есть энергия
	if event is InputEventMouseMotion and not is_tablet_open and energy > 0:
		if player_cam and player_cam.current:
			# Прямо прибавляем движение мыши к текущему углу камеры по оси Y (влево/вправо)
			# Никаких ограничений (clamp) нет — крутимся бесконечно
			player_cam.rotate_y(deg_to_rad(-event.relative.x * mouse_sensitivity))

	# Обработка остальных клавиш
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_TAB: toggle_tablet()
		if event.keycode == KEY_Q: toggle_left_door()
		if event.keycode == KEY_E: toggle_right_door()
		
		if not is_tablet_open and energy > 0:
			if event.keycode == KEY_F:
				is_left_light_on = !is_left_light_on
				if light_left: light_left.visible = is_left_light_on
			if event.keycode == KEY_G:
				is_right_light_on = !is_right_light_on
				if light_right: light_right.visible = is_right_light_on

func toggle_tablet():
	if energy <= 0: return
	is_left_light_on = false
	is_right_light_on = false
	if light_left: light_left.visible = false
	if light_right: light_right.visible = false
	
	is_tablet_open = !is_tablet_open
	if camera_menu: camera_menu.visible = is_tablet_open
	if tablet_sound: tablet_sound.play()
	
	if is_tablet_open:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE) 
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED) 
		switch_camera(player_cam)

func switch_camera(c):
	if not c: return
	var cams = [player_cam, cam_1_burger, cam_2_corridor, cam_3_room, cam_4_kidroom]
	for cam in cams:
		if cam: cam.current = false
	c.current = true
	if tablet_sound and is_tablet_open: tablet_sound.play()

func _on_button_cam_1_pressed(): switch_camera(cam_1_burger)
func _on_button_cam_2_pressed(): switch_camera(cam_2_corridor)
func _on_button_cam_3_pressed(): switch_camera(cam_3_room)
func _on_button_cam_4_pressed(): switch_camera(cam_4_kidroom)

# --- УПРАВЛЕНИЕ ДВЕРЯМИ ---
func toggle_left_door():
	if energy <= 0: return
	is_left_door_closed = !is_left_door_closed
	if door_sound: door_sound.play()
	if door_left_mesh:
		var target_y = door_left_closed_y if is_left_door_closed else (door_left_closed_y + door_move_distance)
		door_left_mesh.position.y = target_y

func toggle_right_door():
	if energy <= 0: return
	is_right_door_closed = !is_right_door_closed
	if door_sound: door_sound.play()
	if door_right_mesh:
		var target_y = door_right_closed_y if is_right_door_closed else (door_right_closed_y + door_move_distance)
		door_right_mesh.position.y = target_y

# --- ТАЙМЕРЫ ИИ ---
func _on_timer_timeout():
	_process_kanjo_ai()
	_process_springy_ai()

func _process_kanjo_ai():
	var old_pos = kanjo_current_position
	if kanjo_current_position == 2:
		if is_left_door_closed:
			kanjo_current_position = randi_range(0, 1)
			_update_kanjo_pos()
			if kanjo_step_sound: kanjo_step_sound.play()
		else:
			_trigger_screamer(false) 
		return
	
	kanjo_current_position = clampi(kanjo_current_position + randi_range(-1, 1), 0, 2)
	_update_kanjo_pos()
	if old_pos != kanjo_current_position and kanjo_step_sound:
		kanjo_step_sound.play()

func _update_kanjo_pos():
	var target = pos_burger
	match kanjo_current_position:
		0: target = pos_burger
		1: target = target 
		2: target = pos_office
	if kanjo_mesh and target:
		kanjo_mesh.global_position = target.global_position

func _process_springy_ai():
	var old_pos = springy_current_position
	if springy_current_position == 5:
		if is_right_door_closed:
			springy_current_position = randi_range(0, 2)
			_update_springy_pos()
			if kanjo_step_sound: kanjo_step_sound.play()
		else:
			_trigger_screamer(true) 
		return
	
	var move_roll = randi_range(0, 4)
	if move_roll >= 3: 
		springy_current_position = clampi(springy_current_position + randi_range(1, 2), 0, 5)
	else: 
		springy_current_position = clampi(springy_current_position + randi_range(-1, 0), 0, 5)
		
	_update_springy_pos()
	if old_pos != springy_current_position and kanjo_step_sound:
		kanjo_step_sound.play()

func _update_springy_pos():
	var target = pos_0_springy
	match springy_current_position:
		0: target = pos_0_springy
		1: target = pos_1_kid_room
		2: target = pos_2_corridor
		3: target = pos_3_corridor2
		4: target = pos_4_corridor3
		5: target = pos_5_office
	if springy_mesh and target:
		springy_mesh.global_position = target.global_position

func _trigger_screamer(is_springy: bool):
	set_process(false)
	set_process_input(false)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE) 
	if is_springy:
		if springy_screamer_ui: springy_screamer_ui.visible = true
	else:
		if screamer_ui: screamer_ui.visible = true
	if screamer_sound: screamer_sound.play()
	await get_tree().create_timer(1.5).timeout
	if ResourceLoader.exists(menu_scene_path):
		get_tree().change_scene_to_file(menu_scene_path)

func _handle_blackout():
	is_left_door_closed = false
	is_right_door_closed = false
	is_left_light_on = false
	is_right_light_on = false
	if is_tablet_open: toggle_tablet()
	if light_left: light_left.visible = false
	if light_right: light_right.visible = false
	if door_sound: door_sound.play()
	if door_left_mesh: door_left_mesh.position.y = door_left_closed_y + door_move_distance
	if door_right_mesh: door_right_mesh.position.y = door_right_closed_y + door_move_distance

func _on_win_timer_timeout():
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	if ResourceLoader.exists(menu_scene_path):
		get_tree().change_scene_to_file(menu_scene_path)
