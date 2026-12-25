extends "res://MenuSaisieWeb.gd"


var popup
var value


# Called when the node enters the scene tree for the first time.
func _ready():
	# On reset la variable globale liée au 2ème joueur
	Globals._2emeJoueur = ["",""]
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
	# On stocke localement le nom du joueur surlequel on a cliqué
	value = popup.get_item_text(ID)
	# Et on change le texte du bouton
	self.text = value
	# On stocke aussi le 2ème joueur dans une variable globale
	if ID == 0:
		Globals._2emeJoueur = ["EquipeA","Joueur1"]
	elif ID == 1:
		Globals._2emeJoueur = ["EquipeA","Joueur2"]
	elif ID == 2:
		Globals._2emeJoueur = ["EquipeB","Joueur1"]
	elif ID == 3:
		Globals._2emeJoueur = ["EquipeB","Joueur2"]
