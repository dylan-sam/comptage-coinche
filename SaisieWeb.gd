extends Reference

# Garde la référence du callback tant que le contrôle existe dans la scène.
var _navigateur
var _rappel
var _menu: MenuButton
var _id = ""

func _initialiser(controle, recepteur, methode):
	if not OS.has_feature("JavaScript") or not Engine.has_singleton("JavaScript"):
		return false
	var javascript = Engine.get_singleton("JavaScript")
	var navigateur = javascript.get_interface("CoincheInput")
	if navigateur == null or not navigateur.enabled:
		return false
	_navigateur = navigateur
	_rappel = javascript.create_callback(recepteur, methode)
	_id = str(controle.get_instance_id())
	return true

func enregistrer(champ, libelle, numerique, limite, valeur, recepteur, methode):
	if not _initialiser(champ, recepteur, methode):
		return
	var zone = champ.get_global_rect()
	_navigateur.add(_id, zone.position.x, zone.position.y, zone.size.x, zone.size.y,
		libelle, numerique, limite, str(valeur), _rappel)

func enregistrer_menu(menu):
	if not _initialiser(menu, self, "_choisir_option"):
		return
	_menu = menu
	var popup = menu.get_popup()
	var options = []
	for index in range(popup.get_item_count()):
		options.append([popup.get_item_id(index), popup.get_item_text(index)])
	var zone = menu.get_global_rect()
	_navigateur.addMenu(_id, zone.position.x, zone.position.y, zone.size.x, zone.size.y,
		menu.text, JSON.print(options), _rappel)

func _choisir_option(arguments):
	# Les scripts de menu continuent à traiter la sélection comme dans Godot.
	_menu.get_popup().emit_signal("id_pressed", int(arguments[0]))

func retirer():
	if _navigateur != null:
		_navigateur.remove(_id)
		_navigateur = null
		_rappel = null
		_menu = null
