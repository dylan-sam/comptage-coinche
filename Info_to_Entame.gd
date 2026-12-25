extends Button


# Called when the node enters the scene tree for the first time.
func _ready():
	pass 


# Lorsqu'on clique sur le bouton "Suivant", le bouton émet un signal
# qui lance la fonction _on_sauvegarderNoms de la scène "Info"
func _on_Suivant_pressed():
	Globals.emit_signal("sauvegarderNoms")
	# Changement de scène
	get_tree().change_scene("res://Entame.tscn")





#func _on_Suivant_gui_input(event):
#	if (event is InputEventMouseButton or event is InputEventScreenTouch):
#		if event.pressed:
#			Globals.emit_signal("sauvegarderNoms")
#			# Changement de scène
#			get_tree().change_scene("res://Entame.tscn")
