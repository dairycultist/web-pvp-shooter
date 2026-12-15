extends Button

func _ready() -> void:
	pressed.connect(_on_pressed)

func _on_pressed():
	get_parent().get_parent().get_parent().get_parent().visible = false
