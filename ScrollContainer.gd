extends ScrollContainer


# Declare member variables here. Examples:
onready var scrollBar = self.get_v_scrollbar()
onready var maxScrollLength = 0

# Called when the node enters the scene tree for the first time.
func _ready():
	scrollBar.connect("changed",self,"autoscroll")
	scrollBar.rect_min_size.x = 24
	maxScrollLength = scrollBar.max_value


func autoscroll():
	if maxScrollLength != scrollBar.max_value:
		maxScrollLength = scrollBar.max_value
		self.scroll_vertical = maxScrollLength
		
