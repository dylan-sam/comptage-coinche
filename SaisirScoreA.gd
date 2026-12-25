extends Button

var child
var saisieScore = preload("res://SaisieScore.tscn")


# Called when the node enters the scene tree for the first time.
func _ready():
	Globals.connect("scoreSaisi", self, "_on_scoreSaisi")


func _on_SaisirScoreA_pressed():
	self.get_parent().get_node("SaisirScoreA").disabled = true
	self.get_parent().get_node("SaisirScoreB").disabled = true
	# On montre la page pour saisir le score
	child = saisieScore.instance()
	self.add_child(child)
	child.global_position = Vector2(0,0)
	child.get_node("Fond/Ajouter").equipe = "EquipeA"


func _on_scoreSaisi(equipe,score):
	removeSaisieScore()

func removeSaisieScore():
	if child != null:
		self.get_parent().get_node("SaisirScoreA").disabled = false
		self.get_parent().get_node("SaisirScoreB").disabled = false
		# On cache la page pour saisir le score
		self.remove_child(child)
		child.queue_free()
		child = null
