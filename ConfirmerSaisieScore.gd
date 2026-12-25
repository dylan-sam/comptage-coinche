extends Button

var equipe = "" setget choisir_equipe

func choisir_equipe(identifiant):
	# Le même formulaire sert aux deux boutons. Le titre garde le nom de
	# l'équipe visible pendant la saisie de ses points de plis.
	equipe = identifiant
	var nom = Globals.Equipes[equipe]["Nom"].strip_edges()
	if nom.empty():
		nom = "Équipe A" if equipe == "EquipeA" else "Équipe B"
	$"../AjoutezDesPoints".text = "Points · " + nom

func _on_Ajouter_pressed():
	Globals.emit_signal("scoreSaisi", equipe, int($"../BoxPoints".value))
