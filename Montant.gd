extends "res://MenuSaisieWeb.gd"


var popup


# Called when the node enters the scene tree for the first time.
func _ready():
	self.text = "Montant"
	# On reset la variable globale liée au montant du contrat
	Globals.montantContrat = ""
	# On prend le PopupMenu associé à notre bouton
	popup = get_popup()
	# On ajoute les noms des joueurs
	for i in range(60,160,10):
		popup.add_item(str(i))
	popup.add_item("Match")
	popup.add_item("Générale")
	# On connecte une fonction qui est émise lorsqu'on clique sur un des items du menu
	popup.connect("id_pressed", self, "_on_item_pressed")
	lier_menu_mobile()

	
func _on_item_pressed(ID):
	# On change le texte du bouton
	self.text = popup.get_item_text(ID)
	# On stocke aussi le montant dans une variable globale
	Globals.montantContrat = self.text
