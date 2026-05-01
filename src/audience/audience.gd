extends VBoxContainer

var seats : int = 100:
	set = set_seats
var _pawns_seated : int = 0
var _seats_dict : Dictionary[int, Node] = {}:
	set = _set_seats_dict



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func set_seats(amount : int) -> void:
	seats = amount


func _set_seats_dict(new_dict: Dictionary) -> void:
	_seats_dict = new_dict
