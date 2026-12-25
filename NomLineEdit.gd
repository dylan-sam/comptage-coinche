extends LineEdit

const SaisieWeb = preload("res://SaisieWeb.gd")
var saisie_web = SaisieWeb.new()

func _ready():
	call_deferred("_enregistrer_saisie_web")

func _enregistrer_saisie_web():
	if not is_inside_tree():
		return
	# Info.gd restitue les valeurs après l'initialisation des champs enfants.
	var etiquette = get_parent()
	var libelle = etiquette.text
	if str(etiquette.name).begins_with("Joueur"):
		libelle += " · Équipe " + str(etiquette.name).right(str(etiquette.name).length() - 1)
	saisie_web.enregistrer(self, libelle, false, max_length, text, self, "_valider_saisie_web")

func _valider_saisie_web(arguments):
	text = str(arguments[0])

func _exit_tree():
	saisie_web.retirer()

func _input(event):
	if (event is InputEventMouseButton or event is InputEventScreenTouch) and event.pressed:
		if not get_global_rect().has_point(event.position):
			release_focus()
