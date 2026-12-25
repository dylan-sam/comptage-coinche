extends Node2D

const Regles = preload("res://ReglesCoinche.gd")
const SaisieWeb = preload("res://SaisieWeb.gd")
const EQUIPES = ["EquipeA", "EquipeB"]
const ATOUTS = {"Trèfle": "♣", "Cœur": "♥", "Pique": "♠", "Carreau": "♦"}

onready var tableau = $Tableau/ScrollContainer/Scores
onready var ligne_exemple = tableau.get_node("LigneExemple")

# Chaque modification est une opération réversible : ouverture du contrat,
# résultat, ou donne nulle. Les nœuds servent uniquement à afficher l'état.
var historique = []
var operations_annulees = []
var lignes = []
var totaux = [0, 0]
var contrat = {}
var gagnante = -1
var bouton_rejouer: Button
var resultat: Label
var saisie_mobile_a = SaisieWeb.new()
var saisie_mobile_b = SaisieWeb.new()

func _ready():
	Globals.connect("contratSaisi", self, "_on_contratSaisi")
	Globals.connect("scoreSaisi", self, "_on_scoreSaisi")
	Globals.Equipes["EquipeA"]["Score"] = 0
	Globals.Equipes["EquipeB"]["Score"] = 0
	installer_fin_partie()
	# La couleur aide à repérer le bouton de la défense ou de l'équipe
	# déclarante. Les lettres A et B identifient aussi les deux boutons.
	var style_b = $SaisirScoreB.get_stylebox("normal").duplicate()
	style_b.bg_color = Color("#f7b4c1")
	$SaisirScoreB.add_stylebox_override("normal", style_b)
	actualiser_commandes()

func _on_contratSaisi():
	if not contrat.empty() or gagnante != -1:
		return
	var entree = {
		"entame": Globals.entame.duplicate(),
		"suivant": Globals._2emeJoueur.duplicate(),
		"passe": Globals._3xPasse,
		"libelle": Globals.montantContrat,
		"valeur": Regles.valeur_contrat(Globals.montantContrat),
		"couleur": Globals.couleurContrat,
		"equipe": EQUIPES.find(Globals.equipeContrat),
		"multiplicateur": 4 if Globals.surcoincheContrat else (2 if Globals.coincheContrat else 1)
	}
	if entree.passe:
		ajouter_operation({"type": "passe", "contrat": entree})
	elif entree.valeur and entree.equipe != -1 and ATOUTS.has(entree.couleur):
		ajouter_operation({"type": "contrat", "contrat": entree})

func _on_scoreSaisi(equipe, points):
	if contrat.empty() or contrat.valeur >= Regles.MATCH or not EQUIPES.has(equipe):
		return
	if typeof(points) != TYPE_INT or points < 0 or points > Regles.TOTAL_PLIS:
		return
	var points_declarante = points if EQUIPES[contrat.equipe] == equipe else Regles.TOTAL_PLIS - points
	terminer_donne("points", points_declarante)

func _on_Match_pressed():
	if not contrat.empty() and contrat.valeur != Regles.GENERALE:
		terminer_donne("match")

func _on_Generale_pressed():
	# Si le contrat est une générale, seul le joueur qui l'a déclarée
	# peut la réussir. Le marqueur vérifie le joueur à la table.
	if not contrat.empty():
		terminer_donne("générale")

func _on_Echec_pressed():
	if not contrat.empty():
		terminer_donne("échec")

func terminer_donne(issue, points_declarante = 0):
	var gains = placer_gains(Regles.donne(contrat, points_declarante, issue))
	var nouveaux = [totaux[0] + gains[0], totaux[1] + gains[1]]
	ajouter_operation({
		"type": "résultat", "contrat": contrat, "avant": totaux,
		"après": nouveaux, "gagnante": Regles.equipe_gagnante(nouveaux, contrat.equipe)
	})

func placer_gains(gains):
	return gains if contrat.equipe == 0 else [gains[1], gains[0]]

func ajouter_operation(operation):
	operations_annulees.clear()
	historique.append(operation)
	appliquer(operation)
	actualiser_commandes()

func appliquer(operation):
	match operation.type:
		"contrat":
			contrat = operation.contrat
			ajouter_ligne(contrat)
		"passe":
			ajouter_ligne(operation.contrat)
			afficher_score(totaux)
			Globals.prochaineEntame()
		"résultat":
			mettre_a_jour_totaux(operation["après"])
			afficher_score(totaux)
			Globals.prochaineEntame()
			contrat = {}
			gagnante = operation.gagnante

func _on_Annuler_clicked(_instance = null):
	if historique.empty():
		return
	var operation = historique.pop_back()
	operations_annulees.append(operation)
	if operation.type == "résultat":
		contrat = operation.contrat
		mettre_a_jour_totaux(operation.avant)
		afficher_score(["", ""])
		gagnante = -1
	else:
		var ligne = lignes.pop_back()
		tableau.remove_child(ligne)
		ligne.queue_free()
		contrat = {}
	# L'entame est capturée lors de l'ajout du contrat. Restaurer cette
	# paire évite un décalage lorsque plusieurs donnes sont annulées.
	Globals.entame = operation.contrat.entame.duplicate()
	Globals._2emeJoueur = operation.contrat.suivant.duplicate()
	actualiser_commandes()

func _on_Retablir_clicked(_instance = null):
	if operations_annulees.empty():
		return
	var operation = operations_annulees.pop_back()
	historique.append(operation)
	appliquer(operation)
	actualiser_commandes()

func ajouter_ligne(entree):
	var ligne = ligne_exemple.duplicate()
	var nom = Globals.Equipes[entree.entame[0]][entree.entame[1]]
	ligne.get_node("PanelEntame/Entame").text = nom.left(2)
	var libelle = "4 passes"
	if not entree.passe:
		libelle = entree.libelle
		if entree.valeur == Regles.MATCH:
			libelle = "M"
		elif entree.valeur == Regles.GENERALE:
			libelle = "G"
		libelle += ATOUTS[entree.couleur]
		if entree.multiplicateur == 2:
			libelle += " C"
		elif entree.multiplicateur == 4:
			libelle += " SC"
	ligne.get_node("PanelContrat/Contrat").text = libelle
	ligne.show()
	tableau.add_child(ligne)
	lignes.append(ligne)
	# Le tableau ne reconstruit pas les lignes précédentes à chaque saisie.
	call_deferred("defiler_en_bas")

func defiler_en_bas():
	var defilement = $Tableau/ScrollContainer
	defilement.scroll_vertical = int(defilement.get_v_scrollbar().max_value)

func afficher_score(valeurs):
	lignes[-1].get_node("PanelEquipeA/EquipeA").text = str(valeurs[0])
	lignes[-1].get_node("PanelEquipeB/EquipeB").text = str(valeurs[1])

func mettre_a_jour_totaux(valeurs):
	totaux = valeurs
	for index in range(EQUIPES.size()):
		Globals.Equipes[EQUIPES[index]]["Score"] = totaux[index]

func actualiser_commandes():
	var saisie = not contrat.empty()
	$NouveauContrat.visible = not saisie and gagnante == -1
	$SaisirScoreA.visible = saisie and contrat.valeur < Regles.MATCH
	$SaisirScoreB.visible = $SaisirScoreA.visible
	call_deferred("_lier_saisie_mobile")
	$Match.visible = saisie and contrat.valeur != Regles.GENERALE
	$Generale.visible = saisie
	$Echec.visible = saisie
	bouton_rejouer.visible = gagnante != -1
	$Annuler.visible = not historique.empty()
	$Retablir.visible = not operations_annulees.empty()
	resultat.visible = gagnante != -1
	if gagnante != -1:
		resultat.text = "Victoire : " + nom_equipe(gagnante)

func _lier_saisie_mobile():
	if not is_inside_tree():
		return
	saisie_mobile_a.retirer()
	saisie_mobile_b.retirer()
	if $SaisirScoreA.visible:
		# Le clic natif sur A+ ou B+ ouvre et valide la saisie en une fois.
		saisie_mobile_a.enregistrer($SaisirScoreA, "Points · " + nom_equipe(0), true,
			Regles.TOTAL_PLIS, "", self, "_score_a_mobile")
		saisie_mobile_b.enregistrer($SaisirScoreB, "Points · " + nom_equipe(1), true,
			Regles.TOTAL_PLIS, "", self, "_score_b_mobile")

func _score_a_mobile(arguments):
	Globals.emit_signal("scoreSaisi", EQUIPES[0], int(arguments[0]))

func _score_b_mobile(arguments):
	Globals.emit_signal("scoreSaisi", EQUIPES[1], int(arguments[0]))

func _exit_tree():
	saisie_mobile_a.retirer()
	saisie_mobile_b.retirer()

func nom_equipe(index):
	var nom = Globals.Equipes[EQUIPES[index]]["Nom"].strip_edges()
	return nom if not nom.empty() else ("Équipe A" if index == 0 else "Équipe B")

func installer_fin_partie():
	bouton_rejouer = Button.new()
	bouton_rejouer.text = "Nouvelle partie"
	bouton_rejouer.rect_position = Vector2(180, 1310)
	bouton_rejouer.rect_min_size = Vector2(360, 85)
	bouton_rejouer.add_font_override("font", preload("res://Police/NotoSans_35px.tres"))
	bouton_rejouer.connect("pressed", self, "recommencer")
	add_child(bouton_rejouer)
	resultat = Label.new()
	resultat.align = Label.ALIGN_CENTER
	resultat.rect_position = Vector2(50, 1190)
	resultat.rect_size = Vector2(620, 90)
	resultat.clip_text = true
	resultat.add_font_override("font", preload("res://Police/NotoSans_45px.tres"))
	add_child(resultat)

func recommencer():
	# Une nouvelle partie conserve les noms saisis dans l'autoload et
	# redemande l'ordre de jeu. La feuille terminée reste consultable
	# jusqu'à l'appui sur le bouton.
	if get_tree().change_scene("res://Info.tscn") != OK:
		resultat.text = "Impossible de recommencer."