extends Reference
## Barème de la Coinche du tournoi (jeu de jass, 36 cartes).

const TOTAL_PLIS = 157
const OBJECTIF = 2000
const MATCH = 250
const GENERALE = 500

static func valeur_contrat(libelle):
	if libelle == "Match":
		return MATCH
	if libelle == "Générale":
		return GENERALE
	if str(libelle).is_valid_integer():
		var valeur = int(libelle)
		if valeur >= 60 and valeur <= 150 and valeur % 10 == 0:
			return valeur
	return 0

static func arrondir(points):
	# Arrondi commercial : 5 s'arrondit à la dizaine supérieure.
	return points + 5 - (points + 5) % 10

static func donne(contrat, points_declarante, issue):
	# Les deux valeurs sont dans l'ordre déclarante/défense, indépendamment
	# de l'équipe qui a compté les cartes sur la table.
	var valeur = contrat["valeur"]
	var multiplicateur = contrat["multiplicateur"]
	if issue == "échec":
		return [0, valeur * multiplicateur + 160]
	if issue == "points" and points_declarante < valeur:
		return [0, valeur * multiplicateur + 160]
	if multiplicateur > 1:
		return [valeur * multiplicateur + 160, 0]
	if issue == "match":
		return [valeur + MATCH, 0]
	if issue == "générale":
		return [valeur + GENERALE, 0]
	return [arrondir(valeur + points_declarante), arrondir(TOTAL_PLIS - points_declarante)]

static func equipe_gagnante(totaux, declarante):
	if totaux[0] >= OBJECTIF and totaux[1] >= OBJECTIF:
		return declarante
	if totaux[0] >= OBJECTIF:
		return 0
	if totaux[1] >= OBJECTIF:
		return 1
	return -1
