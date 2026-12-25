extends SpinBox


# LineEdit object inside the spinbox, on which we will act
onready var lineEditObject = self.get_line_edit()

# Called when the node enters the scene tree for the first time.
func _ready():
	lineEditObject.add_font_override("font", load("res://Police/NotoSans_60px.tres"))



# This function checks if the mouse is in the object
func _is_cursor_in(pos:Vector2):
	var rect=get_global_rect()
	return (pos.x>=rect.position.x and pos.y>=rect.position.y and pos.x<rect.end.x and pos.y<rect.end.y)

# When a click is detected and it is outside the object, we release focus
func _input(event):
	if (event is InputEventMouseButton or event is InputEventScreenTouch):
		if event.pressed:
			if not _is_cursor_in(event.position):
				lineEditObject.release_focus()


