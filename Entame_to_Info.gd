extends Button

# Called when the node enters the scene tree for the first time.
func _ready():
	pass 


func _on_Retour_pressed():
	# Changement de scène
	get_tree().change_scene("res://Info.tscn")
