extends Control


# Called when the node enters the scene tree for the first time.

@onready var url_label:TextEdit = %TextEdit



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


var current_record:Record = Record.new():
	set(a):
		
		%TemperatureGraphRecord.add_value(a.temperature.value)
		%HumidityGraphRecord.add_value(a.humidity.value)
		%SoilHumidityGraphRecord.add_value(a.soil_humidity.value)
		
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
	pass # Replace with function body.



var timer:float 
var timer_done:= true
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	timer += delta
	if timer > 1:
		if sensor_data_http_request.get_http_client_status() == HTTPClient.Status.STATUS_DISCONNECTED:
			get_value()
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
		var string:PackedStringArray = body.get_string_from_utf8().split("\n",false)
		
		if current_record:
			current_record = current_record.from_json_str(body.get_string_from_utf8())
		else:
			current_record = Record.new().from_json_str(body.get_string_from_utf8())
	else:
		switch_ip()
