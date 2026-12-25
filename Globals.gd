extends Node


signal sauvegarderNoms
signal contratSaisi
signal scoreSaisi(equipe, score)

# Noms des équipes/joueurs
var Equipes = {"EquipeA":{"Nom":"","Joueur1":"","Joueur2":"","Score":0}, "EquipeB":{"Nom":"","Joueur1":"","Joueur2":"","Score":0}}
var entame
var _2emeJoueur
var montantContrat
var couleurContrat
var equipeContrat
var coincheContrat
var surcoincheContrat
var _3xPasse

# Called when the node enters the scene tree for the first time.
func _ready():
	pass
	
func prochaineEntame():
	var _3emeJoueur = [entame[0],""]
	if entame[1] == "Joueur1":
		_3emeJoueur[1] = "Joueur2"
	else:
		_3emeJoueur[1] = "Joueur1"
	entame = _2emeJoueur.duplicate()
	_2emeJoueur = _3emeJoueur.duplicate()
	
func ancienneEntame():
	var _4emeJoueur = [_2emeJoueur[0],""]
	if _2emeJoueur[1] == "Joueur1":
		_4emeJoueur[1] = "Joueur2"
	else:
		_4emeJoueur[1] = "Joueur1"
	_2emeJoueur = entame.duplicate()
	entame = _4emeJoueur.duplicate()

