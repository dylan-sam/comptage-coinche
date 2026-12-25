extends Node2D



# Called when the node enters the scene tree for the first time.
func _ready():
	# Lorsqu'on clique sur le bouton "Suivant", le bouton émet un signal
	# qui lance la fonction _on_sauvegarderNoms
	Globals.connect("sauvegarderNoms", self, "_on_sauvegarderNoms")
	recupererNoms()
	

# Cette fonction récupère les noms des équipes/joueurs, stockés dans des variables globales,
# en cas de retour sur cette page
func recupererNoms():
	$EquipeA/Nom.text = Globals.Equipes["EquipeA"]["Nom"]
	$Joueur1A/Nom.text = Globals.Equipes["EquipeA"]["Joueur1"]
	$Joueur2A/Nom.text = Globals.Equipes["EquipeA"]["Joueur2"]
	$EquipeB/Nom.text = Globals.Equipes["EquipeB"]["Nom"]
	$Joueur1B/Nom.text = Globals.Equipes["EquipeB"]["Joueur1"]
	$Joueur2B/Nom.text = Globals.Equipes["EquipeB"]["Joueur2"]  


# Lorsqu'on clique sur "Suivant", on sauvegarde les noms des équipes/joueurs dans 
# des variables globales
func _on_sauvegarderNoms():
	Globals.Equipes["EquipeA"]["Nom"] = $EquipeA/Nom.text
	Globals.Equipes["EquipeA"]["Joueur1"] = $Joueur1A/Nom.text
	Globals.Equipes["EquipeA"]["Joueur2"] = $Joueur2A/Nom.text
	Globals.Equipes["EquipeB"]["Nom"] = $EquipeB/Nom.text
	Globals.Equipes["EquipeB"]["Joueur1"] = $Joueur1B/Nom.text
	Globals.Equipes["EquipeB"]["Joueur2"] = $Joueur2B/Nom.text

