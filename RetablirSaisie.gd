extends TextureButton

var texture
signal clicked(instance)


# Called when the node enters the scene tree for the first time.
func _ready():
	texture = load("res://UndoButton/redo.png")
	texture_normal = texture


# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta):
#	pass


func _on_Retablir_gui_input(event):
	if is_visible():
		if event is InputEventMouseButton:
			if event.pressed:
				modulate = Color.white * 0.7
			else:
				_on_Retablir_mouse_entered()
				emit_signal("clicked", self)



func _on_Retablir_mouse_entered():
	modulate = Color.white * 0.9


func _on_Retablir_mouse_exited():
	modulate = Color.white
