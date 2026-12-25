extends Node2D

const Regles = preload("res://ReglesCoinche.gd")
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
var dialogue_annonce: ConfirmationDialog
var equipe_annonce: OptionButton
var points_annonce = []
var message_annonce: Label
var bouton_annonce: Button
var bouton_rejouer: Button
var defense_a_un_pli: CheckBox
var resultat: Label

func _ready():
	Globals.connect("contratSaisi", self, "_on_contratSaisi")
	Globals.connect("scoreSaisi", self, "_on_scoreSaisi")
	Globals.Equipes["EquipeA"]["Score"] = 0
	Globals.Equipes["EquipeB"]["Score"] = 0
	installer_annonce()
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
	$Match.visible = saisie and contrat.valeur != Regles.GENERALE
	$Generale.visible = saisie
	$Echec.visible = saisie
	bouton_annonce.visible = saisie
	bouton_rejouer.visible = gagnante != -1
	$Annuler.visible = not historique.empty()
	$Retablir.visible = not operations_annulees.empty()
	resultat.visible = gagnante != -1
	if gagnante != -1:
		resultat.text = "Victoire : " + nom_equipe(gagnante)

func nom_equipe(index):
	var nom = Globals.Equipes[EQUIPES[index]]["Nom"].strip_edges()
	return nom if not nom.empty() else ("Équipe A" if index == 0 else "Équipe B")

func installer_annonce():
	bouton_annonce = Button.new()
	bouton_annonce.text = "Nous avons gagné…"
	bouton_annonce.rect_position = Vector2(180, 1310)
	bouton_annonce.rect_min_size = Vector2(360, 85)
	bouton_annonce.add_font_override("font", preload("res://Police/NotoSans_35px.tres"))
	bouton_annonce.connect("pressed", self, "ouvrir_annonce")
	add_child(bouton_annonce)
	bouton_rejouer = Button.new()
	bouton_rejouer.text = "Nouvelle partie"
	bouton_rejouer.rect_position = bouton_annonce.rect_position
	bouton_rejouer.rect_min_size = bouton_annonce.rect_min_size
	bouton_rejouer.add_font_override("font", bouton_annonce.get_font("font"))
	bouton_rejouer.connect("pressed", self, "recommencer")
	add_child(bouton_rejouer)
	resultat = Label.new()
	resultat.align = Label.ALIGN_CENTER
	resultat.rect_position = Vector2(50, 1190)
	resultat.rect_size = Vector2(620, 90)
	resultat.clip_text = true
	resultat.add_font_override("font", preload("res://Police/NotoSans_45px.tres"))
	add_child(resultat)
	dialogue_annonce = ConfirmationDialog.new()
	dialogue_annonce.window_title = "Annonce de victoire"
	var theme_annonce = Theme.new()
	theme_annonce.default_font = preload("res://Police/NotoSans_25px.tres")
	dialogue_annonce.theme = theme_annonce
	dialogue_annonce.get_ok().text = "Confirmer"
	dialogue_annonce.get_cancel().text = "Annuler"
	dialogue_annonce.connect("confirmed", self, "confirmer_annonce")
	add_child(dialogue_annonce)
	var contenu = VBoxContainer.new()
	contenu.rect_position = Vector2(16, 16)
	contenu.rect_min_size = Vector2(548, 300)
	dialogue_annonce.add_child(contenu)
	var instructions = Label.new()
	instructions.text = "Saisir les points des plis terminés.\nUne annonce prématurée fait perdre la partie."
	contenu.add_child(instructions)
	equipe_annonce = OptionButton.new()
	for index in range(2):
		equipe_annonce.add_item(nom_equipe(index))
	contenu.add_child(equipe_annonce)
	for index in range(2):
		var champ = SpinBox.new()
		champ.max_value = Regles.TOTAL_PLIS
		champ.step = 1
		champ.prefix = nom_equipe(index) + " : "
		contenu.add_child(champ)
		points_annonce.append(champ)
	defense_a_un_pli = CheckBox.new()
	defense_a_un_pli.text = "La défense a remporté un pli"
	contenu.add_child(defense_a_un_pli)
	message_annonce = Label.new()
	message_annonce.autowrap = true
	contenu.add_child(message_annonce)

func ouvrir_annonce():
	for champ in points_annonce:
		champ.value = 0
	defense_a_un_pli.pressed = false
	defense_a_un_pli.visible = contrat.valeur == Regles.MATCH and contrat.multiplicateur > 1
	message_annonce.text = ""
	dialogue_annonce.popup_centered(Vector2(600, 440))

func confirmer_annonce():
	var points = [int(points_annonce[0].value), int(points_annonce[1].value)]
	if points[0] + points[1] >= Regles.TOTAL_PLIS:
		# À 157 points, la donne est terminée. Le résultat ordinaire
		# tient alors compte du dernier pli et d'un éventuel match.
		message_annonce.text = "Saisissez le résultat de la donne terminée."
		call_deferred("rouvrir_annonce")
		return
	var declarante = contrat.equipe
	var equipe = equipe_annonce.selected
	var gains = placer_gains(Regles.annonce(contrat, points[declarante], points[1 - declarante], defense_a_un_pli.pressed))
	var victoire = totaux[equipe] + gains[equipe] >= Regles.OBJECTIF
	if not victoire:
		gains[equipe] = 0
	var nouveaux = [totaux[0] + gains[0], totaux[1] + gains[1]]
	ajouter_operation({
		"type": "résultat", "contrat": contrat, "avant": totaux,
		"après": nouveaux, "gagnante": equipe if victoire else 1 - equipe
	})

func rouvrir_annonce():
	dialogue_annonce.popup_centered(Vector2(600, 440))

func recommencer():
	# Une nouvelle partie conserve les noms saisis dans l'autoload et
	# redemande l'ordre de jeu. La feuille terminée reste consultable
	# jusqu'à l'appui sur le bouton.
	if get_tree().change_scene("res://Info.tscn") != OK:
		resultat.text = "Impossible de recommencer."