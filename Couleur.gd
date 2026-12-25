extends "res://MenuSaisieWeb.gd"


var popup


# Called when the node enters the scene tree for the first time.
func _ready():
	self.text = "Couleur"
	# On reset la variable globale liée à la couleur du contrat
	Globals.couleurContrat = ""
	# On prend le PopupMenu associé à notre bouton
	popup = get_popup()
	# On ajoute les noms des joueurs
	popup.add_item("Cœur")
	popup.add_item("Pique")
	popup.add_item("Carreau")
	popup.add_item("Trèfle")
	# On connecte une fonction qui est émise lorsqu'on clique sur un des items du menu
	popup.connect("id_pressed", self, "_on_item_pressed")
	lier_menu_mobile()


func _on_item_pressed(ID):
	# On change le texte du bouton
	self.text = popup.get_item_text(ID)
	# On stocke aussi la couleur dans une variable globale
	Globals.couleurContrat = self.text
