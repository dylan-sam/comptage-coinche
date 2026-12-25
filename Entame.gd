extends "res://MenuSaisieWeb.gd"


var popup


# Called when the node enters the scene tree for the first time.
func _ready():
	# On reset la variable globale liée à l'entame
	Globals.entame = ["",""]
	# On prend le PopupMenu associé à notre bouton
	popup = get_popup()
	# On ajoute les noms des joueurs
	popup.add_item(Globals.Equipes["EquipeA"]["Joueur1"] + " (A1)")
	popup.add_item(Globals.Equipes["EquipeA"]["Joueur2"] + " (A2)")
	popup.add_item(Globals.Equipes["EquipeB"]["Joueur1"] + " (B1)")
	popup.add_item(Globals.Equipes["EquipeB"]["Joueur2"] + " (B2)")
	# On connecte une fonction qui est émise lorsqu'on clique sur un des items du menu
	popup.connect("id_pressed", self, "_on_item_pressed")
	lier_menu_mobile()


func _on_item_pressed(ID):
	# On change le texte du bouton
	self.text = popup.get_item_text(ID)
	# On stocke aussi l'entame dans une variable globale
	if ID == 0:
		Globals.entame = ["EquipeA","Joueur1"]
	elif ID == 1:
		Globals.entame = ["EquipeA","Joueur2"]
	elif ID == 2:
		Globals.entame = ["EquipeB","Joueur1"]
	elif ID == 3:
		Globals.entame = ["EquipeB","Joueur2"]

