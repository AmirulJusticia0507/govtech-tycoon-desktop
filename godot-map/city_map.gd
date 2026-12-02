extends Node2D

var agencies: Array[Dictionary] = [
	{"id": "dukcapil", "name": "Dukcapil", "short": "DUK", "position": Vector2(300, 230), "integrated": true, "load": 62.0},
	{"id": "dinsos", "name": "Dinas Sosial", "short": "SOS", "position": Vector2(610, 180), "integrated": false, "load": 54.0},
	{"id": "perizinan", "name": "Perizinan", "short": "IZN", "position": Vector2(900, 310), "integrated": false, "load": 82.0},
	{"id": "dishub", "name": "Dishub", "short": "HUB", "position": Vector2(460, 520), "integrated": true, "load": 45.0},
]
var zoom := 1.0
var dragging := false
var last_mouse := Vector2.ZERO

func _ready() -> void:
	set_process_input(true)
	if OS.has_feature("web"):
		var window := JavaScriptBridge.get_interface("window")
		window.addEventListener("message", JavaScriptBridge.create_callback(Callable(self, "_on_browser_message")))

func _draw() -> void:
	var viewport := get_viewport_rect().size
	for x in range(-800, int(viewport.x) + 800, 80):
		draw_line(Vector2(x, -800), Vector2(x + 800, viewport.y + 800), Color("173044"), 1.0)
	for x in range(-800, int(viewport.x) + 800, 80):
		draw_line(Vector2(x, -800), Vector2(x - 800, viewport.y + 800), Color("173044"), 1.0)
	var hub := viewport * 0.5
	for agency in agencies:
		if agency.integrated:
			draw_line(hub, agency.position, Color("28a884"), 2.0)
	for agency in agencies:
		var point: Vector2 = agency.position
		var color := Color("29a783") if agency.integrated else Color("b47b3e")
		draw_rect(Rect2(point - Vector2(39, 25), Vector2(78, 50)), Color("0b202a"), true)
		draw_rect(Rect2(point - Vector2(39, 25), Vector2(78, 50)), color, false, 2.0)
		draw_string(ThemeDB.fallback_font, point + Vector2(-15, 4), agency.short, HORIZONTAL_ALIGNMENT_CENTER, -1, 15, color)
		draw_string(ThemeDB.fallback_font, point + Vector2(-44, 42), agency.name, HORIZONTAL_ALIGNMENT_CENTER, 90, 11, Color("b4c5ce"))

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			dragging = event.pressed
			last_mouse = event.position
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			zoom = minf(zoom + 0.1, 1.5)
			_scale_map()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			zoom = maxf(zoom - 0.1, 0.65)
			_scale_map()
		elif event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			for agency in agencies:
				if Rect2(agency.position - Vector2(39, 25), Vector2(78, 50)).has_point(to_local(event.position)):
					if OS.has_feature("web"):
						JavaScriptBridge.eval("window.parent.postMessage(JSON.stringify({type:'building-selected',agencyId:'%s'}),'*')" % agency.id)
	elif event is InputEventMouseMotion and dragging:
		var delta: Vector2 = event.position - last_mouse
		position += delta
		last_mouse = event.position

func _scale_map() -> void:
	scale = Vector2.ONE * zoom
	queue_redraw()

func update_city_state(payload: Array) -> void:
	var viewport := get_viewport_rect().size
	agencies.clear()
	for item in payload:
		var agency: Dictionary = item.duplicate()
		agency.position = Vector2(float(agency.x) * viewport.x / 100.0, float(agency.y) * viewport.y / 100.0)
		agencies.append(agency)
	queue_redraw()

func _on_browser_message(args: Array) -> void:
	if args.is_empty():
		return
	var message: Variant = JSON.parse_string(args[0].data)
	if message is Dictionary and message.get("type") == "city-state" and message.get("payload") is String:
		var payload: Variant = JSON.parse_string(message.payload)
		if payload is Array:
			update_city_state(payload)
