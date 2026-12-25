extends SceneTree

const Regles = preload("res://ReglesCoinche.gd")
var erreurs = 0

func _init():
	call_deferred("executer")

func verifier(obtenu, attendu, cas):
	if obtenu != attendu:
		erreurs += 1
		printerr("%s : attendu %s, obtenu %s" % [cas, attendu, obtenu])

func executer():
	verifier(Regles.valeur_contrat("150"), 150, "Dernière enchère numérique")
	verifier(Regles.valeur_contrat("160"), 0, "Enchère trop haute")
	verifier(Regles.valeur_contrat("Générale"), 500, "Générale (UTF-8)")
	var contrat = {"valeur": 80, "multiplicateur": 1}
	verifier(Regles.donne(contrat, 85, "points"), [170, 70], "Arrondis indépendants")
	verifier(Regles.donne(contrat, 76, "points"), [0, 240], "Contrat chuté")
	verifier(Regles.donne(contrat, 157, "match"), [330, 0], "Match réalisé")
	contrat.multiplicateur = 4
	verifier(Regles.donne(contrat, 80, "points"), [480, 0], "Surcoinche réussie")
	verifier(Regles.donne(contrat, 0, "échec"), [0, 480], "Surcoinche chutée")
	verifier(Regles.equipe_gagnante([2001, 2000], 1), 1, "Égalité de seuil")
	verifier(Regles.equipe_gagnante([1990, 2000], 0), 1, "Victoire à 2000")
	verifier(Regles.equipe_gagnante([1990, 1990], 0), -1, "Partie en cours")
	var globals = get_root().get_node("Globals")
	globals.entame = ["EquipeA", "Joueur1"]
	globals._2emeJoueur = ["EquipeB", "Joueur1"]
	var score = load("res://Score.tscn").instance()
	get_root().add_child(score)
	var libelle = "80"
	globals.montantContrat = libelle
	globals.equipeContrat = "EquipeA"
	globals.couleurContrat = "Cœur"
	globals.coincheContrat = false
	globals.surcoincheContrat = false
	globals._3xPasse = false
	globals.emit_signal("contratSaisi")
	globals.emit_signal("scoreSaisi", "EquipeB", 72)
	verifier(score.totaux, [170, 70], "Saisie de la défense")
	verifier(globals.entame, ["EquipeB", "Joueur1"], "Rotation après résultat")
	globals._3xPasse = true
	globals.emit_signal("contratSaisi")
	verifier(globals.entame, ["EquipeA", "Joueur2"], "Rotation après quatre passes")
	verifier(score.lignes.size(), 2, "Deux lignes")
	score._on_Annuler_clicked(null)
	score._on_Annuler_clicked(null)
	verifier(score.totaux, [0, 0], "Annulation du résultat")
	verifier(globals.entame, ["EquipeA", "Joueur1"], "Entame restaurée")
	score._on_Annuler_clicked(null)
	verifier(score.lignes.size(), 0, "Annulation du contrat")
	score._on_Retablir_clicked(null)
	score._on_Retablir_clicked(null)
	score._on_Retablir_clicked(null)
	verifier(score.totaux, [170, 70], "Rétablissement du résultat")
	verifier(globals.entame, ["EquipeA", "Joueur2"], "Entame après trois rétablissements")
	verifier(score.lignes.size(), 2, "Lignes restaurées")
	var formulaire = load("res://Contrat.tscn").instance()
	get_root().add_child(formulaire)
	var formulaire_entame = load("res://Entame.tscn").instance()
	get_root().add_child(formulaire_entame)
	var menus = [
		formulaire.get_node("FondMontant/Montant"),
		formulaire.get_node("FondCouleur/Couleur"),
		formulaire.get_node("FondEquipe/Equipe"),
		formulaire_entame.get_node("FondEntame/Entame"),
		formulaire_entame.get_node("Fond2emeJoueur/2emeJoueur"),
	]
	for menu in menus:
		verifier(menu.flat, false, "Bordure normale du menu : " + menu.name)
		verifier(menu.get_stylebox("normal").border_width_left > 0, true, "Contour visible : " + menu.name)
		for etat in ["font_color", "font_color_focus", "font_color_hover", "font_color_hover_pressed", "font_color_pressed", "font_color_disabled"]:
			verifier(menu.get_color(etat).v < 0.5, true, "Texte sombre : %s, %s" % [menu.name, etat])
		verifier(menu.get_popup().get_color("font_color_hover").v < 0.5, true, "Texte surligné du menu déroulant")
	var passes = formulaire.get_node("3xPasse")
	verifier(passes.rect_size.x >= passes.get_minimum_size().x, true, "Libellé Quatre passes visible")
	verifier(passes.rect_position.x + passes.rect_size.x <= 720, true, "Case de quatre passes dans l'écran")
	var erreur_entame = formulaire_entame.get_node("Erreur")
	var suivant = formulaire_entame.get_node("Suivant")
	var retour = formulaire_entame.get_node("Retour")
	var bas_erreur = erreur_entame.rect_position.y + erreur_entame.rect_size.y
	verifier(bas_erreur < min(suivant.rect_position.y, retour.rect_position.y), true, "Erreur au-dessus des boutons")
	for nom in ["Annuler", "Retablir"]:
		var bouton = score.get_node(nom)
		verifier(bouton.icon.get_size().x <= bouton.rect_size.x, true, "Flèche d’historique dans le bouton : " + nom)
	verifier(score.has_node("LiensCoinche/Site"), true, "Lien vers coinche.ch")
	verifier(score.has_node("LiensCoinche/Regles"), true, "Lien vers le règlement")
	if erreurs == 0:
		print("Tests du barème et de l'historique réussis.")
	quit(1 if erreurs else 0)
