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
var animation_time := 0.0

func _process(delta: float) -> void:
	animation_time += delta
	queue_redraw()

func _ready() -> void:
	set_process_input(true)
	if OS.has_feature("web"):
		var window := JavaScriptBridge.get_interface("window")
		window.addEventListener("message", JavaScriptBridge.create_callback(Callable(self, "_on_browser_message")))

func _draw() -> void:
	var viewport := get_viewport_rect().size
	_draw_city_illustration(viewport)
	_draw_citizens(viewport)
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

func _draw_city_illustration(viewport: Vector2) -> void:
	# Original tropical city-at-dusk artwork behind the live agency network.
	for band in range(24):
		var t := float(band) / 23.0
		var sky := Color("182f4a").lerp(Color("ef956f"), t)
		draw_rect(Rect2(0, viewport.y * t * 0.55, viewport.x, viewport.y * 0.55 / 24.0 + 2), sky)
	draw_rect(Rect2(0, viewport.y * 0.55, viewport.x, viewport.y * 0.45), Color("263c48"))
	var sun := Vector2(viewport.x * 0.79, viewport.y * 0.25)
	draw_circle(sun, viewport.y * 0.085, Color("ffd29a"))
	draw_circle(sun, viewport.y * 0.105, Color(1.0, 0.72, 0.47, 0.22))

	var heights := [0.19, 0.28, 0.22, 0.34, 0.25, 0.30, 0.20, 0.37, 0.24, 0.31, 0.21, 0.29, 0.18, 0.33, 0.23, 0.30]
	var widths := [0.055, 0.07, 0.05, 0.08, 0.06, 0.07, 0.055, 0.075, 0.06, 0.08, 0.05, 0.07, 0.06, 0.075, 0.055, 0.08]
	for i in range(heights.size()):
		var x := viewport.x * float(i) / float(heights.size())
		var building_width := viewport.x * widths[i]
		var building_height := viewport.y * heights[i]
		var color := Color("334454").lerp(Color("765451"), float(i % 4) / 8.0)
		var rect := Rect2(x, viewport.y * 0.55 - building_height, building_width, building_height)
		draw_rect(rect, color)
		draw_rect(Rect2(x, rect.position.y, building_width, 3), Color("f2b17d"))
		for row in range(2, int(building_height / 15.0)):
			for col in range(1, int(building_width / 13.0)):
				if (row + col + i) % 4 != 0:
					draw_rect(Rect2(x + col * 13.0, rect.position.y + row * 15.0, 4, 6), Color(1.0, 0.76, 0.47, 0.68))

	# Boulevard and side streets converge toward the civic center.
	var road := PackedVector2Array([
		Vector2(viewport.x * 0.44, viewport.y * 0.43),
		Vector2(viewport.x * 0.56, viewport.y * 0.43),
		Vector2(viewport.x * 0.82, viewport.y),
		Vector2(viewport.x * 0.20, viewport.y),
	])
	draw_colored_polygon(road, Color("263139"))
	draw_line(Vector2(viewport.x * 0.5, viewport.y * 0.50), Vector2(viewport.x * 0.5, viewport.y), Color("f2bd78", 0.58), 2.0)
	for mark in range(6):
		var y := viewport.y * (0.59 + mark * 0.075)
		draw_rect(Rect2(viewport.x * 0.5 - 2, y, 4, viewport.y * 0.025), Color("ffe3ae", 0.76))

	_draw_palm(Vector2(viewport.x * 0.12, viewport.y * 0.66), viewport.y * 0.20)
	_draw_palm(Vector2(viewport.x * 0.91, viewport.y * 0.68), viewport.y * 0.17)
	draw_string(ThemeDB.fallback_font, Vector2(viewport.x * 0.05, viewport.y * 0.60), "KAWASAN PESISIR", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("ffd7ae", 0.82))
	draw_string(ThemeDB.fallback_font, Vector2(viewport.x * 0.68, viewport.y * 0.60), "PUSAT KOTA", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("ffd7ae", 0.82))

func _draw_palm(base: Vector2, height: float) -> void:
	var crown := base + Vector2(0, -height)
	draw_line(base, crown, Color("6a5142"), 6.0)
	for frond in range(7):
		var angle := PI * (float(frond) / 6.0) + PI
		var tip := crown + Vector2(cos(angle) * height * 0.48, sin(angle) * height * 0.31)
		draw_line(crown, tip, Color("3d6956"), 4.0)
		draw_line(crown.lerp(tip, 0.56), tip + Vector2(cos(angle) * 9.0, 8.0), Color("668565"), 1.5)

func _draw_citizens(viewport: Vector2) -> void:
	var people := [
		[0.31, 0.80, "e7a180", "e06b55", "26364a", "382d32"],
		[0.37, 0.88, "c98368", "e6bd69", "334354", "252a32"],
		[0.41, 0.76, "f0bd98", "57a49a", "27384a", "342b2c"],
		[0.58, 0.83, "9d624e", "5b79a0", "302e3c", "27262a"],
		[0.65, 0.91, "e4a37e", "e2765f", "34364b", "332728"],
		[0.73, 0.78, "c68162", "dfb856", "354653", "28252b"],
		[0.23, 0.91, "f0bd98", "648f7b", "393448", "30272b"],
		[0.82, 0.87, "9f684f", "d87555", "2d3548", "28262c"],
		[0.47, 0.92, "d89573", "7491a6", "343445", "35282c"],
		[0.55, 0.73, "eaba94", "d5a950", "2f3a4b", "28252a"],
	]
	for i in range(people.size()):
		var person: Array = people[i]
		var position := Vector2(viewport.x * float(person[0]), viewport.y * float(person[1]))
		var bob := sin(animation_time * 2.2 + i * 1.7) * 1.5
		_draw_person(position + Vector2(0, bob), viewport.y * (0.046 if i % 3 == 0 else 0.038), Color(person[2]), Color(person[3]), Color(person[4]), Color(person[5]))

func _draw_person(feet: Vector2, size: float, skin: Color, shirt: Color, pants: Color, hair: Color) -> void:
	var head := size * 0.12
	draw_circle(feet + Vector2(0, 2), size * 0.19, Color(0.06, 0.09, 0.12, 0.42))
	draw_line(feet + Vector2(-size * 0.07, -size * 0.30), feet + Vector2(-size * 0.10, -size * 0.02), pants, size * 0.095)
	draw_line(feet + Vector2(size * 0.07, -size * 0.30), feet + Vector2(size * 0.11, -size * 0.02), pants, size * 0.095)
	draw_line(feet + Vector2(-size * 0.09, -size * 0.015), feet + Vector2(-size * 0.16, 0), Color("ead2b8"), size * 0.065)
	draw_line(feet + Vector2(size * 0.10, -size * 0.015), feet + Vector2(size * 0.17, 0), Color("ead2b8"), size * 0.065)
	draw_colored_polygon(PackedVector2Array([
		feet + Vector2(-size * 0.16, -size * 0.70), feet + Vector2(size * 0.14, -size * 0.70),
		feet + Vector2(size * 0.20, -size * 0.34), feet + Vector2(-size * 0.20, -size * 0.34),
	]), shirt)
	draw_line(feet + Vector2(-size * 0.14, -size * 0.64), feet + Vector2(-size * 0.22, -size * 0.39), skin, size * 0.075)
	draw_line(feet + Vector2(size * 0.13, -size * 0.64), feet + Vector2(size * 0.23, -size * 0.44), skin, size * 0.075)
	var face := feet + Vector2(0, -size * 0.80)
	draw_circle(face, head, skin)
	draw_arc(face + Vector2(0, -head * 0.12), head * 1.03, PI, TAU, 12, hair, head * 0.55)
	draw_circle(face + Vector2(head * 0.45, 0), head * 0.12, Color("382d32"))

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
