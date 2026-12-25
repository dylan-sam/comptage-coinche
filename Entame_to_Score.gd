extends Button

func _on_Suivant_pressed():
	# Le formulaire exige deux joueurs successifs d'équipes opposées.
	if Globals.entame[0].empty() or Globals._2emeJoueur[0].empty():
		$"../Erreur".text = "Sélectionnez les deux joueurs."
		return
	if Globals.entame[0] == Globals._2emeJoueur[0]:
		$"../Erreur".text = "Choisissez deux joueurs d’équipes opposées."
		return
	if get_tree().change_scene("res://Score.tscn") != OK:
		$"../Erreur".text = "Impossible d’ouvrir la feuille de marque."
