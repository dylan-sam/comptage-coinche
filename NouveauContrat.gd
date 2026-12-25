extends Button

const SAISIE_CONTRAT = preload("res://Contrat.tscn")

var formulaire: Node

func _ready():
	Globals.connect("contratSaisi", self, "fermer_formulaire")

func _on_NouveauContrat_pressed():
	if is_instance_valid(formulaire):
		return
	disabled = true
	formulaire = SAISIE_CONTRAT.instance()
	add_child(formulaire)
	formulaire.global_position = Vector2.ZERO

func fermer_formulaire():
	if not is_instance_valid(formulaire):
		return
	remove_child(formulaire)
	formulaire.queue_free()
	formulaire = null
	disabled = false
