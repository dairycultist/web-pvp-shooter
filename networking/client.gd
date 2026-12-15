extends Node
class_name Client

var local_username: String
var _connected := false

func _enter_tree() -> void:
	Network.connect_to_client_signal(
		_on_peer_connected,
		_on_peer_disconnected,
		_on_connected_to_server,
		_on_connection_failed,
		_on_server_disconnected
	)

func _process(_delta: float) -> void:
	
	if not _connected:
		return
	
	if Input.is_action_just_pressed("escape"):
		if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			$EscapeMenu.visible = false
			$Chat/ChatEntry.release_focus()
		else:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			$EscapeMenu.visible = true
			$Chat/ChatEntry.grab_focus()

func _on_peer_connected(id: int):
	
	# send our username to the newly connected user
	$Chat.register_id_to_username.rpc_id(id, multiplayer.get_unique_id(), local_username)

func _on_peer_disconnected(id: int):
	$Chat.deregister_id(id)

func _on_connected_to_server():
	_connected = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	$Chat.visible = true
	$AwaitingServerMenu.queue_free()

func _on_connection_failed():
	Network.leave_server("Server did not respond.")

func _on_server_disconnected():
	Network.leave_server("Server shut down by itself.")
