@tool
extends EditorPlugin

var _default_key_actions : Dictionary = {
	'forward': KEY_W,
	'back': KEY_S,
	'left': KEY_A,
	'right': KEY_D,
}
var _default_mouse_actions : Dictionary = {
	'primary': MOUSE_BUTTON_LEFT,
	'secondary': MOUSE_BUTTON_RIGHT,
}

func _enable_plugin() -> void:
	# Add autoloads here.
	pass


func _disable_plugin() -> void:
	# Remove autoloads here.
	pass


func _enter_tree() -> void:
	var edited_action = false
	for action in _default_key_actions.keys():
		if _insert_key_action(action, _default_key_actions[action]): 
			edited_action = true
	for action in _default_mouse_actions.keys():
		if _insert_mouse_action(action, _default_mouse_actions[action]): 
			edited_action = true

	if edited_action:	
		ProjectSettings.save()

		var menu = _create_restart_popup()
		EditorInterface.popup_dialog_centered(menu)


func _exit_tree() -> void:
	# Clean-up of the plugin goes here.

	# Don't need to remove keybinds, we don't know if the user is referencing them elsewhere
	pass


func _key_exists(action:String) -> bool:
	return ProjectSettings.get_setting('input/' + action) != null

func _insert_key_action(action:String, key:Key) -> bool:
	if _key_exists(action): return false

	# Create the input events
	var event_key = InputEventKey.new()
	event_key.physical_keycode = key

	# Create the input dictionary
	var input = {
		"deadzone": 0.2,
		"events": [
			event_key
		]
	}

	# Set the input/<name_of_your_input_action> in the project settings
	ProjectSettings.set_setting('input/' + action, input)

	return true

func _insert_mouse_action(action:String, key:Key) -> bool:
	if _key_exists(action): return false

	# Create the input events
	var event_key = InputEventMouseButton.new()
	event_key.button_index = key

	# Create the input dictionary
	var input = {
		"deadzone": 0.2,
		"events": [
			event_key,
		]
	}

	# Set the input/<name_of_your_input_action> in the project settings
	ProjectSettings.set_setting('input/' + action, input)

	return true

#func _insert_controller_action():
	#var event_joypad = InputEventJoypadButton.new()
	#event_joypad.button_index = JOY_BUTTON_X


func _create_restart_popup():
	var warning = preload('res://addons/fpscharactercontroller/editor_restart_popup.tscn')
	var menu = warning.instantiate()
	menu.close_requested.connect(menu.queue_free)

	var restart_btn = menu.get_node('MarginContainer/VBoxContainer/HBoxContainer/SaveButton')
	restart_btn.pressed.connect(_on_restart_pressed)
	restart_btn.pressed.connect(menu.queue_free)
	var close_btn = menu.get_node('MarginContainer/VBoxContainer/HBoxContainer/CloseButton')
	close_btn.pressed.connect(menu.queue_free)

	return menu
	

func _on_restart_pressed():
	EditorInterface.restart_editor(true)