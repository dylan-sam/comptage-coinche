extends HBoxContainer

func _on_Site_pressed():
	ouvrir("https://coinche.ch/")

func _on_Regles_pressed():
	ouvrir("https://coinche.ch/regles_coinche.pdf")

func ouvrir(adresse):
	# L'appel reste synchrone pour que le navigateur l'associe au clic
	# de l'utilisateur et puisse ouvrir les règles dans un autre onglet.
	if OS.shell_open(adresse) != OK:
		push_warning("Impossible d’ouvrir " + adresse)
