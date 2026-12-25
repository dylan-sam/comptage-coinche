extends "res://MenuSaisieWeb.gd"


var popup
var value


# Called when the node enters the scene tree for the first time.
func _ready():
	self.text = "Équipe"
	# On reset la variable globale liée à la couleur du contrat
	Globals.equipeContrat = ""
	# On prend le PopupMenu associé à notre bouton
	popup = get_popup()
	# On ajoute les noms des joueurs
	popup.add_item(Globals.Equipes["EquipeA"]["Nom"] + " (A)")
	popup.add_item(Globals.Equipes["EquipeB"]["Nom"] + " (B)")
	# On connecte une fonction qui est émise lorsqu'on clique sur un des items du menu
	popup.connect("id_pressed", self, "_on_item_pressed")
	lier_menu_mobile()


func _on_item_pressed(ID):
	# On change le texte du bouton
	self.text = popup.get_item_text(ID)
	if ID == 0:
	# On stocke aussi la couleur dans une variable globale
		Globals.equipeContrat = "EquipeA"
	elif ID == 1:
		Globals.equipeContrat = "EquipeB"
