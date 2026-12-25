extends HBoxContainer


# Declare member variables here. Examples:
onready var LabelA = $PanelEquipeA/EquipeA
onready var LabelB = $PanelEquipeB/EquipeB
# Nombre de px pour x lettres. De 45 px à 25 px.
var px = {"0":"45","1":"45","2":"45","3":"45","4":"45","5":"45","6":"45","7":"40","8":"35","9":"30","10":"25"}


# Called when the node enters the scene tree for the first time.
func _ready():
	# Noms par défaut
	LabelA.text = "Équipe A"
	LabelB.text = "Équipe B"
	# Noms inscrits par l'utilisateur
	var nomA = Globals.Equipes["EquipeA"]["Nom"]
	var nomB = Globals.Equipes["EquipeB"]["Nom"]
	# On change la taille de la police selon la longueur des noms
	if nomA.strip_edges(true, true) != "":
		$PanelEquipeA/EquipeA.add_font_override("font", load("res://Police/NotoSans_" + px[str(nomA.length())]+ "px.tres"))
		LabelA.text = nomA
	if nomB.strip_edges(true, true) != "":
		$PanelEquipeB/EquipeB.add_font_override("font", load("res://Police/NotoSans_" + px[str(nomB.length())]+ "px.tres"))
		LabelB.text = nomB
