extends Node3D
## Kala science game Mission 1: Water Cycle 3D story prototype.
## Hard rules: no voice, Bahasa default, story + experiment + blackboard,
## name saved once and never shown again during play.

const World := preload("res://scripts/world.gd")

const SAVE_PATH := "user://kala_save.cfg"
var save_path := SAVE_PATH
var transitioning := false
var avatar_previews: Array = []
var lang_btn: Button

var lang := "id"
var player_name := ""
var avatar_kind := 0
var has_badge := false
var muted := false

var stage := "boot"
var story_beat := 0
var progress := 0.0
var holding := false
var hold_valid := false
var pointer_pos := Vector2.ZERO
var drag_start := Vector2.ZERO
var counted := 0
var add_wrong := 0
var river_step := 0
var time := 0.0
var last_tick_msec := 0
var test_mode := false
var droplet_base_scale := 1.0
var sun_base_scale := 1.0
var vapor_home: Array = []
var river_under: Array = []
var river_rings: Array = []
var frost_p: CPUParticles3D
var avatar_stage: Node3D
var cold_failed_taps := 0
var name_draft := ""
var rename_return := ""
var sticker_fact_shown := false
var stage_token := 0
var active_tweens: Array = []
var last_add_tap_msec := 0
var marker_wiggle := -1
var marker_wiggle_until := 0
var rotate_panel: PanelContainer
var sun_grab_offset := Vector3.ZERO

var camera: Camera3D
var cam_target_pos := Vector3(0, 12.5, 12.5)
var cam_target_look := Vector3(0, 0.8, -0.5)

var sun: Dictionary
var cloud: Dictionary
var droplet: Dictionary
var avatar: Dictionary
var mountain_face: Dictionary
var vapor_drops: Array = []
var river_segments: Array = []
var river_markers: Array = []
var puddle_drops: Array = []
var puddle_discs: Array = []
var wind_swirls: Array = []
var trees: Array = []
var waves: Array = []
var rain_p: CPUParticles3D
var vapor_p: CPUParticles3D
var splash_p: CPUParticles3D
var confetti_p: CPUParticles3D

var ui: CanvasLayer
var prompt_label: Label
var word_label: Label
var counter_label: Label
var action_btn: Button
var choices_box: HBoxContainer
var overlay: Control
var mute_btn: Button
var progress_bar: ProgressBar
var prompt_panel: PanelContainer

var players: Dictionary = {}

const TEXT := {
	"id": {
		"choose_lang": "Pilih bahasa",
		"your_name": "Siapa namamu?", "name_hint": "Ketuk kotak, ketik namamu",
		"start": "Mulai", "change_name": "Ganti nama", "ok": "Mulai", "pick_avatar": "Pilih temanmu!",
		"avatars": ["Astronot", "Robot", "Planet", "Roket"],
		"story1": "Tetes ingin jalan-jalan ke gunung, tapi tidak bisa terbang!",
		"story2": "Matahari berkata: Panasku bisa membantumu naik ke langit!",
		"story3": "Ayo bantu Tetes naik ke langit!",
		"sun": "Tahan dan seret Matahari. Hangatkan lautnya!",
		"sun_word": "Penguapan",
		"sun_done": "Air laut jadi uap dan naik. Ini penguapan!",
		"count": "Ketuk tetes uapnya. Hitung bersama!",
		"cold": "Geser angin dingin ke uap air!",
		"cold_word": "Kondensasi",
		"cold_done": "Uap dingin berkumpul jadi awan. Ini kondensasi!",
		"squeeze": "Tahan awan untuk memeras hujan!",
		"squeeze_word": "Presipitasi",
		"squeeze_done": "Hujan turun! Ini presipitasi.",
		"payoff": "Hujan membawa Tetes sampai di gunung. Tetes senang sekali!",
		"add": "4 tetes tambah 3 tetes, semuanya berapa?",
		"add_hint": "Hitung lagi pelan-pelan, satu-satu.",
		"add_done": "Betul! 4 tambah 3 sama dengan 7.",
		"river": "Ketuk titik emas, antar Tetes pulang ke laut!",
		"river_word": "Pengumpulan",
		"river_done": "Tetes pulang ke laut. Ini pengumpulan!",
		"board_title": "Papan Ilmu: Siklus Air",
		"board": [
			["1. Penguapan", "Matahari panaskan air. Jadi uap, naik."],
			["2. Kondensasi", "Uap dingin jadi awan."],
			["3. Presipitasi", "Awan berat turunkan hujan."],
			["4. Pengumpulan", "Air ke sungai dan laut. Mulai lagi!"],
		],
		"badge": "Hebat! Kamu dapat Lencana Pembuat Hujan!",
		"sticker": "Stiker Awan masuk ke buku stiker.",
		"again": "Main Lagi", "map": "Peta", "next": "Lanjut", "stickers": "Buku Stiker", "sticker_fact": "Awan berat menurunkan hujan.", "locked": "Terkunci",
		"map_title": "Peta Misi",
		"missions": ["Siklus Air", "Siang dan Malam", "Bentuk Bulan", "Delapan Planet", "Gravitasi", "Petir dan Guntur", "Gunung Berapi", "Tornado", "Peta dan Negara", "Roket ke Antariksa"],
		"soon": "Segera hadir", "done": "Selesai",
		"hold_sun": "Hangatkan!", "blow": "Tiup angin!", "squeeze_btn": "Peras!",
		"hello": "Halo, %s!", "fact_tap": "Ketuk stiker emas untuk fakta seru!", "you_are_here": "Kamu di sini",
	},
	"en": {
		"choose_lang": "Choose language",
		"your_name": "What is your name?", "name_hint": "Tap the box, type your name",
		"start": "Start", "change_name": "Change name", "ok": "Start", "pick_avatar": "Pick your buddy!",
		"avatars": ["Astronaut", "Robot", "Planet", "Rocket"],
		"story1": "Tetes wants to visit the mountain, but cannot fly!",
		"story2": "The Sun says: My heat can help you rise to the sky!",
		"story3": "Let us help Tetes rise to the sky!",
		"sun": "Hold and drag the Sun. Warm the sea!",
		"sun_word": "Evaporation",
		"sun_done": "Sea water becomes vapor and rises. Evaporation!",
		"count": "Tap the vapor drops. Count together!",
		"cold": "Swipe the cold wind to the vapor!",
		"cold_word": "Condensation",
		"cold_done": "Cold vapor gathers into a cloud. Condensation!",
		"squeeze": "Hold the cloud to squeeze out rain!",
		"squeeze_word": "Precipitation",
		"squeeze_done": "Rain falls! This is precipitation.",
		"payoff": "The rain carried Tetes to the mountain. Tetes is so happy!",
		"add": "4 drops plus 3 drops, how many in all?",
		"add_hint": "Count again slowly, one by one.",
		"add_done": "Yes! 4 plus 3 equals 7.",
		"river": "Tap the gold dots, guide Tetes home to the sea!",
		"river_word": "Collection",
		"river_done": "Tetes is home in the sea. Collection!",
		"board_title": "Science Board: The Water Cycle",
		"board": [
			["1. Evaporation", "The Sun warms water. It rises as vapor."],
			["2. Condensation", "Cold vapor forms a cloud."],
			["3. Precipitation", "The heavy cloud drops rain."],
			["4. Collection", "Water flows home. Then it starts again!"],
		],
		"badge": "Great job! You earned the Rain Maker Badge!",
		"sticker": "The Cloud Sticker goes into your sticker book.",
		"again": "Play Again", "map": "Map", "next": "Next", "stickers": "Sticker Book", "sticker_fact": "A heavy cloud drops rain.", "locked": "Locked",
		"map_title": "Mission Map",
		"missions": ["Water Cycle", "Day and Night", "Moon Shapes", "Eight Planets", "Gravity", "Thunder and Lightning", "Volcano", "Tornado", "Map and Countries", "Rocket to Space"],
		"soon": "Coming soon", "done": "Done",
		"hold_sun": "Warm it!", "blow": "Blow wind!", "squeeze_btn": "Squeeze!",
		"hello": "Hello, %s!", "fact_tap": "Tap the gold sticker for a fun fact!", "you_are_here": "You are here",
	},
}

func t(key: String) -> Variant:
	return TEXT[lang][key]

func mk_tween() -> Tween:
	var tw := create_tween()
	active_tweens.append(tw)
	return tw

func kill_tweens() -> void:
	for tw in active_tweens:
		if is_instance_valid(tw) and tw.is_valid():
			tw.kill()
	active_tweens.clear()
	stage_token += 1

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	test_mode = args.has("--kala-test")
	if test_mode:
		save_path = "user://kala_test_save.cfg"
	for a in args:
		if a.begins_with("--kala-shot="):
			save_path = "user://kala_shot_save.cfg"
	load_save()
	build_world()
	build_ui()
	build_audio()
	if test_mode:
		run_test()
		return
	for a in args:
		if a.begins_with("--kala-shot="):
			var which := a.trim_prefix("--kala-shot=")
			setup_shot(which)
			for i in 45:
				await get_tree().process_frame
			var img := get_viewport().get_texture().get_image()
			var out := "user://shot_" + which + ".png"
			for b in args:
				if b.begins_with("--kala-shot-path="):
					out = b.trim_prefix("--kala-shot-path=")
			img.save_png(out)
			var probs := layout_problems()
			print("KALA_LAYOUT ", which, " ", "OK" if probs.is_empty() else str(probs))
			print("KALA_SHOT_SAVED ", out, " ", img.get_size())
			get_tree().quit(0)
			return
	get_tree().root.size_changed.connect(on_viewport_resized)
	show_language()

func on_viewport_resized() -> void:
	# Rebuild position-computed screens so rotation cannot strand buttons.
	if test_mode:
		return
	match stage:
		"avatar":
			show_avatar()
		"map":
			show_map()
		"badge":
			show_badge(false)

# ---------- save ----------
func load_save() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(save_path) == OK:
		lang = str(cfg.get_value("kala", "lang", "id"))
		player_name = str(cfg.get_value("kala", "name", "")).strip_edges()
		avatar_kind = clampi(int(cfg.get_value("kala", "avatar", 0)), 0, 3)
		has_badge = bool(cfg.get_value("kala", "badge", false))
		muted = bool(cfg.get_value("kala", "muted", false))
	if lang != "id" and lang != "en":
		lang = "id"

func write_save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("kala", "lang", lang)
	cfg.set_value("kala", "name", player_name)
	cfg.set_value("kala", "avatar", avatar_kind)
	cfg.set_value("kala", "badge", has_badge)
	cfg.set_value("kala", "muted", muted)
	var err := cfg.save(save_path)
	if err != OK:
		push_warning("Kala save failed: " + str(err))

# ---------- world ----------
func build_world() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.55, 0.8, 0.92)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.92, 0.96, 1.0)
	e.ambient_light_energy = 0.28
	e.fog_enabled = true
	e.fog_light_color = Color(0.78, 0.9, 0.96)
	e.fog_density = 0.0012
	env.environment = e
	add_child(env)
	var sun_light := DirectionalLight3D.new()
	sun_light.rotation_degrees = Vector3(-52, -35, 0)
	sun_light.light_energy = 0.95
	sun_light.shadow_enabled = true
	sun_light.directional_shadow_max_distance = 60.0
	add_child(sun_light)
	camera = Camera3D.new()
	camera.position = cam_target_pos
	camera.fov = 42
	add_child(camera)
	camera.look_at(cam_target_look)
	# Terrain: grass ground fills frame, vertex-style color patches
	World.box(self, Vector3(0, -0.3, -1.5), Vector3(30, 0.6, 15), Color(0.2, 0.58, 0.24))
	var patch_cols := [Color(0.27, 0.66, 0.27), Color(0.18, 0.56, 0.22), Color(0.32, 0.7, 0.28), Color(0.24, 0.62, 0.32)]
	for i in 26:
		var px := -11.0 + float(i % 7) * 3.4 + sin(float(i) * 2.7) * 0.9
		var pz := -6.5 + float(i / 7) * 2.6 + cos(float(i) * 1.9) * 0.6
		var patch := World.cyl(self, Vector3(px, 0.02, pz), 1.5, 0.06, patch_cols[i % 4])
		patch.scale = Vector3(1.4, 1, 0.8)
		patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Dirt path winding across grass
	var path_pts := [Vector3(-9, 0.04, 1.8), Vector3(-5.5, 0.04, 0.6), Vector3(-2, 0.04, 1.4), Vector3(1.5, 0.04, 0.2), Vector3(4.5, 0.04, 1.0), Vector3(8, 0.04, -0.2)]
	for i in path_pts.size() - 1:
		var a: Vector3 = path_pts[i]
		var b: Vector3 = path_pts[i + 1]
		var seg := World.box(self, (a + b) / 2.0, Vector3(a.distance_to(b) + 0.5, 0.07, 1.15), Color(0.93, 0.82, 0.6))
		seg.rotation.y = -atan2(b.z - a.z, b.x - a.x)
		seg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Sea foreground with sandy shore
	World.box(self, Vector3(0, -0.12, 6.2), Vector3(30, 0.35, 5.5), Color(0.02, 0.34, 0.8))
	World.box(self, Vector3(0, 0.02, 3.55), Vector3(30, 0.14, 1.1), Color(0.98, 0.88, 0.62))
	# Sea gradient bands, shallow to deep, with wave crest rows
	World.box(self, Vector3(0, 0.06, 4.55), Vector3(30, 0.1, 0.9), Color(0.25, 0.68, 0.95))
	World.box(self, Vector3(0, 0.05, 5.7), Vector3(30, 0.1, 1.3), Color(0.08, 0.5, 0.9))
	World.box(self, Vector3(0, 0.04, 7.3), Vector3(30, 0.1, 1.9), Color(0.02, 0.36, 0.78))
	for i in 18:
		var crest := World.sphere(self, Vector3(-11.5 + i * 1.35, 0.14, 4.7 + (i % 3) * 1.15), Vector3(0.8, 0.09, 0.22), Color(0.82, 0.95, 1.0))
		crest.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 12:
		var w := World.sphere(self, Vector3(-10.5 + i * 1.9, 0.1, 5.0 + (i % 3) * 1.1), Vector3(1.3, 0.12, 0.35), Color(0.6, 0.88, 1.0))
		w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		waves.append(w)
	# Mountain back right with snow cap and sleepy face
	var mountain := Node3D.new()
	mountain.position = Vector3(6.2, 0, -4.2)
	add_child(mountain)
	World.cone(mountain, Vector3(0, 2.2, 0), 3.0, 4.6, Color(0.1, 0.4, 0.4))
	World.cone(mountain, Vector3(-2.2, 1.4, 0.6), 1.9, 2.9, Color(0.24, 0.56, 0.48))
	World.cone(mountain, Vector3(0, 4.05, 0), 1.05, 1.5, Color.WHITE)
	mountain_face = World.face(mountain, Vector3(-0.2, 2.1, 1.85), 1.25, "sleepy")
	# Houses with roofs, like a little village
	for hp in [[-7.5, -3.8, Color(1.0, 0.75, 0.55), Color(0.9, 0.4, 0.32)], [-4.2, -4.6, Color(0.85, 0.92, 1.0), Color(0.35, 0.55, 0.9)], [1.8, -4.8, Color(1.0, 0.9, 0.7), Color(0.95, 0.6, 0.3)]]:
		var house := Node3D.new()
		house.position = Vector3(hp[0], 0, hp[1])
		add_child(house)
		World.box(house, Vector3(0, 0.85, 0), Vector3(2.1, 1.7, 1.8), hp[2])
		var roof := World.box(house, Vector3(0, 2.05, 0), Vector3(2.5, 0.28, 2.15), hp[3])
		roof.rotation.z = deg_to_rad(0)
		World.box(house, Vector3(0, 2.3, 0), Vector3(1.7, 0.5, 1.6), hp[3])
		World.box(house, Vector3(0, 0.6, 0.93), Vector3(0.55, 1.15, 0.08), Color(0.55, 0.38, 0.25))
		World.box(house, Vector3(-0.62, 1.15, 0.93), Vector3(0.45, 0.45, 0.08), Color(0.65, 0.88, 1.0))
		World.box(house, Vector3(0.62, 1.15, 0.93), Vector3(0.45, 0.45, 0.08), Color(0.65, 0.88, 1.0))
	# Trees, rocks, flowers, fences, lamps
	var tree_spots := [[-9.5, -1.5, 1.2], [-6.0, -2.2, 1.0], [-2.8, -3.4, 1.25], [0.4, -2.6, 0.95], [3.4, -3.2, 1.15], [9.3, -2.6, 1.3], [-8.6, 2.4, 0.9], [8.8, 1.6, 1.0], [-1.2, -5.6, 1.1], [4.8, 2.2, 0.85]]
	for ts in tree_spots:
		trees.append(World.make_tree(self, Vector3(ts[0], 0, ts[1]), ts[2]))
	for i in 14:
		World.sphere(self, Vector3(-10.0 + float(i) * 1.55 + sin(float(i) * 3.1), 0.16, -0.8 + cos(float(i) * 2.3) * 2.4), Vector3(0.5, 0.34, 0.42), Color(0.72, 0.76, 0.8))
	for i in 30:
		var fx := -10.5 + float(i % 10) * 2.2 + sin(float(i) * 4.7) * 0.7
		var fz := -5.5 + float(i / 10) * 3.2 + cos(float(i) * 3.3) * 0.8
		World.cyl(self, Vector3(fx, 0.16, fz), 0.035, 0.32, Color(0.3, 0.65, 0.35))
		World.sphere(self, Vector3(fx, 0.4, fz), Vector3.ONE * 0.2, [Color(1, 0.55, 0.6), Color(1, 0.8, 0.35), Color(0.8, 0.62, 1), Color.WHITE][i % 4])
	for i in 8:
		World.box(self, Vector3(-8.5 + i * 0.85, 0.32, 2.55), Vector3(0.12, 0.64, 0.12), Color(0.98, 0.95, 0.9))
	World.box(self, Vector3(-5.5, 0.48, 2.55), Vector3(6.4, 0.1, 0.08), Color(0.98, 0.95, 0.9))
	# River channel carved mountain to sea, always visible saturated blue
	var pts := [Vector3(5.6, 0.1, -2.6), Vector3(4.2, 0.1, -1.1), Vector3(2.9, 0.1, 0.5), Vector3(1.7, 0.1, 2.0), Vector3(0.9, 0.1, 3.6), Vector3(0.6, 0.1, 5.2)]
	for i in pts.size() - 1:
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var mid := (a + b) / 2.0
		var under := World.box(self, mid + Vector3(0, 0.0, 0), Vector3(a.distance_to(b) + 0.55, 0.16, 1.55), Color(0.35, 0.68, 0.95))
		under.rotation.y = -atan2(b.z - a.z, b.x - a.x)
		river_under.append(under)
		var seg := World.box(self, mid + Vector3(0, 0.1, 0), Vector3(a.distance_to(b) + 0.5, 0.16, 1.2), Color(0.05, 0.42, 1.0))
		seg.rotation.y = -atan2(b.z - a.z, b.x - a.x)
		river_segments.append(seg)
		for k in 3:
			var foam := World.sphere(self, a.lerp(b, float(k + 1) / 4.0) + Vector3(0, 0.22, 0), Vector3(0.42, 0.1, 0.2), Color(0.85, 0.95, 1.0))
			foam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Sandy banks flanking the carved river channel
	for i in pts.size() - 1:
		var a2: Vector3 = pts[i]
		var b2: Vector3 = pts[i + 1]
		for side_sign in [-1.0, 1.0]:
			var perp: Vector3 = Vector3(-(b2.z - a2.z), 0, b2.x - a2.x).normalized() * 0.95 * side_sign
			var bank := World.box(self, (a2 + b2) / 2.0 + perp + Vector3(0, 0.03, 0), Vector3(a2.distance_to(b2) + 0.4, 0.12, 0.42), Color(0.96, 0.86, 0.6))
			bank.rotation.y = -atan2(b2.z - a2.z, b2.x - a2.x)
			bank.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Shoreline foam where sea meets sand
	for i in 16:
		var foam2 := World.sphere(self, Vector3(-11.0 + i * 1.45, 0.12, 4.15 + sin(float(i) * 1.7) * 0.18), Vector3(0.85, 0.1, 0.3), Color(0.95, 0.99, 1.0))
		foam2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Grass tufts for ground texture variation
	for i in 42:
		var gx := -11.0 + float(i % 11) * 2.1 + sin(float(i) * 5.3) * 0.8
		var gz := -6.0 + float(i / 11) * 2.7 + cos(float(i) * 4.1) * 0.7
		var tuft := World.cone(self, Vector3(gx, 0.22, gz), 0.22, 0.45, Color(0.16, 0.52, 0.2))
		tuft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 4:
		var mk := World.sphere(self, pts[i + 1] + Vector3(0, 0.85, 0), Vector3.ONE * 0.6, Color(1.0, 0.72, 0.12))
		var ring := World.torus(self, pts[i + 1] + Vector3(0, 0.85, 0.1), 0.4, 0.53, Color.WHITE)
		ring.visible = false
		river_rings.append(ring)
		mk.visible = false
		river_markers.append(mk)
	# Puddles with countable drops on grass
	for side in 2:
		var px := -3.4 if side == 0 else -0.6
		var disc := World.cyl(self, Vector3(px, 0.1, 1.6), 1.05, 0.14, Color(0.2, 0.58, 1.0))
		disc.visible = false
		puddle_discs.append(disc)
		var n := 4 if side == 0 else 3
		for i in n:
			var offs := [-0.62, -0.21, 0.21, 0.62]
			var d := World.sphere(self, Vector3(px + offs[i], 0.55, 1.6 + (0.28 if i % 2 == 0 else -0.2)), Vector3(0.46, 0.64, 0.46), Color(0.1, 0.48, 1.0))
			d.visible = false
			puddle_drops.append(d)
	# Characters in world
	sun = World.make_sun(self)
	sun["root"].position = Vector3(-5.5, 5.2, -3.5)
	cloud = World.make_cloud(self)
	cloud["root"].position = Vector3(1.5, 5.2, -3.0)
	cloud["root"].scale = Vector3.ONE * 0.01
	cloud["root"].visible = false
	droplet = World.make_droplet(self)
	droplet["root"].position = Vector3(-3.5, 0.75, 4.4)
	World.set_mood(droplet["face"], "sad")
	avatar = World.make_avatar(self, avatar_kind)
	avatar["root"].position = Vector3(-1.2, 0, 2.2)
	avatar["root"].rotation.y = deg_to_rad(-14)
	for i in 8:
		var v := World.make_droplet(self, Color(0.45, 0.75, 1.0))
		v["root"].scale = Vector3.ONE * 0.55
		v["root"].position = Vector3(-5.0 + (i % 4) * 1.6, 1.6 + (i / 4) * 1.4, 2.6)
		v["root"].visible = false
		vapor_drops.append(v)
	for i in 3:
		var sw := World.sphere(self, Vector3(-6.8, 2.6 + i * 0.7, 1.4), Vector3(1.9, 0.2, 0.2), Color(0.9, 0.97, 1.0))
		sw.rotation.z = deg_to_rad(8)
		sw.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sw.visible = false
		wind_swirls.append(sw)
	vapor_p = World.particles(self, Vector3(-4.0, 0.4, 4.2), 46, Color(0.88, 0.96, 1.0, 0.85), Vector3.UP, 1.7, 24, 2.2, 0.24, Vector3(0, 0.4, 0))
	rain_p = World.particles(self, Vector3(2.5, 4.6, -1.0), 260, Color(0.2, 0.5, 1.0), Vector3.DOWN, 6.5, 8, 0.95, 0.3, Vector3(0, -3, 0))
	splash_p = World.particles(self, Vector3(0.6, 0.4, 5.0), 50, Color(0.65, 0.9, 1.0), Vector3.UP, 2.8, 42, 0.8, 0.17, Vector3(0, -5, 0), true)
	confetti_p = World.particles(self, Vector3(0, 6.2, 0.5), 170, Color(1.0, 0.65, 0.35), Vector3.DOWN, 1.5, 55, 2.6, 0.2, Vector3(0, -1.5, 0), true)
	frost_p = World.particles(self, Vector3(-1.5, 5.4, 0.8), 100, Color(0.78, 0.92, 1.0), Vector3.DOWN, 1.1, 30, 2.4, 0.15, Vector3(0, -0.7, 0))
	avatar_stage = Node3D.new()
	add_child(avatar_stage)
	var stage_base := World.cyl(avatar_stage, Vector3(0, 0.12, 0.6), 1.0, 0.24, Color(0.98, 0.88, 0.62))
	stage_base.scale = Vector3(6.2, 1.0, 2.0)
	avatar_stage.visible = false

func rebuild_avatar() -> void:
	var old_pos: Vector3 = avatar["root"].position
	avatar["root"].queue_free()
	avatar = World.make_avatar(self, avatar_kind)
	avatar["root"].position = old_pos
	avatar["root"].rotation.y = deg_to_rad(-18)

# ---------- audio ----------
func build_audio() -> void:
	for snd in ["music", "pop", "click", "success", "wrong", "rain", "splash", "wind"]:
		var p := AudioStreamPlayer.new()
		var stream: AudioStreamWAV = load("res://assets/audio/" + snd + ".wav")
		if snd == "music" or snd == "rain":
			stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
			stream.loop_begin = 0
			stream.loop_end = int(stream.get_length() * stream.mix_rate)
		p.stream = stream
		p.volume_db = -14.0 if snd == "music" else -6.0
		add_child(p)
		players[snd] = p
	if not muted:
		players["music"].play()

func sfx(snd: String) -> void:
	if muted:
		return
	players[snd].play()

func toggle_language() -> void:
	if stage == "name":
		var f: LineEdit = overlay.find_child("NameField", true, false)
		if f != null:
			name_draft = f.text
	lang = "en" if lang == "id" else "id"
	lang_btn.text = "ID" if lang == "id" else "EN"
	write_save()
	sfx("click")
	match stage:
		"lang":
			show_language()
		"name":
			show_name()
		"avatar":
			show_avatar()
		"board":
			show_board()
		"badge":
			show_badge(false)
		"map":
			show_map()
		"stickers":
			show_stickers()
		"story":
			set_prompt(t("story" + str(story_beat + 1)))
			action_btn.text = t("next")
		"sun":
			set_prompt(t("sun"), t("sun_word"))
			action_btn.text = t("hold_sun")
		"count":
			set_prompt(t("count"), t("sun_word"))
		"cold":
			set_prompt(t("cold"), t("cold_word"))
			action_btn.text = t("blow")
		"squeeze":
			set_prompt(t("squeeze"), t("squeeze_word"))
			action_btn.text = t("squeeze_btn")
		"payoff":
			set_prompt(t("payoff"), t("squeeze_word"))
			action_btn.text = t("next")
		"add":
			if transitioning:
				set_prompt(t("add_done"), t("squeeze_word"))
			elif add_wrong == 1:
				set_prompt(t("add_hint") + "\n" + t("add"), t("squeeze_word"))
			else:
				set_prompt(t("add"), t("squeeze_word"))
		"river":
			set_prompt(t("river_done") if river_step >= 4 else t("river"), t("river_word"))

func begin_transition() -> bool:
	# Overlay double-tap guard. Test harness calls screens directly, skip there.
	if test_mode:
		return true
	if transitioning:
		return false
	transitioning = true
	get_tree().create_timer(0.25).timeout.connect(func() -> void: transitioning = false)
	return true

func set_muted(v: bool) -> void:
	muted = v
	write_save()
	if muted:
		for p in players.values():
			p.stop()
	else:
		players["music"].play()
		if stage == "squeeze" and holding:
			players["rain"].play()
	mute_btn.text = "Diam" if muted else "Suara"

# ---------- UI ----------
func style_btn(b: Button, bg: Color, font_size: int = 34) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.corner_radius_top_left = 26
	sb.corner_radius_top_right = 26
	sb.corner_radius_bottom_left = 26
	sb.corner_radius_bottom_right = 26
	sb.content_margin_left = 24
	sb.content_margin_right = 24
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	b.add_theme_stylebox_override("normal", sb)
	var sb2 := sb.duplicate() as StyleBoxFlat
	sb2.bg_color = bg.lightened(0.12)
	b.add_theme_stylebox_override("hover", sb2)
	b.add_theme_stylebox_override("pressed", sb2)
	b.add_theme_color_override("font_color", Color(0.13, 0.2, 0.35))
	b.add_theme_color_override("font_hover_color", Color(0.13, 0.2, 0.35))
	b.add_theme_color_override("font_pressed_color", Color(0.13, 0.2, 0.35))
	b.add_theme_color_override("font_focus_color", Color(0.13, 0.2, 0.35))
	b.add_theme_font_size_override("font_size", font_size)

func make_label(text: String, size: int, color: Color = Color(0.13, 0.2, 0.35)) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

func pill_label(text: String, size: int, color: Color = Color(0.13, 0.2, 0.35)) -> Label:
	var l := make_label(text, size, color)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.clip_text = true
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(1, 1, 1, 1.0)
	bg.corner_radius_top_left = 26
	bg.corner_radius_top_right = 26
	bg.corner_radius_bottom_left = 26
	bg.corner_radius_bottom_right = 26
	bg.content_margin_left = 26
	bg.content_margin_right = 26
	bg.content_margin_top = 6
	bg.content_margin_bottom = 6
	l.add_theme_stylebox_override("normal", bg)
	return l

func build_ui() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	# Word chip top-left
	word_label = make_label("", 25, Color.WHITE)
	word_label.set_anchors_preset(Control.PRESET_TOP_LEFT)
	word_label.position = Vector2(14, 78)
	word_label.size = Vector2(236, 44)
	var chip := StyleBoxFlat.new()
	chip.bg_color = Color(0.16, 0.45, 0.72, 0.92)
	chip.corner_radius_top_left = 24
	chip.corner_radius_top_right = 24
	chip.corner_radius_bottom_left = 24
	chip.corner_radius_bottom_right = 24
	word_label.add_theme_stylebox_override("normal", chip)
	word_label.visible = false
	ui.add_child(word_label)
	# Counter top center
	counter_label = make_label("", 64, Color(0.13, 0.35, 0.65))
	counter_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	counter_label.position = Vector2(-120, 70)
	counter_label.size = Vector2(240, 100)
	ui.add_child(counter_label)
	# Mute top-right
	mute_btn = Button.new()
	mute_btn.text = "Diam" if muted else "Suara"
	mute_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	mute_btn.position = Vector2(-132, 12)
	mute_btn.size = Vector2(118, 62)
	style_btn(mute_btn, Color(1, 1, 1, 0.92), 27)
	mute_btn.pressed.connect(func() -> void: set_muted(not muted))
	ui.add_child(mute_btn)
	lang_btn = Button.new()
	lang_btn.text = "ID" if lang == "id" else "EN"
	lang_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	lang_btn.position = Vector2(-218, 12)
	lang_btn.size = Vector2(78, 62)
	style_btn(lang_btn, Color(1, 1, 1, 0.92), 32)
	lang_btn.pressed.connect(toggle_language)
	ui.add_child(lang_btn)
	# Progress bar above prompt
	progress_bar = ProgressBar.new()
	progress_bar.min_value = 0
	progress_bar.max_value = 100
	progress_bar.value = 0
	progress_bar.show_percentage = false
	progress_bar.set_anchors_preset(Control.PRESET_TOP_LEFT)
	progress_bar.offset_left = 16
	progress_bar.offset_right = 250
	progress_bar.offset_top = 130
	progress_bar.offset_bottom = 150
	progress_bar.visible = false
	var pbg := StyleBoxFlat.new()
	pbg.bg_color = Color(1, 1, 1, 0.75)
	pbg.corner_radius_top_left = 12
	pbg.corner_radius_top_right = 12
	pbg.corner_radius_bottom_left = 12
	pbg.corner_radius_bottom_right = 12
	var pfill := StyleBoxFlat.new()
	pfill.bg_color = Color(1.0, 0.62, 0.25)
	pfill.corner_radius_top_left = 12
	pfill.corner_radius_top_right = 12
	pfill.corner_radius_bottom_left = 12
	pfill.corner_radius_bottom_right = 12
	progress_bar.add_theme_stylebox_override("background", pbg)
	progress_bar.add_theme_stylebox_override("fill", pfill)
	ui.add_child(progress_bar)
	# Choices row
	choices_box = HBoxContainer.new()
	choices_box.alignment = BoxContainer.ALIGNMENT_CENTER
	choices_box.add_theme_constant_override("separation", 26)
	choices_box.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	choices_box.offset_left = 40
	choices_box.offset_right = -40
	choices_box.offset_top = -150
	choices_box.offset_bottom = -24
	ui.add_child(choices_box)
	# Action button
	action_btn = Button.new()
	action_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	action_btn.position = Vector2(-292, -104)
	action_btn.size = Vector2(268, 82)
	style_btn(action_btn, Color(1.0, 0.78, 0.32), 34)
	action_btn.visible = false
	action_btn.button_down.connect(on_action_down)
	action_btn.button_up.connect(on_action_up)
	ui.add_child(action_btn)
	# Prompt bubble bottom
	var panel := PanelContainer.new()
	prompt_panel = panel
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color(1, 1, 1, 1.0)
	ps.corner_radius_top_left = 34
	ps.corner_radius_top_right = 34
	ps.corner_radius_bottom_left = 34
	ps.corner_radius_bottom_right = 34
	ps.content_margin_left = 34
	ps.content_margin_right = 34
	ps.content_margin_top = 10
	ps.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", ps)
	panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	panel.offset_left = 300
	panel.offset_right = -300
	panel.offset_top = 12
	panel.offset_bottom = 82
	ui.add_child(panel)
	prompt_label = make_label("", 24)
	prompt_label.custom_minimum_size = Vector2(460, 44)
	prompt_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	panel.add_child(prompt_label)
	# Portrait guard: game is landscape, never let portrait strand targets.
	rotate_panel = PanelContainer.new()
	var rs := StyleBoxFlat.new()
	rs.bg_color = Color(1, 1, 1, 0.97)
	rs.corner_radius_top_left = 36
	rs.corner_radius_top_right = 36
	rs.corner_radius_bottom_left = 36
	rs.corner_radius_bottom_right = 36
	rs.content_margin_left = 40
	rs.content_margin_right = 40
	rs.content_margin_top = 30
	rs.content_margin_bottom = 30
	rotate_panel.add_theme_stylebox_override("panel", rs)
	rotate_panel.set_anchors_preset(Control.PRESET_CENTER)
	rotate_panel.position = Vector2(-340, -110)
	rotate_panel.size = Vector2(680, 220)
	rotate_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var rotate_label := make_label("Putar HP-nya ya!\nTurn your phone sideways!", 44)
	rotate_panel.add_child(rotate_label)
	rotate_panel.visible = false
	ui.add_child(rotate_panel)
	# Overlay for full screens
	overlay = Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(overlay)

func clear_overlay() -> void:
	for c in overlay.get_children():
		c.queue_free()
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	choices_box.visible = true
	counter_label.visible = true

func overlay_panel(title: String) -> VBoxContainer:
	clear_overlay()
	set_camera(Vector3(0, 0, 14.5), Vector3(0, 0.7, 0.2))
	sun["root"].position = Vector3(-6.3, 2.95, -3.2)
	sun_base_scale = 0.58
	prompt_panel.visible = false
	action_btn.visible = false
	choices_box.visible = false
	counter_label.visible = false
	word_label.visible = false
	progress_bar.visible = false
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.2, 0.4, 0.6, 0.07)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dim)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 60)
	margin.add_theme_constant_override("margin_right", 60)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 30)
	overlay.add_child(margin)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 12)
	margin.add_child(v)
	mute_btn.move_to_front()
	lang_btn.move_to_front()
	if title != "":
		var tl := make_label(title, 40)
		tl.autowrap_mode = TextServer.AUTOWRAP_OFF
		tl.custom_minimum_size = Vector2(820, 62)
		tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var ts := StyleBoxFlat.new()
		ts.bg_color = Color(1, 1, 1, 1.0)
		ts.corner_radius_top_left = 24
		ts.corner_radius_top_right = 24
		ts.corner_radius_bottom_left = 24
		ts.corner_radius_bottom_right = 24
		ts.content_margin_left = 28
		ts.content_margin_right = 28
		ts.content_margin_top = 8
		ts.content_margin_bottom = 8
		tl.add_theme_stylebox_override("normal", ts)
		tl.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(tl)
	return v

func big_button(text: String, bg: Color, font_size: int = 42) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(360, 80)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	style_btn(b, bg, font_size)
	return b

func set_prompt(text: String, word: String = "") -> void:
	prompt_label.text = text
	prompt_panel.visible = text != ""
	word_label.text = word
	word_label.visible = word != ""

func set_camera(pos: Vector3, look: Vector3) -> void:
	# Isometric high angle: ignore old front pos, derive 45 degree offset from look.
	var dist := clampf(pos.z, 9.0, 15.5) * 1.0
	var vp_size := get_viewport().get_visible_rect().size
	if vp_size.y > 0.0 and vp_size.x / vp_size.y < 1.6:
		dist *= clampf(1.6 / (vp_size.x / vp_size.y), 1.0, 1.9)
	cam_target_look = look
	cam_target_pos = look + Vector3(0, dist * 0.68, dist * 0.98)

func clear_choices() -> void:
	for c in choices_box.get_children():
		c.queue_free()

# ---------- screens ----------
func show_language() -> void:
	stage = "lang"
	set_prompt("")
	action_btn.visible = false
	var v := overlay_panel("Pilih bahasa / Choose language")
	var id_btn := big_button("Bahasa Indonesia", Color(1.0, 0.78, 0.32) if lang == "id" else Color.WHITE, 46)
	var en_btn := big_button("English", Color(1.0, 0.78, 0.32) if lang == "en" else Color.WHITE, 46)
	var start_btn := big_button("Mulai" if lang == "id" else "Start", Color(0.55, 0.85, 0.55), 52)
	start_btn.custom_minimum_size = Vector2(420, 96)
	# Tapping a language only selects it. Mulai is the one way forward.
	id_btn.pressed.connect(func() -> void:
		lang = "id"
		lang_btn.text = "ID"
		write_save()
		sfx("click")
		show_language())
	en_btn.pressed.connect(func() -> void:
		lang = "en"
		lang_btn.text = "EN"
		write_save()
		sfx("click")
		show_language())
	start_btn.pressed.connect(func() -> void: pick_language(lang))
	v.add_child(id_btn)
	v.add_child(en_btn)
	v.add_child(start_btn)

func pick_language(l: String) -> void:
	if not begin_transition():
		return
	lang = l
	lang_btn.text = "ID" if lang == "id" else "EN"
	write_save()
	sfx("click")
	if player_name != "":
		# Saved name: never show name selection again.
		rebuild_avatar()
		start_story()
	else:
		show_name()

func show_name() -> void:
	stage = "name"
	droplet["root"].visible = false
	avatar["root"].visible = false
	cloud["root"].visible = false
	var v := overlay_panel(t("your_name"))
	# Keep field and button in the top half so the phone keyboard
	# opening over the bottom half never covers them.
	v.alignment = BoxContainer.ALIGNMENT_BEGIN
	var hint := pill_label(t("name_hint"), 30)
	hint.custom_minimum_size = Vector2(560, 52)
	hint.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(hint)
	var field := LineEdit.new()
	field.name = "NameField"
	field.text = name_draft if name_draft != "" else player_name
	field.placeholder_text = "KALA"
	field.max_length = 12
	field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	field.custom_minimum_size = Vector2(560, 104)
	field.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	field.virtual_keyboard_enabled = true
	field.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_DEFAULT
	field.add_theme_font_size_override("font_size", 56)
	field.add_theme_color_override("font_color", Color(0.13, 0.2, 0.35))
	field.add_theme_color_override("font_placeholder_color", Color(0.55, 0.62, 0.72))
	field.add_theme_color_override("caret_color", Color(0.9, 0.45, 0.15))
	for state in ["normal", "focus", "read_only"]:
		var fs := StyleBoxFlat.new()
		fs.bg_color = Color.WHITE
		fs.corner_radius_top_left = 28
		fs.corner_radius_top_right = 28
		fs.corner_radius_bottom_left = 28
		fs.corner_radius_bottom_right = 28
		fs.border_width_left = 5
		fs.border_width_right = 5
		fs.border_width_top = 5
		fs.border_width_bottom = 5
		fs.border_color = Color(1.0, 0.62, 0.25) if state == "focus" else Color(0.75, 0.85, 0.95)
		fs.content_margin_left = 24
		fs.content_margin_right = 24
		field.add_theme_stylebox_override(state, fs)
	v.add_child(field)
	var ok_btn := big_button(t("start"), Color(0.55, 0.85, 0.55), 52)
	ok_btn.custom_minimum_size = Vector2(420, 96)
	v.add_child(ok_btn)
	if rename_return != "":
		var cancel_btn := big_button("Batal" if lang == "id" else "Cancel", Color.WHITE, 40)
		cancel_btn.custom_minimum_size = Vector2(360, 80)
		cancel_btn.pressed.connect(func() -> void:
			if not begin_transition():
				return
			name_draft = ""
			var back := rename_return
			rename_return = ""
			if back == "stickers":
				show_stickers()
			else:
				show_map())
		v.add_child(cancel_btn)
	# Never stuck: Mulai always works, empty field falls back to KALA.
	var submit := func() -> void:
		if not begin_transition():
			return
		var entered := field.text.strip_edges()
		if entered != "":
			player_name = entered
		elif player_name == "":
			player_name = "KALA"
		name_draft = ""
		write_save()
		sfx("success")
		if rename_return != "":
			var back := rename_return
			rename_return = ""
			if back == "stickers":
				show_stickers()
			else:
				show_map()
		else:
			show_avatar()
	ok_btn.pressed.connect(submit)
	field.text_submitted.connect(func(_txt: String) -> void: submit.call())
	field.focus_entered.connect(func() -> void: field.select_all.call_deferred())
	field.grab_focus.call_deferred()

func show_avatar() -> void:
	stage = "avatar"
	clear_overlay()
	for pv in avatar_previews:
		pv["root"].queue_free()
	avatar_previews.clear()
	prompt_panel.visible = false
	action_btn.visible = false
	choices_box.visible = false
	counter_label.visible = false
	word_label.visible = false
	progress_bar.visible = false
	set_camera(Vector3(0, 0, 11.5), Vector3(0, 1.0, 0.2))
	camera.position = cam_target_pos
	camera.look_at(cam_target_look)
	sun["root"].visible = true
	sun_base_scale = 0.62
	sun["root"].position = Vector3(-6.4, 2.9, -3.2)
	cloud["root"].visible = false
	avatar["root"].visible = false
	droplet["root"].visible = false
	avatar_stage.visible = true
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var title := pill_label(t("hello") % player_name + "  " + t("pick_avatar"), 38)
	title.clip_text = false
	title.set_anchors_preset(Control.PRESET_CENTER_TOP)
	var title_w := minf(get_viewport().get_visible_rect().size.x - 300.0, 1020.0)
	title.position = Vector2(-title_w / 2.0, 16)
	title.size = Vector2(title_w, 72)
	overlay.add_child(title)
	var names: Array = t("avatars")
	var cols := [Color(1, 0.82, 0.62), Color(0.75, 0.88, 0.95), Color(0.7, 0.85, 1), Color(1, 0.8, 0.72)]
	var vp := get_viewport().get_visible_rect().size
	var projs: Array = []
	for i in 4:
		var prev = World.make_avatar(self, i)
		prev["root"].position = Vector3(-6.5 + i * 2.6, 0.25, 0.2)
		prev["root"].scale = Vector3.ONE * 1.42
		avatar_previews.append(prev)
		projs.append(camera.unproject_position(prev["root"].position + Vector3(0, 0.8, 0)))
	for i in 4:
		var prev = avatar_previews[i]
		var b := Button.new()
		b.text = names[i]
		b.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
		var spacing := 260.0
		if i < 3:
			spacing = absf(projs[i + 1].x - projs[i].x)
		elif i > 0:
			spacing = absf(projs[i].x - projs[i - 1].x)
		var bw := clampf(spacing * 0.94, 130.0, 230.0)
		var proj: Vector2 = projs[i]
		b.position = Vector2(clampf(proj.x, bw / 2.0 + 8.0, vp.x - bw / 2.0 - 8.0) - bw / 2.0, -205)
		b.size = Vector2(bw, 88)
		style_btn(b, cols[i], 25)
		var kind := i
		b.pressed.connect(func() -> void:
			if not begin_transition():
				return
			avatar_kind = kind
			write_save()
			for pv in avatar_previews:
				pv["root"].queue_free()
			avatar_previews.clear()
			avatar_stage.visible = false
			rebuild_avatar()
			sfx("success")
			start_story())
		overlay.add_child(b)
	mute_btn.move_to_front()
	lang_btn.move_to_front()

# ---------- story and stages ----------
func start_story() -> void:
	kill_tweens()
	holding = false
	hold_valid = false
	splash_p.emitting = false
	confetti_p.emitting = false
	clear_overlay()
	avatar_stage.visible = false
	sun["root"].visible = true
	avatar["root"].visible = true
	droplet["root"].visible = true
	clear_choices()
	story_beat = 0
	stage = "story"
	progress = 0
	counted = 0
	add_wrong = 0
	river_step = 0
	# Reset world state for replay
	cloud["root"].visible = false
	cloud["root"].scale = Vector3.ONE * 0.01
	World.set_cloud_grey(cloud, 0)
	droplet_base_scale = 1.55
	droplet["root"].position = Vector3(-3.2, 0.85, 3.9)
	World.set_mood(droplet["face"], "sad")
	sun_base_scale = 0.72
	sun["root"].position = Vector3(-6.1, 3.0, -2.6)
	avatar["root"].position = Vector3(-0.8, 0, 2.0)
	avatar["root"].scale = Vector3.ONE * 0.95
	World.set_mood(sun["face"], "happy")
	for v in vapor_drops:
		v["root"].visible = false
	for s in river_segments:
		s.visible = true
	for m in river_markers:
		m.visible = false
	for r in river_rings:
		r.visible = false
	for u in river_under:
		u.visible = true
	frost_p.emitting = false
	for d in puddle_drops:
		d.visible = false
	for d in puddle_discs:
		d.visible = false
	for w in wind_swirls:
		w.visible = false
	rain_p.emitting = false
	vapor_p.emitting = false
	set_camera(Vector3(0, 0, 11.5), Vector3(-1.2, 1.0, 0.6))
	set_prompt(t("story1"))
	action_btn.text = t("next")
	action_btn.visible = true
	progress_bar.visible = false
	counter_label.text = ""

func story_next() -> void:
	if transitioning and not test_mode:
		return
	transitioning = true
	get_tree().create_timer(0.35).timeout.connect(func() -> void: transitioning = false)
	story_beat += 1
	sfx("click")
	if story_beat == 1:
		World.set_mood(droplet["face"], "wow")
		sun_base_scale = 1.0
		var tw := mk_tween()
		tw.tween_property(sun["root"], "position", Vector3(-5.6, 3.5, -2.0), 0.8).set_trans(Tween.TRANS_SINE)
		droplet_base_scale = 1.25
		tw.parallel().tween_property(droplet["root"], "position", Vector3(-1.8, 0.85, 3.2), 0.8).set_trans(Tween.TRANS_SINE)
		set_camera(Vector3(0, 0, 11.5), Vector3(-1.6, 1.4, 0.2))
		set_prompt(t("story2"))
	elif story_beat == 2:
		World.set_mood(droplet["face"], "happy")
		droplet_base_scale = 1.4
		var tw2 := mk_tween()
		tw2.tween_property(droplet["root"], "position", Vector3(-2.6, 0.85, 3.6), 0.7).set_trans(Tween.TRANS_SINE)
		set_camera(Vector3(0, 0, 11.5), Vector3(-1.4, 1.2, 0.4))
		set_prompt(t("story3"))
	else:
		start_sun()

func start_sun() -> void:
	stage = "sun"
	progress = 0
	set_prompt(t("sun"), t("sun_word"))
	action_btn.text = t("hold_sun")
	action_btn.visible = true
	progress_bar.visible = true
	progress_bar.value = 0
	sun_base_scale = 1.0
	sun["root"].position = Vector3(-5.6, 3.5, -1.5)
	droplet_base_scale = 1.15
	droplet["root"].position = Vector3(-4.2, 0.75, 4.3)
	avatar["root"].position = Vector3(0.6, 0, 1.8)
	vapor_p.position = Vector3(-4.2, 0.4, 4.3)
	set_camera(Vector3(0, 0, 11.8), Vector3(-2.0, 1.3, 0.8))

func sun_complete() -> void:
	stage = "count"
	progress_bar.visible = false
	action_btn.visible = false
	vapor_p.emitting = true
	World.set_mood(droplet["face"], "wow")
	set_prompt(t("count"), t("sun_word"))
	counted = 0
	counter_label.text = "0"
	sun_base_scale = 0.72
	sun["root"].position = Vector3(-6.2, 3.0, -2.8)
	droplet_base_scale = 1.0
	droplet["root"].position = Vector3(-6.2, 0.75, 3.8)
	avatar["root"].position = Vector3(6.9, 0, 0.7)
	set_camera(Vector3(0, 0, 12.0), Vector3(-1.8, 1.5, 0.6))
	vapor_home.clear()
	for i in vapor_drops.size():
		var v = vapor_drops[i]
		var home := Vector3(-5.8 + (i % 4) * 1.55, 1.45 + (i / 4) * 1.65 + (i % 4) * 0.32, 3.5 - (i / 4) * 1.5)
		vapor_home.append(home)
		v["root"].position = home
		v["root"].visible = true
		v["root"].scale = Vector3.ONE * 0.01
		var tw := mk_tween()
		tw.tween_property(v["root"], "scale", Vector3.ONE * 0.72, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	sfx("success")

func tap_vapor(v: Dictionary) -> void:
	if not v["root"].visible:
		return
	v["root"].visible = false
	counted += 1
	counter_label.text = str(counted)
	sfx("pop")
	if counted >= 8:
		counter_label.text = ""
		start_cold()

func start_cold() -> void:
	stage = "cold"
	progress = 0
	cold_failed_taps = 0
	vapor_p.emitting = false
	sun["root"].visible = false
	droplet_base_scale = 0.9
	droplet["root"].position = Vector3(-6.2, 0.75, 3.8)
	avatar["root"].position = Vector3(5.7, 0, 2.9)
	vapor_home.clear()
	for i in vapor_drops.size():
		var v = vapor_drops[i]
		var home := Vector3(-4.6 + (i % 4) * 1.15, 1.8 + (i / 4) * 1.45 + (i % 4) * 0.42, 3.4 - (i / 4) * 1.4)
		vapor_home.append(home)
		v["root"].visible = true
		v["root"].scale = Vector3.ONE * 0.55
		v["root"].position = home
	for i in wind_swirls.size():
		wind_swirls[i].visible = true
		wind_swirls[i].position = Vector3(-6.7, 2.6 + i * 0.7, 1.6)
	# Faint forming cloud the vapor gathers into, grows with progress
	cloud["root"].visible = true
	cloud["root"].position = Vector3(0.6, 4.55, -2.6)
	cloud["root"].scale = Vector3.ONE * 0.42
	World.set_cloud_color(cloud, Color(0.78, 0.88, 0.99))
	World.set_mood(cloud["face"], "sleepy")
	frost_p.position = Vector3(-1.8, 5.4, 0.8)
	frost_p.emitting = true
	set_camera(Vector3(0, 0, 12.2), Vector3(-1.0, 1.7, 0.2))
	set_prompt(t("cold"), t("cold_word"))
	action_btn.text = t("blow")
	action_btn.visible = true
	progress_bar.visible = true
	progress_bar.value = 0
	sfx("wind")

func cold_complete() -> void:
	holding = false
	hold_valid = false
	if players.has("wind"):
		players["wind"].stop()
	stage = "squeeze"
	progress = 0
	for v in vapor_drops:
		v["root"].visible = false
	for w in wind_swirls:
		w.visible = false
	frost_p.emitting = false
	sun["root"].visible = true
	sun_base_scale = 0.68
	sun["root"].position = Vector3(-6.2, 3.0, -2.8)
	cloud["root"].visible = true
	cloud["root"].position = Vector3(1.8, 4.05, -1.2)
	rain_p.position = Vector3(1.8, 3.3, 0.0)
	var tw := mk_tween()
	tw.tween_property(cloud["root"], "scale", Vector3.ONE * 1.12, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	World.set_mood(cloud["face"], "giggly")
	World.set_cloud_grey(cloud, 0.15)
	droplet_base_scale = 0.95
	droplet["root"].position = Vector3(-4.6, 0.75, 3.6)
	avatar["root"].position = Vector3(6.6, 0, 2.7)
	set_camera(Vector3(0, 0, 12.0), Vector3(0.2, 1.7, 0.2))
	set_prompt(t("squeeze"), t("squeeze_word"))
	action_btn.text = t("squeeze_btn")
	action_btn.visible = true
	progress_bar.visible = true
	progress_bar.value = 0
	sfx("success")

func squeeze_complete() -> void:
	stage = "payoff"
	progress_bar.visible = false
	action_btn.visible = false
	rain_p.emitting = false
	if players.has("rain"):
		players["rain"].stop()
	World.set_cloud_grey(cloud, 0)
	World.set_mood(cloud["face"], "giggly")
	cloud["root"].scale = Vector3.ONE * 0.95
	cloud["root"].position = Vector3(5.7, 4.5, -2.6)
	sun_base_scale = 0.72
	sun["root"].position = Vector3(-4.4, 4.0, -3.2)
	for d in puddle_drops:
		d.visible = true
	for d in puddle_discs:
		d.visible = true
	# Tetes lands big and visible on the mountain slope
	droplet_base_scale = 2.2
	var tw2 := mk_tween()
	tw2.tween_property(droplet["root"], "position", Vector3(4.5, 2.35, -1.6), 0.9).set_trans(Tween.TRANS_SINE)
	World.set_mood(droplet["face"], "giggly")
	avatar["root"].position = Vector3(0.4, 0, 1.7)
	set_camera(Vector3(0, 0, 11.0), Vector3(2.4, 1.7, -0.8))
	splash_p.position = Vector3(4.7, 1.7, -1.7)
	splash_p.restart()
	confetti_p.position = Vector3(3.2, 7.0, -4.6)
	confetti_p.restart()
	set_prompt("", t("squeeze_word"))
	action_btn.text = t("next")
	get_tree().create_timer(0.55).timeout.connect(func() -> void:
		if stage == "payoff":
			set_prompt(t("payoff"), t("squeeze_word"))
			action_btn.visible = true)

func show_add() -> void:
	stage = "add"
	action_btn.visible = false
	confetti_p.emitting = false
	set_camera(Vector3(0, 0, 11.8), Vector3(-1.2, 1.2, 0.8))
	sun_base_scale = 0.72
	sun["root"].position = Vector3(-6.2, 3.0, -2.8)
	cloud["root"].position = Vector3(1.2, 5.0, -3.5)
	cloud["root"].scale = Vector3.ONE * 0.75
	droplet_base_scale = 1.0
	droplet["root"].position = Vector3(-4.9, 0.8, 3.5)
	avatar["root"].position = Vector3(-6.2, 0, 0.7)
	set_prompt(t("add"), t("squeeze_word"))
	clear_choices()
	for n in [6, 7, 8]:
		var b := Button.new()
		b.text = str(n)
		b.custom_minimum_size = Vector2(150, 120)
		style_btn(b, Color.WHITE, 58)
		var val: int = n
		b.pressed.connect(func() -> void: answer_add(val, b))
		choices_box.add_child(b)
	sfx("splash")

func answer_add(val: int, b: Button) -> void:
	if transitioning and not test_mode:
		return
	var now := Time.get_ticks_msec()
	if val != 7 and now - last_add_tap_msec < 600 and not test_mode:
		return
	last_add_tap_msec = now
	if val == 7:
		transitioning = true
		clear_choices()
		set_prompt(t("add_done"), t("squeeze_word"))
		sfx("success")
		var token := stage_token
		await get_tree().create_timer(1.4).timeout
		if token != stage_token:
			return
		transitioning = false
		start_river()
	else:
		add_wrong += 1
		sfx("wrong")
		var tw := mk_tween()
		var x := b.position.x
		tw.tween_property(b, "position:x", x - 14, 0.06)
		tw.tween_property(b, "position:x", x + 14, 0.12)
		tw.tween_property(b, "position:x", x, 0.06)
		if add_wrong >= 2:
			# Show right answer with explanation, move on. No fail state.
			set_prompt(t("add_done"), t("squeeze_word"))
			for c in choices_box.get_children():
				if c.text == "7":
					style_btn(c, Color(0.6, 0.9, 0.6), 58)
			transitioning = true
			var token2 := stage_token
			await get_tree().create_timer(1.8).timeout
			if token2 != stage_token:
				return
			transitioning = false
			clear_choices()
			start_river()
		else:
			set_prompt(t("add_hint") + "\n" + t("add"), t("squeeze_word"))

func start_river() -> void:
	stage = "river"
	river_step = 0
	action_btn.visible = false
	progress_bar.visible = false
	set_prompt(t("river"), t("river_word"))
	set_camera(Vector3(0, 0, 13.0), Vector3(1.6, 0.9, 0.6))
	sun_base_scale = 0.66
	sun["root"].position = Vector3(-6.2, 3.0, -3.0)
	cloud["root"].visible = false
	avatar["root"].position = Vector3(7.5, 0, 3.1)
	droplet_base_scale = 1.65
	droplet["root"].position = Vector3(5.35, 1.5, -2.35)
	for u in river_under:
		u.visible = true
	for mk in river_markers:
		mk.visible = true
	for r in river_rings:
		r.visible = true

func tap_marker(i: int) -> void:
	if i != river_step:
		# Future marker: wiggle via _process so scale is not overwritten.
		marker_wiggle = i
		marker_wiggle_until = Time.get_ticks_msec() + 450
		sfx("click")
		return
	river_markers[i].visible = false
	river_rings[i].visible = false
	river_segments[i].visible = true
	sfx("splash")
	splash_p.position = river_segments[i].position + Vector3(0, 0.3, 0)
	splash_p.restart()
	river_step += 1
	var targets := [Vector3(4.2, 1.0, -1.1), Vector3(2.9, 1.0, 0.5), Vector3(1.7, 1.0, 2.0), Vector3(0.8, 0.95, 4.2)]
	var tw := mk_tween()
	tw.tween_property(droplet["root"], "position", targets[i], 0.65).set_trans(Tween.TRANS_SINE)
	if river_step < 4:
		river_markers[river_step].visible = true
		river_rings[river_step].visible = true
	else:
		World.set_mood(droplet["face"], "giggly")
		set_prompt(t("river_done"), t("river_word"))
		sfx("success")
		var token := stage_token
		await get_tree().create_timer(1.6).timeout
		if token == stage_token and stage == "river":
			show_board()

func show_board() -> void:
	splash_p.emitting = false
	confetti_p.emitting = false
	stage = "board"
	action_btn.visible = false
	set_prompt("")
	var v := overlay_panel(t("board_title"))
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 16)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(grid)
	var rows: Array = t("board")
	var icons := ["1", "2", "3", "4"]
	var cols := [Color(1.0, 0.85, 0.45), Color(0.85, 0.92, 1.0), Color(0.6, 0.8, 1.0), Color(0.55, 0.9, 0.8)]
	for i in rows.size():
		var card := PanelContainer.new()
		var cs := StyleBoxFlat.new()
		cs.bg_color = Color(0.16, 0.32, 0.28)
		cs.corner_radius_top_left = 28
		cs.corner_radius_top_right = 28
		cs.corner_radius_bottom_left = 28
		cs.corner_radius_bottom_right = 28
		cs.content_margin_left = 22
		cs.content_margin_right = 22
		cs.content_margin_top = 20
		cs.content_margin_bottom = 20
		card.add_theme_stylebox_override("panel", cs)
		card.custom_minimum_size = Vector2(238, 292)
		grid.add_child(card)
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 12)
		card.add_child(cv)
		cv.add_child(make_label(icons[i], 84, cols[i]))
		cv.add_child(make_label(rows[i][0], 27, Color(1.0, 0.85, 0.45)))
		cv.add_child(make_label(rows[i][1], 24, Color.WHITE))
	var cycle := make_label("1 > 2 > 3 > 4 > 1", 36, Color(0.13, 0.35, 0.65))
	cycle.autowrap_mode = TextServer.AUTOWRAP_OFF
	cycle.custom_minimum_size = Vector2(420, 52)
	cycle.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var cyc_bg := StyleBoxFlat.new()
	cyc_bg.bg_color = Color(1, 1, 1, 0.94)
	cyc_bg.corner_radius_top_left = 24
	cyc_bg.corner_radius_top_right = 24
	cyc_bg.corner_radius_bottom_left = 24
	cyc_bg.corner_radius_bottom_right = 24
	cycle.add_theme_stylebox_override("normal", cyc_bg)
	v.add_child(cycle)
	var next_btn := big_button(t("next"), Color(1.0, 0.78, 0.32), 44)
	next_btn.pressed.connect(func() -> void:
		if begin_transition():
			show_badge())
	v.add_child(next_btn)


func show_badge(celebrate: bool = true) -> void:
	stage = "badge"
	has_badge = true
	write_save()
	clear_overlay()
	prompt_panel.visible = false
	action_btn.visible = false
	choices_box.visible = false
	counter_label.visible = false
	word_label.visible = false
	progress_bar.visible = false
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Celebration scene: whole cast on stage, confetti falling
	avatar_stage.visible = true
	sun["root"].visible = true
	sun_base_scale = 0.66
	sun["root"].position = Vector3(-6.2, 3.0, -2.8)
	cloud["root"].visible = true
	cloud["root"].position = Vector3(6.4, 3.6, -3.0)
	cloud["root"].scale = Vector3.ONE * 0.78
	World.set_cloud_grey(cloud, 0)
	World.set_mood(cloud["face"], "giggly")
	droplet_base_scale = 1.35
	droplet["root"].position = Vector3(-2.8, 0.95, 1.9)
	World.set_mood(droplet["face"], "giggly")
	avatar["root"].visible = true
	avatar["root"].position = Vector3(2.8, 0, 1.7)
	set_camera(Vector3(0, 0, 12.0), Vector3(0, 1.3, 0.2))
	confetti_p.position = Vector3(0, 7.0, -4.2)
	if celebrate:
		confetti_p.restart()
		sfx("success")
	var vp := get_viewport().get_visible_rect().size
	var title := pill_label(t("badge"), 35)
	title.set_anchors_preset(Control.PRESET_CENTER_TOP)
	title.position = Vector2(-450, 84)
	title.size = Vector2(900, 68)
	overlay.add_child(title)
	# Big badge medallion center
	var medallion := PanelContainer.new()
	var ms := StyleBoxFlat.new()
	ms.bg_color = Color(1.0, 0.78, 0.25)
	ms.corner_radius_top_left = 110
	ms.corner_radius_top_right = 110
	ms.corner_radius_bottom_left = 110
	ms.corner_radius_bottom_right = 110
	ms.border_width_left = 10
	ms.border_width_right = 10
	ms.border_width_top = 10
	ms.border_width_bottom = 10
	ms.border_color = Color(0.95, 0.55, 0.15)
	medallion.add_theme_stylebox_override("panel", ms)
	medallion.set_anchors_preset(Control.PRESET_CENTER_TOP)
	medallion.position = Vector2(-110, 160)
	medallion.size = Vector2(220, 220)
	overlay.add_child(medallion)
	var star := make_label("Hujan!", 54, Color.WHITE)
	star.autowrap_mode = TextServer.AUTOWRAP_OFF
	star.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	medallion.add_child(star)
	var sticker_line := pill_label(t("sticker"), 28)
	sticker_line.clip_text = false
	sticker_line.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	sticker_line.position = Vector2(-430, -190)
	sticker_line.size = Vector2(860, 56)
	overlay.add_child(sticker_line)
	# Cloud sticker flies from medallion toward the sticker book button
	var fly := make_label("Awan", 44, Color(0.35, 0.65, 1.0))
	fly.name = "FlyLabel"
	fly.set_anchors_preset(Control.PRESET_TOP_LEFT)
	fly.position = Vector2(vp.x / 2.0 - 70, 190)
	fly.size = Vector2(140, 80)
	overlay.add_child(fly)
	fly.visible = celebrate
	var ftw := mk_tween()
	ftw.tween_interval(0.15)
	ftw.tween_property(fly, "position", Vector2(170, vp.y - 120), 1.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	ftw.parallel().tween_property(fly, "scale", Vector2(0.5, 0.5), 1.7)
	var stickers_btn := big_button(t("stickers"), Color(1.0, 0.85, 0.45), 42)
	stickers_btn.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	stickers_btn.position = Vector2(60, -128)
	stickers_btn.size = Vector2(360, 96)
	stickers_btn.pressed.connect(func() -> void:
		if begin_transition():
			show_stickers())
	overlay.add_child(stickers_btn)
	var again := big_button(t("again"), Color(0.55, 0.85, 0.55), 42)
	again.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	again.position = Vector2(-180, -128)
	again.size = Vector2(360, 96)
	again.pressed.connect(func() -> void:
		if begin_transition():
			start_story())
	overlay.add_child(again)
	var map_btn := big_button(t("map"), Color.WHITE, 42)
	map_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	map_btn.position = Vector2(-420, -128)
	map_btn.size = Vector2(360, 96)
	map_btn.pressed.connect(func() -> void:
		if begin_transition():
			show_map())
	overlay.add_child(map_btn)
	mute_btn.move_to_front()
	lang_btn.move_to_front()

func add_change_name_button(parent: Node, anchor: int, pos: Vector2) -> void:
	var b := big_button(t("change_name"), Color.WHITE, 30)
	b.set_anchors_preset(anchor)
	b.position = pos
	b.size = Vector2(300, 72)
	b.custom_minimum_size = Vector2(300, 72)
	b.pressed.connect(func() -> void:
		if begin_transition():
			rename_return = "map"
			show_name())
	parent.add_child(b)

func show_map() -> void:
	splash_p.emitting = false
	confetti_p.emitting = false
	stage = "map"
	clear_overlay()
	prompt_panel.visible = false
	action_btn.visible = false
	choices_box.visible = false
	counter_label.visible = false
	word_label.visible = false
	progress_bar.visible = false
	confetti_p.emitting = false
	avatar_stage.visible = false
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Isometric world map: real terrain behind, mission islands along a winding path
	sun["root"].visible = true
	sun_base_scale = 0.62
	sun["root"].position = Vector3(-6.3, 2.95, -3.4)
	cloud["root"].visible = true
	cloud["root"].position = Vector3(7.4, 3.35, -3.8)
	cloud["root"].scale = Vector3.ONE * 0.7
	World.set_cloud_grey(cloud, 0)
	World.set_mood(cloud["face"], "giggly")
	avatar["root"].visible = true
	avatar["root"].position = Vector3(-7.7, 0, 3.0)
	droplet_base_scale = 1.1
	droplet["root"].visible = true
	droplet["root"].position = Vector3(-6.0, 0.8, 3.9)
	World.set_mood(droplet["face"], "happy")
	set_camera(Vector3(0, 0, 14.5), Vector3(0, 0.7, 0.2))
	camera.position = cam_target_pos
	var vp := get_viewport().get_visible_rect().size
	var title := pill_label(t("map_title"), 44)
	title.set_anchors_preset(Control.PRESET_CENTER_TOP)
	title.position = Vector2(-220, 12)
	title.size = Vector2(440, 72)
	overlay.add_child(title)
	var missions: Array = t("missions")
	var icons := ["1", "2", "3", "4", "5", "6", "7", "8", "9", "10"]
	var island_cols := [Color(0.45, 0.85, 0.5), Color(1.0, 0.85, 0.45), Color(0.75, 0.8, 0.95), Color(0.95, 0.65, 0.55), Color(0.65, 0.9, 0.8), Color(1.0, 0.9, 0.5), Color(0.95, 0.7, 0.6), Color(0.8, 0.85, 0.9), Color(0.7, 0.9, 0.7), Color(0.95, 0.6, 0.6)]
	var centers: Array = []
	for i in missions.size():
		var row := i / 5
		var col := i % 5
		if row == 1:
			col = 4 - col
		var fx := 0.15 + float(col) * 0.175
		var fy := 0.68 if row == 0 else 0.37
		centers.append(Vector2(vp.x * fx, vp.y * fy))
	for i in centers.size() - 1:
		var a: Vector2 = centers[i]
		var b: Vector2 = centers[i + 1]
		for k in 4:
			var dot := PanelContainer.new()
			var ds := StyleBoxFlat.new()
			ds.bg_color = Color.WHITE
			ds.corner_radius_top_left = 8
			ds.corner_radius_top_right = 8
			ds.corner_radius_bottom_left = 8
			ds.corner_radius_bottom_right = 8
			dot.add_theme_stylebox_override("panel", ds)
			dot.position = a.lerp(b, float(k + 1) / 5.0) - Vector2(8, 8)
			dot.size = Vector2(16, 16)
			overlay.add_child(dot)
	for i in missions.size():
		var c: Vector2 = centers[i]
		var unlocked := i == 0
		var d := minf(178.0, vp.x / 7.2)
		# Island base: sandy shore ellipse under a grassy top, world shows around it
		var shore := PanelContainer.new()
		var shs := StyleBoxFlat.new()
		shs.bg_color = Color(0.97, 0.88, 0.62)
		shs.corner_radius_top_left = 90
		shs.corner_radius_top_right = 90
		shs.corner_radius_bottom_left = 90
		shs.corner_radius_bottom_right = 90
		shs.shadow_color = Color(0.15, 0.3, 0.2, 0.35)
		shs.shadow_size = 7
		shs.shadow_offset = Vector2(0, 6)
		shore.add_theme_stylebox_override("panel", shs)
		shore.position = c - Vector2((d + 38.0) / 2.0, (d + 22.0) / 2.0)
		shore.size = Vector2(d + 38.0, d + 22.0)
		overlay.add_child(shore)
		var b := Button.new()
		b.text = icons[i] + "\n" + missions[i] + ("\nSelesai" if unlocked and has_badge else ("\n" + t("soon") if not unlocked else ""))
		b.position = c - Vector2(d / 2.0, d / 2.0)
		b.size = Vector2(d, d)
		b.custom_minimum_size = Vector2(d, d)
		b.clip_text = true
		var sb := StyleBoxFlat.new()
		sb.bg_color = island_cols[i] if unlocked else island_cols[i].lerp(Color(0.72, 0.76, 0.8), 0.62)
		sb.corner_radius_top_left = 76
		sb.corner_radius_top_right = 76
		sb.corner_radius_bottom_left = 76
		sb.corner_radius_bottom_right = 76
		sb.border_width_left = 7
		sb.border_width_right = 7
		sb.border_width_top = 7
		sb.border_width_bottom = 7
		sb.border_color = Color(0.98, 0.88, 0.6) if unlocked else Color(0.62, 0.68, 0.74)
		sb.content_margin_left = 8
		sb.content_margin_right = 8
		sb.shadow_color = Color(0.15, 0.3, 0.2, 0.35)
		sb.shadow_size = 6
		sb.shadow_offset = Vector2(0, 5)
		b.add_theme_stylebox_override("normal", sb)
		var sb2 := sb.duplicate() as StyleBoxFlat
		sb2.bg_color = sb.bg_color.lightened(0.1)
		b.add_theme_stylebox_override("hover", sb2)
		b.add_theme_stylebox_override("pressed", sb2)
		b.add_theme_color_override("font_color", Color(0.13, 0.2, 0.35) if unlocked else Color(0.42, 0.48, 0.55))
		b.add_theme_font_size_override("font_size", 17)
		if unlocked:
			b.pressed.connect(func() -> void:
				if begin_transition():
					start_story())
		else:
			b.pressed.connect(func() -> void: sfx("click"))
		overlay.add_child(b)
		if unlocked:
			var marker := make_label("v " + (player_name if player_name != "" else "KALA"), 28, Color(0.85, 0.3, 0.2))
			marker.position = c + Vector2(-110, -132)
			marker.size = Vector2(220, 42)
			overlay.add_child(marker)
	var stickers_btn := big_button(t("stickers"), Color(1.0, 0.85, 0.45), 36)
	stickers_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	stickers_btn.position = Vector2(-400, -112)
	stickers_btn.size = Vector2(360, 88)
	stickers_btn.pressed.connect(func() -> void:
		if begin_transition():
			show_stickers())
	overlay.add_child(stickers_btn)
	add_change_name_button(overlay, Control.PRESET_BOTTOM_LEFT, Vector2(40, -100))
	mute_btn.move_to_front()
	lang_btn.move_to_front()

func show_stickers() -> void:
	splash_p.emitting = false
	confetti_p.emitting = false
	stage = "stickers"
	avatar_stage.visible = false
	confetti_p.emitting = false
	var v := overlay_panel(t("stickers"))
	# Fact line lives inside the overlay, always visible
	var fact := make_label(("Awan: " + t("sticker_fact")) if sticker_fact_shown else (t("fact_tap") if has_badge else t("locked")), 34, Color(0.13, 0.35, 0.65))
	fact.custom_minimum_size = Vector2(760, 44)
	fact.autowrap_mode = TextServer.AUTOWRAP_OFF
	fact.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var fact_bg := StyleBoxFlat.new()
	fact_bg.bg_color = Color(1, 1, 1, 0.94)
	fact_bg.corner_radius_top_left = 22
	fact_bg.corner_radius_top_right = 22
	fact_bg.corner_radius_bottom_left = 22
	fact_bg.corner_radius_bottom_right = 22
	fact.add_theme_stylebox_override("normal", fact_bg)
	v.add_child(fact)
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(grid)
	var missions: Array = t("missions")
	var icons := ["1", "2", "3", "4", "5", "6", "7", "8", "9", "10"]
	var cols := [Color(0.55, 0.8, 1.0), Color(1.0, 0.85, 0.45), Color(0.75, 0.8, 0.95), Color(0.95, 0.65, 0.55), Color(0.65, 0.9, 0.8), Color(1.0, 0.9, 0.5), Color(0.95, 0.7, 0.6), Color(0.8, 0.85, 0.9), Color(0.7, 0.9, 0.7), Color(0.95, 0.6, 0.6)]
	for i in missions.size():
		var earned := i == 0 and has_badge
		var b := Button.new()
		b.text = icons[i] + "\n" + missions[i] + (" OK" if earned else "\n" + t("locked"))
		b.custom_minimum_size = Vector2(172, 118)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(1.0, 0.78, 0.25) if earned else cols[i].lerp(Color(0.78, 0.82, 0.86), 0.5)
		sb.corner_radius_top_left = 44
		sb.corner_radius_top_right = 44
		sb.corner_radius_bottom_left = 44
		sb.corner_radius_bottom_right = 44
		sb.border_width_left = 8
		sb.border_width_right = 8
		sb.border_width_top = 8
		sb.border_width_bottom = 8
		sb.border_color = Color.WHITE
		b.add_theme_stylebox_override("normal", sb)
		var sb2 := sb.duplicate() as StyleBoxFlat
		sb2.bg_color = sb.bg_color.lightened(0.1)
		b.add_theme_stylebox_override("hover", sb2)
		b.add_theme_stylebox_override("pressed", sb2)
		b.add_theme_color_override("font_color", Color(0.13, 0.2, 0.35) if earned else Color(0.45, 0.52, 0.58))
		b.add_theme_font_size_override("font_size", 17)
		if earned:
			b.pressed.connect(func() -> void:
				sfx("pop")
				sticker_fact_shown = true
				fact.text = "Awan: " + t("sticker_fact")
				var tw := mk_tween()
				b.pivot_offset = b.size / 2.0
				tw.tween_property(b, "scale", Vector2(1.08, 1.08), 0.12)
				tw.tween_property(b, "scale", Vector2.ONE, 0.16))
		grid.add_child(b)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 20)
	v.add_child(row)
	var back := big_button(t("map"), Color.WHITE, 40)
	back.pressed.connect(func() -> void:
		if begin_transition():
			show_map())
	row.add_child(back)
	var rename := big_button(t("change_name"), Color.WHITE, 34)
	rename.pressed.connect(func() -> void:
		if begin_transition():
			rename_return = "stickers"
			show_name())
	row.add_child(rename)

# ---------- input ----------
func on_action_down() -> void:
	holding = true
	hold_valid = true
	if stage == "story":
		holding = false
		hold_valid = false
		story_next()
	elif stage == "payoff":
		holding = false
		hold_valid = false
		sfx("click")
		show_add()

func on_action_up() -> void:
	holding = false
	hold_valid = false

func _input(event: InputEvent) -> void:
	# Release anywhere ends a hold, even over UI or outside the button.
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if not muted and players.has("music") and not players["music"].playing:
				players["music"].play()
		else:
			holding = false
			hold_valid = false

func _unhandled_input(event: InputEvent) -> void:
	# Touch emulates mouse (project setting). Handling both event types
	# processed every physical tap twice, so only mouse events count here.
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			drag_start = event.position
			pointer_pos = event.position
			holding = true
			hold_valid = near_hold_object(event.position)
			if stage == "sun" and hold_valid:
				var from := camera.project_ray_origin(event.position)
				var dir := camera.project_ray_normal(event.position)
				if absf(dir.z) > 0.001:
					var hit := from + dir * ((-1.5 - from.z) / dir.z)
					sun_grab_offset = sun["root"].position - hit
			handle_tap(event.position)
	elif event is InputEventMouseMotion:
		pointer_pos = event.position
		if holding:
			handle_drag(event.position, event.relative)

func screen_pos(node: Node3D) -> Vector2:
	return camera.unproject_position(node.global_position)

func near_hold_object(pos: Vector2) -> bool:
	match stage:
		"sun":
			return pos.distance_to(screen_pos(sun["root"])) < 300.0
		"squeeze":
			return pos.distance_to(screen_pos(cloud["root"])) < 340.0
		"cold":
			var centroid := Vector3.ZERO
			for v in vapor_drops:
				centroid += v["root"].position
			centroid /= maxf(vapor_drops.size(), 1)
			if pos.distance_to(camera.unproject_position(centroid)) < 350.0:
				return true
			for w in wind_swirls:
				if pos.distance_to(screen_pos(w)) < 240.0:
					return true
			return false
		_:
			return false

func handle_tap(pos: Vector2) -> void:
	if stage == "cold" and not near_hold_object(pos):
		cold_failed_taps += 1
		if cold_failed_taps >= 2:
			action_btn.visible = true
	elif stage == "count":
		var best: Dictionary = {}
		var best_d := 125.0
		for v in vapor_drops:
			if v["root"].visible:
				var d := pos.distance_to(screen_pos(v["root"]))
				if d < best_d:
					best_d = d
					best = v
		if not best.is_empty():
			tap_vapor(best)
	elif stage == "river":
		var best_i := -1
		var best_rd := 90.0
		for i in river_markers.size():
			if river_markers[i].visible:
				var d := pos.distance_to(screen_pos(river_markers[i]))
				if d < best_rd:
					best_rd = d
					best_i = i
		if best_i >= 0:
			tap_marker(best_i)
	elif stage == "avatar":
		for i in avatar_previews.size():
			if pos.distance_to(screen_pos(avatar_previews[i]["root"])) < 170.0:
				if begin_transition():
					avatar_kind = i
					write_save()
					for pv in avatar_previews:
						pv["root"].queue_free()
					avatar_previews.clear()
					avatar_stage.visible = false
					rebuild_avatar()
					sfx("success")
					start_story()
				return

func handle_drag(pos: Vector2, rel: Vector2) -> void:
	if stage == "sun":
		# Drag sun across the sky while warming.
		var from := camera.project_ray_origin(pos)
		var dir := camera.project_ray_normal(pos)
		if absf(dir.z) > 0.001:
			var tt := (-1.5 - from.z) / dir.z
			var hit := from + dir * tt
			if hold_valid:
				sun["root"].position.x = clampf(hit.x + sun_grab_offset.x, -6.8, -2.2)
				sun["root"].position.y = clampf(hit.y + sun_grab_offset.y, 2.9, 4.6)
	elif stage == "cold":
		if rel.x > 0 and hold_valid:
			progress += rel.x * 0.14
			progress_bar.value = progress
			for w in wind_swirls:
				w.position.x = minf(w.position.x + rel.x * 0.01, 2.2)
			if progress >= 100.0 and stage == "cold":
				cold_complete()

# ---------- per-frame ----------
func _process(delta: float) -> void:
	# Real elapsed time: frame delta is capped at low fps, which made
	# hold-to-progress crawl on slow devices. Holds must feel the same.
	var now_msec := Time.get_ticks_msec()
	if last_tick_msec > 0:
		delta = clampf(float(now_msec - last_tick_msec) / 1000.0, 0.0, 1.0)
	last_tick_msec = now_msec
	time += delta
	var vp_now := get_viewport().get_visible_rect().size
	if rotate_panel != null:
		rotate_panel.visible = vp_now.x < vp_now.y
		if rotate_panel.visible:
			rotate_panel.pivot_offset = Vector2(340, 110)
			var rs2 := clampf(vp_now.y / 720.0, 1.0, 3.2)
			rotate_panel.scale = Vector2(rs2, rs2)
			rotate_panel.move_to_front()
	# Camera glide
	camera.position = camera.position.lerp(cam_target_pos, minf(delta * 2.2, 1.0))
	var look := cam_target_look
	camera.look_at(look)
	# Idle animation: squash, bounce, sway
	sun["rays"].rotation.z += delta * 0.35
	sun["root"].scale = Vector3.ONE * sun_base_scale * (1.0 + sin(time * 2.4) * 0.04)
	if cloud["root"].visible and stage == "cold":
		var k := clampf(progress / 100.0, 0.0, 1.0)
		cloud["root"].scale = Vector3.ONE * lerpf(0.42, 1.05, k)
		World.set_cloud_color(cloud, Color(0.78, 0.88, 0.99).lerp(Color.WHITE, k))
	elif cloud["root"].visible and stage not in ["squeeze", "add", "badge"]:
		cloud["root"].position.y += sin(time * 1.3) * delta * 0.1
	droplet["root"].position.y += sin(time * 3.2) * delta * 0.1
	droplet["root"].scale = Vector3(droplet_base_scale * (1.0 + sin(time * 3.2) * 0.05), droplet_base_scale * (1.0 - sin(time * 3.2) * 0.05), droplet_base_scale)
	avatar["arm_r"].rotation.z = deg_to_rad(-35) + sin(time * 4.0) * 0.45
	avatar["root"].rotation.y = deg_to_rad(-14) + sin(time * 2.2) * 0.08
	avatar["root"].rotation.x = -0.28
	droplet["root"].rotation.x = -0.34
	sun["root"].rotation.x = -0.3
	cloud["root"].rotation.x = -0.28
	var ab := 1.0 + absf(sin(time * 3.4)) * 0.05
	avatar["root"].scale = Vector3(2.0 - ab, ab, 1.0) * 1.22
	for i in trees.size():
		trees[i].rotation.z = sin(time * 1.1 + i * 1.7) * 0.035
	for i in waves.size():
		waves[i].position.x += sin(time * 0.9 + i) * delta * 0.25
	if stage == "count":
		for i in vapor_drops.size():
			var v = vapor_drops[i]
			if v["root"].visible and i < vapor_home.size():
				v["root"].position = vapor_home[i] + Vector3(0, sin(time * 2.2 + i * 1.3) * 0.09, 0)
	for mi in river_markers.size():
		var m = river_markers[mi]
		if m.visible:
			var s := 0.55 + sin(time * 5.0) * 0.08
			if stage == "river" and mi == river_step:
				s = 0.78 + sin(time * 6.0) * 0.1
			if mi == marker_wiggle and Time.get_ticks_msec() < marker_wiggle_until:
				s += sin(time * 40.0) * 0.12
			m.scale = Vector3.ONE * s
	for i in wind_swirls.size():
		if wind_swirls[i].visible:
			wind_swirls[i].rotation.z = deg_to_rad(8) + sin(time * 3.0 + i) * 0.08
			wind_swirls[i].position.y = 2.6 + i * 0.7 + sin(time * 2.0 + i) * 0.12
			wind_swirls[i].position.x = -6.7 + sin(time * 1.6 + i * 0.9) * 0.55 + clampf(progress, 0.0, 100.0) * 0.035
	if stage == "cold":
		var k := clampf(progress / 100.0, 0.0, 1.0)
		for i in vapor_drops.size():
			var v = vapor_drops[i]
			if v["root"].visible:
				var home: Vector3 = vapor_home[i] if i < vapor_home.size() else v["root"].position
				v["root"].position = home.lerp(cloud["root"].position + Vector3(0, 0, 0.7), k * 0.78)
	# Hold mechanics. World holds must stay near the object.
	if holding and hold_valid and stage in ["squeeze", "cold"] and not near_hold_object(pointer_pos):
		# Action button hold keeps pointer on the button, far from object.
		var vp2 := get_viewport().get_visible_rect().size
		if pointer_pos.x < vp2.x - 320.0 or pointer_pos.y < vp2.y - 130.0:
			hold_valid = false
	if holding and hold_valid and stage == "sun":
		progress += delta * 45.0
		progress_bar.value = progress
		vapor_p.emitting = progress > 25.0
		if progress >= 100.0:
			holding = false
			sun_complete()
	elif holding and hold_valid and stage == "cold":
		progress += delta * 40.0
		progress_bar.value = progress
		if progress >= 100.0:
			holding = false
			cold_complete()
	elif holding and hold_valid and stage == "squeeze":
		progress += delta * 45.0
		progress_bar.value = progress
		var k := clampf(progress / 100.0, 0.0, 1.0)
		World.set_cloud_grey(cloud, 0.15 + k * 0.7)
		World.set_mood(cloud["face"], "grumpy" if k > 0.55 else "tired")
		cloud["root"].scale = Vector3(1.12 + k * 0.18, 1.12 - k * 0.32, 1.12)
		rain_p.emitting = true
		if not muted and not players["rain"].playing:
			players["rain"].play()
		if progress >= 100.0:
			holding = false
			squeeze_complete()
	elif stage == "squeeze":
		rain_p.emitting = false
		if players.has("rain") and players["rain"].playing:
			players["rain"].stop()

# ---------- QA harness ----------
func run_test() -> void:
	get_window().size = Vector2i(1280, 720)
	await get_tree().process_frame
	await get_tree().process_frame
	var fails: Array = []
	# Language default Bahasa
	if lang != "id" and player_name == "":
		fails.append("default lang not id")
	# Simulate first run: name + avatar saved
	player_name = "KALA"
	avatar_kind = 0
	write_save()
	rebuild_avatar()
	start_story()
	if stage != "story":
		fails.append("story stage")
	story_next()
	story_next()
	story_next()
	if stage != "sun":
		fails.append("sun stage got " + stage)
	progress = 100.0
	sun_complete()
	if stage != "count":
		fails.append("count stage")
	for v in vapor_drops.duplicate():
		tap_vapor(v)
	if stage != "cold":
		fails.append("cold stage got " + stage)
	cold_complete()
	if stage != "squeeze":
		fails.append("squeeze stage")
	squeeze_complete()
	if stage != "payoff":
		fails.append("payoff stage got " + stage)
	show_add()
	if stage != "add":
		fails.append("add stage")
	answer_add(6, choices_box.get_child(0))
	if add_wrong != 1:
		fails.append("add wrong count")
	answer_add(7, choices_box.get_child(1))
	await get_tree().create_timer(1.7).timeout
	if stage != "river":
		fails.append("river stage got " + stage)
	for i in 4:
		tap_marker(i)
	await get_tree().create_timer(1.9).timeout
	if stage != "board":
		fails.append("board stage got " + stage)
	show_badge()
	if stage != "badge" or not has_badge:
		fails.append("badge stage")
	show_stickers()
	if stage != "stickers":
		fails.append("stickers stage")
	toggle_language()
	if lang != "en" or stage != "stickers":
		fails.append("language toggle refresh")
	toggle_language()
	if lang != "id":
		fails.append("language toggle back")
	show_map()
	if stage != "map":
		fails.append("map stage")
	# Synthetic input: tap near a vapor drop in count stage via real handler
	start_story()
	start_sun()
	sun_complete()
	await get_tree().process_frame
	await get_tree().process_frame
	camera.position = cam_target_pos
	handle_tap(screen_pos(vapor_drops[0]["root"]))
	if counted != 1:
		fails.append("synthetic vapor tap counted=" + str(counted))
	# Layout assertion on overlay screens (controls visible, no collapsed titles)
	for scr in ["lang", "name", "avatar", "stickers", "map", "board"]:
		match scr:
			"lang": show_language()
			"name": show_name()
			"avatar": show_avatar()
			"stickers": show_stickers()
			"map": show_map()
			"board": show_board()
		await get_tree().process_frame
		await get_tree().process_frame
		var probs := layout_problems()
		if not probs.is_empty():
			fails.append("layout " + scr + " " + str(probs))
	# Name screen: native text field prefilled, no alphabet grid, Mulai enabled
	show_name()
	await get_tree().process_frame
	await get_tree().process_frame
	var name_field: LineEdit = overlay.find_child("NameField", true, false)
	if name_field == null:
		fails.append("name field missing")
	elif name_field.text == "" and name_field.placeholder_text == "":
		fails.append("name field no placeholder")
	elif not name_field.virtual_keyboard_enabled:
		fails.append("virtual keyboard disabled")
	var letter_buttons := 0
	var stack2: Array = [overlay]
	while not stack2.is_empty():
		var n2: Node = stack2.pop_back()
		for c2 in n2.get_children():
			stack2.append(c2)
		if n2 is Button and n2.text.length() == 1:
			letter_buttons += 1
	if letter_buttons > 0:
		fails.append("alphabet grid still present")
	# Name-return blocker: saved name must skip name screen on relaunch path
	var saved_name := player_name
	player_name = ""
	load_save()
	if player_name != saved_name:
		fails.append("save reload name")
	pick_language("id")
	if stage == "name":
		fails.append("returned to name selection")
	if fails.is_empty():
		print("KALA_TEST_PASS stages=lang,name,avatar,story,sun,count,cold,squeeze,add,river,board,badge,stickers,map name_skip=ok")
	else:
		print("KALA_TEST_FAIL ", fails)
	get_tree().quit(0 if fails.is_empty() else 1)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		write_save()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		holding = false
		hold_valid = false

func layout_problems() -> Array:
	var problems: Array = []
	var vp := get_viewport().get_visible_rect().size
	var stack: Array = [overlay]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
		if n is Button and n.visible:
			var r: Rect2 = n.get_global_rect()
			if r.size.x < 40.0 or r.size.y < 30.0:
				problems.append("tiny button " + n.text)
			if r.position.x < -4.0 or r.position.y < -4.0 or r.end.x > vp.x + 4.0 or r.end.y > vp.y + 4.0:
				problems.append("button offscreen " + n.text + " " + str(r))
		if n is LineEdit and n.visible:
			var r3: Rect2 = n.get_global_rect()
			if r3.size.x < 200.0 or r3.size.y < 50.0:
				problems.append("tiny name field " + str(r3))
			if r3.position.x < -4.0 or r3.position.y < -4.0 or r3.end.x > vp.x + 4.0 or r3.end.y > vp.y + 4.0:
				problems.append("name field offscreen " + str(r3))
		if n is Label and n.visible and n.text.length() > 3 and n.name != "FlyLabel":
			var r2: Rect2 = n.get_global_rect()
			if r2.size.x < 90.0:
				problems.append("collapsed label " + n.text)
			if r2.position.x < -4.0 or r2.end.x > vp.x + 4.0 or r2.end.y > vp.y + 4.0:
				problems.append("label offscreen " + n.text + " " + str(r2))
	return problems

func setup_shot(which: String) -> void:
	lang = "id"
	player_name = "KALA"
	avatar_kind = 0
	rebuild_avatar()
	match which:
		"lang":
			show_language()
		"name":
			player_name = ""
			show_name()
		"avatar":
			show_avatar()
		"story":
			start_story()
		"sun":
			start_story()
			story_beat = 2
			story_next()
		"count":
			start_story()
			start_sun()
			sun_complete()
		"cold":
			start_story()
			start_sun()
			sun_complete()
			for v in vapor_drops.duplicate():
				tap_vapor(v)
			progress = 45.0
			progress_bar.value = 45.0
		"squeeze":
			start_story()
			start_sun()
			sun_complete()
			for v in vapor_drops.duplicate():
				tap_vapor(v)
			cold_complete()
			progress = 65.0
			progress_bar.value = 65.0
			World.set_cloud_grey(cloud, 0.6)
			World.set_mood(cloud["face"], "grumpy")
			cloud["root"].scale = Vector3(1.24, 0.91, 1.12)
			rain_p.emitting = true
		"add":
			start_story()
			start_sun()
			sun_complete()
			for v in vapor_drops.duplicate():
				tap_vapor(v)
			cold_complete()
			squeeze_complete()
			show_add()
		"river":
			start_story()
			start_river()
		"board":
			start_story()
			show_board()
		"badge":
			start_story()
			show_badge()
		"map":
			start_story()
			show_map()
		"stickers":
			start_story()
			has_badge = true
			show_stickers()
		"payoff":
			start_story()
			start_sun()
			sun_complete()
			for v in vapor_drops.duplicate():
				tap_vapor(v)
			cold_complete()
			squeeze_complete()
