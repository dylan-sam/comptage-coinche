extends Button

const Regles = preload("res://ReglesCoinche.gd")

func _on_Confirmer_pressed():
	# Quatre passes annulent la donne et n'exigent aucun choix de contrat.
	if Globals._3xPasse:
		Globals.emit_signal("contratSaisi")
		return

	var valeur = Regles.valeur_contrat(Globals.montantContrat)
	if valeur == 0 or Globals.couleurContrat.empty() or Globals.equipeContrat.empty():
		$"../Erreur".text = "Choisissez le montant, l’atout et l’équipe."
		return
	if valeur == Regles.GENERALE and (Globals.coincheContrat or Globals.surcoincheContrat):
		$"../Erreur".text = "Il est interdit de coincher une générale."
		return
	# Surcoincher implique une coinche préalable. Le résultat n'est compté
	# qu'une fois, avec le multiplicateur x4 calculé dans la scène Score.
	Globals.coincheContrat = Globals.coincheContrat or Globals.surcoincheContrat
	Globals.emit_signal("contratSaisi")
