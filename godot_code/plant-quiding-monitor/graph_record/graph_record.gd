extends Control


@onready var scrol_cont = %ScrollContainer
var is_scrol_in_focus:= false

@export var max_y:int
@export var min_y:int
@export var graph_bar_scene:PackedScene
@export var div_label_scene:PackedScene
var last_change_index:int = 0



var data:Dictionary[int,float] = {}:
	set(d):
		(func add_new_bar():
			var colum:HBoxContainer = %ColumHolder
			var new_bar:Panel = graph_bar_scene.instantiate()
			new_bar.custom_maximum_size.y = 0
			new_bar.label.text = str(int(d[last_change_index]))
			colum.add_child(new_bar)
			var maped_height = clamp(remap(d[last_change_index],min_y,max_y,35,size.y),35,size.y)
			var new_bar_tween:= new_bar.create_tween()
			new_bar_tween.set_trans(Tween.TRANS_CUBIC)
			new_bar_tween.set_ease(Tween.EASE_OUT)
			new_bar_tween.tween_property(new_bar,"custom_maximum_size",Vector2(new_bar.custom_maximum_size.x,maped_height),1.5)
			await new_bar.ready
		).call()
		
		(func add_new_div():
			var div_hb_container:HBoxContainer = %horizontal_div
			var new_div:div_label = div_label_scene.instantiate()
			var time = Time.get_time_dict_from_system()
			new_div.label.text = ("{0}:{1}:{2}").format([time["hour"],time["minute"],time["second"]])
			div_hb_container.add_child(new_div)
			
		).call()
		
		data = d



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	randomize()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if is_scrol_in_focus == false:
		scrol_cont.scroll_horizontal += 3000*delta



func add_value(new_value: float):
	
	var index = data.size()
	last_change_index = index
	var new_data = data
	new_data[index] = new_value
	data = new_data







func _on_button_toggled(toggled_on: bool) -> void:
	is_scrol_in_focus = toggled_on
	if is_scrol_in_focus:
		scrol_cont.horizontal_scroll_mode = ScrollContainer.ScrollMode.SCROLL_MODE_AUTO
	else :
		scrol_cont.horizontal_scroll_mode = ScrollContainer.ScrollMode.SCROLL_MODE_SHOW_NEVER


@export var v:int = 5

var value_to_add:float = 0
var up:bool =  true
func _on_timer_timeout() -> void:
	#add_value(v)
	#if up:
		#value_to_add += 1
		#add_value(value_to_add)
		#if value_to_add > 100:
			#up = !up
	#else:
		#value_to_add -= 1
		#add_value(value_to_add)
		#if value_to_add < 0:
			#up = !up
	pass
