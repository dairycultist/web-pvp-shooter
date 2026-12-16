extends CharacterBody3D

const SPEED = 8.0
const ACCELERATION = 15.0
const JUMP_VELOCITY = 6.0
const MOUSE_SENSITIVITY = 0.003

## this is just exposed so it can be synchronized across the network for animation
@export var input_dir: Vector2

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
	
	# animation
	$Model/AnimationTree.set("parameters/JumpFac/blend_amount", lerp($Model/AnimationTree.get("parameters/JumpFac/blend_amount"), 0.0 if $AnimationGroundingRay.is_colliding() else 1.0, 16.0 * delta))
	$Model/AnimationTree.set("parameters/Run2D/blend_position", lerp($Model/AnimationTree.get("parameters/Run2D/blend_position"), input_dir, 10.0 * delta))
	
	if not is_local:
		return
	
	velocity += get_gravity() * delta

	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:

		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = JUMP_VELOCITY

		input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	
	else:
		input_dir = Vector2.ZERO
	
	if input_dir or is_on_floor():
		
		var move := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized() * SPEED
		
		velocity.x = lerp(velocity.x, move.x, ACCELERATION * delta)
		velocity.z = lerp(velocity.z, move.z, ACCELERATION * delta)

	move_and_slide()

func _input(event: InputEvent) -> void:
	
	if not is_local:
		return
	
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		$Camera.rotation.x = clamp($Camera.rotation.x - event.screen_relative.y * MOUSE_SENSITIVITY, -PI/2, PI/2)
		global_rotation.y -= event.screen_relative.x * MOUSE_SENSITIVITY
