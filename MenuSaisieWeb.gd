extends MenuButton

const SaisieWeb = preload("res://SaisieWeb.gd")
var saisie_web = SaisieWeb.new()

func lier_menu_mobile():
	# Le formulaire contrat est repositionné après l'ajout de ses enfants.
	call_deferred("_enregistrer_menu_mobile")

func _enregistrer_menu_mobile():
	if is_inside_tree():
		saisie_web.enregistrer_menu(self)

func _exit_tree():
	saisie_web.retirer()
