extends AspectRatioContainer

var v:Vector2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	v = DisplayServer.window_get_size()
	ratio = v.x/v.y
	get_viewport().size_changed.connect(
		func():
			print("bruh " + str(ratio))
			v = DisplayServer.window_get_size()
			get_viewport_rect().size = Vector2(v.x,v.y)
			ratio = v.x/v.y
	)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
