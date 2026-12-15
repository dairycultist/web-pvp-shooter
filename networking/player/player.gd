extends CharacterBody3D

const SPEED = 5.0
const ACCELERATION = 10.0
const JUMP_VELOCITY = 4.5
const MOUSE_SENSITIVITY = 0.003

var is_local: bool

func _enter_tree() -> void:
	
	# identify who this player belongs to
	var player_id := name.substr("Player".length()).to_int()
	
	# give the correct player authority
	set_multiplayer_authority(player_id)
	
	# if player is on the server, make it invisible + uninteractable
	# as to not mess with the local client
	if multiplayer.is_server():
		visible = false
		collision_layer = 0
		collision_mask = 0
		return
	
	# identify if this is the local player
	is_local = player_id == multiplayer.get_unique_id()
	
	if is_local:
		$Camera.make_current()
		$Model.visible = false
		$Username.visible = false
		
		# get our username from the parent's parent, which is the Client node
		$Username.text = get_parent().get_parent().local_username

func _physics_process(delta: float) -> void:
	
	var head_bone_idx: int = $Model/root/Skeleton3D.find_bone("head")
	$Model/root/Skeleton3D.set_bone_pose_rotation(head_bone_idx, Quaternion.from_euler(Vector3(0.0, 0.0, $Camera.rotation.x)))
	
	if not is_local:
		return
	
	velocity += get_gravity() * delta

	var input_dir := Vector2.ZERO

	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:

		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = JUMP_VELOCITY

		input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	velocity.x = lerp(velocity.x, direction.x * SPEED, ACCELERATION * delta)
	velocity.z = lerp(velocity.z, direction.z * SPEED, ACCELERATION * delta)

	move_and_slide()
	
	# animation
	if not is_on_floor():
		$Model/AnimationPlayer.play("Jump", 0.15)
	elif input_dir:
		$Model/AnimationPlayer.play("Run", 0.3)
	else:
		$Model/AnimationPlayer.play("Idle", 0.3)

func _input(event: InputEvent) -> void:
	
	if not is_local:
		return
	
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		$Camera.rotation.x = clamp($Camera.rotation.x - event.screen_relative.y * MOUSE_SENSITIVITY, -PI/2, PI/2)
		global_rotation.y -= event.screen_relative.x * MOUSE_SENSITIVITY
