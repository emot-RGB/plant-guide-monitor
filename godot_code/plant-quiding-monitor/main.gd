extends Control


# Called when the node enters the scene tree for the first time.





var current_ip = GlobalData.HostIP
const null_ip = GlobalData.null_ip

var data_request:String = "http://"+current_ip+"/get_latest_record"

func switch_ip():
	var local_ip = GlobalData.localIP
	var host_ip = GlobalData.HostIP
	if current_ip == host_ip and local_ip != null_ip:
		current_ip = local_ip
	else:
		current_ip = host_ip
	data_request = "http://"+current_ip+"/get_latest_record"


var current_record:Record :
	set(a):
		if a:
			%TemperatureLabel.text =  str(a.temperature.value) + a.temperature.unit
			%HumidityLabel.text = str(a.humidity.value) + a.humidity.unit
			%SoilHumidityLabel.text = str(a.soil_humidity.value) + a.humidity.unit
			var max = int(%max.text)
			if a.soil_humidity.value > max:
				%max.text = str(a.soil_humidity.value)
			var min = int(%min.text)
			if a.soil_humidity.value < min:
				%min.text = str(a.soil_humidity.value)
		current_record = a
	get:
		return current_record


@onready var sensor_data_http_request:HTTPRequest = %SensorDataHTTPRequest
func _ready() -> void:
	sensor_data_http_request.connect("request_completed",request_completed)
	
	%TabContainer.current_tab = 0
	for i in range(%TabContainer.get_tab_count()):
		%TabContainer.current_tab = i
	%TabContainer.current_tab = 1
	get_value()
	pass # Replace with function body.



var timer:float 
var timer_done:= true
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	timer += delta
	if timer > 1:
		timer=0
	
	var add_to_counter = func ():
		%count.text = str(int(%count.text) + 1)
	
	
	if timer_done:
		timer_done = false
		get_tree().create_timer(1.0).timeout.connect(func():
			add_to_counter.call()
			timer_done = true
		)
	
	pass


func get_value():
	sensor_data_http_request.request(data_request)


func request_completed(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray):
	if result == HTTPRequest.RESULT_SUCCESS:
		if current_ip == GlobalData.HostIP:
			%HostState.self_modulate = Color(0.0, 1.0, 0.0, 1.0)
		
		if current_ip == GlobalData.localIP:
			%LocalState.self_modulate = Color(0.0, 1.0, 0.0, 1.0)
		
		GlobalData.current_ip = current_ip
		var string:PackedStringArray = body.get_string_from_utf8().split("\n",false)
		
		if current_record:
			current_record = current_record.from_json_str(body.get_string_from_utf8())
		else:
			current_record = Record.new().from_json_str(body.get_string_from_utf8())
	else:
		current_record = null
		if current_ip == GlobalData.HostIP:
			%HostState.self_modulate = Color(1.0, 0.0, 0.0, 1.0)
		if current_ip == GlobalData.localIP:
			%LocalState.self_modulate = Color(1.0, 0.0, 0.0, 1.0)
		switch_ip()
	
	get_value()


func _on_timer_timeout() -> void:
	if current_record:
		%TemperatureGraphRecord.add_value(current_record.temperature.value)
		%HumidityGraphRecord.add_value(current_record.humidity.value)
		%SoilHumidityGraphRecord.add_value(current_record.soil_humidity.value)

var can_resquest_pump:bool = true
var is_pump_on:bool
func _on_button_toggled(toggled_on: bool) -> void:
	is_pump_on = toggled_on
	if can_resquest_pump:
		%BombaHTTPRequest.request("http://"+current_ip+"/switchpumpstate?state="+str(int(toggled_on)))
	pass # Replace with function body.


func _on_bomba_http_request_request_completed(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	can_resquest_pump = true
	if result == HTTPRequest.RESULT_SUCCESS:
		print(body.get_string_from_utf8())
		if body.get_string_from_utf8() != str(is_pump_on):
			%BombaHTTPRequest.request("http://"+current_ip+"/switchpumpstate?state="+str(int(is_pump_on)))
			can_resquest_pump = false
	pass # Replace with function body.
