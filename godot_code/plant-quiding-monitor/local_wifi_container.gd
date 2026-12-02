extends VBoxContainer
@onready var ssid_edit:LineEdit= %SSIDLineEdit
@onready var pass_word_edit:LineEdit= %PassWordLineEdit
@onready var wifi_config_http_request:HTTPRequest = %WifiConfigHTTPRequest
var request_change_wifi:String 
var request_local_ip:String = "http://192.168.4.1/ipplease"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	pass # Replace with function body.









func _on_wifi_config_http_request_request_completed(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	if result == HTTPRequest.RESULT_SUCCESS:
		var ip = body.get_string_from_utf8()
		print(ip)
		if "0.0.0.0" == ip:
			wifi_config_http_request.request(request_local_ip)
			%WifiNotConnectLabel.visible = true
			%WifiConnectedLabel.visible = false
		else:
			GlobalData.localIP = ip
			%WifiNotConnectLabel.visible = false
			%WifiConnectedLabel.visible = true



func _on_wifi_submit_button_pressed() -> void:
	if ssid_edit.text.is_empty() and pass_word_edit.text.is_empty():
		return
	%WifiNotConnectLabel.visible = true
	%WifiConnectedLabel.visible = false
	request_change_wifi = "http://192.168.4.1/switchwifi?ssid="+ssid_edit.text+"&password="+pass_word_edit.text
	request_change_wifi = request_change_wifi.strip_escapes().strip_edges()
	print(request_change_wifi)
	wifi_config_http_request.request(request_change_wifi)
