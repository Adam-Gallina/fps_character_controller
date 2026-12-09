extends CharacterBody3D
class_name FPSCharacterController

signal interaction_hovered(interaction:InteractionBase)
signal interaction_unhovered(interaction:InteractionBase)

@export_category('Movement')
@export var MoveSpeed = 10
var _disable_movement = false

@export_category('Camera')
@export var CamPivot : Node3D
@export var PlayerPivot : Node3D
func set_cam_pivot(new_pivot : Node3D): CamPivot = new_pivot
@export var CamSpeed = .125
@export var MinPitch = -90.
@export var MaxPitch = 90.
var pitch:
	set(val): CamPivot.rotation.x = val
	get: return CamPivot.rotation.x
var yaw:
	set(val): PlayerPivot.rotation.y = val
	get: return PlayerPivot.rotation.y
var _disable_cam = false
@export var CamMod = 1.

@export var InteractionRaycast : RayCast3D
func set_interaction_raycast(new_raycast : RayCast3D): InteractionRaycast = new_raycast
var _curr_interaction : InteractionBase
@export var InteractionAction : String = 'primary'

func set_input(enable_movement=true, enable_cam=true):
	_disable_movement = not enable_movement
	_disable_cam = not enable_cam


func _process(delta):
	_handle_input(delta)

func _physics_process(delta: float) -> void:
	if not _disable_movement:
		velocity = _handle_movement(delta)
	else:
		velocity = Vector3.ZERO
	move_and_slide()
	apply_floor_snap()


func _handle_movement(_delta):
	var x = Input.get_axis('left', 'right')
	var z = Input.get_axis('forward', 'back')

	var b : Basis = PlayerPivot.transform.basis
	var dir = (b.z * z + b.x * x).normalized() * MoveSpeed

	return dir

func _handle_input(_delta):
	if Input.is_key_pressed(KEY_ESCAPE):
		if Input.is_key_pressed(KEY_SHIFT):
			get_tree().quit()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		

	if _disable_cam: return

	if Input.is_action_just_pressed(InteractionAction):
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	if InteractionRaycast != null:
		if InteractionRaycast.is_colliding():
			var coll = InteractionRaycast.get_collider()
			if coll is InteractionBase:
				if _curr_interaction != null:
					interaction_unhovered.emit(_curr_interaction)
				_curr_interaction = coll
				interaction_hovered.emit(_curr_interaction)
				if Input.is_action_just_pressed(InteractionAction):
					coll.interact()
		elif _curr_interaction != null:
			interaction_unhovered.emit(_curr_interaction)
			_curr_interaction = null




func set_camera(p: float, y: float):
	yaw = y
	if p < MinPitch: p = MinPitch
	elif p > MaxPitch: p = MaxPitch
	pitch = p

func _rotate_camera(dp: float, dy: float):
	yaw -= dy * CamSpeed * CamMod * PI / 180
	var p = pitch * 180 / PI - dp * CamSpeed * CamMod
	if p < MinPitch: p = MinPitch
	elif p > MaxPitch: p = MaxPitch
	pitch = p * PI / 180

func _input(event):
	if event is InputEventMouseMotion and not _disable_cam:
		_rotate_camera(event.relative.y, event.relative.x)
