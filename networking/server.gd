extends Node
class_name Server

func _enter_tree() -> void:
	Network.connect_to_server_signal(
		_on_peer_connected,
		_on_peer_disconnected
	)

func _on_peer_connected(id: int):
	
	# spawn the player
	var player: Node3D = load("res://networking/player/player.tscn").instantiate()
	
	player.name = "Player" + str(id)
	
	$Players.add_child(player, true)

func _on_peer_disconnected(id: int):
	
	# despawn the player
	$Players.get_node("Player" + str(id)).queue_free()
