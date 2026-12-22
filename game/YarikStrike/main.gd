extends Node3D

const GRAV := 22.0
const EYE := 1.62
const MAPS := ["dust", "arena", "maze", "nuke", "mirage", "train", "arena1v1", "dust_night", "inferno", "overpass", "vertigo"]
const ASSET_DIRS := ["mods", "textures", "models", "maps", "servers"]
var custom_tex := {}
var custom_maps: Array = []
var launcher_quality := "normal"
var launcher_fps := 0
var launcher_fullscreen := false
var launcher_vsync := true
var launcher_map := "dust"

var state := {
	"mode": "menu", "paused": false, "console": false,
	"kills": 0, "deaths": 0, "god": false, "noclip": false,
	"bhop": false, "ultrabhop": false, "inf_ammo": true, "fps_cap": 120, "show_fps": false, "show_speedo": false, "bhop_ramp": 0.0, "bhop_time": 0.0, "bhop_step": 0,
	"game_mode": "dm", "map": "dust", "sens": 1.0, "quality": "normal", "lang": "ru",
	"shield": false, "laser": false, "suppressor": false, "medkits": 2, "coins": 0,
	"bot_count": 5, "difficulty": "normal", "match_kills": 5, "round_limit": 115, "start_money": 800,
	"fov": 75.0, "gravity": 22.0, "timescale": 1.0, "hint": "",
	"mod_dmg": 0.0, "mod_nodelay": false, "mod_inf": false, "money": 800, "buy_open": false, "round_t": 0.0, "team": "ct", "round": 1, "round_wins": 0, "round_losses": 0
}

var player: CharacterBody3D
var cam: Camera3D
var fade_layer: CanvasLayer
var fade_rect: ColorRect
var fade_t := 0.0
var yaw := 0.0
var pitch := 0.0
var hp := 100.0
var alive := true
var respawn_t := 0.0
var invuln := 0.0
var shake := 0.0
var vel := Vector3.ZERO
var crouch := false
var third_person := false
var aiming := false
var aim_t := 0.0
var tp_dist := 3.2
var tp_pos := Vector3.ZERO
var tp_init := false
var net_mode := "off"
var net_ip_input: LineEdit
var fr_name_input: LineEdit
var fr_ip_input: LineEdit
var friends_list: Array = []
var friends_box: VBoxContainer
var servers_panel: Control
var servers_list: VBoxContainer
var servers_hint: Label
var servers_addr: LineEdit
var server_entries: Array = []
var server_buttons: Array = []
var players := {}
var scores := {}
var my_id := 0
var net_acc := 0.0
var my_nick := "Игрок"
const SB_URL := "https://njxmsjlckmvzwgvzoleh.supabase.co"
const SB_KEY := "sb_publishable_7hBpDAZN6uoeBedxSs_-vQ_jKzRoqb7"
var sb_online := false
var _sb_lock := false
var sb_last_error := ""
var acc_name := ""
var acc_pass := ""
var acc_logged := false
var acc_panel: Control
var acc_list: VBoxContainer
var acc_name_input: LineEdit
var acc_pass_input: LineEdit
var acc_hint: Label
var autosave_t := 0.0
var total_kills := 0
var total_deaths := 0
var total_matches := 0
var total_wins := 0
var anticheat := true
var cheats := false
var ac_last_pos := Vector3.ZERO
var ac_last_t := 0.0
var ac_violations: Array = []
var ac_last_report_t := 0.0
var ac_kicks := 0
const AC_MAX_SPEED := 55.0
const AC_TELEPORT_DIST := 22.0
var cl_cheats := false
const CHEAT_CMDS := ["god", "noclip", "fly", "bhop", "ultrabhop", "sv_infinite_ammo", "infammo", "spawn", "portals", "ent_remove_all", "bot_add", "bot_kick", "map", "gamemode", "restart", "map_restart", "split", "thirdperson", "tp", "sv_anticheat", "anticheat", "fov", "fps_max", "nick", "mod_dmg", "mod_nodelay", "mod_inf", "ac_status"]
const LOCAL_CHEAT_CMDS := ["god", "noclip", "fly", "bhop", "ultrabhop", "sv_infinite_ammo", "infammo", "split", "thirdperson", "tp", "fov", "fps_max", "sv_anticheat", "anticheat", "nick"]
var ac_flags := 0
var move_track := {}
var hit_track := {}
var shot_track := {}
var split := false
var p2: CharacterBody3D
var p2_hp := 100.0
var p2_alive := true
var p2_respawn := 0.0
var p2_yaw := 0.0
var p2_pitch := 0.0
var p2_vel := Vector3.ZERO
var p2_crouch := false
var p2_weapon := "rifle"
var p2_ammo := {"rifle": 30, "pistol": 12}
var p2_fire_cd := 0.0
var p2_reload_t := 0.0
var split_layer: CanvasLayer
var cam_v1: Camera3D
var cam_v2: Camera3D
var vp1: SubViewport
var vp2: SubViewport
var lbl_p2hp: Label
var cross2: Label
var hm_parts: Array = []
var hm_t := 0.0
var vm: Node3D
var vm_parts := []
var vm_mag: Node3D
var vm_flash: MeshInstance3D
var carried = null
var portals := {}
var bomb = null
var bomb_depth := 0
var explode_depth := 0

var weapons := {
	"rifle": {"name": "AK-47", "mag": 30, "dmg": 36.0, "rpm": 600.0, "auto": true, "reload": 2.5, "kick": 0.016, "spread": 0.012, "melee": false, "portal": false, "bomb": false},
	"pistol": {"name": "USP-S", "mag": 12, "dmg": 35.0, "rpm": 400.0, "auto": false, "reload": 2.2, "kick": 0.02, "spread": 0.006, "melee": false, "portal": false, "bomb": false},
	"knife": {"name": "НОЖ", "mag": 1, "dmg": 65.0, "rpm": 120.0, "auto": false, "reload": 0.0, "kick": 0.01, "spread": 0.0, "melee": true, "portal": false, "bomb": false},
	"portal": {"name": "ПОРТАЛЬНАЯ ПУШКА", "mag": 1, "dmg": 0.0, "rpm": 120.0, "auto": false, "reload": 0.0, "kick": 0.006, "spread": 0.0, "melee": false, "portal": true, "bomb": false},
	"bomb": {"name": "C4", "mag": 1, "dmg": 0.0, "rpm": 60.0, "auto": false, "reload": 0.0, "kick": 0.0, "spread": 0.0, "melee": false, "portal": false, "bomb": true},
	"shotgun": {"name": "XM1014", "mag": 8, "dmg": 20.0, "rpm": 200.0, "auto": false, "reload": 2.9, "kick": 0.05, "spread": 0.055, "melee": false, "portal": false, "bomb": false, "pellets": 8},
	"pp": {"name": "MP9", "mag": 30, "dmg": 26.0, "rpm": 850.0, "auto": true, "reload": 2.1, "kick": 0.012, "spread": 0.02, "melee": false, "portal": false, "bomb": false},
	"revolver": {"name": "Desert Eagle", "mag": 7, "dmg": 63.0, "rpm": 267.0, "auto": false, "reload": 2.2, "kick": 0.06, "spread": 0.004, "melee": false, "portal": false, "bomb": false},
	"sniper": {"name": "AWP", "mag": 10, "dmg": 115.0, "rpm": 41.0, "auto": false, "reload": 3.7, "kick": 0.09, "spread": 0.0015, "melee": false, "portal": false, "bomb": false}
}
var ammo := {"rifle": 30, "pistol": 12, "shotgun": 8, "sniper": 10, "pp": 30, "revolver": 7}
var weapon := "rifle"
var shots_fired := 0
var hits_landed := 0
var damage_dealt := 0.0
var cross_scale := 1.0
var ui_scale := 1.0
var mines: Array = []
var smoke_zones: Array = []
var fire_zones: Array = []
var fire_cd := 0.0
var reload_total := 0.0
var reload_need := 0
var reload_start_ammo := 0
var reload_done_count := 0
var fire_mode := "auto"
var burst_left := 0
var grenade_molotov := 0
var live_grenades: Array = []
var decals: Array = []
var noise_pos := Vector3.ZERO
var noise_t := 0.0
var minimap_zones: Array = []
var radio_idx := 0
var cross_lines: Array = []
var cross_dot_rect: ColorRect
var cross_color := Color("9dffb0")
var cross_gap := 4.0
var cross_size := 8.0
var cross_dot := false
var hostage_node = null
var hostage_pos := Vector3.ZERO
var hostage_progress := 0.0
var reload_t := 0.0
var heat := 0.0
var equip_t := 0.0
var slash_t := 0.0
var knife_open := 1.0
var knife_target := 0.0
var knife_twirl := 0.0
var armor := 0.0
var grenade_flash := 0
var grenade_smoke := 0
var grenade_select := 0
var grenade_frag := 0
var crouch_lean := 0.0
var flash_blind := 0.0
var blind_overlay: ColorRect
var slide_t := 0.0
var slide_dir := Vector3.ZERO
var scoreboard: Control
var sc_text: Label
var ch_size := 1.0
var xp := 0
var xp_frac := 0.0
var rank_name := ""
var weapon_skin := "default"
var stash_spot := Vector3.ZERO
var stash_ready := false
var blood_decals: Array = []
var weapon_thrown: Array = []
var killfeed: Array = []
var kill_streak := 0
var best_streak := 0
var killfeed_t := 0.0
var lean_amount := 0.0
var lbl_killfeed: Label
var bomb_zones: Array = []
var flash_t := 0.0
var recoil_p := 0.0
var recoil_y := 0.0
var mouse_down := false

var level_root: Node3D
var level_body: StaticBody3D
var mats := {}
var bots := []
var ally_bots := []
var enemies := []
var props := []
var effects := []
var bot_grenades := []
var pickups := []
var tracers := []
var _tracer_pool := []
var _tracer_cache := {}
var _spark_mesh: BoxMesh
var _flat_mats := {}
var _box_meshes := {}
var sfx := {}
var sfx_players: Array = []
var sfx_i := 0
var music_player: AudioStreamPlayer
var music_track := 0
var music_base_db := -16.0
var music_vol := 0.8
var sfx_vol := 0.9
var music_duck := 0.0
var music_cache: Dictionary = {}
var alarm_t := 0.0
var world_env: WorldEnvironment
var sun: DirectionalLight3D

var ui_layer: CanvasLayer
var hud: Control
var lbl_hp: Label
var lbl_ammo: Label
var lbl_money: Label
var lbl_wname: Label
var lbl_kills: Label
var lbl_map: Label
var lbl_fps: Label
var minimap: Control
var minimap_blocks: Array = []
var lbl_speedo: Label
var lbl_hint: Label
var lbl_feed: Label
var cross: Control
var scope: Control
var scope_bars: Array = []
var scope_cross: Array = []
var menu: Control
var pause_menu: Control
var console_box: Control
var console_log: RichTextLabel
var console_input: LineEdit
var menu_map: OptionButton
var menu_mode: OptionButton
var btn_team_t: Button
var btn_team_ct: Button
var btn_pause_team_t: Button
var btn_pause_team_ct: Button
var team_bar: Label
var menu_quality: OptionButton
var menu_sens: HSlider
var sp_bots: SpinBox
var opt_diff: OptionButton
var sp_mk: SpinBox
var sp_rl: SpinBox
var pause_quality: OptionButton
var pause_sens: HSlider
var pause_map: OptionButton
var pause_mode: OptionButton
var workshop: Control
var ws_maps: ItemList
var ws_mods: ItemList
var ws_tex: ItemList
var ws_status: Label
var ws_settings_box: Panel
var ws_set_mode: OptionButton
var ws_set_map: OptionButton
var ws_set_quality: OptionButton
var ws_set_sens: HSlider
var ws_set_fps: OptionButton
var ws_set_fov: HSlider
var result_screen: Control
var buy_menu: Panel
var has_bomb := false
var result_title: Label
var result_stats: Label
var death_bg: ColorRect
var death_panel: Panel
var death_label: Label
var hit_label: Label
var hit_flash := 0.0
var last_killer := "БОТ"
var killcam_t := 0.0
var killcam_look := Vector3.ZERO
var last_hit_from := Vector3.ZERO
var respawn_big: Label
var holes: Array = []
var feed_lines: Array = []
var feed_t := 0.0
var log_history: Array = []
var log_buf: Array = []
var log_flush_cd := 0.0
var console_history: Array = []
var console_history_index := -1
var hud_timer := 0.0
var noise_tex: NoiseTexture2D
var noise_normal: NoiseTexture2D
var ent_mats := {}
var ent_tex := {}
var binds := {}

var map_spawns := {}
var map_name := "dust"


var _boot_path := ""
var _boot_step := 0


func _boot_log(step: String) -> void:
	if _boot_path == "":
		_boot_path = OS.get_environment("YARIK_BOOT_LOG")
		if _boot_path == "":
			_boot_path = ProjectSettings.globalize_path("res://boot_progress.txt")
		if _boot_path == "":
			return
	_boot_step += 1
	var pct := mini(98, _boot_step * 7)
	var f := FileAccess.open(_boot_path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string("%d|%s" % [pct, step])
	f.close()




func _game_version() -> String:
	var v := str(ProjectSettings.get_setting("application/config/version", ""))
	if v == "":
		v = "dev"
	return v

func _ready() -> void:
	DisplayServer.window_set_title("Yarik Strike " + _game_version())
	# ограничиваем нагрузку на систему: vsync и потолок кадров
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	Engine.max_fps = int(state["fps_cap"]) if int(state["fps_cap"]) > 0 else 120
	Engine.physics_ticks_per_second = 60
	randomize()
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)
	_boot_log("загрузка привязок клавиш")
	_load_binds()
	_boot_log("инициализация звука")
	_setup_audio()
	_setup_music()
	_boot_log("генерация текстур шума")
	_make_noise()
	_boot_log("текстуры объектов")
	_make_ent_textures()
	_ensure_asset_dirs()
	_boot_log("сканирование ресурсов")
	_scan_assets()
	_boot_log("моды не грузятся автоматически — только по кнопке")
	_boot_log("сборка окружения")
	_build_environment()
	_boot_log("подготовка уровня")
	_build_level_holder()
	_boot_log("создание игрока")
	_build_player()
	_boot_log("построение интерфейса")
	_build_ui()
	_boot_log("настройка оружия")
	_build_weapons()
	_boot_log("загрузка профиля")
	_load_profile()
	_load_achievements()
	_daily_load()
	_weekly_load()
	_boot_log("загрузка карты")
	load_map("dust")
	_boot_log("готово")
	_show_menu()
	set_process(true)
	if OS.get_environment("KARTOFEL_NET") == "1":
		host_game()
	if OS.get_environment("KARTOFEL_NET") == "2":
		await get_tree().create_timer(1.0).timeout
		join_game()
	if OS.get_environment("KARTOFEL_NET") == "3":
		var srv_port := 4242
		if OS.get_environment("KARTOFEL_PORT") != "":
			srv_port = int(OS.get_environment("KARTOFEL_PORT"))
		start_dedicated_server(srv_port)
	if OS.get_environment("KARTOFEL_TEST") == "1":
		await get_tree().process_frame
		start_game()
		switch_weapon("knife")
		spawn_entity("cube")
		spawn_entity("explosive")
		spawn_entity("headcrab")
		spawn_entity("health")
		plant_bomb()
		fire_portal(false)
		explode(player.global_position + Vector3(3, 1, 0), 4.0, 50.0)
		print("AUTOTEST bots=", bots.size(), " props=", props.size(), " enemies=", enemies.size(), " pickups=", pickups.size())
		_execute("bind f4 spawn barrel")
		print("AUTOTEST bind_f4=", binds.get(KEY_F4, "none"))
	if OS.get_environment("KARTOFEL_QUIT_SEC") != "":
		await get_tree().create_timer(float(OS.get_environment("KARTOFEL_QUIT_SEC"))).timeout
		get_tree().quit()


func _setup_audio() -> void:
	for i in range(8):
		var ap := AudioStreamPlayer.new()
		ap.bus = "Master"
		ap.volume_db = -6.0
		add_child(ap)
		sfx_players.append(ap)
	sfx["shot"] = _gen_sfx("shot", 0.14)
	sfx["enemy"] = _gen_sfx("enemy", 0.12)
	sfx["hit"] = _gen_sfx("hit", 0.07)
	sfx["kill"] = _gen_sfx("kill", 0.35)
	sfx["hurt"] = _gen_sfx("hurt", 0.22)
	sfx["reload"] = _gen_sfx("reload", 0.16)
	sfx["knife"] = _gen_sfx("knife", 0.12)
	sfx["win"] = _gen_sfx("win", 0.8)
	sfx["lose"] = _gen_sfx("lose", 0.9)
	sfx["beep"] = _gen_sfx("beep", 0.09)
	sfx["defuse"] = _gen_sfx("defuse", 0.5)
	sfx["plant"] = _gen_sfx("plant", 0.3)
	sfx["step"] = _gen_sfx("step", 0.11)


func _gen_sfx(kind: String, dur: float) -> AudioStreamWAV:
	var rate := 22050
	var n := int(rate * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(kind)
	for i in range(n):
		var t := float(i) / float(rate)
		var v := 0.0
		if kind == "shot":
			v = rng.randf_range(-1.0, 1.0) * exp(-t * 42.0) * 0.85 + sin(TAU * 120.0 * t) * exp(-t * 30.0) * 0.45
		elif kind == "enemy":
			v = rng.randf_range(-1.0, 1.0) * exp(-t * 55.0) * 0.5 + sin(TAU * 90.0 * t) * exp(-t * 40.0) * 0.3
		elif kind == "hit":
			v = sin(TAU * 1400.0 * t) * exp(-t * 110.0) * 0.7
		elif kind == "kill":
			v = sin(TAU * (520.0 + t * 700.0) * t) * exp(-t * 7.0) * 0.55
		elif kind == "hurt":
			v = sin(TAU * (150.0 - t * 120.0) * t) * exp(-t * 12.0) * 0.7
		elif kind == "reload":
			v = rng.randf_range(-1.0, 1.0) * exp(-t * 90.0) * 0.35 + sin(TAU * 220.0 * t) * exp(-t * 60.0) * 0.3
		elif kind == "knife":
			v = rng.randf_range(-1.0, 1.0) * exp(-t * 30.0) * 0.3 + sin(TAU * 700.0 * t) * exp(-t * 50.0) * 0.25
		elif kind == "win":
			v = sin(TAU * (392.0 if t < dur * 0.5 else 523.0) * t) * exp(-t * 2.5) * 0.5
		elif kind == "lose":
			v = sin(TAU * (220.0 - t * 90.0) * t) * exp(-t * 2.0) * 0.5
		elif kind == "step":
			v = rng.randf_range(-1.0, 1.0) * exp(-t * 70.0) * 0.42 + sin(TAU * 160.0 * t) * exp(-t * 55.0) * 0.22
			v = sin(TAU * 2100.0 * t) * exp(-t * 26.0) * 0.55
		elif kind == "defuse":
			v = sin(TAU * (300.0 + t * 500.0) * t) * exp(-t * 3.0) * 0.4
		elif kind == "plant":
			v = rng.randf_range(-1.0, 1.0) * exp(-t * 18.0) * 0.3 + sin(TAU * 180.0 * t) * exp(-t * 10.0) * 0.35
		var s := int(clampf(v, -1.0, 1.0) * 30000.0)
		data.encode_s16(i * 2, s)
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.stereo = false
	w.data = data
	return w


func _step_material() -> String:
	match str(state.get("map", "dust")):
		"dust", "dust_night", "inferno", "mirage":
			return "sand"
		"maze":
			return "wood"
		"arena", "nuke", "overpass", "vertigo", "train", "arena1v1":
			return "metal"
	return "concrete"


func _play_sfx(name: String) -> void:
	if not sfx.has(name) or sfx_players.is_empty():
		return
	if name == "shot" or name == "enemy":
		music_duck = 0.22
	var ap: AudioStreamPlayer = sfx_players[sfx_i % sfx_players.size()]
	sfx_i += 1
	ap.stream = sfx[name]
	ap.volume_db = linear_to_db(clampf(sfx_vol, 0.01, 1.0))
	if name == "step":
		ap.pitch_scale = float({"sand": 0.9, "wood": 1.15, "metal": 1.35, "concrete": 1.0}.get(_step_material(), 1.0))
	else:
		ap.pitch_scale = 1.0
	ap.play()


func _tracer_material() -> StandardMaterial3D:
	if _tracer_cache.has("m"):
		return _tracer_cache["m"]
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(1.0, 0.89, 0.55, 0.85)
	m.emission_enabled = true
	m.emission = Color(1.0, 0.89, 0.55)
	m.emission_energy_multiplier = 1.4
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_tracer_cache["m"] = m
	return m


func _spawn_tracer(from: Vector3, to: Vector3, col: Color = Color("ffe38a")) -> void:
	var d := to - from
	var ln := d.length()
	if ln < 0.4 or ln > 260.0:
		return
	var mi: MeshInstance3D = null
	if _tracer_pool.size() > 0:
		mi = _tracer_pool.pop_back()
	else:
		mi = MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.03, 0.03, 1.0)
		mi.mesh = bm
		mi.material_override = _tracer_material()
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
	mi.visible = true
	mi.scale = Vector3.ONE
	mi.global_position = (from + to) * 0.5
	var upv := Vector3.UP
	if absf(d.normalized().dot(Vector3.UP)) > 0.99:
		upv = Vector3.RIGHT
	mi.look_at(to, upv)
	mi.scale = Vector3(1.0, 1.0, ln)
	tracers.append({"node": mi, "life": 0.06})


func _update_tracers(delta: float) -> void:
	var alive: Array = []
	for tr in tracers:
		var nd = tr["node"]
		if not is_instance_valid(nd):
			continue
		tr["life"] -= delta
		if tr["life"] <= 0.0:
			nd.visible = false
			if _tracer_pool.size() < 96:
				_tracer_pool.append(nd)
			else:
				nd.queue_free()
		else:
			alive.append(tr)
	tracers = alive

func _build_environment() -> void:
	world_env = WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("c2cdc2")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("b9c6b9")
	env.ambient_light_energy = 0.55
	env.fog_enabled = true
	env.fog_light_color = Color("c2cdc2")
	env.fog_density = 0.0035
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env
	add_child(world_env)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -135, 0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)


func _build_level_holder() -> void:
	level_root = Node3D.new()
	level_root.name = "Level"
	add_child(level_root)
	level_body = StaticBody3D.new()
	level_body.name = "LevelBody"
	level_body.collision_layer = 1
	level_body.collision_mask = 0
	level_root.add_child(level_body)


func _make_noise() -> void:
	var n := FastNoiseLite.new()
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX
	n.frequency = 0.09
	n.fractal_octaves = 4
	noise_tex = NoiseTexture2D.new()
	noise_tex.width = 256
	noise_tex.height = 256
	noise_tex.seamless = true
	noise_tex.noise = n
	var n2 := FastNoiseLite.new()
	n2.noise_type = FastNoiseLite.TYPE_SIMPLEX
	n2.frequency = 0.13
	n2.fractal_octaves = 3
	noise_normal = NoiseTexture2D.new()
	noise_normal.width = 256
	noise_normal.height = 256
	noise_normal.seamless = true
	noise_normal.as_normal_map = true
	noise_normal.bump_strength = 3.0
	noise_normal.noise = n2


func _flat_material(col: Color) -> StandardMaterial3D:
	var key := col.to_html()
	if _flat_mats.has(key):
		return _flat_mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 0.6
	_flat_mats[key] = m
	return m


func _box_mesh(size: Vector3) -> BoxMesh:
	if _box_meshes.has(size):
		return _box_meshes[size]
	var bm := BoxMesh.new()
	bm.size = size
	_box_meshes[size] = bm
	return bm


func _mat(hex: String) -> StandardMaterial3D:
	if mats.has(hex):
		return mats[hex]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(hex)
	m.roughness = 0.82
	if noise_tex != null:
		m.albedo_texture = noise_tex
		m.uv1_triplanar = true
		m.uv1_scale = Vector3(1.6, 1.6, 1.6)
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if noise_normal != null and state["quality"] != "potato":
		m.normal_enabled = true
		m.normal_texture = noise_normal
		m.normal_scale = 0.65
	mats[hex] = m
	return m


func _make_ent_textures() -> void:
	ent_tex["cube"] = _tex_cube(false)
	ent_tex["companion"] = _tex_cube(true)
	ent_tex["turret"] = _tex_turret(false)
	ent_tex["turret_dead"] = _tex_turret(true)
	ent_tex["barrel"] = _tex_barrel(false)
	ent_tex["explosive"] = _tex_barrel(true)
	ent_tex["radio"] = _tex_radio()
	ent_tex["health"] = _tex_pickup(false)
	ent_tex["ammo"] = _tex_pickup(true)


func _tex_cube(companion: bool) -> ImageTexture:
	var img := Image.create(256, 256, false, Image.FORMAT_RGBA8)
	img.fill(Color("d8c9cf") if companion else Color("d7dbde"))
	var edge := Color("bd9aa7") if companion else Color("aab3b8")
	var light := Color("eee6ea") if companion else Color("eef1f3")
	for x in range(256):
		for y in range(256):
			if x < 16 or x > 239 or y < 16 or y > 239:
				img.set_pixel(x, y, edge)
			elif x < 26 or x > 229 or y < 26 or y > 229:
				img.set_pixel(x, y, light)
			elif (x > 122 and x < 134) or (y > 122 and y < 134):
				img.set_pixel(x, y, edge.darkened(0.1))
	var accent := Color("e06a90") if companion else Color("4a90d9")
	for c in [Vector2i(34, 34), Vector2i(222, 34), Vector2i(34, 222), Vector2i(222, 222)]:
		for dx in range(-8, 9):
			for dy in range(-8, 9):
				if abs(dx) + abs(dy) < 10:
					img.set_pixel(c.x + dx, c.y + dy, accent)
	if companion:
		var heart := Color("e2323f")
		var heart_hi := Color("ff6b78")
		for x in range(56, 200):
			for y in range(62, 202):
				var nx := float(x - 128) / 52.0
				var ny := -float(y - 142) / 48.0
				var hv := pow(nx * nx + ny * ny - 0.62, 3.0) - nx * nx * ny * ny * ny
				if hv < 0.0:
					var shade: Color = heart_hi if (x < 112 and y < 128) else heart
					img.set_pixel(x, y, shade)
	else:
		for x in range(26, 230):
			for y in range(192, 214):
				if int((x + y) / 13) % 2 == 0:
					img.set_pixel(x, y, Color("3b4145"))
	return ImageTexture.create_from_image(img)


func _tex_turret(dead: bool) -> ImageTexture:
	var img := Image.create(256, 256, false, Image.FORMAT_RGBA8)
	img.fill(Color("9b9b95") if dead else Color("edf0f1"))
	var seam := Color("73736c") if dead else Color("c2c9cc")
	for x in range(256):
		if x % 43 == 0:
			for y in range(256):
				img.set_pixel(x, y, seam)
	var eye := Color("2a2a28") if dead else Color("e8462f")
	for x in range(88, 168):
		for y in range(52, 132):
			var d := Vector2(x - 128, y - 92).length()
			if d < 26.0:
				img.set_pixel(x, y, eye)
			elif d < 33.0:
				img.set_pixel(x, y, Color("30343a"))
	for y in range(150, 232):
		if y % 6 < 3:
			for x in range(66, 190):
				img.set_pixel(x, y, Color("565b5e") if not dead else Color("5d5d56"))
	if dead:
		var rng := RandomNumberGenerator.new()
		rng.seed = 7
		for i in range(16):
			var px := rng.randi_range(18, 238)
			var py := rng.randi_range(18, 238)
			for s in range(24):
				img.set_pixel(clamp(px, 0, 255), clamp(py, 0, 255), Color("46463f"))
				px += rng.randi_range(-2, 2)
				py += rng.randi_range(-2, 2)
	return ImageTexture.create_from_image(img)


func _tex_barrel(explosive: bool) -> ImageTexture:
	var img := Image.create(256, 256, false, Image.FORMAT_RGBA8)
	img.fill(Color("a8382a") if explosive else Color("4d5f6d"))
	var band := Color("6d2018") if explosive else Color("2b343d")
	for y in range(0, 256, 64):
		for x in range(256):
			for k in range(3):
				img.set_pixel(x, min(255, y + k), band)
	if explosive:
		for x in range(256):
			for y in range(100, 162):
				if int((x + y) / 16) % 2 == 0:
					img.set_pixel(x, y, Color("e8c33a"))
	return ImageTexture.create_from_image(img)


func _tex_radio() -> ImageTexture:
	var img := Image.create(256, 256, false, Image.FORMAT_RGBA8)
	img.fill(Color("6b563c"))
	for x in range(30, 226, 8):
		for y in range(88, 206, 8):
			for dx in range(3):
				for dy in range(3):
					img.set_pixel(x + dx, y + dy, Color("3a2f22"))
	for x in range(30, 226):
		for y in range(248, 256):
			img.set_pixel(x, y, Color("2b2418"))
	return ImageTexture.create_from_image(img)


func _tex_pickup(ammo: bool) -> ImageTexture:
	var img := Image.create(256, 256, false, Image.FORMAT_RGBA8)
	img.fill(Color("4a5a35") if ammo else Color("eef0ea"))
	if ammo:
		for y in range(96, 160):
			for x in range(54, 200, 26):
				for dx in range(12):
					for dy in range(4):
						img.set_pixel(x + dx, y + dy, Color("c9b46a"))
				for dy in range(12):
					for dx in range(4):
						img.set_pixel(x + 4 + dx, y - 12 + dy, Color("c9b46a"))
	else:
		for x in range(104, 152):
			for y in range(64, 192):
				img.set_pixel(x, y, Color("c02a2a"))
		for y in range(112, 144):
			for x in range(64, 192):
				img.set_pixel(x, y, Color("c02a2a"))
	return ImageTexture.create_from_image(img)


func _ent_material(key: String) -> StandardMaterial3D:
	if ent_mats.has(key):
		var cached: StandardMaterial3D = ent_mats[key]
		if cached.albedo_texture != null:
			return cached
		ent_mats.erase(key)
	var m := StandardMaterial3D.new()
	if ent_tex.has(key):
		m.albedo_texture = ent_tex[key]
	m.albedo_color = Color.WHITE
	m.roughness = 0.68
	if state["quality"] != "potato" and noise_normal != null:
		m.normal_enabled = true
		m.normal_texture = noise_normal
		m.normal_scale = 0.35
	ent_mats[key] = m
	return m


func add_box(x: float, y: float, z: float, w: float, h: float, d: float, hex: String, rot_y: float = 0.0) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(w, h, d)
	mi.mesh = bm
	mi.material_override = _mat(hex)
	mi.position = Vector3(x, y, z)
	mi.rotation.y = deg_to_rad(rot_y)
	level_root.add_child(mi)
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(w, h, d)
	cs.shape = sh
	cs.position = Vector3(x, y, z)
	cs.rotation.y = deg_to_rad(rot_y)
	level_body.add_child(cs)


func _map_boxes(name: String) -> Array:
	var file_boxes := _read_map_file(name)
	if file_boxes.size() > 0:
		return file_boxes
	match name:
		"dust": return _map_dust()
		"arena": return _map_arena()
		"maze": return _map_maze()
		"nuke": return _map_nuke()
		"mirage": return _map_mirage()
		"train": return _map_train()
		"arena1v1": return _map_arena1v1()
		"dust_night": return _map_dust_night()
		"inferno": return _map_inferno()
		"overpass": return _map_overpass()
		"vertigo": return _map_vertigo()
	return _map_dust()


func _read_map_file(name: String) -> Array:
	var path := _asset_path("maps", name + ".txt")
	if not FileAccess.file_exists(path):
		return []
	var fh := FileAccess.open(path, FileAccess.READ)
	if fh == null:
		return []
	var boxes: Array = []
	while not fh.eof_reached():
		var ln := fh.get_line().strip_edges()
		if ln == "" or ln.begins_with("#"):
			continue
		var p := ln.split(" ", false)
		if p.size() < 7:
			continue
		boxes.append([float(p[0]), float(p[1]), float(p[2]), float(p[3]), float(p[4]), float(p[5]), str(p[6])])
	fh.close()
	return boxes


func _b(x, y, z, w, h, d, c) -> Array:
	return [x, y, z, w, h, d, c]


func _map_dust() -> Array:
	var a := []
	a.append(_b(10.51, 2.63, 20.74, 14.11, 0.5, 10.37, "c9b184"))
	a.append(_b(10.51, 1.4, 20.74, 14.11, 0.5, 10.37, "b8a171"))
	a.append(_b(-6.34, 8.39, -33.98, 12.67, 0.5, 6.91, "c9b184"))
	a.append(_b(-6.34, 3.71, -33.98, 12.67, 0.5, 6.91, "b8a171"))
	a.append(_b(-6.34, 6.05, -37.44, 12.67, 5.18, 0.5, "d6bf8f"))
	a.append(_b(-6.34, 6.05, -30.53, 12.67, 5.18, 0.5, "d6bf8f"))
	a.append(_b(-20.74, 4.93, 28.22, 6.91, 0.5, 6.91, "c9b184"))
	a.append(_b(-20.74, 3.71, 28.22, 6.91, 0.5, 6.91, "b8a171"))
	a.append(_b(-12.67, 6.05, -33.98, 0.5, 5.18, 6.91, "d6bf8f"))
	a.append(_b(0, 6.05, -33.98, 0.5, 5.18, 6.91, "d6bf8f"))
	a.append(_b(-34.7, 7.81, 21.31, 4.32, 0.5, 9.22, "c9b184"))
	a.append(_b(27.65, 5.43, 24.19, 4.61, 0.5, 5.76, "b8a171"))
	a.append(_b(27.65, 6.66, 24.19, 4.61, 0.5, 5.76, "c9b184"))
	a.append(_b(-2.74, 9.15, 30.53, 5.47, 0.5, 4.61, "c9b184"))
	a.append(_b(10.51, 2.02, 15.55, 14.11, 1.73, 0.5, "d6bf8f"))
	a.append(_b(10.51, 2.02, 25.92, 14.11, 1.73, 0.5, "d6bf8f"))
	a.append(_b(-20.02, 9.33, 35.71, 6.05, 0.5, 5.76, "c9b184"))
	a.append(_b(3.46, 2.02, 20.74, 0.5, 1.73, 10.37, "d6bf8f"))
	a.append(_b(17.57, 2.02, 20.74, 0.5, 1.73, 10.37, "d6bf8f"))
	a.append(_b(-24.91, 7.81, 34.7, 3.74, 0.5, 5.47, "c9b184"))
	a.append(_b(14.26, 4.93, 23.9, 4.32, 0.5, 4.03, "c9b184"))
	a.append(_b(31.97, 7.06, -14.4, 4.03, 4.32, 0.5, "d6bf8f"))
	a.append(_b(31.97, 2.45, -8.35, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(-8.5, 9.11, 30.42, 6.05, 0.5, 4.39, "c9b184"))
	a.append(_b(31.97, 5.01, 28.51, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(31.97, 3.85, 23.9, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(21.02, 2.13, 19.3, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(4.9, 3.71, -33.7, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(-27.94, 4.36, -27.07, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(18.14, 7.2, 28.8, 4.03, 4.03, 0.5, "d6bf8f"))
	a.append(_b(32.54, 3.21, 3.74, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(32.54, 3.21, 7.78, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(32.54, 3.21, 11.81, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(29.95, 6.05, 9.5, 0.5, 4.03, 4.03, "d6bf8f"))
	a.append(_b(29.95, 6.05, 5.47, 0.5, 4.03, 4.03, "d6bf8f"))
	a.append(_b(26.21, 6.05, 1.73, 4.03, 4.03, 0.5, "d6bf8f"))
	a.append(_b(13.54, 0.9, 23.33, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(14.11, 0.9, 19.3, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(12.1, 7.2, 23.33, 0.5, 4.03, 4.03, "d6bf8f"))
	a.append(_b(13.54, 4.86, 23.33, 4.03, 0.5, 4.03, "b8a171"))
	a.append(_b(13.54, 4.86, 19.3, 4.03, 0.5, 4.03, "b8a171"))
	a.append(_b(4.9, 4.86, 19.3, 4.03, 0.5, 4.03, "b8a171"))
	a.append(_b(16.13, 6.05, 10.08, 0.5, 4.03, 4.03, "d6bf8f"))
	a.append(_b(-31.39, 6.05, 45.5, 4.03, 4.03, 0.5, "d6bf8f"))
	a.append(_b(-37.15, 3.78, 44.06, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(-5.47, 4.28, 5.47, 4.03, 0.5, 4.03, "b8a171"))
	a.append(_b(-9.5, 4.28, 5.47, 4.03, 0.5, 4.03, "b8a171"))
	a.append(_b(-30.24, 7.16, 3.17, 4.03, 0.5, 4.03, "b8a171"))
	a.append(_b(24.19, 6.05, -10.66, 0.5, 4.03, 4.03, "d6bf8f"))
	a.append(_b(26.21, 3.21, -3.74, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(26.21, 3.21, -8.35, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(31.97, 3.71, -16.99, 4.03, 0.5, 4.03, "b8a171"))
	a.append(_b(16.13, 6.05, -4.32, 0.5, 4.03, 4.03, "d6bf8f"))
	a.append(_b(18.14, 7.16, -9.5, 4.03, 0.5, 4.03, "b8a171"))
	a.append(_b(12.38, 3.21, -17.57, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(11.52, 3.21, -33.7, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(-29.95, 8.35, -13.54, 0.5, 4.03, 4.03, "d6bf8f"))
	a.append(_b(-29.95, 8.35, -22.75, 0.5, 4.03, 4.03, "d6bf8f"))
	a.append(_b(-23.9, 3.21, -12.96, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(-27.94, 3.21, -16.99, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(-4.32, 5.51, -33.7, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(-17.57, 5.51, -33.7, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(-13.54, 5.51, -33.7, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(-20.74, 5.51, -27.07, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(13.54, 4.93, 19.3, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(-4.9, 1.23, 23.9, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(21.02, 3.21, -3.74, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(-24.77, 5.51, -33.7, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(-30.53, 6.05, 28.94, 0.5, 4.03, 3.74, "d6bf8f"))
	a.append(_b(13.68, 7.49, 29.38, 4.32, 3.46, 0.5, "d6bf8f"))
	a.append(_b(-33.98, 7.81, 34.13, 3.46, 0.5, 4.32, "c9b184"))
	a.append(_b(-27.94, 3.21, 19.3, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(32.54, 3.21, 16.99, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(-2.02, 0.9, 19.3, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(31.97, 3.21, -1.44, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(-8.64, 1.48, 19.3, 3.46, 0.5, 4.03, "c9b184"))
	a.append(_b(27.88, 5.51, 33.12, 4.15, 0.5, 4.03, "c9b184"))
	a.append(_b(37.44, 3.93, 19.3, 3.46, 0.5, 4.03, "c9b184"))
	a.append(_b(-9.22, 7.39, 28.8, 4.61, 3.26, 0.5, "d6bf8f"))
	a.append(_b(-4.32, 3.21, -13.54, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(-35.27, 9.1, 18.3, 3.97, 0.5, 6.05, "c9b184"))
	a.append(_b(2.31, 9.24, 30.82, 4.62, 0.5, 4.03, "c9b184"))
	a.append(_b(25.34, 7.49, 32.54, 0.5, 3.46, 4.03, "d6bf8f"))
	a.append(_b(27.36, 7.49, 35.14, 4.03, 3.46, 0.5, "d6bf8f"))
	a.append(_b(35.71, 7.49, 3.17, 0.5, 3.46, 4.03, "d6bf8f"))
	a.append(_b(11.52, 7.49, 15.26, 0.5, 3.46, 4.03, "d6bf8f"))
	a.append(_b(18.72, 6.34, 16.7, 4.03, 3.46, 0.5, "d6bf8f"))
	a.append(_b(13.54, 2.88, 16.7, 4.03, 3.46, 0.5, "d6bf8f"))
	a.append(_b(16.13, 2.88, 23.33, 0.5, 3.46, 4.03, "d6bf8f"))
	a.append(_b(13.54, 2.88, 25.34, 4.03, 3.46, 0.5, "d6bf8f"))
	a.append(_b(11.52, 7.49, 10.08, 0.5, 3.46, 4.03, "d6bf8f"))
	a.append(_b(-21.31, 3.21, 28.51, 3.46, 0.5, 4.03, "c9b184"))
	a.append(_b(-27.07, 5.76, 40.61, 0.5, 3.46, 4.03, "d6bf8f"))
	a.append(_b(-37.15, 5.76, 46.08, 4.03, 3.46, 0.5, "d6bf8f"))
	a.append(_b(-37.15, 5.76, 42.05, 4.03, 3.46, 0.5, "d6bf8f"))
	a.append(_b(-17.28, 5.47, 14.98, 0.5, 4.03, 3.46, "d6bf8f"))
	a.append(_b(-19.87, 3.21, 14.98, 4.03, 0.5, 3.46, "c9b184"))
	a.append(_b(-2.3, 3.74, 11.52, 0.5, 4.03, 3.46, "d6bf8f"))
	a.append(_b(-2.3, 3.74, 2.3, 0.5, 4.03, 3.46, "d6bf8f"))
	a.append(_b(-13.25, 4.28, 5.47, 3.46, 0.5, 4.03, "b8a171"))
	a.append(_b(-25.12, 3.21, 14.98, 4.03, 0.5, 3.46, "c9b184"))
	a.append(_b(18.43, 3.21, -21.6, 3.46, 0.5, 4.03, "c9b184"))
	a.append(_b(-18.43, 7.2, -9.22, 0.5, 4.03, 3.46, "d6bf8f"))
	a.append(_b(-23.62, 3.21, -17.57, 3.46, 0.5, 4.03, "c9b184"))
	a.append(_b(-27.94, 3.21, -20.74, 4.03, 0.5, 3.46, "c9b184"))
	a.append(_b(-16.42, 8.06, -38.02, 4.03, 3.46, 0.5, "d6bf8f"))
	a.append(_b(-25.63, 8.06, -38.02, 4.03, 3.46, 0.5, "d6bf8f"))
	a.append(_b(-30.53, 8.35, -18.14, 0.5, 4.03, 4.03, "d6bf8f"))
	a.append(_b(13.54, 4.93, 27.65, 4.03, 0.5, 3.46, "c9b184"))
	a.append(_b(-23.9, 3.21, 19.3, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(-8.64, 3.74, 16.7, 3.46, 4.03, 0.5, "d6bf8f"))
	a.append(_b(-19.8, 5.76, 11.88, 0.5, 3.46, 2.74, "d6bf8f"))
	a.append(_b(-24.48, 7.16, 2.3, 4.03, 0.5, 3.46, "b8a171"))
	a.append(_b(-27.65, 3.78, 30.82, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(11.52, 7.49, 19.15, 0.5, 3.46, 3.74, "d6bf8f"))
	a.append(_b(2.3, 3.02, 11.52, 0.5, 3.74, 3.46, "d6bf8f"))
	a.append(_b(-31.1, 5.76, 33.84, 0.5, 3.46, 3.74, "d6bf8f"))
	a.append(_b(35.71, 7.63, 32.54, 0.5, 3.17, 4.03, "d6bf8f"))
	a.append(_b(-21.17, 5.51, -33.7, 3.17, 0.5, 4.03, "c9b184"))
	a.append(_b(31.97, 0.29, -14.11, 4.03, 0.5, 2.88, "c9b184"))
	a.append(_b(37.44, 3.93, 15.55, 3.46, 0.5, 3.46, "c9b184"))
	a.append(_b(31.97, 5.51, 33.12, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(30.24, 3.21, -3.74, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(-16.7, 5.51, -27.07, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(17.57, 1.26, 19.3, 2.88, 0.5, 4.03, "c9b184"))
	a.append(_b(1.44, 4.57, -33.7, 2.88, 0.5, 4.03, "c9b184"))
	a.append(_b(9.79, 7.49, 8.06, 3.46, 3.46, 0.5, "d6bf8f"))
	a.append(_b(-27.07, 5.76, 44.35, 0.5, 3.46, 3.46, "d6bf8f"))
	a.append(_b(-13.25, 1.19, 4.61, 3.46, 0.5, 3.46, "c9b184"))
	a.append(_b(39.17, 6.34, -4.61, 0.5, 3.46, 3.46, "d6bf8f"))
	a.append(_b(-20.16, 3.21, -13.25, 3.46, 0.5, 3.46, "c9b184"))
	a.append(_b(-17.28, 4.32, 28.22, 0.5, 1.73, 6.91, "d6bf8f"))
	a.append(_b(-20.74, 4.32, 24.77, 6.91, 1.73, 0.5, "d6bf8f"))
	a.append(_b(8.64, 3.21, -13.82, 3.46, 0.5, 3.46, "c9b184"))
	a.append(_b(-29.66, 5.51, -33.7, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(-29.15, 3.21, 14.98, 4.03, 0.5, 3.46, "c9b184"))
	a.append(_b(-12.1, 2.83, 22.9, 3.46, 0.5, 3.17, "c9b184"))
	a.append(_b(26.78, 6.05, 16.7, 2.88, 4.03, 0.5, "d6bf8f"))
	a.append(_b(26.78, 3.21, 19.3, 2.88, 0.5, 4.03, "c9b184"))
	a.append(_b(5.47, 0.9, 18.14, 4.03, 0.5, 2.88, "c9b184"))
	a.append(_b(9.5, 0.9, 18.14, 4.03, 0.5, 2.88, "c9b184"))
	a.append(_b(7.78, 7.78, 5.18, 4.03, 2.88, 0.5, "d6bf8f"))
	a.append(_b(-5.47, 0.9, 19.3, 2.88, 0.5, 4.03, "c9b184"))
	a.append(_b(-8.93, 1.19, 6.05, 4.03, 0.5, 2.88, "c9b184"))
	a.append(_b(-4.9, 1.19, 6.05, 4.03, 0.5, 2.88, "c9b184"))
	a.append(_b(-27.65, 5.47, 7.78, 0.5, 2.88, 4.03, "d6bf8f"))
	a.append(_b(4.61, 7.78, -4.32, 0.5, 2.88, 4.03, "d6bf8f"))
	a.append(_b(20.74, 7.78, -19.3, 0.5, 2.88, 4.03, "d6bf8f"))
	a.append(_b(4.32, 3.21, -13.54, 4.03, 0.5, 2.88, "c9b184"))
	a.append(_b(4.32, 7.78, -14.98, 4.03, 2.88, 0.5, "d6bf8f"))
	a.append(_b(9.79, 7.78, -22.75, 0.5, 2.88, 4.03, "d6bf8f"))
	a.append(_b(2.02, 7.78, -38.59, 4.03, 2.88, 0.5, "d6bf8f"))
	a.append(_b(3.17, 7.78, -29.38, 4.03, 2.88, 0.5, "d6bf8f"))
	a.append(_b(8.93, 7.78, -36.29, 4.03, 2.88, 0.5, "d6bf8f"))
	a.append(_b(-19.01, 7.78, -20.45, 0.5, 2.88, 4.03, "d6bf8f"))
	a.append(_b(-7.78, 5.51, -33.7, 2.88, 0.5, 4.03, "c9b184"))
	a.append(_b(-14.11, 7.78, -25.34, 4.03, 2.88, 0.5, "d6bf8f"))
	a.append(_b(-3.17, 7.78, -38.59, 4.03, 2.88, 0.5, "d6bf8f"))
	a.append(_b(-7.2, 7.78, -38.59, 4.03, 2.88, 0.5, "d6bf8f"))
	a.append(_b(-20.74, 7.78, -38.59, 4.03, 2.88, 0.5, "d6bf8f"))
	a.append(_b(-31.39, 7.78, -38.59, 4.03, 2.88, 0.5, "d6bf8f"))
	a.append(_b(-30.53, 8.35, -26.78, 0.5, 4.03, 2.88, "d6bf8f"))
	a.append(_b(9.5, 0.9, 23.33, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(18.72, 2.95, 16.7, 4.03, 3.31, 0.5, "d6bf8f"))
	a.append(_b(-2.3, 4.1, -4.32, 0.5, 3.31, 4.03, "d6bf8f"))
	a.append(_b(-5.18, 7.74, -13.54, 3.46, 0.5, 4.03, "b8a171"))
	a.append(_b(-32.26, 5.76, 40.9, 0.5, 3.46, 2.3, "d6bf8f"))
	a.append(_b(-26.06, 7.81, 42.48, 1.44, 0.5, 7.78, "c9b184"))
	a.append(_b(37.73, 4.36, -7.2, 2.88, 0.5, 4.03, "c9b184"))
	a.append(_b(27.79, 4.93, 28.08, 3.74, 0.5, 4.32, "c9b184"))
	a.append(_b(-36.43, 7.81, 40.75, 5.47, 0.5, 2.02, "c9b184"))
	a.append(_b(-30.67, 9.54, -39.89, 5.47, 0.5, 2.02, "c9b184"))
	a.append(_b(22.61, 7.49, 29.38, 3.17, 3.46, 0.5, "d6bf8f"))
	a.append(_b(11.52, 7.49, 27.79, 0.5, 3.46, 3.17, "d6bf8f"))
	a.append(_b(-36.29, 7.81, 31.54, 1.15, 0.5, 9.5, "c9b184"))
	a.append(_b(12.38, 3.21, -21.02, 4.03, 0.5, 2.88, "c9b184"))
	a.append(_b(-20.16, 5.62, -7.49, 3.46, 3.17, 0.5, "d6bf8f"))
	a.append(_b(18.43, 3.21, -17.57, 3.46, 0.5, 4.03, "c9b184"))
	a.append(_b(36, 6.77, -14.4, 2.88, 3.74, 0.5, "d6bf8f"))
	a.append(_b(20.74, 7.78, -23.18, 0.5, 2.88, 3.74, "d6bf8f"))
	a.append(_b(-27.94, 3.53, -23.76, 4.03, 0.5, 2.59, "c9b184"))
	a.append(_b(-27.94, 5.19, -30.38, 4.03, 0.5, 2.59, "c9b184"))
	a.append(_b(-19.73, 3.21, 19.3, 4.32, 0.5, 4.03, "c9b184"))
	a.append(_b(-34.56, 7.81, 37.44, 4.61, 0.5, 2.3, "c9b184"))
	a.append(_b(-31.97, 7.81, 21.31, 1.15, 0.5, 9.22, "c9b184"))
	a.append(_b(32.83, 1.73, -20.16, 3.46, 3.46, 0.5, "d6bf8f"))
	a.append(_b(-2.3, 3.74, -0.86, 0.5, 4.03, 2.88, "d6bf8f"))
	a.append(_b(-12.1, 2.63, 19.87, 3.46, 0.5, 2.88, "c9b184"))
	a.append(_b(18.43, 4.93, 24.62, 4.03, 0.5, 2.59, "c9b184"))
	a.append(_b(18.14, 3.21, -10.8, 4.03, 0.5, 2.59, "c9b184"))
	a.append(_b(8.21, 3.21, -33.7, 2.59, 0.5, 4.03, "c9b184"))
	a.append(_b(-16.7, 5.51, -30.38, 4.03, 0.5, 2.59, "c9b184"))
	a.append(_b(-20.74, 5.51, -30.38, 4.03, 0.5, 2.59, "c9b184"))
	a.append(_b(-17.28, 5.18, 22.9, 0.5, 3.46, 3.17, "d6bf8f"))
	a.append(_b(-16.13, 5.18, 22.9, 0.5, 3.46, 3.17, "d6bf8f"))
	a.append(_b(-5.5, 3.17, 27.07, 2.82, 2.88, 0.5, "d6bf8f"))
	a.append(_b(27.65, 4.93, 23.33, 3.46, 0.5, 2.88, "c9b184"))
	a.append(_b(4.61, 7.78, 2.3, 0.5, 2.88, 3.46, "d6bf8f"))
	a.append(_b(4.75, 3.21, 6.62, 4.32, 0.5, 4.03, "c9b184"))
	a.append(_b(0, 7.78, -18.43, 0.5, 2.88, 3.46, "d6bf8f"))
	a.append(_b(4.61, 7.78, -8.06, 0.5, 2.88, 3.46, "d6bf8f"))
	a.append(_b(13.82, 7.78, -29.95, 0.5, 2.88, 3.46, "d6bf8f"))
	a.append(_b(-21.89, 5.47, -5.18, 0.5, 2.88, 3.46, "d6bf8f"))
	a.append(_b(-1.15, 6.59, -22.9, 2.3, 0.5, 4.32, "b8a171"))
	a.append(_b(-24.19, 5.47, -5.18, 0.5, 2.88, 3.46, "d6bf8f"))
	a.append(_b(25.34, 6.05, 24.19, 0.5, 1.73, 5.76, "d6bf8f"))
	a.append(_b(29.95, 6.05, 24.19, 0.5, 1.73, 5.76, "d6bf8f"))
	a.append(_b(31.97, 1.26, -11.52, 4.03, 0.5, 2.3, "c9b184"))
	a.append(_b(-3.17, 3.74, 15.84, 0.5, 4.03, 1.73, "d6bf8f"))
	a.append(_b(2.02, 4.72, -37.44, 4.03, 0.5, 2.3, "c9b184"))
	a.append(_b(4.82, 8.86, 31.39, 4.18, 0.5, 2.88, "c9b184"))
	a.append(_b(-31.97, 8.35, -28.8, 2.88, 4.03, 0.5, "d6bf8f"))
	a.append(_b(24.19, 2.92, 19.3, 2.3, 0.5, 4.03, "c9b184"))
	a.append(_b(-2.59, 7.49, 2.59, 0.5, 2.3, 4.03, "d6bf8f"))
	a.append(_b(1.15, 1.98, -1.44, 2.3, 0.5, 4.03, "c9b184"))
	a.append(_b(-2.59, 7.49, -4.32, 0.5, 2.3, 4.03, "d6bf8f"))
	a.append(_b(-1.15, 1.98, -1.44, 2.3, 0.5, 4.03, "c9b184"))
	a.append(_b(-7.2, 7.49, -31.39, 4.03, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-1.15, 5.22, -33.7, 2.3, 0.5, 4.03, "c9b184"))
	a.append(_b(-18.14, 5.47, 30.82, 0.5, 4.03, 1.73, "d6bf8f"))
	a.append(_b(-8.5, 9.4, 31.41, 6.05, 0.5, 2.85, "c9b184"))
	a.append(_b(-30.24, 5.76, 0.58, 4.03, 2.3, 0.5, "d6bf8f"))
	a.append(_b(0, 4.61, 41.76, 0.5, 2.3, 4.03, "d6bf8f"))
	a.append(_b(23.04, 4.93, 28.08, 4.03, 0.5, 4.32, "c9b184"))
	a.append(_b(35.71, 7.2, 24.77, 0.5, 4.03, 2.3, "d6bf8f"))
	a.append(_b(38.02, 7.2, 21.31, 2.3, 4.03, 0.5, "d6bf8f"))
	a.append(_b(30.53, 6.62, 16.13, 0.5, 4.03, 2.3, "d6bf8f"))
	a.append(_b(29.38, 6.62, 17.28, 2.3, 4.03, 0.5, "d6bf8f"))
	a.append(_b(30.53, 6.62, 2.3, 0.5, 4.03, 2.3, "d6bf8f"))
	a.append(_b(29.95, 6.05, 12.67, 0.5, 4.03, 2.3, "d6bf8f"))
	a.append(_b(29.38, 6.62, 1.15, 2.3, 4.03, 0.5, "d6bf8f"))
	a.append(_b(10.37, 4.86, 19.3, 2.3, 0.5, 4.03, "b8a171"))
	a.append(_b(10.37, 4.86, 23.33, 2.3, 0.5, 4.03, "b8a171"))
	a.append(_b(13.54, 7.49, 5.18, 4.03, 2.3, 0.5, "d6bf8f"))
	a.append(_b(19.58, 6.05, 1.73, 2.3, 4.03, 0.5, "d6bf8f"))
	a.append(_b(8.93, 4.61, 5.18, 4.03, 2.3, 0.5, "d6bf8f"))
	a.append(_b(8.93, 3.21, 6.34, 4.03, 0.5, 2.3, "c9b184"))
	a.append(_b(-1.15, 6.01, 42.34, 2.3, 0.5, 4.03, "b8a171"))
	a.append(_b(-2.3, 4.61, 41.76, 0.5, 2.3, 4.03, "d6bf8f"))
	a.append(_b(-1.15, 3.21, 42.34, 2.3, 0.5, 4.03, "c9b184"))
	a.append(_b(-5.18, 3.74, 16.7, 2.3, 4.03, 0.5, "d6bf8f"))
	a.append(_b(-20.74, 3.21, 23.9, 2.3, 0.5, 4.03, "c9b184"))
	a.append(_b(-2.3, 3.74, 7.49, 0.5, 4.03, 2.3, "d6bf8f"))
	a.append(_b(-5.47, 2.88, 7.49, 4.03, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-9.5, 2.88, 7.49, 4.03, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-5.47, 2.88, 2.88, 4.03, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-14.11, 7.16, 1.73, 4.03, 0.5, 2.3, "b8a171"))
	a.append(_b(-23.04, 3.21, 23.9, 2.3, 0.5, 4.03, "c9b184"))
	a.append(_b(-31.1, 5.47, 22.46, 0.5, 4.03, 2.3, "d6bf8f"))
	a.append(_b(-25.06, 5.76, 5.18, 4.03, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-23.04, 5.47, 8.64, 2.3, 4.03, 0.5, "d6bf8f"))
	a.append(_b(-28.8, 7.16, 9.5, 2.3, 0.5, 4.03, "b8a171"))
	a.append(_b(-28.8, 3.78, 10.08, 2.3, 0.5, 4.03, "c9b184"))
	a.append(_b(-27.94, 3.78, 1.73, 4.03, 0.5, 2.3, "c9b184"))
	a.append(_b(-23.9, 3.78, 1.73, 4.03, 0.5, 2.3, "c9b184"))
	a.append(_b(0, 4.61, -22.18, 0.5, 2.3, 4.03, "d6bf8f"))
	a.append(_b(0, 4.61, -26.21, 0.5, 2.3, 4.03, "d6bf8f"))
	a.append(_b(25.06, 3.21, -0.58, 4.03, 0.5, 2.3, "c9b184"))
	a.append(_b(26.21, 3.21, -11.52, 4.03, 0.5, 2.3, "c9b184"))
	a.append(_b(31.97, -0.25, -16.7, 4.03, 0.5, 2.3, "c9b184"))
	a.append(_b(21.89, 6.05, -6.34, 2.3, 4.03, 0.5, "d6bf8f"))
	a.append(_b(16.13, 4.61, -10.08, 0.5, 2.3, 4.03, "d6bf8f"))
	a.append(_b(4.61, 4.61, -3.74, 0.5, 2.3, 4.03, "d6bf8f"))
	a.append(_b(4.61, 4.61, -7.78, 0.5, 2.3, 4.03, "d6bf8f"))
	a.append(_b(1.15, 3.21, -8.35, 2.3, 0.5, 4.03, "c9b184"))
	a.append(_b(20.74, 4.61, -19.01, 0.5, 2.3, 4.03, "d6bf8f"))
	a.append(_b(20.74, 4.61, -23.04, 0.5, 2.3, 4.03, "d6bf8f"))
	a.append(_b(18.14, 7.16, -13.25, 4.03, 0.5, 2.3, "b8a171"))
	a.append(_b(18.14, 8.06, -15.55, 4.03, 2.3, 0.5, "d6bf8f"))
	a.append(_b(4.32, 4.61, -14.98, 4.03, 2.3, 0.5, "d6bf8f"))
	a.append(_b(13.82, 8.06, -34.27, 0.5, 2.3, 4.03, "d6bf8f"))
	a.append(_b(3.17, 4.61, -29.38, 4.03, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-1.15, 3.21, -8.35, 2.3, 0.5, 4.03, "c9b184"))
	a.append(_b(-17.57, 3.78, -0.58, 4.03, 0.5, 2.3, "c9b184"))
	a.append(_b(-1.15, 3.21, -17.57, 2.3, 0.5, 4.03, "c9b184"))
	a.append(_b(-18.43, 8.06, -13.54, 0.5, 2.3, 4.03, "d6bf8f"))
	a.append(_b(-23.04, 3.78, -4.9, 2.3, 0.5, 4.03, "c9b184"))
	a.append(_b(-27.65, 8.35, -8.64, 2.3, 4.03, 0.5, "d6bf8f"))
	a.append(_b(-29.95, 4.61, -14.98, 0.5, 2.3, 4.03, "d6bf8f"))
	a.append(_b(-29.95, 4.61, -19.01, 0.5, 2.3, 4.03, "d6bf8f"))
	a.append(_b(-1.15, 3.21, -27.07, 2.3, 0.5, 4.03, "c9b184"))
	a.append(_b(-2.3, 4.61, -29.09, 0.5, 2.3, 4.03, "d6bf8f"))
	a.append(_b(-23.9, 5.51, -28.22, 2.3, 0.5, 4.03, "c9b184"))
	a.append(_b(35.71, 7.2, 27.07, 0.5, 4.03, 2.3, "d6bf8f"))
	a.append(_b(29.38, 3.21, 19.3, 2.3, 0.5, 4.03, "c9b184"))
	a.append(_b(-29.09, 3.78, 27.65, 4.03, 0.5, 3.46, "c9b184"))
	a.append(_b(12.24, 7.78, -11.52, 3.17, 2.88, 0.5, "d6bf8f"))
	a.append(_b(7.34, 7.78, -10.94, 3.17, 2.88, 0.5, "d6bf8f"))
	a.append(_b(9.22, 7.78, -18.29, 0.5, 2.88, 3.17, "d6bf8f"))
	a.append(_b(9.22, 7.78, -26.64, 0.5, 2.88, 3.17, "d6bf8f"))
	a.append(_b(7.78, 4.61, -36.29, 4.03, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-10.37, 7.78, -26.64, 0.5, 2.88, 3.17, "d6bf8f"))
	a.append(_b(-11.95, 7.78, -38.59, 3.17, 2.88, 0.5, "d6bf8f"))
	a.append(_b(-19.87, 4.32, 31.68, 5.18, 1.73, 0.5, "d6bf8f"))
	a.append(_b(-24.19, 4.32, 27.36, 0.5, 1.73, 5.18, "d6bf8f"))
	a.append(_b(2.3, 3.02, 23.14, 0.5, 3.74, 3.65, "d6bf8f"))
	a.append(_b(-21.6, 4.61, 34.32, 2.88, 2.3, 0.5, "d6bf8f"))
	a.append(_b(2.3, 3.02, 14.4, 0.5, 3.74, 2.3, "d6bf8f"))
	a.append(_b(2.3, 2.3, 2.59, 0.5, 2.3, 4.03, "d6bf8f"))
	a.append(_b(16.99, 8.06, -27.07, 4.03, 2.3, 0.5, "d6bf8f"))
	a.append(_b(11.66, 4.61, -36.29, 3.74, 2.3, 0.5, "d6bf8f"))
	a.append(_b(32.26, 7.2, 35.42, 3.46, 2.88, 0.5, "d6bf8f"))
	a.append(_b(-31.39, 4.9, 19.01, 0.5, 2.88, 3.46, "d6bf8f"))
	a.append(_b(18.43, 4.9, -27.07, 3.46, 2.88, 0.5, "d6bf8f"))
	a.append(_b(13.82, 4.9, -33.98, 0.5, 2.88, 3.46, "d6bf8f"))
	a.append(_b(-6.91, 4.9, -13.25, 0.5, 2.88, 3.46, "d6bf8f"))
	a.append(_b(-18.43, 4.9, -13.25, 0.5, 2.88, 3.46, "d6bf8f"))
	a.append(_b(-33.7, 7.2, -33.98, 0.5, 2.88, 3.46, "d6bf8f"))
	a.append(_b(-29.95, 4.61, -23.04, 0.5, 2.3, 4.03, "d6bf8f"))
	a.append(_b(-14.11, 7.16, -0.58, 4.03, 0.5, 2.3, "b8a171"))
	a.append(_b(18.58, 4.93, 27.36, 4.32, 0.5, 2.88, "c9b184"))
	a.append(_b(-29.95, 5.47, 10.08, 0.5, 2.88, 2.88, "d6bf8f"))
	a.append(_b(6.62, 7.78, -29.38, 2.88, 2.88, 0.5, "d6bf8f"))
	a.append(_b(12.24, 3.21, -27.94, 2.59, 0.5, 4.03, "c9b184"))
	a.append(_b(39.17, 7.06, 19.3, 0.5, 2.02, 4.03, "d6bf8f"))
	a.append(_b(35.71, 4.75, 3.74, 0.5, 2.02, 4.03, "d6bf8f"))
	a.append(_b(35.71, 4.75, 7.78, 0.5, 2.02, 4.03, "d6bf8f"))
	a.append(_b(13.54, 4.93, 14.26, 4.03, 0.5, 2.02, "c9b184"))
	a.append(_b(1.73, 6.48, 21.6, 0.5, 2.02, 4.03, "d6bf8f"))
	a.append(_b(3.6, 3.21, -1.44, 2.02, 0.5, 4.03, "c9b184"))
	a.append(_b(8.93, 3.21, -28.51, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(-18.43, 7.2, -16.56, 0.5, 4.03, 2.02, "d6bf8f"))
	a.append(_b(-27.94, 3.21, -12.96, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(-27.94, 3.21, -12.96, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(-20.74, 9.54, -39.89, 4.03, 0.5, 2.02, "c9b184"))
	a.append(_b(-13.97, 6.98, 29.11, 4.9, 2.16, 0.5, "d6bf8f"))
	a.append(_b(1.15, 1.12, 23.06, 2.3, 0.5, 3.49, "c9b184"))
	a.append(_b(-15.97, 8.84, 30.81, 5.62, 0.5, 2.32, "c9b184"))
	a.append(_b(35.71, 7.34, 29.38, 0.5, 3.74, 2.3, "d6bf8f"))
	a.append(_b(24.19, 6.34, 16.7, 2.3, 3.46, 0.5, "d6bf8f"))
	a.append(_b(35.71, 7.49, 6.34, 0.5, 3.46, 2.3, "d6bf8f"))
	a.append(_b(35.71, 7.49, 8.64, 0.5, 3.46, 2.3, "d6bf8f"))
	a.append(_b(21.89, 6.34, 16.7, 2.3, 3.46, 0.5, "d6bf8f"))
	a.append(_b(10.37, 2.88, 16.7, 2.3, 3.46, 0.5, "d6bf8f"))
	a.append(_b(10.37, 2.88, 25.34, 2.3, 3.46, 0.5, "d6bf8f"))
	a.append(_b(8.06, 2.88, 24.19, 0.5, 3.46, 2.3, "d6bf8f"))
	a.append(_b(4.61, 4.61, 2.3, 0.5, 2.3, 3.46, "d6bf8f"))
	a.append(_b(-2.3, 8.06, 6.34, 0.5, 3.46, 2.3, "d6bf8f"))
	a.append(_b(-13.25, 5.76, 2.88, 3.46, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-18.43, 7.16, 1.73, 3.46, 0.5, 2.3, "b8a171"))
	a.append(_b(-14.98, 2.88, 4.61, 0.5, 2.3, 3.46, "d6bf8f"))
	a.append(_b(0, 4.61, -18.43, 0.5, 2.3, 3.46, "d6bf8f"))
	a.append(_b(39.17, 6.34, -7.49, 0.5, 3.46, 2.3, "d6bf8f"))
	a.append(_b(29.95, 1.73, -16.7, 0.5, 3.46, 2.3, "d6bf8f"))
	a.append(_b(32.83, -0.25, -19.01, 3.46, 0.5, 2.3, "c9b184"))
	a.append(_b(13.82, 4.61, -29.95, 0.5, 2.3, 3.46, "d6bf8f"))
	a.append(_b(-2.3, 8.06, -7.49, 0.5, 3.46, 2.3, "d6bf8f"))
	a.append(_b(-18.43, 7.16, -0.58, 3.46, 0.5, 2.3, "b8a171"))
	a.append(_b(-19.58, 3.78, -9.22, 2.3, 0.5, 3.46, "c9b184"))
	a.append(_b(-2.3, 8.06, -19.01, 0.5, 3.46, 2.3, "d6bf8f"))
	a.append(_b(-2.3, 4.61, -19.58, 0.5, 2.3, 3.46, "d6bf8f"))
	a.append(_b(-23.62, 3.78, -1.73, 3.46, 0.5, 2.3, "c9b184"))
	a.append(_b(-23.62, 7.16, -1.73, 3.46, 0.5, 2.3, "b8a171"))
	a.append(_b(-3.46, 8.06, -31.68, 2.3, 3.46, 0.5, "d6bf8f"))
	a.append(_b(-2.3, 8.06, -30.53, 0.5, 3.46, 2.3, "d6bf8f"))
	a.append(_b(27.65, 6.05, 21.31, 4.61, 1.73, 0.5, "d6bf8f"))
	a.append(_b(27.65, 6.05, 27.07, 4.61, 1.73, 0.5, "d6bf8f"))
	a.append(_b(-1.15, 0.9, 6.62, 2.3, 0.5, 4.03, "c9b184"))
	a.append(_b(-36.43, 7.81, 47.09, 5.47, 0.5, 1.44, "c9b184"))
	a.append(_b(-33.41, 7.78, -30.12, 0.5, 2.88, 3.13, "d6bf8f"))
	a.append(_b(32.54, 3.21, 20.16, 4.03, 0.5, 2.3, "c9b184"))
	a.append(_b(1.15, 0.9, 19.3, 2.3, 0.5, 4.03, "c9b184"))
	a.append(_b(-1.15, 3.21, -13.54, 2.3, 0.5, 4.03, "c9b184"))
	a.append(_b(12.38, 3.21, -23.76, 4.03, 0.5, 2.59, "c9b184"))
	a.append(_b(-23.62, 3.21, 11.66, 3.46, 0.5, 3.17, "c9b184"))
	a.append(_b(-1.44, 7.78, -28.22, 2.88, 2.88, 0.5, "d6bf8f"))
	a.append(_b(-20.91, 7.81, 33.74, 4.26, 0.5, 3.55, "c9b184"))
	a.append(_b(-29.09, 3.78, 34.27, 4.03, 0.5, 2.88, "c9b184"))
	a.append(_b(-24.19, 5.47, 9.94, 0.5, 2.88, 2.59, "d6bf8f"))
	a.append(_b(37.73, 4.36, -3.17, 2.88, 0.5, 4.03, "c9b184"))
	a.append(_b(18.43, 3.21, -6.48, 3.46, 0.5, 2.59, "c9b184"))
	a.append(_b(7.34, 4.61, -10.94, 3.17, 2.3, 0.5, "d6bf8f"))
	a.append(_b(9.22, 4.61, -18.29, 0.5, 2.3, 3.17, "d6bf8f"))
	a.append(_b(9.22, 4.61, -26.64, 0.5, 2.3, 3.17, "d6bf8f"))
	a.append(_b(-19.73, 5.51, -23.9, 4.32, 0.5, 2.3, "c9b184"))
	a.append(_b(-30.53, 8.35, -9.79, 0.5, 4.03, 2.3, "d6bf8f"))
	a.append(_b(-23.62, 4.61, -22.46, 3.46, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-7.2, 5.73, -37.15, 4.03, 0.5, 1.73, "c9b184"))
	a.append(_b(-16.7, 5.73, -37.15, 4.03, 0.5, 1.73, "c9b184"))
	a.append(_b(-20.74, 5.73, -37.15, 4.03, 0.5, 1.73, "c9b184"))
	a.append(_b(-27.36, 5.73, -37.15, 4.03, 0.5, 1.73, "c9b184"))
	a.append(_b(-31.39, 5.73, -37.15, 4.03, 0.5, 1.73, "c9b184"))
	a.append(_b(7.78, 2.88, 16.13, 1.73, 3.46, 0.5, "d6bf8f"))
	a.append(_b(-2.3, 3.1, 25.11, 2.3, 3.02, 0.5, "d6bf8f"))
	a.append(_b(-1.44, 1.13, 23.12, 2.88, 0.5, 3.62, "c9b184"))
	a.append(_b(21.6, 3.78, 23.04, 2.88, 2.81, 0.5, "d6bf8f"))
	a.append(_b(-30.38, 3.78, 43.92, 3.74, 0.5, 3.74, "c9b184"))
	a.append(_b(14.26, 3.21, -23.18, 3.74, 0.5, 3.74, "c9b184"))
	a.append(_b(27.36, 4.32, 21.31, 4.03, 1.73, 0.5, "d6bf8f"))
	a.append(_b(7.78, 4.86, 19.3, 1.73, 0.5, 4.03, "b8a171"))
	a.append(_b(4.9, 4.86, 16.42, 4.03, 0.5, 1.73, "b8a171"))
	a.append(_b(13.54, 3.21, 7.78, 4.03, 0.5, 1.73, "c9b184"))
	a.append(_b(16.99, 6.05, 1.73, 1.73, 4.03, 0.5, "d6bf8f"))
	a.append(_b(-4.9, 1.19, 3.74, 4.03, 0.5, 1.73, "c9b184"))
	a.append(_b(-27.36, 7.16, 3.17, 1.73, 0.5, 4.03, "b8a171"))
	a.append(_b(16.13, 6.05, -1.44, 0.5, 4.03, 1.73, "d6bf8f"))
	a.append(_b(15.26, 3.21, -17.57, 1.73, 0.5, 4.03, "c9b184"))
	a.append(_b(18.43, 3.21, -26.06, 3.46, 0.5, 2.02, "c9b184"))
	a.append(_b(1.15, 3.1, 24.79, 2.3, 3.02, 0.5, "d6bf8f"))
	a.append(_b(-34.64, 9.43, 14.26, 3.73, 0.5, 2.03, "c9b184"))
	a.append(_b(1.15, 2.85, -4.9, 2.3, 0.5, 2.88, "c9b184"))
	a.append(_b(-2.59, 7.49, -0.86, 0.5, 2.3, 2.88, "d6bf8f"))
	a.append(_b(-1.15, 2.85, -4.9, 2.3, 0.5, 2.88, "c9b184"))
	a.append(_b(-34.7, 9.72, 11.11, 2.59, 0.5, 4.28, "c9b184"))
	a.append(_b(17.66, 3.21, -3.74, 3.07, 0.5, 4.03, "c9b184"))
	a.append(_b(21.74, 4.93, 24.62, 2.59, 0.5, 2.59, "c9b184"))
	a.append(_b(1.15, 0.9, 11.52, 2.3, 0.5, 3.46, "c9b184"))
	a.append(_b(24.48, 4.93, 24.77, 2.88, 0.5, 2.3, "c9b184"))
	a.append(_b(1.15, 0.9, 16.99, 2.3, 0.5, 4.03, "c9b184"))
	a.append(_b(12.96, 4.61, 5.18, 2.88, 2.3, 0.5, "d6bf8f"))
	a.append(_b(1.15, 6.05, 8.64, 2.3, 2.88, 0.5, "d6bf8f"))
	a.append(_b(1.15, 6.05, 9.79, 2.3, 2.88, 0.5, "d6bf8f"))
	a.append(_b(-31.39, 3.78, 40.9, 4.03, 0.5, 2.3, "c9b184"))
	a.append(_b(-1.15, 0.9, 16.99, 2.3, 0.5, 4.03, "c9b184"))
	a.append(_b(-1.15, 0.9, 11.52, 2.3, 0.5, 3.46, "c9b184"))
	a.append(_b(-18.72, 5.76, 2.88, 2.88, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-29.95, 5.47, 7.49, 0.5, 2.88, 2.3, "d6bf8f"))
	a.append(_b(-28.8, 3.78, 6.62, 2.3, 0.5, 2.88, "c9b184"))
	a.append(_b(37.73, 4.36, -10.8, 2.88, 0.5, 3.74, "c9b184"))
	a.append(_b(28.51, 3.21, -0.58, 2.88, 0.5, 2.3, "c9b184"))
	a.append(_b(31.97, 3.21, -5.18, 4.03, 0.5, 2.3, "c9b184"))
	a.append(_b(4.61, 7.78, -0.58, 0.5, 2.88, 2.3, "d6bf8f"))
	a.append(_b(13.82, 7.78, -13.25, 0.5, 2.88, 2.3, "d6bf8f"))
	a.append(_b(6.62, 4.61, -29.38, 2.88, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-1.15, 7.78, -20.16, 2.3, 2.88, 0.5, "d6bf8f"))
	a.append(_b(-23.04, 7.16, -4.9, 2.3, 0.5, 2.88, "b8a171"))
	a.append(_b(-9.22, 7.78, -36.86, 0.5, 2.88, 2.3, "d6bf8f"))
	a.append(_b(36.29, 7.2, 21.89, 0.5, 4.03, 1.15, "d6bf8f"))
	a.append(_b(36.29, 7.2, 11.52, 0.5, 4.03, 1.15, "d6bf8f"))
	a.append(_b(17.28, 6.05, 1.15, 0.5, 4.03, 1.15, "d6bf8f"))
	a.append(_b(17.86, 6.05, 1.15, 0.5, 4.03, 1.15, "d6bf8f"))
	a.append(_b(28.22, 7.2, -14.98, 0.5, 4.03, 1.15, "d6bf8f"))
	a.append(_b(16.7, 6.05, 0, 0.5, 4.03, 1.15, "d6bf8f"))
	a.append(_b(-2.18, 6.82, 27.25, 4.37, 0.5, 1.94, "c9b184"))
	a.append(_b(-13.82, 5.67, 28.17, 4.61, 0.5, 1.49, "c9b184"))
	a.append(_b(29.95, 2.27, -10.66, 0.5, 2.38, 4.03, "d6bf8f"))
	a.append(_b(1.15, 7.07, 27.85, 2.3, 0.5, 3.05, "c9b184"))
	a.append(_b(-21.6, 6.62, 34.32, 2.88, 1.73, 0.5, "d6bf8f"))
	a.append(_b(-19.58, 3.21, -17.28, 2.3, 0.5, 3.46, "c9b184"))
	a.append(_b(-24.34, 8.06, -7.49, 3.74, 1.73, 0.5, "d6bf8f"))
	a.append(_b(-10.37, 5.51, -33.98, 2.3, 0.5, 3.46, "c9b184"))
	a.append(_b(24.19, 6.05, -14.76, 0.5, 4.03, 1.59, "d6bf8f"))
	a.append(_b(-11.95, 9.54, -39.89, 3.17, 0.5, 2.02, "c9b184"))
	a.append(_b(9.5, 0.9, 20.45, 4.03, 0.5, 1.73, "c9b184"))
	a.append(_b(5.47, 2.88, 21.31, 1.73, 3.46, 0.5, "d6bf8f"))
	a.append(_b(9.79, 4.32, 8.06, 3.46, 1.73, 0.5, "d6bf8f"))
	a.append(_b(-27.07, 5.76, 33.7, 0.5, 3.46, 1.73, "d6bf8f"))
	a.append(_b(20.74, 4.61, -10.8, 0.5, 2.3, 2.59, "d6bf8f"))
	a.append(_b(4.03, 3.21, -9.22, 3.46, 0.5, 3.46, "c9b184"))
	a.append(_b(-20.16, 8.06, -7.49, 3.46, 1.73, 0.5, "d6bf8f"))
	a.append(_b(-1.15, 6.59, -26.35, 2.3, 0.5, 2.59, "b8a171"))
	a.append(_b(-21.89, 4.9, 31.97, 2.3, 2.88, 0.5, "d6bf8f"))
	a.append(_b(-21.89, 4.9, 32.83, 2.3, 2.88, 0.5, "d6bf8f"))
	a.append(_b(-23.9, 7.74, 34.9, 1.73, 0.5, 4.13, "b8a171"))
	a.append(_b(39.17, 5.33, 19.3, 0.5, 1.44, 4.03, "d6bf8f"))
	a.append(_b(39.17, 7.06, 15.26, 0.5, 2.02, 2.88, "d6bf8f"))
	a.append(_b(16.13, 6.62, 14.26, 0.5, 2.88, 2.02, "d6bf8f"))
	a.append(_b(-27.79, 3.78, 44.06, 1.44, 0.5, 4.03, "c9b184"))
	a.append(_b(-34.42, 3.78, 44.06, 1.44, 0.5, 4.03, "c9b184"))
	a.append(_b(24.19, 6.05, -7.92, 0.5, 4.03, 1.44, "d6bf8f"))
	a.append(_b(3.6, 3.21, -4.9, 2.02, 0.5, 2.88, "c9b184"))
	a.append(_b(12.53, 7.78, -36.29, 2.02, 2.88, 0.5, "d6bf8f"))
	a.append(_b(-25.2, 5.47, -7.49, 2.02, 2.88, 0.5, "d6bf8f"))
	a.append(_b(38.3, 7.56, 12.1, 1.73, 3.31, 0.5, "d6bf8f"))
	a.append(_b(-31.82, 7.81, 35.28, 0.86, 0.5, 6.62, "c9b184"))
	a.append(_b(-32.4, 3.78, 43.92, 2.59, 0.5, 3.74, "c9b184"))
	a.append(_b(-13.1, 5.73, -37.15, 3.17, 0.5, 1.73, "c9b184"))
	a.append(_b(24.77, 7.49, 29.95, 0.5, 3.46, 1.15, "d6bf8f"))
	a.append(_b(-26.5, 5.76, 32.26, 0.5, 3.46, 1.15, "d6bf8f"))
	a.append(_b(-18.14, 3.33, 29.66, 1.73, 0.5, 4.03, "c9b184"))
	a.append(_b(-15.26, 3.4, 22.9, 1.73, 0.5, 3.17, "c9b184"))
	a.append(_b(-13.68, 5.51, -29.81, 2.02, 0.5, 3.74, "c9b184"))
	a.append(_b(35.71, 1.87, -18.72, 0.5, 3.17, 1.73, "d6bf8f"))
	a.append(_b(3.17, 3.21, -30.24, 4.03, 0.5, 1.73, "c9b184"))
	a.append(_b(-23.62, 3.21, -21.02, 3.46, 0.5, 2.88, "c9b184"))
	a.append(_b(1.15, 1.19, 1.73, 2.3, 0.5, 2.3, "c9b184"))
	a.append(_b(-1.15, 1.19, 1.73, 2.3, 0.5, 2.3, "c9b184"))
	a.append(_b(-20.16, 3.21, 11.88, 3.46, 0.5, 2.74, "c9b184"))
	a.append(_b(35.71, 2.41, -10.66, 0.5, 2.09, 4.03, "d6bf8f"))
	a.append(_b(13.82, 2.88, 16.06, 2.3, 2.3, 0.5, "d6bf8f"))
	a.append(_b(21.89, 6.91, 1.73, 2.3, 2.3, 0.5, "d6bf8f"))
	a.append(_b(2.3, 2.3, 7.49, 0.5, 2.3, 2.3, "d6bf8f"))
	a.append(_b(-1.15, 4.61, 39.74, 2.3, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-1.15, 4.61, 44.35, 2.3, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-28.22, 5.18, 38.59, 2.3, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-24.48, 5.18, 34.56, 0.5, 2.3, 2.3, "d6bf8f"))
	a.append(_b(-18.43, 3.21, 22.46, 2.3, 0.5, 2.3, "c9b184"))
	a.append(_b(-2.3, 4.61, 5.18, 0.5, 2.3, 2.3, "d6bf8f"))
	a.append(_b(-10.37, 2.88, 2.88, 2.3, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-29.95, 3.21, 22.46, 2.3, 0.5, 2.3, "c9b184"))
	a.append(_b(-32.26, 5.76, 1.73, 0.5, 2.3, 2.3, "d6bf8f"))
	a.append(_b(-31.1, 3.78, 1.73, 2.3, 0.5, 2.3, "c9b184"))
	a.append(_b(-29.95, 5.18, 4.03, 0.5, 2.3, 2.3, "d6bf8f"))
	a.append(_b(-31.1, 5.18, 2.88, 2.3, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-31.1, 6.09, 4.03, 2.3, 0.5, 2.3, "c9b184"))
	a.append(_b(21.89, 4.61, -0.58, 2.3, 2.3, 0.5, "d6bf8f"))
	a.append(_b(4.61, 4.61, -0.58, 0.5, 2.3, 2.3, "d6bf8f"))
	a.append(_b(3.46, 3.21, -8.06, 2.3, 0.5, 3.46, "c9b184"))
	a.append(_b(13.82, 4.61, -13.25, 0.5, 2.3, 2.3, "d6bf8f"))
	a.append(_b(16.13, 4.61, -13.25, 0.5, 2.3, 2.3, "d6bf8f"))
	a.append(_b(20.74, 4.61, -13.25, 0.5, 2.3, 2.3, "d6bf8f"))
	a.append(_b(-2.3, 4.61, -7.49, 0.5, 2.3, 2.3, "d6bf8f"))
	a.append(_b(-5.76, 4.61, -10.94, 2.3, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-20.74, 3.78, -0.58, 2.3, 0.5, 2.3, "c9b184"))
	a.append(_b(-5.76, 4.61, -15.55, 2.3, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-25.34, 5.76, -1.73, 0.5, 2.3, 2.3, "d6bf8f"))
	a.append(_b(-23.9, 7.81, -23.9, 2.3, 0.5, 2.3, "c9b184"))
	a.append(_b(-22.75, 6.91, -23.9, 0.5, 2.3, 2.3, "d6bf8f"))
	a.append(_b(-12.67, 6.91, -30.53, 0.5, 2.3, 2.3, "d6bf8f"))
	a.append(_b(-32.54, 7.81, 40.18, 2.3, 0.5, 3.17, "c9b184"))
	a.append(_b(38.3, 6.55, -12.67, 1.73, 3.02, 0.5, "d6bf8f"))
	a.append(_b(37.44, 6.55, -13.54, 0.5, 3.02, 1.73, "d6bf8f"))
	a.append(_b(18.14, 3.21, -13.25, 4.03, 0.5, 2.3, "c9b184"))
	a.append(_b(21.6, 2.38, 22.18, 2.88, 0.5, 1.73, "c9b184"))
	a.append(_b(36.29, 6.77, -1.15, 0.5, 3.74, 1.15, "d6bf8f"))
	a.append(_b(2.15, 8.34, 29.34, 4.3, 1.69, 0.5, "d6bf8f"))
	a.append(_b(-31.39, 3.78, 44.35, 4.03, 0.5, 2.3, "c9b184"))
	a.append(_b(-27.94, 5.51, -32.83, 4.03, 0.5, 2.3, "c9b184"))
	a.append(_b(-25.34, 4.61, -23.76, 0.5, 2.3, 2.59, "d6bf8f"))
	a.append(_b(-3.74, 5.73, -37.15, 2.88, 0.5, 1.73, "c9b184"))
	a.append(_b(35.14, 2.59, -8.35, 1.15, 0.5, 4.03, "c9b184"))
	a.append(_b(-16.61, 8.95, 32.4, 6.41, 0.5, 0.86, "c9b184"))
	a.append(_b(22.61, 4.93, 27.79, 3.17, 0.5, 3.17, "c9b184"))
	a.append(_b(19.44, 4.93, 27.5, 3.17, 0.5, 3.17, "c9b184"))
	a.append(_b(10.8, 3.21, -26.64, 3.17, 0.5, 3.17, "c9b184"))
	a.append(_b(32.26, 5.51, 34.27, 3.46, 0.5, 2.3, "c9b184"))
	a.append(_b(39.17, 5.33, 15.55, 0.5, 1.44, 3.46, "d6bf8f"))
	a.append(_b(2.3, 5.62, 17.57, 0.5, 1.44, 3.46, "d6bf8f"))
	a.append(_b(3.6, 2.88, 15.55, 1.44, 3.46, 0.5, "d6bf8f"))
	a.append(_b(6.19, 2.88, 15.55, 1.44, 3.46, 0.5, "d6bf8f"))
	a.append(_b(16.13, 6.62, 6.05, 0.5, 2.88, 1.73, "d6bf8f"))
	a.append(_b(12.96, 3.21, 6.05, 2.88, 0.5, 1.73, "c9b184"))
	a.append(_b(10.66, 7.78, 5.18, 1.73, 2.88, 0.5, "d6bf8f"))
	a.append(_b(-27.79, 3.78, 40.32, 1.44, 0.5, 3.46, "c9b184"))
	a.append(_b(-27.79, 5.76, 46.08, 1.44, 3.46, 0.5, "d6bf8f"))
	a.append(_b(-34.42, 5.76, 46.08, 1.44, 3.46, 0.5, "d6bf8f"))
	a.append(_b(-34.42, 5.76, 42.05, 1.44, 3.46, 0.5, "d6bf8f"))
	a.append(_b(-27.65, 5.47, 10.66, 0.5, 2.88, 1.73, "d6bf8f"))
	a.append(_b(18.43, 3.21, -24.34, 3.46, 0.5, 1.44, "c9b184"))
	a.append(_b(20.74, 7.78, -16.42, 0.5, 2.88, 1.73, "d6bf8f"))
	a.append(_b(-18.43, 6.19, -1.73, 3.46, 1.44, 0.5, "d6bf8f"))
	a.append(_b(-10.37, 7.78, -37.15, 0.5, 2.88, 1.73, "d6bf8f"))
	a.append(_b(-33.41, 7.78, -37.15, 0.5, 2.88, 1.73, "d6bf8f"))
	a.append(_b(29.95, 4.32, 23.33, 0.5, 1.73, 4.03, "d6bf8f"))
	a.append(_b(-29.38, 3.78, 28.94, 2.3, 0.5, 3.74, "c9b184"))
	a.append(_b(2.02, 4.32, -31.1, 4.03, 1.73, 0.5, "d6bf8f"))
	a.append(_b(-7.49, 1.42, 23.9, 1.15, 0.5, 4.03, "c9b184"))
	a.append(_b(35.14, 5.15, 28.51, 1.15, 0.5, 4.03, "c9b184"))
	a.append(_b(35.14, 4, 23.9, 1.15, 0.5, 4.03, "c9b184"))
	a.append(_b(23.76, 6.05, -6.77, 0.5, 4.03, 0.86, "d6bf8f"))
	a.append(_b(14.4, 5.4, -26.5, 0.5, 3.02, 1.15, "d6bf8f"))
	a.append(_b(24.19, 6.05, -13.28, 0.5, 4.03, 1.22, "d6bf8f"))
	a.append(_b(35.14, 5.65, 33.12, 1.15, 0.5, 4.03, "c9b184"))
	a.append(_b(35.14, 3.35, 19.3, 1.15, 0.5, 4.03, "c9b184"))
	a.append(_b(35.14, 3.35, 3.74, 1.15, 0.5, 4.03, "c9b184"))
	a.append(_b(35.14, 3.35, 7.78, 1.15, 0.5, 4.03, "c9b184"))
	a.append(_b(35.14, 3.35, 11.81, 1.15, 0.5, 4.03, "c9b184"))
	a.append(_b(-8.18, 3.9, 28.54, 2.54, 3.76, 0.5, "d6bf8f"))
	a.append(_b(-20.91, 8.61, 33.74, 4.26, 1.09, 0.5, "d6bf8f"))
	a.append(_b(5.18, 7.78, 4.61, 0.5, 2.88, 1.15, "d6bf8f"))
	a.append(_b(5.18, 7.78, -10.37, 0.5, 2.88, 1.15, "d6bf8f"))
	a.append(_b(14.4, 7.78, -14.98, 0.5, 2.88, 1.15, "d6bf8f"))
	a.append(_b(8.64, 7.78, -16.13, 0.5, 2.88, 1.15, "d6bf8f"))
	a.append(_b(0.58, 7.78, -16.13, 0.5, 2.88, 1.15, "d6bf8f"))
	a.append(_b(0.58, 7.78, -28.8, 0.5, 2.88, 1.15, "d6bf8f"))
	a.append(_b(8.64, 7.78, -28.8, 0.5, 2.88, 1.15, "d6bf8f"))
	a.append(_b(5.18, 7.78, -36.86, 0.5, 2.88, 1.15, "d6bf8f"))
	a.append(_b(35.71, 7.2, 23.04, 0.5, 4.03, 1.15, "d6bf8f"))
	a.append(_b(32.54, 3.21, 14.4, 4.03, 0.5, 1.15, "c9b184"))
	a.append(_b(29.95, 6.05, 14.4, 0.5, 4.03, 1.15, "d6bf8f"))
	a.append(_b(35.71, 7.2, 10.37, 0.5, 4.03, 1.15, "d6bf8f"))
	a.append(_b(32.54, 3.21, 1.15, 4.03, 0.5, 1.15, "c9b184"))
	a.append(_b(26.21, 3.21, 1.15, 4.03, 0.5, 1.15, "c9b184"))
	a.append(_b(21.89, 3.46, 16.7, 2.3, 2.3, 0.5, "d6bf8f"))
	a.append(_b(1.73, 6.48, 14.4, 0.5, 2.02, 2.3, "d6bf8f"))
	a.append(_b(15.12, 3.21, 10.94, 2.02, 0.5, 2.3, "c9b184"))
	a.append(_b(13.54, 4.93, 12.67, 4.03, 0.5, 1.15, "c9b184"))
	a.append(_b(16.13, 6.05, 1.15, 0.5, 4.03, 1.15, "d6bf8f"))
	a.append(_b(6.34, 5.47, 8.64, 1.15, 4.03, 0.5, "d6bf8f"))
	a.append(_b(3.6, 3.21, 1.73, 2.02, 0.5, 2.3, "c9b184"))
	a.append(_b(1.73, 6.48, 12.1, 0.5, 2.02, 2.3, "d6bf8f"))
	a.append(_b(-19.58, 5.47, 31.68, 1.15, 4.03, 0.5, "d6bf8f"))
	a.append(_b(-23.62, 3.21, 28.51, 1.15, 0.5, 4.03, "c9b184"))
	a.append(_b(-8.35, 6.91, 16.7, 4.03, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-2.3, 3.74, 13.82, 0.5, 4.03, 1.15, "d6bf8f"))
	a.append(_b(-14.11, 6.91, 16.7, 4.03, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-11.52, 5.76, 1.87, 0.5, 2.3, 2.02, "d6bf8f"))
	a.append(_b(-19.3, 3.78, 2.3, 4.03, 0.5, 1.15, "c9b184"))
	a.append(_b(-18.14, 3.78, 1.15, 4.03, 0.5, 1.15, "c9b184"))
	a.append(_b(-27.94, 3.78, 24.48, 4.03, 0.5, 1.15, "c9b184"))
	a.append(_b(-31.1, 5.47, 16.13, 0.5, 4.03, 1.15, "d6bf8f"))
	a.append(_b(-25.06, 3.78, 4.61, 4.03, 0.5, 1.15, "c9b184"))
	a.append(_b(35.71, 7.2, 0, 0.5, 4.03, 1.15, "d6bf8f"))
	a.append(_b(23.62, 3.21, -3.74, 1.15, 0.5, 4.03, "c9b184"))
	a.append(_b(28.8, 3.21, -8.35, 1.15, 0.5, 4.03, "c9b184"))
	a.append(_b(35.14, 3.71, -16.99, 1.15, 0.5, 4.03, "b8a171"))
	a.append(_b(27.65, 6.05, -16.13, 0.5, 4.03, 1.15, "d6bf8f"))
	a.append(_b(29.38, 7.2, -14.4, 1.15, 4.03, 0.5, "d6bf8f"))
	a.append(_b(20.45, 3.21, -1.15, 4.03, 0.5, 1.15, "c9b184"))
	a.append(_b(17.28, 3.21, -0.58, 2.3, 0.5, 2.3, "c9b184"))
	a.append(_b(18.14, 7.49, -6.34, 4.03, 1.15, 0.5, "d6bf8f"))
	a.append(_b(4.32, 3.21, -11.52, 4.03, 0.5, 1.15, "c9b184"))
	a.append(_b(20.74, 4.61, -26.06, 0.5, 2.3, 2.02, "d6bf8f"))
	a.append(_b(8.93, 3.21, -31.1, 4.03, 0.5, 1.15, "c9b184"))
	a.append(_b(-15.12, 5.76, -1.73, 2.02, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-3.46, 8.64, -15.84, 0.5, 1.15, 4.03, "d6bf8f"))
	a.append(_b(-29.95, 4.61, -11.95, 0.5, 2.3, 2.02, "d6bf8f"))
	a.append(_b(-1.15, 3.21, -30.1, 2.3, 0.5, 2.02, "c9b184"))
	a.append(_b(-1.15, 4.61, -31.1, 2.3, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-2.3, 4.61, -26.06, 0.5, 2.3, 2.02, "d6bf8f"))
	a.append(_b(-33.41, 9.79, -34.27, 0.5, 1.15, 4.03, "d6bf8f"))
	a.append(_b(-24.05, 5.73, -37.15, 2.59, 0.5, 1.73, "c9b184"))
	a.append(_b(-23.62, 3.42, -21.17, 3.46, 0.5, 2.59, "c9b184"))
	a.append(_b(-26.93, 7.81, 47.09, 3.17, 0.5, 1.44, "c9b184"))
	a.append(_b(12.24, 3.21, -30.82, 2.59, 0.5, 1.73, "c9b184"))
	a.append(_b(-21.31, 3.21, -17.71, 1.15, 0.5, 4.32, "c9b184"))
	a.append(_b(-15.55, 5.51, -27.07, 4.03, 0.5, 4.03, "c9b184"))
	a.append(_b(-14.4, 5.68, -26.32, 4.03, 0.5, 1.96, "c9b184"))
	a.append(_b(-24.73, 3.78, 3.46, 4.03, 0.5, 1.15, "c9b184"))
	a.append(_b(-33.41, 9.79, -30.24, 0.5, 1.15, 4.03, "d6bf8f"))
	a.append(_b(-17.28, 5.6, 29.38, 0.5, 3.79, 1.15, "d6bf8f"))
	a.append(_b(-11.28, 4.03, 16.7, 1.81, 3.46, 0.5, "d6bf8f"))
	a.append(_b(-23.76, 4.61, 36.12, 1.44, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-31.59, 5.95, 14.05, 0.5, 2.8, 1.61, "d6bf8f"))
	a.append(_b(15.26, 3.21, -21.02, 1.73, 0.5, 2.88, "c9b184"))
	a.append(_b(-24.77, 5.76, 36.34, 0.5, 3.46, 1.25, "d6bf8f"))
	a.append(_b(-21.6, 7.74, 34.18, 2.88, 0.5, 2.69, "b8a171"))
	a.append(_b(-8.87, 2.22, 27.33, 3.92, 0.5, 2.32, "c9b184"))
	a.append(_b(-17.28, 5.38, 25.2, 0.5, 3.06, 1.44, "d6bf8f"))
	a.append(_b(19.37, 4.88, -15.27, 1.58, 2.85, 0.5, "d6bf8f"))
	a.append(_b(17.5, 4.88, -14.68, 1.58, 2.85, 0.5, "d6bf8f"))
	a.append(_b(-16.41, 4.88, 18.07, 0.5, 2.85, 1.58, "d6bf8f"))
	a.append(_b(-17, 4.88, 19.94, 0.5, 2.85, 1.58, "d6bf8f"))
	a.append(_b(0.94, 2.58, 9.53, 1.58, 2.85, 0.5, "d6bf8f"))
	a.append(_b(-0.94, 2.58, 8.94, 1.58, 2.85, 0.5, "d6bf8f"))
	a.append(_b(13.1, 3.21, -14.11, 3.74, 0.5, 2.88, "c9b184"))
	a.append(_b(-1.15, 5.44, -37.15, 2.3, 0.5, 1.73, "c9b184"))
	a.append(_b(-23.33, 4.32, 30.82, 0.5, 1.73, 1.73, "d6bf8f"))
	a.append(_b(-22.49, 3.21, 14.98, 1.21, 0.5, 3.46, "c9b184"))
	a.append(_b(-17.28, 5.02, 27.94, 0.5, 2.63, 1.73, "d6bf8f"))
	a.append(_b(-23.78, 3.78, 0, 3.78, 0.5, 1.15, "c9b184"))
	a.append(_b(-23.78, 7.16, 0, 3.78, 0.5, 1.15, "b8a171"))
	a.append(_b(25.59, 4.61, -15.55, 1.81, 2.3, 0.5, "d6bf8f"))
	a.append(_b(24.19, 4.14, 23.04, 2.3, 2.09, 0.5, "d6bf8f"))
	a.append(_b(6.05, 0.9, 20.45, 2.88, 0.5, 1.73, "c9b184"))
	a.append(_b(7.78, 4.86, 22.75, 2.88, 0.5, 2.88, "b8a171"))
	a.append(_b(17.57, 3.21, -3.17, 2.88, 0.5, 2.88, "c9b184"))
	a.append(_b(9.94, 7.78, -11.52, 1.44, 2.88, 0.5, "d6bf8f"))
	a.append(_b(11.81, 3.21, -14.11, 2.88, 0.5, 2.88, "c9b184"))
	a.append(_b(1.44, 3.21, -29.66, 2.88, 0.5, 2.88, "c9b184"))
	a.append(_b(-18.43, 7.78, -23.47, 0.5, 2.88, 1.44, "d6bf8f"))
	a.append(_b(-17.14, 7.78, -24.77, 1.44, 2.88, 0.5, "d6bf8f"))
	a.append(_b(-23.33, 3.78, -8.93, 2.88, 0.5, 2.88, "c9b184"))
	a.append(_b(-28.66, 7.78, -38.59, 1.44, 2.88, 0.5, "d6bf8f"))
	a.append(_b(24.19, 3.03, 22.18, 2.3, 0.5, 1.73, "c9b184"))
	a.append(_b(0.96, 2.57, 9.67, 1.53, 2.84, 0.5, "d6bf8f"))
	a.append(_b(-0.96, 2.57, 8.78, 1.53, 2.84, 0.5, "d6bf8f"))
	a.append(_b(35.14, 3.35, 15.55, 1.15, 0.5, 3.46, "c9b184"))
	a.append(_b(35.14, 3.35, -1.15, 1.15, 0.5, 3.46, "c9b184"))
	a.append(_b(-17.14, 4.88, 19.97, 0.5, 2.84, 1.53, "d6bf8f"))
	a.append(_b(-16.26, 4.88, 18.04, 0.5, 2.84, 1.53, "d6bf8f"))
	a.append(_b(17.47, 4.88, -14.53, 1.53, 2.84, 0.5, "d6bf8f"))
	a.append(_b(19.39, 4.88, -15.42, 1.53, 2.84, 0.5, "d6bf8f"))
	a.append(_b(13.68, 3.02, 16.13, 2.02, 2.02, 0.5, "d6bf8f"))
	a.append(_b(-26.78, 3.78, -9.07, 2.88, 0.5, 2.59, "c9b184"))
	a.append(_b(-32.95, 9.64, 10.64, 0.92, 0.5, 5.22, "c9b184"))
	a.append(_b(-27.36, 5.76, 0.58, 1.73, 2.3, 0.5, "d6bf8f"))
	a.append(_b(27.65, 4.93, 25.34, 3.46, 0.5, 1.15, "c9b184"))
	a.append(_b(23.62, 6.34, 1.73, 1.15, 3.46, 0.5, "d6bf8f"))
	a.append(_b(13.25, 4.93, 15.84, 3.46, 0.5, 1.15, "c9b184"))
	a.append(_b(1.15, 0.9, 14.11, 2.3, 0.5, 1.73, "c9b184"))
	a.append(_b(8.64, 2.88, 25.34, 1.15, 3.46, 0.5, "d6bf8f"))
	a.append(_b(11.52, 7.49, 12.67, 0.5, 3.46, 1.15, "d6bf8f"))
	a.append(_b(12.67, 3.21, 11.23, 2.3, 0.5, 1.73, "c9b184"))
	a.append(_b(-31.1, 5.76, 39.17, 0.5, 3.46, 1.15, "d6bf8f"))
	a.append(_b(-25.06, 3.78, 29.38, 1.15, 0.5, 4.03, "c9b184"))
	a.append(_b(-25.34, 5.76, 31.68, 1.15, 3.46, 0.5, "d6bf8f"))
	a.append(_b(-34.56, 7.81, 26.35, 4.61, 0.5, 0.86, "c9b184"))
	a.append(_b(-21.89, 5.76, 9.22, 0.5, 3.46, 1.15, "d6bf8f"))
	a.append(_b(-17.86, 5.76, 13.25, 1.15, 3.46, 0.5, "d6bf8f"))
	a.append(_b(-1.15, 0.9, 14.11, 2.3, 0.5, 1.73, "c9b184"))
	a.append(_b(-20.74, 3.21, 20.45, 2.3, 0.5, 2.88, "c9b184"))
	a.append(_b(-1.15, 6.62, 9.79, 2.3, 1.73, 0.5, "d6bf8f"))
	a.append(_b(-2.3, 6.91, 11.52, 0.5, 1.15, 3.46, "d6bf8f"))
	a.append(_b(-1.15, 6.62, 8.64, 2.3, 1.73, 0.5, "d6bf8f"))
	a.append(_b(-1.15, 0.9, 3.74, 2.3, 0.5, 1.73, "c9b184"))
	a.append(_b(-10.37, 1.19, 3.74, 2.3, 0.5, 1.73, "c9b184"))
	a.append(_b(-23.04, 3.21, 20.45, 2.3, 0.5, 2.88, "c9b184"))
	a.append(_b(-27.65, 3.21, 22.18, 2.3, 0.5, 1.73, "c9b184"))
	a.append(_b(-28.8, 7.16, 6.62, 2.3, 0.5, 1.73, "b8a171"))
	a.append(_b(-24.77, 7.16, 4.61, 3.46, 0.5, 1.15, "b8a171"))
	a.append(_b(37.44, 6.34, -1.73, 1.15, 3.46, 0.5, "d6bf8f"))
	a.append(_b(39.17, 6.34, -12.1, 0.5, 3.46, 1.15, "d6bf8f"))
	a.append(_b(25.92, 6.66, -17.28, 3.46, 0.5, 1.15, "c9b184"))
	a.append(_b(25.92, 7.49, -17.86, 3.46, 1.15, 0.5, "d6bf8f"))
	a.append(_b(25.92, 6.34, -16.7, 3.46, 1.15, 0.5, "d6bf8f"))
	a.append(_b(29.95, 2.3, -18.72, 0.5, 2.3, 1.73, "d6bf8f"))
	a.append(_b(1.15, 3.21, -11.23, 2.3, 0.5, 1.73, "c9b184"))
	a.append(_b(1.01, 3.21, -13.25, 2.02, 0.5, 2.3, "c9b184"))
	a.append(_b(19.87, 8.06, -27.07, 1.73, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-2.88, 8.06, -8.64, 1.15, 3.46, 0.5, "d6bf8f"))
	a.append(_b(-21.31, 7.16, -1.15, 1.15, 0.5, 3.46, "b8a171"))
	a.append(_b(-18.43, 4.61, -9.22, 0.5, 1.15, 3.46, "d6bf8f"))
	a.append(_b(-1.15, 3.21, -20.45, 2.3, 0.5, 1.73, "c9b184"))
	a.append(_b(-2.88, 8.06, -17.86, 1.15, 3.46, 0.5, "d6bf8f"))
	a.append(_b(-5.9, 3.21, -13.25, 2.02, 0.5, 3.46, "c9b184"))
	a.append(_b(-23.04, 3.78, -8.35, 2.3, 0.5, 2.88, "c9b184"))
	a.append(_b(-27.36, 5.18, -8.64, 1.73, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-25.06, 7.2, -23.9, 0.5, 1.73, 2.3, "d6bf8f"))
	a.append(_b(-23.9, 7.2, -22.75, 2.3, 1.73, 0.5, "d6bf8f"))
	a.append(_b(-10.37, 8.64, -29.95, 0.5, 1.15, 3.46, "d6bf8f"))
	a.append(_b(-31.97, 5.51, -30.53, 2.88, 0.5, 2.3, "c9b184"))
	a.append(_b(-4.19, 7.8, 28.22, 3.76, 1.67, 0.5, "d6bf8f"))
	a.append(_b(-12.86, 9.22, 31.39, 2.69, 0.5, 2.88, "c9b184"))
	a.append(_b(2.3, 2.59, -0.86, 0.5, 1.73, 2.88, "d6bf8f"))
	a.append(_b(-23.9, 6.62, 36.24, 1.73, 1.73, 0.5, "d6bf8f"))
	a.append(_b(-17.28, 5.6, 26.5, 0.5, 3.79, 1.15, "d6bf8f"))
	a.append(_b(35.14, 7.49, 35.14, 1.15, 3.46, 0.5, "d6bf8f"))
	a.append(_b(35.14, 1.73, -19.58, 1.15, 3.46, 0.5, "d6bf8f"))
	a.append(_b(5.18, 4.61, 4.61, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(5.18, 4.61, -10.37, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(14.4, 4.61, -14.98, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(8.64, 4.61, -16.13, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(0.58, 4.61, -16.13, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(14.4, 8.06, -27.65, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(0.58, 4.61, -28.8, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(8.64, 4.61, -28.8, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(-4.03, 4.61, -10.37, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(-4.03, 4.61, -16.13, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(25.49, 4.93, 28.08, 0.86, 0.5, 4.32, "c9b184"))
	a.append(_b(17.57, 3.21, -8.5, 2.88, 0.5, 2.02, "c9b184"))
	a.append(_b(13.1, 5.4, -26.64, 0.5, 3.02, 0.86, "d6bf8f"))
	a.append(_b(13.1, 5.4, -27.5, 0.5, 3.02, 0.86, "d6bf8f"))
	a.append(_b(-28.35, 3.78, 3.46, 3.2, 0.5, 1.15, "c9b184"))
	a.append(_b(-23.62, 3.21, 34.66, 1.15, 0.5, 3.65, "c9b184"))
	a.append(_b(4.03, 3.02, 23.62, 1.15, 3.17, 0.5, "d6bf8f"))
	a.append(_b(-35.28, 7.81, 39.17, 3.17, 0.5, 1.15, "c9b184"))
	a.append(_b(-10.94, 5.8, -26.64, 1.15, 0.5, 3.17, "c9b184"))
	a.append(_b(35.14, 0.43, -14.11, 1.15, 0.5, 2.88, "c9b184"))
	a.append(_b(14.98, 3.21, -26.06, 2.3, 0.5, 2.02, "c9b184"))
	a.append(_b(4.61, 3.02, 24.19, 0.5, 3.17, 1.15, "d6bf8f"))
	a.append(_b(3.46, 3.02, 24.19, 0.5, 3.17, 1.15, "d6bf8f"))
	a.append(_b(-21.31, 3.49, -20.74, 1.15, 0.5, 3.46, "c9b184"))
	a.append(_b(-5.37, 7.49, 28.22, 3.09, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-9.79, 2.04, 22.75, 1.15, 0.5, 2.88, "c9b184"))
	a.append(_b(-24.62, 5.47, 11.66, 0.5, 2.88, 0.86, "d6bf8f"))
	a.append(_b(-14.76, 3.21, 19.44, 1.87, 0.5, 3.74, "c9b184"))
	a.append(_b(39.17, 7.06, 12.96, 0.5, 2.02, 1.73, "d6bf8f"))
	a.append(_b(15.98, 4.93, 19.3, 0.86, 0.5, 4.03, "c9b184"))
	a.append(_b(2.3, 4.46, 17.57, 0.5, 0.86, 4.03, "d6bf8f"))
	a.append(_b(4.03, 3.1, 24.77, 1.15, 3.02, 0.5, "d6bf8f"))
	a.append(_b(-30.67, 3.21, 19.01, 1.44, 0.5, 3.46, "c9b184"))
	a.append(_b(-29.09, 3.78, 25.49, 4.03, 0.5, 0.86, "c9b184"))
	a.append(_b(35.71, 4.46, -10.66, 0.5, 0.86, 4.03, "d6bf8f"))
	a.append(_b(28.51, 3.21, -14.11, 1.73, 0.5, 2.88, "c9b184"))
	a.append(_b(31.97, 4.46, -14.4, 4.03, 0.86, 0.5, "d6bf8f"))
	a.append(_b(-18.72, 5.04, -1.73, 4.03, 0.86, 0.5, "d6bf8f"))
	a.append(_b(-18.43, 4.32, -16.56, 0.5, 1.73, 2.02, "d6bf8f"))
	a.append(_b(-26.21, 8.35, -7.92, 0.5, 4.03, 0.86, "d6bf8f"))
	a.append(_b(-0.58, 3.1, 24.81, 1.15, 3.02, 0.5, "d6bf8f"))
	a.append(_b(-29.95, 4.93, -26.35, 0.5, 1.66, 2.59, "d6bf8f"))
	a.append(_b(-25.34, 4.93, -26.35, 0.5, 1.66, 2.59, "d6bf8f"))
	a.append(_b(29.95, 0.86, -14.11, 0.5, 1.73, 2.88, "d6bf8f"))
	a.append(_b(-31.54, 5.51, -30.38, 2.59, 0.5, 2.59, "c9b184"))
	a.append(_b(-28.08, 5.51, -34.42, 2.59, 0.5, 2.59, "c9b184"))
	a.append(_b(2.3, 2.96, 23.66, 0.5, 3.3, 2.22, "d6bf8f"))
	a.append(_b(24.19, 3.74, 16.7, 2.3, 1.73, 0.5, "d6bf8f"))
	a.append(_b(2.88, 0.9, 18.14, 1.15, 0.5, 2.88, "c9b184"))
	a.append(_b(16.13, 6.62, 12.67, 0.5, 2.88, 1.15, "d6bf8f"))
	a.append(_b(19.01, 3.21, 1.15, 3.46, 0.5, 1.15, "c9b184"))
	a.append(_b(8.06, 8.64, 10.51, 0.5, 1.15, 3.17, "d6bf8f"))
	a.append(_b(-15.41, 4.61, 16.7, 1.44, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-13.82, 3.31, 7.49, 2.3, 1.44, 0.5, "d6bf8f"))
	a.append(_b(-23.04, 3.21, 9.94, 2.3, 0.5, 2.59, "c9b184"))
	a.append(_b(-27.07, 5.47, 12.1, 1.15, 2.88, 0.5, "d6bf8f"))
	a.append(_b(-28.51, 3.78, 4.61, 2.88, 0.5, 1.15, "c9b184"))
	a.append(_b(8.06, 3.21, -11.52, 3.46, 0.5, 1.15, "c9b184"))
	a.append(_b(20.74, 4.61, -16.27, 0.5, 2.3, 1.44, "d6bf8f"))
	a.append(_b(15.55, 7.78, -15.55, 1.15, 2.88, 0.5, "d6bf8f"))
	a.append(_b(9.79, 3.21, -18.72, 1.15, 0.5, 4.03, "c9b184"))
	a.append(_b(20.74, 7.78, -26.5, 0.5, 2.88, 1.15, "d6bf8f"))
	a.append(_b(6.34, 7.78, -36.29, 1.15, 2.88, 0.5, "d6bf8f"))
	a.append(_b(4.61, 7.78, -38.02, 0.5, 2.88, 1.15, "d6bf8f"))
	a.append(_b(-3.46, 8.64, -10.08, 0.5, 1.15, 2.88, "d6bf8f"))
	a.append(_b(-21.31, 3.78, -8.93, 1.15, 0.5, 2.88, "c9b184"))
	a.append(_b(-2.3, 4.61, -24.34, 0.5, 2.3, 1.44, "d6bf8f"))
	a.append(_b(-1.15, 3.21, -24.34, 2.3, 0.5, 1.44, "c9b184"))
	a.append(_b(-0.58, 7.78, -38.59, 1.15, 2.88, 0.5, "d6bf8f"))
	a.append(_b(-23.9, 5.51, -30.96, 2.3, 0.5, 1.44, "c9b184"))
	a.append(_b(-11.28, 2.36, 17.57, 1.81, 0.5, 1.73, "c9b184"))
	a.append(_b(-1.15, 8.02, 28.51, 2.3, 1.63, 0.5, "d6bf8f"))
	a.append(_b(-5.5, 1.62, 27.07, 2.82, 0.5, 2.3, "c9b184"))
	a.append(_b(19.39, 3.21, -17.2, 1.53, 0.5, 4.27, "c9b184"))
	a.append(_b(1.44, 0.9, 7.49, 1.73, 0.5, 2.3, "c9b184"))
	a.append(_b(-30.53, 5.47, 12.1, 1.15, 2.88, 0.5, "d6bf8f"))
	a.append(_b(-24.77, 3.78, -8.93, 1.15, 0.5, 2.88, "c9b184"))
	a.append(_b(-1.39, 1.2, 23.71, 2.78, 0.5, 2.28, "c9b184"))
	a.append(_b(-12.5, 5.71, -26.78, 1.96, 0.5, 2.88, "c9b184"))
	a.append(_b(2.93, 7.09, 28.01, 1.25, 0.5, 3.36, "c9b184"))
	a.append(_b(-31.25, 6.12, 12.67, 0.5, 2.74, 1.15, "d6bf8f"))
	a.append(_b(36.58, 3.71, 12.96, 1.73, 0.5, 1.73, "c9b184"))
	a.append(_b(-18.14, 3.33, 26.78, 1.73, 0.5, 1.73, "c9b184"))
	a.append(_b(4.32, 4.75, 8.93, 1.73, 2.02, 0.5, "d6bf8f"))
	a.append(_b(39.46, 5.9, -10.08, 0.5, 2.02, 1.73, "d6bf8f"))
	a.append(_b(11.52, 4.75, -11.23, 1.73, 2.02, 0.5, "d6bf8f"))
	a.append(_b(9.5, 4.75, -22.46, 0.5, 2.02, 1.73, "d6bf8f"))
	a.append(_b(25.24, 4.93, -14.5, 2.11, 0.5, 2.11, "c9b184"))
	a.append(_b(26.07, 4.32, -14.28, 0.5, 1.73, 1.67, "d6bf8f"))
	a.append(_b(-12.45, 4.56, 17.57, 1.64, 0.5, 1.73, "c9b184"))
	a.append(_b(-13.54, 4.27, 17.57, 0.5, 1.64, 1.73, "d6bf8f"))
	a.append(_b(31.39, 3.21, 19.01, 1.73, 0.5, 3.46, "c9b184"))
	a.append(_b(38.3, 5.65, 12.96, 1.73, 0.5, 1.73, "c9b184"))
	a.append(_b(37.44, 5.04, 12.96, 0.5, 1.73, 1.73, "d6bf8f"))
	a.append(_b(19.3, 4.32, 23.04, 1.73, 1.73, 0.5, "d6bf8f"))
	a.append(_b(19.3, 3.21, 22.18, 1.73, 0.5, 1.73, "c9b184"))
	a.append(_b(3.74, 2.02, 19.58, 1.73, 1.73, 0.5, "d6bf8f"))
	a.append(_b(4.61, 2.02, 20.45, 0.5, 1.73, 1.73, "d6bf8f"))
	a.append(_b(15.26, 4.32, 6.91, 1.73, 1.73, 0.5, "d6bf8f"))
	a.append(_b(15.26, 4.93, 6.05, 1.73, 0.5, 1.73, "c9b184"))
	a.append(_b(14.4, 4.32, 6.05, 0.5, 1.73, 1.73, "d6bf8f"))
	a.append(_b(4.32, 6.62, 8.64, 1.73, 1.73, 0.5, "d6bf8f"))
	a.append(_b(6.34, 7.81, 9.36, 3.46, 0.5, 0.86, "c9b184"))
	a.append(_b(3.89, 3.21, 3.74, 2.59, 0.5, 1.73, "c9b184"))
	a.append(_b(3.46, 3.21, 6.91, 1.73, 0.5, 3.46, "c9b184"))
	a.append(_b(1.44, 0.9, 3.74, 1.73, 0.5, 1.73, "c9b184"))
	a.append(_b(1.44, 2.02, 6.34, 1.73, 1.73, 0.5, "d6bf8f"))
	a.append(_b(1.44, 2.63, 5.47, 1.73, 0.5, 1.73, "c9b184"))
	a.append(_b(1.44, 2.02, 4.61, 1.73, 1.73, 0.5, "d6bf8f"))
	a.append(_b(0.58, 2.02, 5.47, 0.5, 1.73, 1.73, "d6bf8f"))
	a.append(_b(-30.24, 4.9, 38.59, 1.73, 1.73, 0.5, "d6bf8f"))
	a.append(_b(-29.81, 3.78, 39.17, 2.59, 0.5, 1.15, "c9b184"))
	a.append(_b(-31.1, 5.76, 26.35, 0.5, 3.46, 0.86, "d6bf8f"))
	a.append(_b(-27.07, 6.62, 35.42, 0.5, 1.73, 1.73, "d6bf8f"))
	a.append(_b(-27.94, 4.9, 34.56, 1.73, 1.73, 0.5, "d6bf8f"))
	a.append(_b(-27.94, 5.51, 35.42, 1.73, 0.5, 1.73, "c9b184"))
	a.append(_b(-28.8, 4.9, 35.42, 0.5, 1.73, 1.73, "d6bf8f"))
	a.append(_b(-2.88, 2.74, 3.46, 0.5, 2.59, 1.15, "d6bf8f"))
	a.append(_b(-2.88, 2.74, 6.91, 0.5, 2.59, 1.15, "d6bf8f"))
	a.append(_b(-8.35, 2.3, 4.61, 1.73, 1.73, 0.5, "d6bf8f"))
	a.append(_b(-7.49, 2.3, 3.74, 0.5, 1.73, 1.73, "d6bf8f"))
	a.append(_b(-9.22, 2.3, 3.74, 0.5, 1.73, 1.73, "d6bf8f"))
	a.append(_b(-8.35, 2.92, 3.74, 1.73, 0.5, 1.73, "c9b184"))
	a.append(_b(-31.1, 5.76, 25.49, 0.5, 3.46, 0.86, "d6bf8f"))
	a.append(_b(-25.63, 4.93, 22.75, 1.73, 0.5, 1.73, "c9b184"))
	a.append(_b(-25.63, 4.32, 21.89, 1.73, 1.73, 0.5, "d6bf8f"))
	a.append(_b(-24.77, 4.32, 22.75, 0.5, 1.73, 1.73, "d6bf8f"))
	a.append(_b(35.71, 4.46, -6.91, 0.5, 0.86, 3.46, "d6bf8f"))
	a.append(_b(38.3, 7.81, -13.54, 1.73, 0.5, 1.73, "c9b184"))
	a.append(_b(35.71, 2.59, -13.54, 0.5, 1.73, 1.73, "d6bf8f"))
	a.append(_b(29.95, 2.59, -13.54, 0.5, 1.73, 1.73, "d6bf8f"))
	a.append(_b(19.87, 4.32, -9.5, 1.73, 1.73, 0.5, "d6bf8f"))
	a.append(_b(19.01, 4.32, -8.64, 0.5, 1.73, 1.73, "d6bf8f"))
	a.append(_b(19.87, 4.93, -8.64, 1.73, 0.5, 1.73, "c9b184"))
	a.append(_b(6.05, 3.21, -30.24, 1.73, 0.5, 1.73, "c9b184"))
	a.append(_b(-19.87, 4.93, -19.87, 1.73, 0.5, 1.73, "c9b184"))
	a.append(_b(-19.87, 4.93, -21.6, 1.73, 0.5, 1.73, "c9b184"))
	a.append(_b(-19.87, 4.32, -19.01, 1.73, 1.73, 0.5, "d6bf8f"))
	a.append(_b(-29.09, 4.9, -10.37, 1.73, 1.73, 0.5, "d6bf8f"))
	a.append(_b(-29.09, 5.51, -9.5, 1.73, 0.5, 1.73, "c9b184"))
	a.append(_b(-28.22, 4.9, -9.5, 0.5, 1.73, 1.73, "d6bf8f"))
	a.append(_b(-12.73, 4, 18.43, 2.2, 2.19, 0.5, "d6bf8f"))
	a.append(_b(-11.91, 3.72, 17.57, 0.5, 1.63, 1.73, "d6bf8f"))
	a.append(_b(25.02, 4.32, -13.67, 1.66, 1.73, 0.5, "d6bf8f"))
	a.append(_b(2.88, 2.02, 20.45, 0.5, 1.73, 1.73, "d6bf8f"))
	a.append(_b(19.05, 3.21, -14.39, 2.22, 0.5, 2.28, "c9b184"))
	a.append(_b(-16.12, 3.21, 19.63, 2.28, 0.5, 2.22, "c9b184"))
	a.append(_b(-17.29, 3.21, 18.39, 2.28, 0.5, 2.22, "c9b184"))
	a.append(_b(35.14, 1.41, -11.52, 1.15, 0.5, 2.3, "c9b184"))
	a.append(_b(-11.95, 3.03, 24.91, 3.17, 0.5, 0.86, "c9b184"))
	a.append(_b(-37.1, 8.92, 19.79, 1.84, 0.5, 3.05, "c9b184"))
	a.append(_b(-16.13, 6.48, 25.2, 0.5, 2.02, 1.44, "d6bf8f"))
	a.append(_b(25.49, 4.32, -15.34, 1.61, 1.73, 0.5, "d6bf8f"))
	a.append(_b(-12.53, 5.51, -28.32, 2.02, 0.5, 2.11, "c9b184"))
	a.append(_b(24.41, 4.32, -14.76, 0.5, 1.73, 1.59, "d6bf8f"))
	a.append(_b(26.75, 3.21, -14.04, 1.8, 0.5, 2.16, "c9b184"))
	a.append(_b(-8.64, 1.62, 22.46, 1.15, 0.5, 2.3, "c9b184"))
	a.append(_b(8.06, 2.02, 20.74, 0.5, 1.73, 1.15, "d6bf8f"))
	a.append(_b(6.91, 3.74, 21.89, 0.5, 1.73, 1.15, "d6bf8f"))
	a.append(_b(6.91, 2.02, 20.74, 0.5, 1.73, 1.15, "d6bf8f"))
	a.append(_b(8.06, 2.02, 21.89, 0.5, 1.73, 1.15, "d6bf8f"))
	a.append(_b(-3.17, 6.91, 15.84, 0.5, 1.15, 1.73, "d6bf8f"))
	a.append(_b(28.22, 4.32, -14.98, 0.5, 1.73, 1.15, "d6bf8f"))
	a.append(_b(5.18, 4.75, -36.86, 0.5, 2.02, 1.15, "d6bf8f"))
	a.append(_b(-12.56, 8.96, 30.67, 2.08, 0.5, 2.59, "c9b184"))
	a.append(_b(25.34, 4.32, 22.18, 0.5, 1.73, 1.73, "d6bf8f"))
	a.append(_b(-15.26, 4.66, 24.48, 1.73, 1.62, 0.5, "d6bf8f"))
	a.append(_b(16.7, 3.82, 22.18, 0.5, 1.58, 1.73, "d6bf8f"))
	a.append(_b(-3.6, 8.93, 7.49, 2.02, 1.73, 0.5, "d6bf8f"))
	a.append(_b(-20.74, 4.32, -19.87, 0.5, 1.73, 1.73, "d6bf8f"))
	a.append(_b(-2.59, 7.49, -28.8, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(0.86, 0.9, 8.65, 1.73, 0.5, 2.33, "c9b184"))
	a.append(_b(-23.62, 4.84, 32.83, 1.15, 2.77, 0.5, "d6bf8f"))
	a.append(_b(-23.62, 4.84, 31.97, 1.15, 2.77, 0.5, "d6bf8f"))
	a.append(_b(15.55, 6.34, 16.42, 1.15, 2.3, 0.5, "d6bf8f"))
	a.append(_b(14.98, 6.34, 15.84, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(15.55, 6.34, 15.26, 1.15, 2.3, 0.5, "d6bf8f"))
	a.append(_b(9.22, 0.9, 24.19, 2.3, 0.5, 2.3, "c9b184"))
	a.append(_b(7.06, 0.9, 16.13, 3.17, 0.5, 1.15, "c9b184"))
	a.append(_b(7.49, 2.63, 21.31, 2.3, 0.5, 2.3, "c9b184"))
	a.append(_b(5.47, 2.3, 16.13, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(4.9, 2.3, 16.7, 1.15, 2.3, 0.5, "d6bf8f"))
	a.append(_b(4.32, 2.3, 16.13, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(14.69, 3.21, 9.22, 2.88, 0.5, 1.15, "c9b184"))
	a.append(_b(20.74, 4.61, 1.15, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(21.89, 5.51, 1.15, 2.3, 0.5, 1.15, "c9b184"))
	a.append(_b(6.91, 4.61, 8.06, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(7.49, 4.61, 7.49, 1.15, 2.3, 0.5, "d6bf8f"))
	a.append(_b(6.34, 4.61, 5.18, 1.15, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-24.77, 6.91, 34.56, 0.5, 1.15, 2.3, "d6bf8f"))
	a.append(_b(-30.53, 5.18, 35.71, 1.15, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-29.95, 5.18, 36.29, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(-25.92, 3.78, 27.07, 2.3, 0.5, 2.3, "c9b184"))
	a.append(_b(-5.18, 6.91, 16.7, 2.3, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-14.98, 3.21, 20.16, 2.3, 0.5, 2.3, "c9b184"))
	a.append(_b(-18.43, 3.21, 20.16, 2.3, 0.5, 2.3, "c9b184"))
	a.append(_b(-11.52, 2.88, 2.3, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(-1.15, 5.18, 8.64, 2.3, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-1.15, 5.18, 9.79, 2.3, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-14.98, 4.07, 1.15, 2.3, 0.5, 1.15, "c9b184"))
	a.append(_b(-21.31, 5.76, 2.88, 1.15, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-21.31, 7.16, 1.73, 1.15, 0.5, 2.3, "b8a171"))
	a.append(_b(-12.1, 2.88, 7.49, 1.15, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-14.4, 2.88, 2.88, 1.15, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-13.82, 2.02, 6.34, 2.3, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-13.82, 2.34, 6.91, 2.3, 0.5, 1.15, "c9b184"))
	a.append(_b(-13.82, 2.88, 2.3, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(-25.92, 4.61, 13.25, 1.15, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-29.95, 3.21, 20.16, 2.3, 0.5, 2.3, "c9b184"))
	a.append(_b(-31.1, 6.34, 24.48, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(-26.5, 4.61, 12.67, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(-25.34, 4.61, 12.67, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(-23.04, 5.76, 4.61, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(23.04, 4.61, 0, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(38.59, 6.91, -1.73, 1.15, 2.3, 0.5, "d6bf8f"))
	a.append(_b(39.17, 6.91, -2.3, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(28.8, 3.21, -11.52, 1.15, 0.5, 2.3, "c9b184"))
	a.append(_b(34.56, 0.58, -16.7, 0.5, 1.15, 2.3, "d6bf8f"))
	a.append(_b(25.34, 5.51, -16.13, 2.3, 0.5, 1.15, "c9b184"))
	a.append(_b(24.19, 7.49, -16.7, 0.5, 1.15, 2.3, "d6bf8f"))
	a.append(_b(26.5, 4.61, -16.13, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(27.07, 4.61, -16.7, 1.15, 2.3, 0.5, "d6bf8f"))
	a.append(_b(30.53, 0.9, -19.01, 1.15, 0.5, 2.3, "c9b184"))
	a.append(_b(31.1, 0.58, -19.01, 0.5, 1.15, 2.3, "d6bf8f"))
	a.append(_b(19.58, 3.21, 0, 2.3, 0.5, 1.15, "c9b184"))
	a.append(_b(20.74, 4.61, 0, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(21.89, 5.51, 0, 2.3, 0.5, 1.15, "c9b184"))
	a.append(_b(19.58, 3.21, -13.25, 2.3, 0.5, 2.3, "c9b184"))
	a.append(_b(15.55, 4.61, -15.55, 1.15, 2.3, 0.5, "d6bf8f"))
	a.append(_b(9.22, 3.21, -16.7, 2.3, 0.5, 2.3, "c9b184"))
	a.append(_b(15.55, 4.61, -27.07, 1.15, 2.3, 0.5, "d6bf8f"))
	a.append(_b(12.53, 3.21, -26.06, 2.02, 0.5, 2.02, "c9b184"))
	a.append(_b(-23.33, 6.91, -25.06, 1.15, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-5.76, 6.91, -10.94, 2.3, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-2.3, 4.61, -9.22, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(-2.88, 4.61, -9.79, 1.15, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-20.74, 5.76, -2.3, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(-2.3, 4.61, -17.28, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(-0.58, 3.21, -22.46, 1.15, 0.5, 2.3, "c9b184"))
	a.append(_b(-1.15, 4.03, -22.46, 0.5, 1.15, 2.3, "d6bf8f"))
	a.append(_b(-5.76, 7.74, -14.4, 2.3, 0.5, 2.3, "b8a171"))
	a.append(_b(-3.46, 8.64, -12.67, 0.5, 1.15, 2.3, "d6bf8f"))
	a.append(_b(-5.76, 6.91, -15.55, 2.3, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-2.88, 4.61, -16.7, 1.15, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-19.01, 4.61, -18.43, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(-10.94, 6.91, -31.68, 1.15, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-10.94, 7.81, -30.53, 1.15, 0.5, 2.3, "c9b184"))
	a.append(_b(-12.1, 6.91, -31.68, 1.15, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-12.1, 6.91, -29.38, 1.15, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-12.1, 7.81, -30.53, 1.15, 0.5, 2.3, "c9b184"))
	a.append(_b(-32.26, 5.51, -32.83, 2.3, 0.5, 2.3, "c9b184"))
	a.append(_b(-18.43, 4.36, 27.07, 2.3, 0.5, 1.15, "c9b184"))
	a.append(_b(-18.43, 4.03, 27.65, 2.3, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-18.43, 3.71, 27.07, 2.3, 0.5, 1.15, "b8a171"))
	a.append(_b(-18.43, 4.03, 26.5, 2.3, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-18.43, 4.61, 28.22, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(-17.86, 4.61, 27.65, 1.15, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-17.28, 4.61, 28.22, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(-17.86, 4.61, 28.8, 1.15, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-21.89, 4.61, 25.63, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(-22.46, 4.61, 25.06, 1.15, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-23.04, 4.61, 25.63, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(-22.46, 4.61, 26.21, 1.15, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-11.52, 6.91, -28.8, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(15.98, 4.93, 27.65, 0.86, 0.5, 3.46, "c9b184"))
	a.append(_b(38.3, 5.04, 13.82, 1.73, 1.73, 0.5, "d6bf8f"))
	a.append(_b(17.57, 2.16, 21.31, 1.73, 1.73, 0.5, "d6bf8f"))
	a.append(_b(19.3, 2.59, 21.31, 1.73, 1.73, 0.5, "d6bf8f"))
	a.append(_b(25.92, 3.21, -13.28, 3.46, 0.5, 1.22, "c9b184"))
	a.append(_b(35.71, 1.01, -14.11, 0.5, 1.44, 2.88, "d6bf8f"))
	a.append(_b(-0.86, 0.9, 9.81, 1.73, 0.5, 2.27, "c9b184"))
	a.append(_b(-21.89, 3.21, 31.25, 2.3, 0.5, 1.44, "c9b184"))
	a.append(_b(-10.94, 6.94, -28.22, 1.15, 2.26, 0.5, "d6bf8f"))
	a.append(_b(29.66, 5.47, 28.08, 0.5, 0.58, 4.32, "d6bf8f"))
	a.append(_b(13.68, 5.47, 29.38, 4.32, 0.58, 0.5, "d6bf8f"))
	a.append(_b(13.68, 9.5, 29.38, 4.32, 0.58, 0.5, "d6bf8f"))
	a.append(_b(29.66, 5.47, 23.76, 0.5, 0.58, 4.32, "d6bf8f"))
	a.append(_b(-15.26, 5.22, 25.2, 1.73, 0.5, 1.44, "c9b184"))
	a.append(_b(36.72, 4.36, -13.54, 1.44, 0.5, 1.73, "c9b184"))
	a.append(_b(7.63, 7.78, -15.55, 0.86, 2.88, 0.5, "d6bf8f"))
	a.append(_b(1.58, 7.78, -15.55, 0.86, 2.88, 0.5, "d6bf8f"))
	a.append(_b(20.74, 7.78, -25.49, 0.5, 2.88, 0.86, "d6bf8f"))
	a.append(_b(-1.15, 3.21, -10.94, 2.3, 0.5, 1.15, "c9b184"))
	a.append(_b(-2.3, 6.05, -22.9, 0.5, 0.58, 4.32, "d6bf8f"))
	a.append(_b(-10.8, 7.78, -24.77, 0.86, 2.88, 0.5, "d6bf8f"))
	a.append(_b(-32.83, 5.51, -33.98, 1.15, 0.5, 3.46, "c9b184"))
	a.append(_b(25.91, 5.51, 32.27, 1.13, 0.5, 3.49, "c9b184"))
	a.append(_b(-3.78, 3.14, 25.66, 0.64, 2.95, 0.5, "d6bf8f"))
	a.append(_b(-12.82, 5.76, -1.15, 0.86, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-12.1, 5.76, -0.43, 0.5, 2.3, 0.86, "d6bf8f"))
	a.append(_b(-9.18, 2.93, 27.52, 2.38, 1.05, 0.5, "d6bf8f"))
	a.append(_b(-15.26, 4.75, 26.21, 1.73, 1.36, 0.5, "d6bf8f"))
	a.append(_b(-21.53, 4.61, 10.87, 0.5, 2.3, 0.72, "d6bf8f"))
	a.append(_b(-22.25, 4.61, 10.87, 0.5, 2.3, 0.72, "d6bf8f"))
	a.append(_b(-22.25, 4.61, 10.15, 0.5, 2.3, 0.72, "d6bf8f"))
	a.append(_b(-12.34, 7.62, 29.51, 1.64, 2.8, 0.5, "d6bf8f"))
	a.append(_b(-30.24, 4.32, 0.58, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(35.71, 9.5, 31.97, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(35.71, 9.5, 27.94, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(25.34, 9.5, 32.54, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(27.36, 9.5, 35.14, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(31.97, 9.5, 35.14, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(18.14, 9.5, 28.8, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(38.88, 9.5, 21.31, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(27.36, 5.47, 21.31, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(29.95, 5.47, 23.33, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(27.65, 5.47, 21.6, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(35.71, 4.75, 1.15, 0.5, 2.02, 1.15, "d6bf8f"))
	a.append(_b(35.71, 9.5, 6.62, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(35.71, 9.5, 2.59, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(38.88, 9.5, 12.1, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(29.95, 3.74, 9.5, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(29.95, 3.74, 5.47, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(26.21, 3.74, 1.73, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(11.52, 9.5, 15.26, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(11.52, 5.47, 15.26, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(16.42, 5.47, 18.72, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(18.43, 5.47, 23.33, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(16.7, 5.47, 18.72, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(18.72, 5.47, 23.04, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(12.1, 9.5, 23.33, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(16.7, 4.32, 18.72, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(16.7, 4.9, 18.72, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(16.13, 4.32, 18.72, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(3.31, 0.9, 16.13, 2.02, 0.5, 1.15, "c9b184"))
	a.append(_b(2.88, 4.32, 17.57, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(1.73, 7.78, 21.6, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(11.52, 9.5, 10.08, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(11.52, 5.47, 10.08, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(13.54, 8.93, 5.18, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(16.13, 3.74, 10.08, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(15.12, 4.03, 12.1, 2.02, 1.15, 0.5, "d6bf8f"))
	a.append(_b(13.54, 6.05, 5.18, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(2.3, 3.74, 6.62, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(2.3, 3.74, 2.59, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(7.78, 6.05, 5.18, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(2.59, 3.74, 6.62, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(2.59, 3.74, 2.59, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-31.39, 8.35, 45.5, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-30.53, 8.35, 29.09, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-24.48, 4.32, 27.94, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-24.19, 3.74, 27.94, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-24.19, 4.32, 27.94, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-35.71, 8.35, 28.8, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-8.35, 6.05, 16.7, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-14.11, 6.05, 16.7, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-17.28, 7.2, 23.9, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-17.28, 7.2, 18.72, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-16.13, 7.2, 18.72, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-2.3, 6.05, 2.59, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-2.88, 8.93, 2.59, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-19.87, 4.32, 2.88, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-31.1, 7.2, 18.72, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-25.06, 4.32, 5.18, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-29.09, 7.2, 12.1, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(0, 6.05, -25.63, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(35.71, 3.74, -10.66, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(38.88, 9.5, -1.73, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(38.88, 8.93, -1.73, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(29.38, 3.74, -10.66, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(29.95, 3.74, -10.66, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(24.19, 3.74, -10.66, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(36.58, 8.93, -14.4, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(36.58, 9.5, -14.4, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(27.65, 8.93, -18.72, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(27.65, 8.93, -22.75, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(27.65, 9.5, -18.72, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(27.65, 9.5, -22.75, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(30.82, 9.5, -14.4, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(31.97, 3.74, -14.4, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(16.13, 3.74, -4.32, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(20.74, 6.62, -10.08, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(20.74, 6.05, -10.08, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(16.13, 6.05, -10.08, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(16.13, 6.62, -10.08, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(2.3, 3.74, -4.32, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(4.61, 6.05, -3.74, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(4.61, 6.05, -7.78, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(2.59, 3.74, -4.32, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(12.96, 3.21, -13.25, 1.73, 0.5, 2.3, "c9b184"))
	a.append(_b(20.74, 6.05, -19.01, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(20.74, 6.05, -23.04, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(4.32, 9.5, -14.98, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(4.32, 6.05, -14.98, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(9.79, 9.5, -22.75, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(9.79, 6.05, -22.75, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(2.02, 6.05, -38.59, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(3.17, 6.05, -29.38, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(7.78, 6.05, -36.29, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-2.3, 6.05, -2.59, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-2.3, 6.05, -6.62, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-2.88, 8.93, -4.32, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-18.72, 4.32, -1.73, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-3.46, 7.78, -15.84, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-6.91, 7.2, -13.54, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-19.01, 9.5, -20.45, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-19.01, 6.05, -20.45, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-27.94, 3.74, -10.94, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-30.53, 8.35, -8.64, 1.15, 4.03, 0.5, "d6bf8f"))
	a.append(_b(-29.95, 10.66, -13.54, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-29.95, 6.05, -14.98, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-29.95, 6.05, -19.01, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-29.95, 6.05, -23.04, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-29.95, 10.66, -22.75, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-16.42, 10.08, -38.02, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-9.22, 8.93, -33.7, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-9.22, 9.5, -36, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-7.2, 6.05, -31.68, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-7.2, 8.93, -31.1, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-14.11, 9.5, -25.34, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-16.7, 10.08, -40.9, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-25.63, 10.08, -38.02, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-29.95, 6.05, -29.66, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-25.34, 6.05, -29.66, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-25.06, 6.05, -29.66, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-27.36, 10.08, -46.66, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-31.39, 10.08, -46.66, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-25.92, 10.08, -40.9, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-18.14, 3.33, 24.77, 1.73, 0.5, 2.3, "c9b184"))
	a.append(_b(-25.78, 3.78, 25.49, 2.59, 0.5, 0.86, "c9b184"))
	a.append(_b(-20.74, 4.46, -21.6, 0.5, 1.44, 1.73, "d6bf8f"))
	a.append(_b(-33.41, 10.08, -40.9, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-19.8, 3.74, 11.88, 0.5, 0.58, 2.74, "d6bf8f"))
	a.append(_b(-16.7, 8.35, 30.82, 3.46, 0.58, 0.5, "d6bf8f"))
	a.append(_b(1.96, 5, -31.68, 3.91, 1.52, 0.5, "d6bf8f"))
	a.append(_b(1.96, 5, -31.1, 3.91, 1.52, 0.5, "d6bf8f"))
	a.append(_b(-21.6, 3.21, 34.18, 2.88, 0.5, 2.69, "c9b184"))
	a.append(_b(-9.5, 2.34, 26.42, 4.03, 0.5, 1.01, "c9b184"))
	a.append(_b(11.52, 9.5, 19.15, 0.5, 0.58, 3.74, "d6bf8f"))
	a.append(_b(11.52, 5.47, 19.15, 0.5, 0.58, 3.74, "d6bf8f"))
	a.append(_b(-24.48, 3.74, 34.85, 0.5, 0.58, 3.74, "d6bf8f"))
	a.append(_b(-16.13, 7.2, 22.61, 0.5, 0.58, 3.74, "d6bf8f"))
	a.append(_b(11.66, 6.05, -36.29, 3.74, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-33.41, 10.08, -44.78, 0.5, 0.58, 3.74, "d6bf8f"))
	a.append(_b(-24.19, 8.64, 36.48, 2.3, 1.15, 0.5, "d6bf8f"))
	a.append(_b(36.29, 4.46, 11.52, 0.5, 1.44, 1.15, "d6bf8f"))
	a.append(_b(-13.68, 5.76, -1.58, 0.86, 2.3, 0.5, "d6bf8f"))
	a.append(_b(26.64, 4.93, 28.51, 1.44, 0.5, 2.88, "c9b184"))
	a.append(_b(-21.31, 4.82, -22.46, 1.15, 1.87, 0.5, "d6bf8f"))
	a.append(_b(-32.4, 5.51, -34.27, 1.44, 0.5, 2.88, "c9b184"))
	a.append(_b(20.16, 2.81, 22.18, 0.5, 1.3, 1.73, "d6bf8f"))
	a.append(_b(35.14, -0.11, -18.72, 1.15, 0.5, 1.73, "c9b184"))
	a.append(_b(-10.94, 5.73, -37.15, 1.15, 0.5, 1.73, "c9b184"))
	a.append(_b(-5.92, 5.82, 28.22, 1.99, 2.43, 0.5, "d6bf8f"))
	a.append(_b(-26.64, 3.78, 27.79, 2.02, 0.5, 2.02, "c9b184"))
	a.append(_b(2.3, 2.95, -4.32, 0.5, 1.01, 4.03, "d6bf8f"))
	a.append(_b(2.02, 5.26, -38.59, 4.03, 1.01, 0.5, "d6bf8f"))
	a.append(_b(-29.95, 5.26, -29.66, 0.5, 1.01, 4.03, "d6bf8f"))
	a.append(_b(-25.34, 5.26, -29.66, 0.5, 1.01, 4.03, "d6bf8f"))
	a.append(_b(35.71, 9.5, 24.19, 0.5, 0.58, 3.46, "d6bf8f"))
	a.append(_b(38.02, 4.61, 21.31, 2.3, 1.15, 0.5, "d6bf8f"))
	a.append(_b(8.64, 4.86, 24.19, 1.15, 0.5, 2.3, "b8a171"))
	a.append(_b(7.78, 4.86, 16.42, 1.73, 0.5, 1.73, "b8a171"))
	a.append(_b(11.52, 4.32, 8.64, 0.5, 1.73, 1.15, "d6bf8f"))
	a.append(_b(12.67, 3.89, 12.1, 2.3, 0.86, 0.5, "d6bf8f"))
	a.append(_b(7.49, 6.62, 8.64, 1.15, 1.73, 0.5, "d6bf8f"))
	a.append(_b(8.06, 9.5, 10.37, 0.5, 0.58, 3.46, "d6bf8f"))
	a.append(_b(4.61, 6.05, 2.3, 0.5, 0.58, 3.46, "d6bf8f"))
	a.append(_b(9.79, 9.5, 8.06, 3.46, 0.58, 0.5, "d6bf8f"))
	a.append(_b(9.79, 5.47, 8.06, 3.46, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-21.89, 3.21, 33.55, 2.3, 0.5, 1.44, "c9b184"))
	a.append(_b(-21.02, 3.21, 31.1, 2.88, 0.5, 1.15, "c9b184"))
	a.append(_b(-28.94, 3.78, 40.9, 0.86, 0.5, 2.3, "c9b184"))
	a.append(_b(-30.53, 6.91, 31.25, 0.5, 2.3, 0.86, "d6bf8f"))
	a.append(_b(-33.98, 8.35, 26.78, 3.46, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-33.98, 8.35, 31.97, 3.46, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-2.3, 6.91, 14.11, 0.5, 1.15, 1.73, "d6bf8f"))
	a.append(_b(-11.23, 6.91, 16.7, 1.73, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-2.3, 6.05, 11.52, 0.5, 0.58, 3.46, "d6bf8f"))
	a.append(_b(-2.3, 1.44, 11.52, 0.5, 0.58, 3.46, "d6bf8f"))
	a.append(_b(-21.02, 3.78, 1.15, 1.73, 0.5, 1.15, "c9b184"))
	a.append(_b(-26.5, 4.32, 22.46, 0.5, 1.73, 1.15, "d6bf8f"))
	a.append(_b(0, 6.05, -18.43, 0.5, 0.58, 3.46, "d6bf8f"))
	a.append(_b(35.71, 4.46, -1.73, 0.5, 0.86, 2.3, "d6bf8f"))
	a.append(_b(39.17, 7.49, -10.08, 0.5, 1.15, 1.73, "d6bf8f"))
	a.append(_b(35.71, 2.3, -15.98, 0.5, 2.3, 0.86, "d6bf8f"))
	a.append(_b(20.16, 4.03, -6.91, 0.5, 1.15, 1.73, "d6bf8f"))
	a.append(_b(16.7, 4.03, -6.91, 0.5, 1.15, 1.73, "d6bf8f"))
	a.append(_b(13.39, 4.61, -11.52, 0.86, 2.3, 0.5, "d6bf8f"))
	a.append(_b(9.65, 4.61, -11.52, 0.86, 2.3, 0.5, "d6bf8f"))
	a.append(_b(7.63, 4.61, -15.55, 0.86, 2.3, 0.5, "d6bf8f"))
	a.append(_b(9.79, 4.61, -24.34, 0.5, 2.3, 0.86, "d6bf8f"))
	a.append(_b(9.79, 4.61, -20.59, 0.5, 2.3, 0.86, "d6bf8f"))
	a.append(_b(13.82, 6.05, -29.95, 0.5, 0.58, 3.46, "d6bf8f"))
	a.append(_b(-3.46, 3.21, -10.37, 2.3, 0.5, 1.15, "c9b184"))
	a.append(_b(-3.46, 3.21, -16.13, 2.3, 0.5, 1.15, "c9b184"))
	a.append(_b(-19.01, 5.47, -20.74, 0.5, 0.58, 3.46, "d6bf8f"))
	a.append(_b(-20.16, 6.05, -22.75, 3.46, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-28.22, 10.66, -8.64, 3.46, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-26.21, 5.18, -7.92, 0.5, 2.3, 0.86, "d6bf8f"))
	a.append(_b(-22.32, 5.51, -23.9, 0.86, 0.5, 2.3, "c9b184"))
	a.append(_b(-23.62, 6.05, -22.46, 3.46, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-31.1, 10.66, -17.86, 0.5, 0.58, 3.46, "d6bf8f"))
	a.append(_b(-33.41, 9.79, -37.15, 0.5, 1.15, 1.73, "d6bf8f"))
	a.append(_b(19.58, 4.32, -7.78, 1.15, 1.73, 0.5, "d6bf8f"))
	a.append(_b(29.95, 5.47, 27.94, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(11.52, 3.21, -12.82, 2.3, 0.5, 1.44, "c9b184"))
	a.append(_b(-14.54, 7.81, 29.78, 3.74, 0.5, 0.82, "c9b184"))
	a.append(_b(36.29, 4.61, 21.89, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(36.29, 8.35, -1.15, 0.5, 1.73, 1.15, "d6bf8f"))
	a.append(_b(-4.03, 6.91, -10.37, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(-4.03, 6.91, -16.13, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(-32.26, 7.78, 40.9, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(22.61, 9.5, 29.38, 3.17, 0.58, 0.5, "d6bf8f"))
	a.append(_b(22.61, 5.47, 29.38, 3.17, 0.58, 0.5, "d6bf8f"))
	a.append(_b(11.52, 9.5, 27.79, 0.5, 0.58, 3.17, "d6bf8f"))
	a.append(_b(11.52, 5.47, 27.79, 0.5, 0.58, 3.17, "d6bf8f"))
	a.append(_b(12.24, 9.5, -11.52, 3.17, 0.58, 0.5, "d6bf8f"))
	a.append(_b(12.24, 6.05, -11.52, 3.17, 0.58, 0.5, "d6bf8f"))
	a.append(_b(7.34, 6.05, -10.94, 3.17, 0.58, 0.5, "d6bf8f"))
	a.append(_b(9.22, 6.05, -18.29, 0.5, 0.58, 3.17, "d6bf8f"))
	a.append(_b(9.22, 6.05, -26.64, 0.5, 0.58, 3.17, "d6bf8f"))
	a.append(_b(5.34, 4.12, -31.68, 3.14, 1.33, 0.5, "d6bf8f"))
	a.append(_b(5.34, 4.12, -31.1, 3.14, 1.33, 0.5, "d6bf8f"))
	a.append(_b(-21.53, 6.62, 10.15, 0.5, 1.73, 0.72, "d6bf8f"))
	a.append(_b(-11.52, 3.02, 1.3, 0.5, 2.02, 0.86, "d6bf8f"))
	a.append(_b(-9.22, 9.5, -32.4, 0.5, 0.58, 3.17, "d6bf8f"))
	a.append(_b(-1.58, 9.5, -28.22, 3.17, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-12.24, 5.15, 16.7, 2.05, 1.22, 0.5, "d6bf8f"))
	a.append(_b(-18.14, 3.33, 24.6, 1.73, 0.5, 1.97, "c9b184"))
	a.append(_b(17.76, 3.21, -14.93, 2.11, 0.5, 1.24, "c9b184"))
	a.append(_b(-16.7, 5.94, 27.79, 1.15, 0.5, 1.44, "c9b184"))
	a.append(_b(26.78, 3.74, 16.7, 2.88, 0.58, 0.5, "d6bf8f"))
	a.append(_b(35.71, 4.46, 10.37, 0.5, 1.44, 1.15, "d6bf8f"))
	a.append(_b(16.99, 8.93, 5.18, 2.88, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-21.6, 7.2, 32.83, 2.88, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-21.6, 7.2, 31.68, 2.88, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-26.06, 7.81, 38.02, 1.44, 0.5, 1.15, "c9b184"))
	a.append(_b(-23.62, 3.21, 31.25, 1.15, 0.5, 1.44, "c9b184"))
	a.append(_b(-2.3, 6.05, 6.05, 0.5, 0.58, 2.88, "d6bf8f"))
	a.append(_b(-15.55, 6.19, 2.88, 1.15, 1.44, 0.5, "d6bf8f"))
	a.append(_b(-14.98, 3.31, 6.91, 0.5, 1.44, 1.15, "d6bf8f"))
	a.append(_b(-12.67, 1.77, 1.3, 2.3, 0.5, 0.86, "c9b184"))
	a.append(_b(-25.2, 3.78, 24.48, 1.44, 0.5, 1.15, "c9b184"))
	a.append(_b(0, 6.05, -22.18, 0.5, 0.58, 2.88, "d6bf8f"))
	a.append(_b(35.71, 4.46, 0, 0.5, 1.44, 1.15, "d6bf8f"))
	a.append(_b(40.03, 8.93, -14.4, 2.88, 0.58, 0.5, "d6bf8f"))
	a.append(_b(40.03, 9.5, -14.4, 2.88, 0.58, 0.5, "d6bf8f"))
	a.append(_b(2.3, 3.74, -0.86, 0.5, 0.58, 2.88, "d6bf8f"))
	a.append(_b(2.59, 3.74, -0.86, 0.5, 0.58, 2.88, "d6bf8f"))
	a.append(_b(6.62, 6.05, -29.38, 2.88, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-3.46, 7.78, -10.08, 0.5, 0.58, 2.88, "d6bf8f"))
	a.append(_b(-2.88, 8.93, -0.86, 0.5, 0.58, 2.88, "d6bf8f"))
	a.append(_b(-14.54, 3.21, -0.58, 0.86, 0.5, 2.3, "c9b184"))
	a.append(_b(-20.45, 6.05, -22.46, 2.88, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-26.21, 10.66, -6.05, 0.5, 0.58, 2.88, "d6bf8f"))
	a.append(_b(-3.74, 6.05, -31.68, 2.88, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-2.3, 6.05, -29.66, 0.5, 0.58, 2.88, "d6bf8f"))
	a.append(_b(-31.97, 6.05, -29.38, 2.88, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-31.97, 7.81, 15.77, 1.15, 0.5, 1.87, "c9b184"))
	a.append(_b(0.43, 3.21, -14.4, 0.86, 0.5, 2.3, "c9b184"))
	a.append(_b(4.9, 3.93, -37.15, 1.73, 0.5, 1.73, "c9b184"))
	a.append(_b(30.53, 2.13, -20.16, 1.15, 1.96, 0.5, "d6bf8f"))
	a.append(_b(-14.11, 6.06, -25.34, 4.03, 0.55, 0.5, "d6bf8f"))
	a.append(_b(-10.51, 5.51, 28.27, 2.01, 0.5, 1.12, "c9b184"))
	a.append(_b(-12.1, 3.31, -0.43, 0.5, 1.44, 0.86, "d6bf8f"))
	a.append(_b(24.34, 5.47, 23.33, 2.59, 0.58, 0.5, "d6bf8f"))
	a.append(_b(16.42, 5.47, 22.03, 0.5, 0.58, 2.59, "d6bf8f"))
	a.append(_b(21.74, 5.47, 23.33, 2.59, 0.58, 0.5, "d6bf8f"))
	a.append(_b(2.3, 4.46, 20.45, 0.5, 0.86, 1.73, "d6bf8f"))
	a.append(_b(-27.94, 3.78, 33.7, 1.73, 0.5, 1.73, "c9b184"))
	a.append(_b(-30.38, 3.78, 32.26, 1.44, 0.5, 1.15, "c9b184"))
	a.append(_b(-3.17, 0.9, 15.84, 1.73, 0.5, 1.73, "c9b184"))
	a.append(_b(-8.35, 3.6, 2.88, 1.73, 0.86, 0.5, "d6bf8f"))
	a.append(_b(-24.19, 3.74, 9.94, 0.5, 0.58, 2.59, "d6bf8f"))
	a.append(_b(-24.19, 7.2, 9.94, 0.5, 0.58, 2.59, "d6bf8f"))
	a.append(_b(39.02, 4.65, -10.08, 0.86, 0.5, 1.73, "c9b184"))
	a.append(_b(35.71, 4.46, -13.54, 0.5, 0.86, 1.73, "d6bf8f"))
	a.append(_b(4.61, 5.04, -38.02, 0.5, 1.44, 1.15, "d6bf8f"))
	a.append(_b(-4.32, 7.74, -10.66, 1.73, 0.5, 1.73, "b8a171"))
	a.append(_b(-15.41, 4.32, -1.73, 2.59, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-0.86, 3.21, -12.38, 1.73, 0.5, 1.73, "c9b184"))
	a.append(_b(-27.36, 3.78, -9.5, 1.73, 0.5, 1.73, "c9b184"))
	a.append(_b(-25.34, 6.05, -23.76, 0.5, 0.58, 2.59, "d6bf8f"))
	a.append(_b(-22.75, 10.08, -39.6, 0.5, 0.58, 2.59, "d6bf8f"))
	a.append(_b(-2.3, 6.05, -26.35, 0.5, 0.58, 2.59, "d6bf8f"))
	a.append(_b(-18.72, 10.08, -39.6, 0.5, 0.58, 2.59, "d6bf8f"))
	a.append(_b(-13.54, 10.08, -39.6, 0.5, 0.58, 2.59, "d6bf8f"))
	a.append(_b(-29.95, 6.05, -26.35, 0.5, 0.58, 2.59, "d6bf8f"))
	a.append(_b(-25.34, 6.05, -26.35, 0.5, 0.58, 2.59, "d6bf8f"))
	a.append(_b(-30.24, 6.05, -30.38, 0.5, 0.58, 2.59, "d6bf8f"))
	a.append(_b(-24.05, 10.08, -46.66, 2.59, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-27.94, 10.08, -39.6, 0.5, 0.58, 2.59, "d6bf8f"))
	a.append(_b(-16.7, 7.45, 28.22, 1.15, 0.5, 1.15, "b8a171"))
	a.append(_b(-15.26, 5.64, 26.53, 1.73, 0.5, 0.83, "c9b184"))
	a.append(_b(-13.82, 8.45, 29.76, 2.3, 0.78, 0.5, "d6bf8f"))
	a.append(_b(-1.3, 7.78, 9.79, 2.59, 0.58, 0.5, "d6bf8f"))
	a.append(_b(38.16, 8.35, -1.73, 2.59, 0.58, 0.5, "d6bf8f"))
	a.append(_b(27.65, 8.35, -16.85, 0.5, 0.58, 2.59, "d6bf8f"))
	a.append(_b(-26.21, 10.08, -5.9, 0.5, 0.58, 2.59, "d6bf8f"))
	a.append(_b(-3.17, 6.05, 15.84, 0.5, 0.58, 1.73, "d6bf8f"))
	a.append(_b(-3.17, 1.44, 15.84, 0.5, 0.58, 1.73, "d6bf8f"))
	a.append(_b(2.3, 5.62, 25.2, 0.5, 1.44, 1.44, "d6bf8f"))
	a.append(_b(35.14, 3.35, 1.15, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(35.14, 3.35, -5.76, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(5.76, 8.64, 30.24, 2.3, 1.14, 0.5, "d6bf8f"))
	a.append(_b(-23.4, 4.36, 31.01, 1.58, 0.5, 1.58, "c9b184"))
	a.append(_b(-23.4, 3.71, 31.01, 1.58, 0.5, 1.58, "b8a171"))
	a.append(_b(4.03, 1.26, 24.19, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(-16.7, 7.45, 27.14, 1.15, 0.5, 1.01, "b8a171"))
	a.append(_b(-23.69, 4.03, 30.51, 1.01, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-23.9, 4.03, 31.3, 0.5, 1.15, 1.01, "d6bf8f"))
	a.append(_b(-23.11, 4.03, 31.52, 1.01, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-22.9, 4.03, 30.73, 0.5, 1.15, 1.01, "d6bf8f"))
	a.append(_b(26.06, 6.66, 34.43, 1.4, 0.5, 1.4, "c9b184"))
	a.append(_b(26.35, 6.09, 23.47, 1.4, 0.5, 1.4, "c9b184"))
	a.append(_b(26.35, 5.43, 23.47, 1.4, 0.5, 1.4, "b8a171"))
	a.append(_b(29.95, 4.45, 22.91, 0.5, 1.4, 1.4, "d6bf8f"))
	a.append(_b(31.1, 4.45, 22.91, 0.5, 1.4, 1.4, "d6bf8f"))
	a.append(_b(25.92, 6.34, 33.88, 1.12, 1.15, 0.5, "d6bf8f"))
	a.append(_b(26.21, 6.34, 34.99, 1.12, 1.15, 0.5, "d6bf8f"))
	a.append(_b(26.62, 6.34, 34.29, 0.5, 1.15, 1.12, "d6bf8f"))
	a.append(_b(25.51, 6.34, 34.58, 0.5, 1.15, 1.12, "d6bf8f"))
	a.append(_b(26.21, 5.76, 22.91, 1.12, 1.15, 0.5, "d6bf8f"))
	a.append(_b(25.79, 5.76, 23.62, 0.5, 1.15, 1.12, "d6bf8f"))
	a.append(_b(26.5, 5.76, 24.03, 1.12, 1.15, 0.5, "d6bf8f"))
	a.append(_b(26.91, 5.76, 23.33, 0.5, 1.15, 1.12, "d6bf8f"))
	a.append(_b(30.53, 4.3, 22.36, 1.15, 1.12, 0.5, "d6bf8f"))
	a.append(_b(30.53, 4.75, 22.77, 1.15, 0.5, 1.12, "c9b184"))
	a.append(_b(30.53, 4.59, 23.47, 1.15, 1.12, 0.5, "d6bf8f"))
	a.append(_b(30.53, 4.14, 23.06, 1.15, 0.5, 1.12, "b8a171"))
	a.append(_b(23.62, 4.03, 0.58, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(27.36, 4.93, 29.09, 2.3, 0.5, 1.15, "c9b184"))
	a.append(_b(23.04, 5.18, 1.15, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(35.71, 4.75, 24.77, 0.5, 0.86, 2.3, "d6bf8f"))
	a.append(_b(40.32, 8.93, 21.31, 2.3, 0.58, 0.5, "d6bf8f"))
	a.append(_b(24.19, 5.47, 23.04, 2.3, 0.58, 0.5, "d6bf8f"))
	a.append(_b(30.53, 3.74, 16.13, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(30.53, 4.32, 16.13, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(29.38, 3.74, 17.28, 2.3, 0.58, 0.5, "d6bf8f"))
	a.append(_b(29.38, 4.32, 17.28, 2.3, 0.58, 0.5, "d6bf8f"))
	a.append(_b(35.71, 9.5, 9.79, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(40.32, 8.93, 12.1, 2.3, 0.58, 0.5, "d6bf8f"))
	a.append(_b(30.53, 3.74, 2.3, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(30.53, 4.32, 2.3, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(29.95, 3.74, 12.67, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(29.38, 3.74, 1.15, 2.3, 0.58, 0.5, "d6bf8f"))
	a.append(_b(29.38, 4.32, 1.15, 2.3, 0.58, 0.5, "d6bf8f"))
	a.append(_b(24.19, 4.03, 1.15, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(23.62, 4.36, 1.15, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(16.7, 5.47, 21.89, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(21.89, 5.47, 23.04, 2.3, 0.58, 0.5, "d6bf8f"))
	a.append(_b(16.7, 4.9, 21.89, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(17.86, 3.6, 21.89, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(17.86, 3.93, 22.46, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(17.28, 3.6, 22.46, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(15.55, 7.24, 15.84, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(4.03, 4.86, 24.19, 1.15, 0.5, 1.15, "b8a171"))
	a.append(_b(4.9, 4.03, 15.55, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(3.46, 3.78, 20.74, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(3.46, 3.46, 20.16, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(4.03, 3.46, 20.74, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(4.9, 3.21, 16.13, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(1.73, 7.78, 14.4, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(14.11, 4.03, 10.94, 0.5, 1.15, 2.3, "d6bf8f"))
	a.append(_b(14.11, 4.32, 10.94, 0.5, 1.73, 2.3, "d6bf8f"))
	a.append(_b(16.99, 8.31, 1.15, 1.73, 0.5, 1.15, "b8a171"))
	a.append(_b(16.99, 3.21, 1.15, 1.73, 0.5, 1.15, "c9b184"))
	a.append(_b(19.58, 3.74, 1.73, 2.3, 0.58, 0.5, "d6bf8f"))
	a.append(_b(7.49, 5.51, 8.06, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(4.32, 3.21, 7.49, 2.3, 0.5, 1.15, "c9b184"))
	a.append(_b(1.73, 7.78, 12.1, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(1.15, 7.78, 9.79, 2.3, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-30.53, 6.34, 38.59, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-31.1, 6.91, 36.29, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(-27.65, 7.24, 37.44, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(-28.8, 7.24, 37.73, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(-29.38, 3.78, 35.42, 1.15, 0.5, 1.73, "c9b184"))
	a.append(_b(-29.38, 6.91, 37.73, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(-27.65, 6.91, 38.02, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-27.65, 6.91, 36.86, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-28.8, 6.91, 38.3, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-29.95, 6.34, 38.02, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(-30.53, 6.34, 37.44, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-30.53, 6.66, 38.02, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(-30.53, 6.09, 36.29, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(-5.18, 6.05, 16.7, 2.3, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-5.18, 1.44, 16.7, 2.3, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-9.79, 3.21, 24.77, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(-8.64, 2.77, 25.34, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(-8.64, 2.63, 24.19, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(-2.88, 8.64, 7.49, 1.15, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-2.3, 6.91, 8.06, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(-2.3, 1.44, 2.3, 0.5, 0.58, 3.46, "d6bf8f"))
	a.append(_b(-2.3, 1.44, 7.49, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(-2.88, 3.74, 5.18, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(-15.55, 5.22, 2.3, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(-15.55, 4.9, 1.73, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-14.98, 4.9, 2.3, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(-14.4, 4.07, 2.3, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(-16.7, 4.93, 2.3, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(-17.28, 4.61, 2.3, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(-16.7, 4.61, 1.73, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-12.67, 2.02, 6.91, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(-12.1, 1.19, 6.91, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(-24.19, 4.32, 24.77, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(-24.19, 3.74, 24.77, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(-29.95, 3.74, 23.62, 2.3, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-29.95, 4.32, 23.62, 2.3, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-30.53, 4.93, 24.48, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(-30.53, 4.61, 25.06, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-29.95, 4.61, 24.48, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(-25.92, 6.34, 12.1, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-25.92, 5.51, 12.67, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(-32.26, 6.62, 4.03, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(-32.26, 4.32, 1.73, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(38.02, 4.36, -10.08, 1.15, 0.5, 2.3, "c9b184"))
	a.append(_b(38.59, 5.18, -2.88, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(38.59, 5.51, -2.3, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(38.02, 5.18, -2.3, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(29.38, 3.74, -7.49, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(29.95, 3.74, -7.49, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(34.56, 1.73, -16.99, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(35.14, 1.73, -16.42, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(35.71, 2.88, -16.99, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(35.14, 2.05, -16.99, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(35.14, 1.73, -17.57, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(27.07, 3.21, -16.13, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(27.65, 7.49, -17.28, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(29.38, 4.61, -14.4, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(24.19, 6.34, -16.13, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(30.53, 0.58, -17.86, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(17.86, 3.21, -8.35, 2.3, 0.5, 1.15, "c9b184"))
	a.append(_b(21.89, 3.74, -6.34, 2.3, 0.58, 0.5, "d6bf8f"))
	a.append(_b(4.61, 6.05, -0.58, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(10.94, 3.21, -22.46, 1.15, 0.5, 2.3, "c9b184"))
	a.append(_b(13.82, 6.05, -13.25, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(16.13, 6.62, -13.25, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(16.13, 6.05, -13.25, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(20.74, 6.62, -13.25, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(20.74, 6.05, -13.25, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(1.44, 4.03, -14.4, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(1.44, 4.36, -14.98, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(0.86, 4.03, -14.98, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(14.4, 6.66, -27.07, 1.15, 0.5, 2.3, "c9b184"))
	a.append(_b(15.55, 7.2, -27.07, 1.15, 1.73, 0.5, "d6bf8f"))
	a.append(_b(-24.48, 7.49, -25.06, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-2.88, 5.51, -9.22, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(-3.46, 6.91, -9.22, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(-5.76, 6.05, -10.94, 2.3, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-21.31, 3.78, -2.3, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(-13.25, 2.63, -0.43, 1.73, 0.5, 2.02, "c9b184"))
	a.append(_b(-13.82, 2.92, -0.58, 1.15, 0.5, 2.3, "c9b184"))
	a.append(_b(-19.58, 3.74, -10.94, 2.3, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-2.3, 6.05, -19.01, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(-1.15, 9.5, -20.16, 2.3, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-1.73, 4.03, -21.31, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-1.15, 6.05, -20.16, 2.3, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-1.15, 6.05, -20.74, 2.3, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-1.73, 5.18, -22.75, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-1.15, 5.18, -22.18, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(-1.73, 5.51, -22.18, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(-1.73, 5.18, -21.6, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-1.73, 4.03, -23.62, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-3.46, 7.78, -12.67, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(-5.76, 6.05, -15.55, 2.3, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-2.88, 5.51, -17.28, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(-3.46, 6.91, -17.28, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(-25.34, 4.32, -1.73, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(-29.95, 6.05, -9.79, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(-1.15, 5.76, -31.68, 2.3, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-1.15, 5.76, -31.1, 2.3, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-1.15, 6.05, -28.22, 2.3, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-1.15, 6.05, -27.65, 2.3, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-10.94, 5.51, -35.14, 1.15, 0.5, 2.3, "c9b184"))
	a.append(_b(-10.94, 5.51, -32.83, 1.15, 0.5, 2.3, "c9b184"))
	a.append(_b(-10.94, 7.81, -28.8, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(-33.41, 6.05, -30.53, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(-23.33, 5.51, -25.63, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(-24.48, 6.66, -25.63, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(-23.9, 6.34, -25.63, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(-24.48, 6.34, -26.21, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-31.1, 10.66, -26.5, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(-17.28, 4.03, 27.07, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(-19.58, 4.03, 27.07, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(-17.86, 5.51, 28.22, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(-17.86, 3.71, 28.22, 1.15, 0.5, 1.15, "b8a171"))
	a.append(_b(-22.46, 5.51, 25.63, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(-22.46, 3.71, 25.63, 1.15, 0.5, 1.15, "b8a171"))
	a.append(_b(26.21, 6.59, 22.46, 1.15, 0.5, 1.15, "b8a171"))
	a.append(_b(26.78, 6.91, 22.46, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(26.21, 6.91, 21.89, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(26.21, 6.91, 23.04, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(26.21, 7.24, 22.46, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(25.63, 6.91, 22.46, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(26.21, 6.09, 22.18, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(26.78, 5.76, 22.18, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(26.21, 5.76, 21.6, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(26.21, 5.76, 22.75, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(26.21, 5.43, 22.18, 1.15, 0.5, 1.15, "b8a171"))
	a.append(_b(25.63, 5.76, 22.18, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(29.09, 6.09, 25.06, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(28.51, 5.76, 25.06, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(29.09, 5.76, 25.63, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(29.66, 5.76, 25.06, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(29.09, 5.43, 25.06, 1.15, 0.5, 1.15, "b8a171"))
	a.append(_b(29.09, 5.76, 24.48, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-15.26, 5.62, 27.04, 1.73, 0.75, 0.5, "d6bf8f"))
	a.append(_b(-15.26, 5.3, 26.71, 1.73, 0.5, 0.74, "b8a171"))
	a.append(_b(-25.06, 3.78, 26.64, 1.15, 0.5, 1.44, "c9b184"))
	a.append(_b(-30.63, 3.21, 14.37, 1.54, 0.5, 2.24, "c9b184"))
	a.append(_b(2.3, 5.62, 10.22, 0.5, 1.44, 0.86, "d6bf8f"))
	a.append(_b(-14.26, 5.04, 16.7, 0.86, 1.44, 0.5, "d6bf8f"))
	a.append(_b(-14.4, 5.04, 25.2, 0.5, 0.86, 1.44, "d6bf8f"))
	a.append(_b(-12.82, 2.34, -0.14, 2.02, 0.5, 1.44, "c9b184"))
	a.append(_b(35.71, 3.74, -7.49, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(-16.13, 6.63, 26.43, 0.5, 1.71, 1.03, "d6bf8f"))
	a.append(_b(-12.82, 3.46, -1.15, 0.86, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-22.38, 7.16, 2.02, 0.99, 0.5, 2.88, "b8a171"))
	a.append(_b(26.17, 3.21, -15.15, 2.96, 0.5, 0.79, "c9b184"))
	a.append(_b(16.77, 4.94, -6.91, 0.5, 0.67, 1.73, "d6bf8f"))
	a.append(_b(20.1, 4.94, -6.91, 0.5, 0.67, 1.73, "d6bf8f"))
	a.append(_b(18.1, 6.52, -6.91, 0.67, 0.5, 1.73, "b8a171"))
	a.append(_b(18.76, 6.52, -6.91, 0.67, 0.5, 1.73, "b8a171"))
	a.append(_b(35.71, 4.61, 23.04, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(17.86, 4.68, 23.04, 1.15, 1.01, 0.5, "d6bf8f"))
	a.append(_b(15.12, 4.9, 12.1, 2.02, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-33.7, 8.35, 46.8, 0.5, 0.58, 2.02, "d6bf8f"))
	a.append(_b(-28.51, 8.35, 46.8, 0.5, 0.58, 2.02, "d6bf8f"))
	a.append(_b(-11.52, 4.32, 1.87, 0.5, 0.58, 2.02, "d6bf8f"))
	a.append(_b(-24.48, 4.32, 24.91, 0.5, 0.58, 2.02, "d6bf8f"))
	a.append(_b(-25.49, 4.32, 23.9, 2.02, 0.58, 0.5, "d6bf8f"))
	a.append(_b(35.14, 0.58, -15.55, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(35.14, 0.58, -17.86, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(20.74, 6.05, -26.06, 0.5, 0.58, 2.02, "d6bf8f"))
	a.append(_b(-29.95, 6.05, -11.95, 0.5, 0.58, 2.02, "d6bf8f"))
	a.append(_b(-21.74, 10.08, -46.66, 2.02, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-0.96, 0.9, 8.43, 1.53, 0.5, 1.42, "c9b184"))
	a.append(_b(-8.06, 2.5, 25.34, 0.5, 1.06, 1.15, "d6bf8f"))
	a.append(_b(-8.06, 2.35, 24.19, 0.5, 1.06, 1.15, "d6bf8f"))
	a.append(_b(-9.79, 2.88, 24.19, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(17.71, 8.35, 1.3, 0.5, 0.58, 1.44, "d6bf8f"))
	a.append(_b(-17.49, 3.21, 19.97, 1.39, 0.5, 1.53, "c9b184"))
	a.append(_b(-15.92, 3.21, 18.04, 1.39, 0.5, 1.53, "c9b184"))
	a.append(_b(17.47, 3.21, -14.19, 1.53, 0.5, 1.39, "c9b184"))
	a.append(_b(0.96, 0.9, 10, 1.53, 0.5, 1.39, "c9b184"))
	a.append(_b(-13.54, 4.18, 25.2, 0.5, 0.85, 1.44, "d6bf8f"))
	a.append(_b(38.45, 8.35, -14.4, 2.02, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-15.41, 3.21, 17.14, 1.44, 0.5, 0.86, "c9b184"))
	a.append(_b(5.47, 3.82, -31.1, 2.88, 0.72, 0.5, "d6bf8f"))
	a.append(_b(-19.15, 5.51, -23.47, 1.44, 0.5, 1.44, "c9b184"))
	a.append(_b(-25.2, 3.78, 30.96, 1.44, 0.5, 1.44, "c9b184"))
	a.append(_b(-27.36, 4.32, 0.58, 1.73, 0.58, 0.5, "d6bf8f"))
	a.append(_b(34.85, 9.5, 35.14, 1.73, 0.58, 0.5, "d6bf8f"))
	a.append(_b(25.63, 5.47, 22.46, 0.5, 0.58, 1.73, "d6bf8f"))
	a.append(_b(25.34, 5.47, 22.18, 0.5, 0.58, 1.73, "d6bf8f"))
	a.append(_b(2.88, 4.32, 20.45, 0.5, 0.58, 1.73, "d6bf8f"))
	a.append(_b(15.26, 5.47, 5.18, 1.73, 0.58, 0.5, "d6bf8f"))
	a.append(_b(16.99, 3.74, 1.73, 1.73, 0.58, 0.5, "d6bf8f"))
	a.append(_b(2.3, 3.17, 5.47, 0.5, 0.58, 1.73, "d6bf8f"))
	a.append(_b(10.66, 6.05, 5.18, 1.73, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-23.9, 7.2, 32.83, 1.73, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-29.38, 6.05, 37.73, 0.5, 0.58, 1.73, "d6bf8f"))
	a.append(_b(-27.94, 6.05, 36.29, 1.73, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-23.9, 7.2, 31.68, 1.73, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-2.3, 6.05, 14.11, 0.5, 0.58, 1.73, "d6bf8f"))
	a.append(_b(-8.64, 2.35, 23.62, 1.15, 1.06, 0.5, "d6bf8f"))
	a.append(_b(-11.23, 6.05, 16.7, 1.73, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-25.63, 4.9, 23.62, 1.73, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-31.39, 6.62, 5.18, 1.73, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-27.22, 3.21, 12.67, 1.44, 0.5, 1.15, "c9b184"))
	a.append(_b(29.95, 3.02, -7.49, 0.5, 0.86, 2.3, "d6bf8f"))
	a.append(_b(35.14, 4.46, -14.4, 1.15, 0.86, 0.5, "d6bf8f"))
	a.append(_b(35.71, 3.74, -13.54, 0.5, 0.58, 1.73, "d6bf8f"))
	a.append(_b(35.14, 0.9, -15.98, 1.15, 0.5, 0.86, "c9b184"))
	a.append(_b(33.7, 9.5, -14.4, 1.73, 0.58, 0.5, "d6bf8f"))
	a.append(_b(29.95, 3.74, -13.54, 0.5, 0.58, 1.73, "d6bf8f"))
	a.append(_b(29.38, 3.74, -13.54, 0.5, 0.58, 1.73, "d6bf8f"))
	a.append(_b(16.56, 8.35, 0, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(16.13, 3.74, -1.44, 0.5, 0.58, 1.73, "d6bf8f"))
	a.append(_b(20.74, 5.47, -8.64, 0.5, 0.58, 1.73, "d6bf8f"))
	a.append(_b(2.02, 4.03, -14.83, 0.5, 1.15, 0.86, "d6bf8f"))
	a.append(_b(1.58, 5.18, -15.55, 0.86, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-2.3, 5.18, -23.18, 0.5, 1.15, 0.86, "d6bf8f"))
	a.append(_b(-1.73, 4.36, -23.18, 1.15, 0.5, 0.86, "c9b184"))
	a.append(_b(-19.87, 5.47, -22.46, 1.73, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-31.1, 10.66, -9.5, 0.5, 0.58, 1.73, "d6bf8f"))
	a.append(_b(-32.54, 10.66, -28.22, 1.73, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-33.41, 9.79, -38.59, 0.5, 1.15, 1.15, "d6bf8f"))
	a.append(_b(-9.94, 7.24, -32.32, 1.44, 0.67, 0.5, "d6bf8f"))
	a.append(_b(-9.94, 7.24, -35.65, 1.44, 0.67, 0.5, "d6bf8f"))
	a.append(_b(-9.94, 8.83, -33.65, 1.44, 0.5, 0.67, "b8a171"))
	a.append(_b(-9.94, 8.83, -34.32, 1.44, 0.5, 0.67, "b8a171"))
	a.append(_b(-17.28, 3.74, 23.9, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(-9.79, 2.94, 25.34, 1.15, 1.03, 0.5, "d6bf8f"))
	a.append(_b(0.33, 4.22, 9.13, 0.67, 0.5, 1.55, "b8a171"))
	a.append(_b(-9.22, 6.05, -36.86, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(18.1, 6.52, -15.07, 0.67, 0.5, 1.53, "b8a171"))
	a.append(_b(18.76, 6.52, -14.88, 0.67, 0.5, 1.53, "b8a171"))
	a.append(_b(-16.61, 6.52, 19.34, 1.53, 0.5, 0.67, "b8a171"))
	a.append(_b(-16.8, 6.52, 18.67, 1.53, 0.5, 0.67, "b8a171"))
	a.append(_b(24.77, 9.5, 29.95, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(36.29, 9.5, 21.89, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(36.29, 9.5, 11.52, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(17.28, 3.74, 1.15, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(17.86, 3.74, 1.15, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(5.18, 6.05, 4.61, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(36.29, 9.5, -1.15, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(28.22, 9.5, -14.98, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(16.7, 3.74, 0, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(5.18, 6.05, -10.37, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(14.4, 6.05, -14.98, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(8.64, 6.05, -16.13, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(0.58, 6.05, -16.13, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(0.58, 6.05, -28.8, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(8.64, 6.05, -28.8, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(5.18, 6.05, -36.86, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(-4.03, 6.05, -10.37, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(-4.03, 6.05, -16.13, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(1.73, 1.73, 8.76, 0.5, 1.15, 0.81, "d6bf8f"))
	a.append(_b(-0.33, 4.22, 9.32, 0.67, 0.5, 1.51, "b8a171"))
	a.append(_b(-16.66, 6.93, 29.09, 0.92, 1.26, 0.5, "d6bf8f"))
	a.append(_b(-16.7, 7.17, 26.95, 0.86, 0.5, 1.41, "c9b184"))
	a.append(_b(24.19, 3.74, -14.76, 0.5, 0.58, 1.59, "d6bf8f"))
	a.append(_b(-24.48, 4.32, 30.74, 0.5, 0.58, 1.58, "d6bf8f"))
	a.append(_b(-16.24, 4.03, 20.74, 0.79, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-17.17, 4.03, 17.28, 0.79, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-1.73, 1.73, 8.75, 0.5, 1.15, 0.79, "d6bf8f"))
	a.append(_b(20.16, 4.03, -14.51, 0.5, 1.15, 0.79, "d6bf8f"))
	a.append(_b(16.7, 4.03, -15.44, 0.5, 1.15, 0.79, "d6bf8f"))
	a.append(_b(-13.43, 4.61, 16.7, 0.78, 2.3, 0.5, "d6bf8f"))
	a.append(_b(1.73, 1.73, 9.69, 0.5, 1.15, 0.77, "d6bf8f"))
	a.append(_b(-17.18, 4.03, 20.74, 0.77, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-16.23, 4.03, 17.28, 0.77, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-1.73, 1.73, 9.69, 0.5, 1.15, 0.77, "d6bf8f"))
	a.append(_b(20.16, 4.03, -15.45, 0.5, 1.15, 0.77, "d6bf8f"))
	a.append(_b(16.7, 4.03, -14.5, 0.5, 1.15, 0.77, "d6bf8f"))
	a.append(_b(19.58, 3.21, -5.57, 2.3, 0.5, 1.54, "c9b184"))
	a.append(_b(-16.56, 6.77, 28.44, 0.5, 1.58, 1.3, "d6bf8f"))
	a.append(_b(18.43, 3.82, 22.46, 0.5, 0.72, 1.15, "d6bf8f"))
	a.append(_b(-8.64, 2.57, 25.92, 1.15, 0.91, 0.5, "d6bf8f"))
	a.append(_b(-31.54, 8.35, 31.97, 1.44, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-31.54, 8.35, 26.78, 1.44, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-24.19, 3.74, 30.67, 0.5, 0.58, 1.44, "d6bf8f"))
	a.append(_b(-24.19, 4.32, 30.67, 0.5, 0.58, 1.44, "d6bf8f"))
	a.append(_b(-10.37, 3.06, 24.77, 0.5, 0.79, 1.15, "d6bf8f"))
	a.append(_b(-25.78, 7.2, 12.1, 1.44, 0.58, 0.5, "d6bf8f"))
	a.append(_b(24.19, 3.74, -7.92, 0.5, 0.58, 1.44, "d6bf8f"))
	a.append(_b(9.94, 6.05, -11.52, 1.44, 0.58, 0.5, "d6bf8f"))
	a.append(_b(9.94, 9.5, -11.52, 1.44, 0.58, 0.5, "d6bf8f"))
	a.append(_b(20.74, 6.05, -16.27, 0.5, 0.58, 1.44, "d6bf8f"))
	a.append(_b(-18.43, 6.05, -23.47, 0.5, 0.58, 1.44, "d6bf8f"))
	a.append(_b(-9.94, 6.05, -35.71, 1.44, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-9.94, 6.62, -35.71, 1.44, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-9.94, 6.05, -32.26, 1.44, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-9.94, 6.62, -32.26, 1.44, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-25.06, 6.05, -26.93, 0.5, 0.58, 1.44, "d6bf8f"))
	a.append(_b(-22.46, 3.21, 9.72, 1.15, 0.5, 1.58, "c9b184"))
	a.append(_b(-16.7, 6.44, 28.44, 1.01, 0.5, 1.3, "b8a171"))
	a.append(_b(-17.14, 6.05, -24.77, 1.44, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-13.68, 3.6, -1.58, 0.86, 0.86, 0.5, "d6bf8f"))
	a.append(_b(30.1, 7.78, 3.46, 0.86, 1.73, 0.5, "d6bf8f"))
	a.append(_b(3.02, 7.78, 19.3, 1.44, 0.58, 0.5, "d6bf8f"))
	a.append(_b(3.02, 7.78, 24.48, 1.44, 0.58, 0.5, "d6bf8f"))
	a.append(_b(3.02, 7.78, 15.84, 1.44, 0.58, 0.5, "d6bf8f"))
	a.append(_b(8.06, 8.35, 9.07, 0.5, 1.73, 0.86, "d6bf8f"))
	a.append(_b(3.02, 7.78, 9.79, 1.44, 0.58, 0.5, "d6bf8f"))
	a.append(_b(3.02, 7.78, 10.66, 1.44, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-31.82, 7.81, 26.35, 0.86, 0.5, 0.86, "c9b184"))
	a.append(_b(-28.66, 6.77, 36.29, 0.86, 0.86, 0.5, "d6bf8f"))
	a.append(_b(-28.66, 6.95, 36.72, 0.86, 0.5, 0.86, "c9b184"))
	a.append(_b(-29.09, 6.77, 36.72, 0.5, 0.86, 0.86, "d6bf8f"))
	a.append(_b(-29.66, 5.33, 31.25, 0.5, 0.86, 0.86, "d6bf8f"))
	a.append(_b(-29.66, 4.46, 31.25, 0.5, 0.86, 0.86, "d6bf8f"))
	a.append(_b(-30.1, 4.46, 31.68, 0.86, 0.86, 0.5, "d6bf8f"))
	a.append(_b(-30.1, 5.33, 31.68, 0.86, 0.86, 0.5, "d6bf8f"))
	a.append(_b(-30.1, 4.46, 30.82, 0.86, 0.86, 0.5, "d6bf8f"))
	a.append(_b(-30.1, 5.33, 30.82, 0.86, 0.86, 0.5, "d6bf8f"))
	a.append(_b(-13.82, 3.89, 17.14, 0.5, 0.86, 0.86, "d6bf8f"))
	a.append(_b(-14.26, 3.89, 17.57, 0.86, 0.86, 0.5, "d6bf8f"))
	a.append(_b(-14.26, 4.07, 17.14, 0.86, 0.5, 0.86, "c9b184"))
	a.append(_b(-14.69, 3.89, 17.14, 0.5, 0.86, 0.86, "d6bf8f"))
	a.append(_b(-2.74, 8.93, 5.18, 0.86, 1.73, 0.5, "d6bf8f"))
	a.append(_b(-30.38, 3.21, 18.14, 0.86, 0.5, 1.73, "c9b184"))
	a.append(_b(37.44, 4.36, -9.65, 1.73, 0.5, 0.86, "c9b184"))
	a.append(_b(13.1, 6.66, -27.07, 0.86, 0.5, 1.73, "c9b184"))
	a.append(_b(-2.74, 8.93, -6.34, 0.86, 1.73, 0.5, "d6bf8f"))
	a.append(_b(-25.78, 9.54, -6.77, 0.86, 0.5, 0.86, "c9b184"))
	a.append(_b(-18.14, 5.04, 27.22, 0.5, 0.86, 0.86, "d6bf8f"))
	a.append(_b(-17.71, 5.04, 26.78, 0.86, 0.86, 0.5, "d6bf8f"))
	a.append(_b(-17.71, 4.86, 27.22, 0.86, 0.5, 0.86, "b8a171"))
	a.append(_b(-17.71, 5.04, 27.65, 0.86, 0.86, 0.5, "d6bf8f"))
	a.append(_b(-17.28, 5.04, 27.22, 0.5, 0.86, 0.86, "d6bf8f"))
	a.append(_b(-17.71, 5.22, 27.22, 0.86, 0.5, 0.86, "c9b184"))
	a.append(_b(4.18, 7.81, 29.47, 0.86, 0.5, 0.95, "c9b184"))
	a.append(_b(-14.4, 5.47, 26.63, 0.5, 1.04, 1.02, "d6bf8f"))
	a.append(_b(24.62, 5.47, 29.81, 0.5, 0.58, 0.86, "d6bf8f"))
	a.append(_b(36.29, 3.64, 21.89, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(-24.62, 3.74, 11.66, 0.5, 0.58, 0.86, "d6bf8f"))
	a.append(_b(-24.62, 7.2, 11.66, 0.5, 0.58, 0.86, "d6bf8f"))
	a.append(_b(23.76, 3.74, -6.77, 0.5, 0.58, 0.86, "d6bf8f"))
	a.append(_b(4.03, 4.36, -38.02, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(24.19, 3.74, -13.28, 0.5, 0.58, 1.22, "d6bf8f"))
	a.append(_b(2.88, 3.4, 20.68, 0.5, 1.04, 1.04, "d6bf8f"))
	a.append(_b(36.29, 3.64, 11.52, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(4.18, 8.64, 29.84, 0.86, 1.14, 0.5, "d6bf8f"))
	a.append(_b(35.71, 9.5, 34.56, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(29.95, 4.9, 27.07, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(29.95, 3.74, 14.4, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(16.13, 7.78, 15.84, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(2.88, 6.91, 19.3, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(2.88, 6.91, 24.48, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(2.88, 6.91, 15.84, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(3.46, 4.32, 21.31, 1.15, 0.58, 0.5, "d6bf8f"))
	a.append(_b(11.52, 9.5, 12.67, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(11.52, 5.47, 12.67, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(16.13, 3.74, 1.15, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(2.88, 6.91, 10.66, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(2.88, 6.91, 9.79, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(6.34, 3.21, 5.76, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(4.03, 3.21, 3.46, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(-31.1, 7.2, 38.02, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(-30.53, 6.05, 36.86, 1.15, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-35.71, 8.35, 31.39, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(-21.89, 3.74, 9.22, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(-17.86, 3.74, 13.25, 1.15, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-2.3, 1.44, 13.82, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(-2.3, 6.05, 8.06, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(-30.53, 4.9, 23.9, 1.15, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-29.38, 4.32, 23.9, 1.15, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-30.53, 3.21, 16.13, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(-23.04, 4.32, 4.61, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(35.71, 9.5, 0, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(38.59, 4.36, -3.46, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(37.44, 4.36, -2.3, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(35.14, 3.74, -14.4, 1.15, 0.58, 0.5, "d6bf8f"))
	a.append(_b(27.65, 8.93, -16.13, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(27.65, 3.74, -16.13, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(27.65, 9.5, -16.13, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(15.55, 6.05, -15.55, 1.15, 0.58, 0.5, "d6bf8f"))
	a.append(_b(0.58, 3.21, -16.13, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(14.11, 3.21, -25.63, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(15.55, 6.05, -27.07, 1.15, 0.58, 0.5, "d6bf8f"))
	a.append(_b(7.49, 3.21, -29.95, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(4.61, 6.05, -38.02, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(-3.46, 6.05, -9.22, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(-2.88, 6.05, -8.64, 1.15, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-2.3, 6.05, 0, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(-20.74, 4.32, -2.3, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(-2.88, 6.05, -17.86, 1.15, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-4.03, 7.74, -16.13, 1.15, 0.5, 1.15, "b8a171"))
	a.append(_b(-3.46, 6.05, -17.28, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(-19.58, 3.21, -18.43, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(-28.8, 6.05, -8.64, 1.15, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-30.53, 10.66, -8.64, 1.15, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-2.88, 8.93, -28.8, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(-1.15, 6.05, -38.59, 2.3, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-14.11, 10.08, -40.9, 1.15, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-20.74, 10.08, -47.23, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(-25.06, 6.62, -25.63, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(-23.33, 10.08, -40.9, 1.15, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-17.08, 7.07, 27.08, 0.5, 1.43, 1.14, "d6bf8f"))
	a.append(_b(-36.52, 8.26, 22.18, 0.69, 0.5, 1.74, "c9b184"))
	a.append(_b(-10.37, 6.05, -37.15, 0.5, 0.58, 1.73, "d6bf8f"))
	a.append(_b(-33.41, 6.05, -37.15, 0.5, 0.58, 1.73, "d6bf8f"))
	a.append(_b(-12.82, 4.32, -1.15, 0.86, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-12.1, 4.32, -0.43, 0.5, 0.58, 0.86, "d6bf8f"))
	a.append(_b(-16.52, 7.03, 27.06, 0.5, 1.38, 1.09, "d6bf8f"))
	a.append(_b(1.66, 2.64, 8.79, 0.5, 0.67, 0.87, "d6bf8f"))
	a.append(_b(-16.27, 4.94, 20.67, 0.85, 0.67, 0.5, "d6bf8f"))
	a.append(_b(-17.14, 4.94, 17.34, 0.85, 0.67, 0.5, "d6bf8f"))
	a.append(_b(16.77, 4.94, -15.41, 0.5, 0.67, 0.85, "d6bf8f"))
	a.append(_b(20.1, 4.94, -14.54, 0.5, 0.67, 0.85, "d6bf8f"))
	a.append(_b(-1.66, 2.64, 9.66, 0.5, 0.67, 0.83, "d6bf8f"))
	a.append(_b(30.28, 2.74, -19.58, 0.67, 1.42, 0.5, "d6bf8f"))
	a.append(_b(30.66, 3.12, -19.58, 1.42, 0.67, 0.5, "d6bf8f"))
	a.append(_b(34.23, 2.74, -19.58, 0.67, 1.42, 0.5, "d6bf8f"))
	a.append(_b(33.85, 3.12, -19.58, 1.42, 0.67, 0.5, "d6bf8f"))
	a.append(_b(-13.68, 4.32, -1.58, 0.86, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-21.53, 5.51, 10.51, 0.72, 0.5, 1.44, "c9b184"))
	a.append(_b(-22.25, 5.51, 10.51, 0.72, 0.5, 1.44, "c9b184"))
	a.append(_b(-1.66, 2.64, 8.75, 0.5, 0.67, 0.79, "d6bf8f"))
	a.append(_b(-17.16, 6.57, 28.5, 0.5, 1.19, 1.17, "d6bf8f"))
	a.append(_b(-17.18, 4.94, 20.67, 0.77, 0.67, 0.5, "d6bf8f"))
	a.append(_b(-16.23, 4.94, 17.34, 0.77, 0.67, 0.5, "d6bf8f"))
	a.append(_b(16.77, 4.94, -14.5, 0.5, 0.67, 0.77, "d6bf8f"))
	a.append(_b(20.1, 4.94, -15.45, 0.5, 0.67, 0.77, "d6bf8f"))
	a.append(_b(1.66, 2.64, 9.69, 0.5, 0.67, 0.77, "d6bf8f"))
	a.append(_b(29.23, 5.47, 30.24, 0.86, 0.58, 0.5, "d6bf8f"))
	a.append(_b(25.49, 5.47, 30.24, 0.86, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-7.78, 1.44, 16.7, 1.73, 0.58, 0.5, "d6bf8f"))
	a.append(_b(7.63, 6.05, -15.55, 0.86, 0.58, 0.5, "d6bf8f"))
	a.append(_b(1.58, 6.05, -15.55, 0.86, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-14.54, 3.74, -1.73, 0.86, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-26.21, 10.66, -7.92, 0.5, 0.58, 0.86, "d6bf8f"))
	a.append(_b(-22.32, 6.05, -22.75, 0.86, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-7.57, 2.78, 28.39, 0.85, 1.35, 0.5, "d6bf8f"))
	a.append(_b(35.71, 3.17, -7.87, 0.5, 0.58, 1.54, "d6bf8f"))
	a.append(_b(-15.8, 6.83, 29.07, 0.66, 1.32, 0.5, "d6bf8f"))
	a.append(_b(-17.93, 7.81, 31.03, 1.87, 0.5, 1.87, "c9b184"))
	a.append(_b(28.22, 8.35, 16.85, 0.5, 0.58, 0.86, "d6bf8f"))
	a.append(_b(28.22, 8.35, 1.58, 0.5, 0.58, 0.86, "d6bf8f"))
	a.append(_b(-9.22, 9.5, -38.45, 0.5, 0.58, 0.86, "d6bf8f"))
	a.append(_b(-30.25, 3.21, 12.85, 0.94, 0.5, 0.79, "c9b184"))
	a.append(_b(30.12, 8.35, 14.98, 0.81, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-16.56, 9.16, 33.26, 0.86, 0.5, 0.86, "c9b184"))
	a.append(_b(-16.13, 6.04, 27.82, 0.5, 0.59, 1.49, "d6bf8f"))
	a.append(_b(-11.95, 5.83, -25.78, 0.86, 0.5, 0.86, "c9b184"))
	a.append(_b(-17.28, 7.2, 27, 0.5, 0.58, 1.3, "d6bf8f"))
	a.append(_b(-16.13, 7.2, 27, 0.5, 0.58, 1.3, "d6bf8f"))
	a.append(_b(-30.1, 5.51, 31.25, 0.86, 0.5, 0.86, "c9b184"))
	a.append(_b(-30.1, 5.51, 31.25, 0.86, 0.5, 0.86, "c9b184"))
	a.append(_b(23.76, 3.21, -6.77, 0.86, 0.5, 0.86, "c9b184"))
	a.append(_b(9.94, 3.21, -24.62, 0.86, 0.5, 0.86, "c9b184"))
	a.append(_b(-16.7, 3.21, 19.01, 1.33, 0.5, 0.76, "c9b184"))
	a.append(_b(-17.71, 7.81, 31.08, 1.44, 0.5, 1.2, "c9b184"))
	a.append(_b(-17.28, 7.2, 28.22, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(-16.13, 7.2, 28.22, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(33.45, 8.39, 34.85, 1.06, 0.5, 0.5, "d6bf8f"))
	a.append(_b(31.06, 8.39, 34.85, 1.06, 0.5, 0.5, "d6bf8f"))
	a.append(_b(16.7, 3.78, 17.23, 0.5, 0.5, 1.06, "d6bf8f"))
	a.append(_b(16.7, 3.78, 20.78, 0.5, 0.5, 1.06, "d6bf8f"))
	a.append(_b(16.13, 3.78, 20.78, 0.5, 0.5, 1.06, "d6bf8f"))
	a.append(_b(16.13, 3.78, 17.23, 0.5, 0.5, 1.06, "d6bf8f"))
	a.append(_b(2.3, 3.78, 16.08, 0.5, 0.5, 1.06, "d6bf8f"))
	a.append(_b(2.3, 3.78, 20.78, 0.5, 0.5, 1.06, "d6bf8f"))
	a.append(_b(2.88, 3.78, 16.08, 0.5, 0.5, 1.06, "d6bf8f"))
	a.append(_b(1.2, 3.78, 10.08, 1.06, 0.5, 0.5, "d6bf8f"))
	a.append(_b(1.2, 3.78, 8.35, 1.06, 0.5, 0.5, "d6bf8f"))
	a.append(_b(-21.27, 6.08, 33.12, 1.06, 0.5, 0.5, "d6bf8f"))
	a.append(_b(-21.27, 6.08, 31.39, 1.06, 0.5, 0.5, "d6bf8f"))
	a.append(_b(-23.66, 6.08, 33.12, 1.06, 0.5, 0.5, "d6bf8f"))
	a.append(_b(-23.66, 6.08, 31.39, 1.06, 0.5, 0.5, "d6bf8f"))
	a.append(_b(-17.57, 6.08, 17.81, 0.5, 0.5, 1.06, "d6bf8f"))
	a.append(_b(-17.57, 6.08, 20.2, 0.5, 0.5, 1.06, "d6bf8f"))
	a.append(_b(-15.84, 6.08, 17.81, 0.5, 0.5, 1.06, "d6bf8f"))
	a.append(_b(-15.84, 6.08, 20.2, 0.5, 0.5, 1.06, "d6bf8f"))
	a.append(_b(-1.2, 3.78, 8.35, 1.06, 0.5, 0.5, "d6bf8f"))
	a.append(_b(-1.2, 3.78, 10.08, 1.06, 0.5, 0.5, "d6bf8f"))
	a.append(_b(-30.82, 6.08, 20.2, 0.5, 0.5, 1.06, "d6bf8f"))
	a.append(_b(-30.82, 6.08, 17.81, 0.5, 0.5, 1.06, "d6bf8f"))
	a.append(_b(35.18, 3.2, -14.4, 1.06, 0.5, 0.5, "d6bf8f"))
	a.append(_b(35.18, 3.2, -14.98, 1.06, 0.5, 0.5, "d6bf8f"))
	a.append(_b(30.48, 3.2, -14.98, 1.06, 0.5, 0.5, "d6bf8f"))
	a.append(_b(30.48, 3.2, -14.4, 1.06, 0.5, 0.5, "d6bf8f"))
	a.append(_b(17.23, 6.08, -6.05, 1.06, 0.5, 0.5, "d6bf8f"))
	a.append(_b(19.63, 6.08, -6.05, 1.06, 0.5, 0.5, "d6bf8f"))
	a.append(_b(17.23, 6.08, -7.78, 1.06, 0.5, 0.5, "d6bf8f"))
	a.append(_b(19.63, 6.08, -7.78, 1.06, 0.5, 0.5, "d6bf8f"))
	a.append(_b(17.23, 6.08, -15.84, 1.06, 0.5, 0.5, "d6bf8f"))
	a.append(_b(19.63, 6.08, -15.84, 1.06, 0.5, 0.5, "d6bf8f"))
	a.append(_b(19.63, 6.08, -14.11, 1.06, 0.5, 0.5, "d6bf8f"))
	a.append(_b(17.23, 6.08, -14.11, 1.06, 0.5, 0.5, "d6bf8f"))
	a.append(_b(13.54, 6.08, -35.18, 0.5, 0.5, 1.06, "d6bf8f"))
	a.append(_b(13.54, 6.08, -32.79, 0.5, 0.5, 1.06, "d6bf8f"))
	a.append(_b(19.63, 6.08, -26.78, 1.06, 0.5, 0.5, "d6bf8f"))
	a.append(_b(17.23, 6.08, -26.78, 1.06, 0.5, 0.5, "d6bf8f"))
	a.append(_b(-6.62, 6.08, -14.44, 0.5, 0.5, 1.06, "d6bf8f"))
	a.append(_b(-6.62, 6.08, -12.05, 0.5, 0.5, 1.06, "d6bf8f"))
	a.append(_b(-18.72, 6.08, -12.05, 0.5, 0.5, 1.06, "d6bf8f"))
	a.append(_b(-18.72, 6.08, -14.44, 0.5, 0.5, 1.06, "d6bf8f"))
	a.append(_b(-9.22, 8.39, -35.18, 0.5, 0.5, 1.06, "d6bf8f"))
	a.append(_b(-9.22, 8.39, -32.79, 0.5, 0.5, 1.06, "d6bf8f"))
	a.append(_b(-10.66, 8.39, -32.79, 0.5, 0.5, 1.06, "d6bf8f"))
	a.append(_b(-10.66, 8.39, -35.18, 0.5, 0.5, 1.06, "d6bf8f"))
	a.append(_b(-33.12, 8.39, -35.18, 0.5, 0.5, 1.06, "d6bf8f"))
	a.append(_b(-33.12, 8.39, -32.79, 0.5, 0.5, 1.06, "d6bf8f"))
	a.append(_b(-14.84, 5.77, 27.27, 0.71, 0.5, 0.75, "b8a171"))
	a.append(_b(-16.13, 4.73, 26.69, 0.5, 0.82, 0.71, "d6bf8f"))
	a.append(_b(-7.3, 5.47, 28.32, 0.77, 0.58, 0.5, "d6bf8f"))
	return a


func _map_mirage() -> Array:
	var a := []
	a.append(_b(-4.61, 8.39, 2.16, 1.73, 0.5, 1.58, "c9b184"))
	a.append(_b(-1.44, 8.39, 4.54, 4.61, 0.5, 2.3, "c9b184"))
	a.append(_b(18.58, 8.39, 23.11, 0.86, 0.5, 1.44, "c9b184"))
	a.append(_b(14.18, 8.39, -2.95, 1.3, 0.5, 4.32, "c9b184"))
	a.append(_b(20.74, 8.39, 14.76, 1.15, 0.5, 2.3, "c9b184"))
	a.append(_b(22.54, 8.39, 19.87, 1.01, 0.5, 7.92, "c9b184"))
	a.append(_b(-16.85, 8.39, -41.62, 6.34, 0.5, 7.06, "c9b184"))
	a.append(_b(1.94, 8.39, 0.72, 3.89, 0.5, 3.89, "c9b184"))
	a.append(_b(1.37, 8.39, 1.3, 3.31, 0.5, 3.31, "c9b184"))
	a.append(_b(28.51, 8.39, 19.58, 1.15, 0.5, 2.74, "c9b184"))
	a.append(_b(2.74, 8.25, 3.06, 2.3, 0.5, 2.52, "c9b184"))
	a.append(_b(9.79, 10.66, 17.21, 5.18, 0.58, 0.5, "d6bf8f"))
	a.append(_b(31.75, 10.26, 13.03, 2.16, 0.5, 3.46, "c9b184"))
	a.append(_b(23.54, 10.26, -3.17, 1.01, 0.5, 1.01, "c9b184"))
	a.append(_b(33.84, 10.26, 13.61, 5.47, 0.5, 4.61, "c9b184"))
	a.append(_b(22.32, 10.26, -8.14, 3.46, 0.5, 2.02, "c9b184"))
	a.append(_b(-15.12, 10.26, 33.91, 4.32, 0.5, 5.18, "c9b184"))
	a.append(_b(0.85, 3.35, -26.59, 2.7, 0.5, 6.16, "cfc6b4"))
	a.append(_b(7.49, 3.35, -9.36, 6.34, 0.5, 5.04, "cfc6b4"))
	a.append(_b(4.18, 3.35, -27.7, 4.61, 0.5, 8.39, "cfc6b4"))
	a.append(_b(19.51, 3.35, -11.09, 0.72, 0.5, 4.46, "cfc6b4"))
	a.append(_b(21.6, 3.35, -13.68, 4.9, 0.5, 0.72, "cfc6b4"))
	a.append(_b(15.62, 3.35, -24.8, 6.19, 0.5, 3.1, "cfc6b4"))
	a.append(_b(15.62, 3.35, -26.68, 6.19, 0.5, 0.65, "cfc6b4"))
	a.append(_b(9.25, 3.35, -28.62, 7.56, 0.5, 4.54, "cfc6b4"))
	a.append(_b(4.36, 3.35, -26.84, 3.53, 0.5, 6.08, "cfc6b4"))
	a.append(_b(8.35, 3.35, -12.24, 4.61, 0.5, 0.72, "cfc6b4"))
	a.append(_b(21.1, 3.35, -20.38, 4.75, 0.5, 5.18, "cfc6b4"))
	a.append(_b(20.16, 3.35, -15.91, 2.88, 0.5, 3.74, "cfc6b4"))
	a.append(_b(22.82, 3.35, -14.47, 2.45, 0.5, 0.86, "cfc6b4"))
	a.append(_b(18.36, 3.35, -9.76, 1.58, 0.5, 1.8, "cfc6b4"))
	a.append(_b(-6.34, 3.35, 19.66, 1.15, 0.5, 3.46, "cfc6b4"))
	a.append(_b(-6.34, 3.35, 24.55, 1.15, 0.5, 3.46, "cfc6b4"))
	a.append(_b(3.6, 3.35, -9.68, 1.44, 0.5, 3.53, "cfc6b4"))
	a.append(_b(1.01, 3.35, -27.36, 1.73, 0.5, 5.76, "cfc6b4"))
	a.append(_b(-17.28, 6.21, 6.26, 0.5, 0.54, 3.74, "d6bf8f"))
	a.append(_b(-17.28, 9.65, 33.26, 0.5, 1.44, 3.02, "d6bf8f"))
	a.append(_b(-22.46, 8.64, 16.7, 0.5, 2.88, 2.45, "d6bf8f"))
	a.append(_b(-22.46, 9.72, 18.29, 0.5, 5.04, 0.72, "d6bf8f"))
	a.append(_b(-22.46, 6.8, 16.7, 0.5, 0.5, 1.58, "d6bf8f"))
	a.append(_b(-7.16, 5.58, -28.3, 1.37, 0.5, 2.02, "c9b184"))
	a.append(_b(20.97, 5.58, -20.52, 2.63, 0.5, 4.03, "9a7b52"))
	a.append(_b(22.18, 5.58, -0.2, 1.22, 0.5, 1.19, "c9b184"))
	a.append(_b(5, 5.58, -29.33, 1.16, 0.5, 1.16, "9a7b52"))
	a.append(_b(0, 8.53, -10.84, 2.3, 0.5, 1.22, "c9b184"))
	a.append(_b(29.09, 8.53, 18, 2.3, 0.5, 5.04, "c9b184"))
	a.append(_b(28.51, 8.53, 19.58, 1.15, 0.5, 2.74, "c9b184"))
	a.append(_b(-48.96, 8.53, -9.58, 5.76, 0.5, 5.76, "c9b184"))
	a.append(_b(-32.18, 8.53, 25.92, 9.07, 0.5, 7.92, "c9b184"))
	a.append(_b(-34.78, 8.53, 46.08, 6.19, 0.5, 5.04, "c9b184"))
	a.append(_b(-15.77, 5.51, 29.95, 2.74, 0.5, 3.6, "c9b184"))
	a.append(_b(41.76, 5.51, -30.24, 1.15, 0.5, 1.3, "cfc6b4"))
	a.append(_b(-7.16, 5.51, -28.3, 1.37, 0.5, 2.02, "c9b184"))
	a.append(_b(-45.86, 5.8, -5.54, 0.72, 0.5, 1.73, "c9b184"))
	a.append(_b(41.54, 5.8, 29.81, 0.79, 0.5, 0.79, "c9b184"))
	a.append(_b(28.19, 5.8, 17.28, 0.65, 0.5, 1.87, "c9b184"))
	a.append(_b(-14.4, 8.35, 29.74, 0.5, 0.58, 1.73, "93a8be"))
	a.append(_b(-14.4, 7.2, 31.39, 0.5, 2.88, 1.3, "93a8be"))
	a.append(_b(-14.4, 4.68, -8.86, 0.5, 2.16, 4.03, "d6bf8f"))
	a.append(_b(-32.18, 8.68, 25.92, 9.07, 0.5, 7.92, "c9b184"))
	a.append(_b(-34.78, 8.68, 46.08, 6.19, 0.5, 5.04, "c9b184"))
	a.append(_b(52.92, 8.68, 29.02, 0.72, 0.5, 6.91, "c9b184"))
	a.append(_b(38.09, 7.38, 23.33, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(28.51, 7.38, 22.97, 2.3, 0.5, 2.02, "c9b184"))
	a.append(_b(38.16, 7.06, 23.11, 0.5, 2.3, 1.73, "d6bf8f"))
	a.append(_b(30.1, 8.06, 23.9, 0.72, 0.58, 0.5, "8f989e"))
	a.append(_b(27.94, 3.31, 14.99, 0.5, 0.61, 2.12, "b0826b"))
	a.append(_b(27.94, 8.35, 17.28, 0.5, 0.58, 1.73, "d6bf8f"))
	a.append(_b(3.53, 1.48, 5.33, 1.3, 0.5, 2.16, "c9b184"))
	a.append(_b(4.39, 8.03, 2.52, 1.01, 3.24, 0.5, "c99b82"))
	a.append(_b(5.4, 6.95, 2.52, 1.01, 1.08, 0.5, "c99b82"))
	a.append(_b(6.19, 10.08, 2.52, 0.86, 0.58, 0.5, "d6bf8f"))
	a.append(_b(12.1, 8.93, 1.8, 1.73, 0.58, 0.5, "d6bf8f"))
	a.append(_b(10.37, 8.24, 1.8, 3.17, 0.5, 0.5, "d6bf8f"))
	a.append(_b(24.05, 8.57, -13.75, 0.5, 0.72, 2.3, "d6bf8f"))
	a.append(_b(21.64, 5.23, -17.78, 1.35, 3.26, 0.5, "8f6f48"))
	a.append(_b(-0.52, 3.06, -26.37, 2.56, 0.5, 5.72, "cfc6b4"))
	a.append(_b(-9.58, 3.06, -23.98, 3.6, 0.5, 6.91, "c9b184"))
	a.append(_b(23.62, 3.46, 13, 0.5, 0.72, 1.94, "d6bf8f"))
	a.append(_b(37.22, 8.1, 23.11, 3.6, 0.5, 1.73, "c9b184"))
	a.append(_b(-8.78, 8.1, -43.42, 7.78, 0.5, 4.32, "c9b184"))
	a.append(_b(-1.15, 5.65, 37.62, 6.34, 0.5, 1.22, "c9b184"))
	a.append(_b(-5.18, 5.65, 38.09, 1.73, 0.5, 2.59, "c9b184"))
	a.append(_b(33.98, 5.65, 22.75, 2.88, 0.5, 1.87, "c9b184"))
	a.append(_b(22.18, 5.65, -0.2, 1.22, 0.5, 1.19, "c9b184"))
	a.append(_b(20.77, 5.65, -17.23, 1.51, 0.5, 1.26, "9a7b52"))
	a.append(_b(21.04, 5.65, -19.15, 3.13, 0.5, 1.15, "9a7b52"))
	a.append(_b(22.95, 5.65, -18.2, 1.04, 0.5, 0.68, "9a7b52"))
	a.append(_b(20.95, 5.65, -18.2, 2.74, 0.5, 0.68, "9a7b52"))
	a.append(_b(12.1, 5.65, -12.02, 2.45, 0.5, 2.16, "cfc6b4"))
	a.append(_b(4.99, 5.65, -29.26, 1.35, 0.5, 1.47, "9a7b52"))
	a.append(_b(20.43, 5.65, -22.63, 1.33, 0.5, 0.68, "9a7b52"))
	a.append(_b(-16.51, 5.65, 8.86, 1.55, 0.5, 1.44, "c9b184"))
	a.append(_b(-16.49, 5.65, 6.26, 1.51, 0.5, 3.74, "c9b184"))
	a.append(_b(21.79, 5.65, -20.2, 3.23, 0.5, 1.45, "9a7b52"))
	a.append(_b(20.83, 5.65, -21.64, 2.98, 0.5, 1.52, "9a7b52"))
	a.append(_b(-2.02, 9.43, -21.67, 1.15, 2.45, 0.5, "93a8be"))
	a.append(_b(-0.29, 10.22, -21.67, 2.3, 0.86, 0.5, "93a8be"))
	a.append(_b(11.81, 7.81, 34.06, 1.15, 0.5, 2.3, "c9b184"))
	a.append(_b(-18.44, 7.81, -32.98, 0.95, 0.5, 1.21, "c9b184"))
	a.append(_b(-17.22, 7.81, -34.46, 1.09, 0.5, 0.7, "c9b184"))
	a.append(_b(-15.08, 7.81, -33.29, 1.55, 0.5, 1.17, "c9b184"))
	a.append(_b(-17.05, 7.81, -29.91, 1.59, 0.5, 1.13, "c9b184"))
	a.append(_b(-19.11, 7.81, -31.15, 0.91, 0.5, 0.88, "c9b184"))
	a.append(_b(-13.77, 2.05, -20.52, 5.08, 2.09, 0.5, "b0826b"))
	a.append(_b(-42.12, 6.55, -20.52, 5.04, 5.62, 0.5, "d6bf8f"))
	a.append(_b(34.56, 7.2, -22.25, 1.08, 2.02, 0.5, "d6bf8f"))
	a.append(_b(31.25, 7.2, -22.25, 1.08, 2.02, 0.5, "d6bf8f"))
	a.append(_b(27.94, 7.2, -22.25, 1.08, 2.02, 0.5, "d6bf8f"))
	a.append(_b(36.29, 12.4, -22.25, 1.73, 0.54, 0.5, "c9c3b4"))
	a.append(_b(26.64, 12.4, -22.25, 1.73, 0.54, 0.5, "c9c3b4"))
	a.append(_b(41.54, 5.94, 29.81, 0.86, 0.5, 0.86, "c9b184"))
	a.append(_b(28.19, 5.94, 17.28, 0.65, 0.5, 1.87, "c9b184"))
	a.append(_b(-19.58, 5.94, -13.32, 4.03, 0.5, 1.73, "c9b184"))
	a.append(_b(-19.58, 5.94, -10.44, 4.03, 0.5, 1.73, "c9b184"))
	a.append(_b(-19.73, 5.94, -11.88, 2.59, 0.5, 1.15, "c9b184"))
	a.append(_b(23.62, 5.94, 25.49, 1.15, 0.5, 1.3, "c9b184"))
	a.append(_b(0.47, 5.94, -10.98, 0.94, 0.5, 0.94, "c9b184"))
	a.append(_b(38.3, 10.39, -17.93, 2.88, 0.54, 0.5, "c9c3b4"))
	a.append(_b(-1.21, 2.92, -26.26, 2.48, 0.5, 5.51, "cfc6b4"))
	a.append(_b(50.11, 2.92, 28.08, 1.73, 0.5, 2.74, "cfc6b4"))
	a.append(_b(-10.01, 2.02, -3.24, 1.01, 2.3, 0.5, "b0826b"))
	a.append(_b(-4.63, 2.2, -25.72, 2.12, 0.5, 4.43, "cfc6b4"))
	a.append(_b(-27.47, 2.2, -8.06, 5.54, 0.5, 0.72, "c9b184"))
	a.append(_b(43.7, 2.2, 21.89, 2.74, 0.5, 0.72, "cfc6b4"))
	a.append(_b(-10.01, 2.99, -4.18, 1.01, 0.5, 1.87, "c9b184"))
	a.append(_b(21.6, 4.72, -0.25, 0.5, 2.23, 1.08, "b8b3a6"))
	a.append(_b(0.16, 3.21, -26.48, 2.63, 0.5, 5.94, "cfc6b4"))
	a.append(_b(9.09, 3.21, -13.68, 6.08, 0.5, 0.72, "cfc6b4"))
	a.append(_b(21.6, 3.21, -11.45, 4.9, 0.5, 5.18, "cfc6b4"))
	a.append(_b(5.54, 3.21, -25.89, 2.45, 0.5, 4.1, "cfc6b4"))
	a.append(_b(7.27, 3.71, 17.64, 0.5, 0.5, 4.32, "b0826b"))
	a.append(_b(-22.82, 6.23, 16.7, 1.01, 0.5, 1.58, "c9b184"))
	a.append(_b(-2.3, 6.34, -6.84, 1.15, 2.3, 0.5, "b0826b"))
	a.append(_b(3.82, 1.62, 5.18, 1.3, 0.5, 2.16, "c9b184"))
	a.append(_b(-6.16, 1.62, -15.84, 1.08, 0.5, 2.16, "cfc6b4"))
	a.append(_b(23.61, 1.62, 24.19, 1.13, 0.5, 4.75, "c9b184"))
	a.append(_b(7.2, 9.43, 14.54, 0.5, 1.58, 1.3, "93a8be"))
	a.append(_b(7.2, 10.66, 21.6, 0.5, 0.58, 1.3, "d6bf8f"))
	a.append(_b(7.2, 9.5, 21.64, 0.5, 1.73, 0.65, "d6bf8f"))
	a.append(_b(7.2, 10.66, 19.66, 0.5, 0.58, 1.44, "d6bf8f"))
	a.append(_b(28.8, 2.99, 28.44, 0.5, 2.09, 0.86, "d6bf8f"))
	a.append(_b(28.8, 9.07, 32.47, 0.5, 2.3, 2.3, "d6bf8f"))
	a.append(_b(34.56, 7.96, -22.82, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(31.25, 7.96, -22.82, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(27.94, 7.96, -22.82, 1.15, 0.5, 1.15, "c9b184"))
	a.append(_b(28.51, 7.53, 22.97, 2.3, 0.5, 2.02, "c9b184"))
	a.append(_b(29.09, 7.53, 22.54, 2.88, 0.5, 2.88, "c9b184"))
	a.append(_b(-36.86, 7.53, 41.47, 2.88, 0.5, 4.18, "c9b184"))
	a.append(_b(24.19, 12.38, 24.77, 0.5, 0.58, 0.72, "d6bf8f"))
	a.append(_b(24.19, 10.94, 24.77, 0.5, 2.3, 0.72, "d6bf8f"))
	a.append(_b(24.19, 11.54, 25.56, 0.5, 0.83, 0.86, "d6bf8f"))
	a.append(_b(24.19, 2.75, 18.5, 0.5, 1.76, 1.15, "b0826b"))
	a.append(_b(23.62, 5.62, 25.42, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-4.75, 8.39, 26.21, 2.02, 0.5, 0.5, "d6bf8f"))
	a.append(_b(-22.9, 11.23, 17.86, 0.86, 2.02, 0.5, "d6bf8f"))
	a.append(_b(32.9, 6.09, -18.72, 2.16, 0.5, 0.72, "c9b184"))
	a.append(_b(29.59, 6.09, -18.72, 2.16, 0.5, 0.72, "c9b184"))
	a.append(_b(-33.19, 6.09, 26.64, 10.22, 0.5, 9.07, "c9b184"))
	a.append(_b(5.26, 6.09, 2.12, 2.59, 0.5, 0.65, "c9b184"))
	a.append(_b(23.18, 6.09, 21.6, 2.3, 0.5, 4.46, "c9b184"))
	a.append(_b(30.96, 3.93, 27.72, 4.32, 0.5, 2.3, "c9b184"))
	a.append(_b(-7.34, 3.93, -32.48, 0.86, 0.5, 6.49, "cfc6b4"))
	a.append(_b(-11.52, 3.93, -33.26, 7.49, 0.5, 8.21, "cfc6b4"))
	a.append(_b(-11.77, 3.93, -28.3, 7.41, 0.5, 1.73, "cfc6b4"))
	a.append(_b(31.5, 3.93, -4.28, 2.52, 0.5, 1.37, "c9b184"))
	a.append(_b(23.65, 3.93, 21.02, 1.22, 0.5, 1.58, "9a7b52"))
	a.append(_b(11.99, 10.58, 29.88, 0.65, 1.87, 0.5, "8f6f48"))
	a.append(_b(28.21, 8.21, 29.74, 1.76, 0.58, 0.5, "d6bf8f"))
	a.append(_b(27.79, 5.46, 32.18, 1.15, 2.32, 0.5, "d6bf8f"))
	a.append(_b(11.81, 8.75, 33.12, 0.5, 1.37, 1.01, "c99b82"))
	a.append(_b(11.81, 9.79, 33.98, 0.5, 3.46, 0.72, "c99b82"))
	a.append(_b(17.86, 12.38, 24.73, 0.5, 0.58, 1.22, "d6bf8f"))
	a.append(_b(17.86, 12.38, 27.4, 0.5, 0.58, 2.09, "d6bf8f"))
	a.append(_b(9.88, 7.89, 28.73, 3.85, 0.5, 2.02, "c9b184"))
	a.append(_b(11.77, 4.82, -9.52, 0.5, 2.16, 2.7, "d6bf8f"))
	a.append(_b(23.08, 14.15, -22.1, 1.37, 0.5, 1.87, "c9b184"))
	a.append(_b(27.07, 14.15, -14.83, 5.18, 0.5, 1.3, "c9b184"))
	a.append(_b(39.24, 11.85, 7.92, 2.45, 0.5, 1.3, "c9b184"))
	a.append(_b(33.07, 11.85, 4.57, 1.84, 0.5, 3.53, "c9b184"))
	a.append(_b(36.29, 11.85, 5.69, 8.06, 0.5, 5.47, "c9b184"))
	a.append(_b(23.54, 11.85, 25.2, 1.01, 0.5, 1.58, "c9b184"))
	a.append(_b(48.82, 11.85, 38.95, 5.47, 0.5, 5.47, "c9b184"))
	a.append(_b(33.12, 11.85, 7.42, 3.46, 0.5, 2.16, "c9b184"))
	a.append(_b(7.92, 10.12, 12.17, 2.02, 0.5, 3.46, "c9b184"))
	a.append(_b(9.22, 10.12, 12.82, 4.03, 0.5, 4.75, "c9b184"))
	a.append(_b(19.37, 10.12, 18.43, 2.16, 0.5, 2.16, "c9b184"))
	a.append(_b(32.76, 10.12, 30.46, 3.6, 0.5, 1.73, "c9b184"))
	a.append(_b(34.97, 10.12, 30.96, 0.83, 0.5, 2.16, "c9b184"))
	a.append(_b(30.1, 10.12, 32.47, 3.17, 0.5, 2.3, "c9b184"))
	a.append(_b(33.12, 10.12, 31.75, 2.88, 0.5, 3.74, "c9b184"))
	a.append(_b(20.16, 10.12, 12.02, 6.34, 0.5, 3.17, "c9b184"))
	a.append(_b(-23.9, 10.12, 38.16, 6.05, 0.5, 4.75, "c9b184"))
	a.append(_b(22.32, 10.12, -8.14, 3.46, 0.5, 2.02, "c9b184"))
	a.append(_b(31.75, 10.12, 13.03, 2.16, 0.5, 3.46, "c9b184"))
	a.append(_b(16.85, 11.3, -7.99, 0.5, 0.72, 1.44, "d6bf8f"))
	a.append(_b(-1.73, 10.41, -13.46, 2.16, 0.5, 1.87, "c9b184"))
	a.append(_b(-2.23, 10.41, -18.22, 1.58, 0.5, 2.3, "c9b184"))
	a.append(_b(1.94, 10.41, -21.24, 2.16, 0.5, 0.86, "c9b184"))
	a.append(_b(5.11, 17.61, -49.39, 1.87, 0.5, 7.63, "c9b184"))
	a.append(_b(30.53, 17.61, -27.94, 8.64, 0.5, 0.86, "c9b184"))
	a.append(_b(9.22, 17.61, -29.16, 6.05, 0.5, 3.31, "c9b184"))
	a.append(_b(38.81, 6.37, -0.86, 2.16, 0.5, 1.87, "cfc6b4"))
	a.append(_b(27.79, 6.37, 30.96, 1.15, 0.5, 2.45, "c9b184"))
	a.append(_b(6.05, 5.22, -22.46, 0.5, 3.1, 1.58, "b0826b"))
	a.append(_b(6.05, 5.22, -13.1, 0.5, 3.1, 1.58, "b0826b"))
	a.append(_b(6.05, 4.9, 23.83, 0.5, 0.58, 2.88, "8f6f48"))
	a.append(_b(15.74, 7.09, -27.4, 5.81, 6.98, 0.5, "d6bf8f"))
	a.append(_b(33.12, 11.99, 7.42, 3.46, 0.5, 2.16, "c9b184"))
	a.append(_b(-36.65, 11.99, 41.54, 3.31, 0.5, 4.32, "c9b184"))
	a.append(_b(-22.61, 11.99, 15.19, 0.86, 0.5, 0.86, "c9b184"))
	a.append(_b(-27.94, 11.99, 18.29, 2.88, 0.5, 0.72, "c9b184"))
	a.append(_b(-8.06, 13, 10.73, 1.73, 0.5, 1.73, "c9b184"))
	a.append(_b(23.08, 15.59, -16.34, 2.52, 0.5, 2.45, "c9b184"))
	a.append(_b(23.33, 8.82, 12.89, 0.5, 2.52, 1.44, "93a8be"))
	a.append(_b(23.33, 7.24, 14.76, 0.5, 0.5, 1.3, "93a8be"))
	a.append(_b(-14.11, 2.81, -15.05, 4.61, 1.15, 0.5, "b0826b"))
	a.append(_b(31.39, 11.56, -2.23, 3.17, 0.5, 3.17, "c9b184"))
	a.append(_b(0.68, 11.56, 2.05, 4.25, 0.5, 4.25, "c9b184"))
	a.append(_b(-12.31, 11.56, 29.09, 1.3, 0.5, 3.02, "c9b184"))
	a.append(_b(15.41, 4.36, 29.23, 3.17, 0.5, 1.87, "c9b184"))
	a.append(_b(35.42, 6.91, 22.9, 0.5, 2.02, 1.01, "8f6f48"))
	a.append(_b(35.42, 3.82, 21.17, 0.5, 4.18, 1.3, "d6bf8f"))
	a.append(_b(35.57, 5.33, -9.14, 0.5, 1.15, 2.74, "d6bf8f"))
	a.append(_b(48.1, 4.75, 31.32, 0.5, 0.86, 2.3, "d6bf8f"))
	a.append(_b(13.03, 11.41, 43.27, 3.6, 0.5, 1.44, "c9b184"))
	a.append(_b(9.79, 11.41, 28.73, 4.03, 0.5, 2.02, "c9b184"))
	a.append(_b(9.79, 11.41, 28.73, 4.03, 0.5, 2.02, "c9b184"))
	a.append(_b(46.33, 5.44, 9.43, 0.79, 3.38, 0.5, "d6bf8f"))
	a.append(_b(39.38, 7.02, 13.61, 1.01, 0.5, 4.61, "c9b184"))
	a.append(_b(-4.57, 6.05, 1.37, 1.66, 4.9, 0.5, "93a8be"))
	a.append(_b(1.98, 6.88, 2.41, 1.37, 0.5, 1.22, "c9b184"))
	a.append(_b(1.4, 6.88, 3.13, 1.08, 0.5, 1.22, "c9b184"))
	a.append(_b(11.3, 3.49, -7.51, 1.01, 0.5, 1.33, "cfc6b4"))
	a.append(_b(-16.42, 3.49, 20.95, 6.05, 0.5, 6.62, "cfc6b4"))
	a.append(_b(-27, 3.49, 25.7, 1.01, 0.5, 1.15, "c9b184"))
	a.append(_b(5, 3.49, -29.33, 1.16, 0.5, 1.16, "9a7b52"))
	a.append(_b(45.94, 4.21, -0.38, 0.5, 0.94, 4.21, "d6bf8f"))
	a.append(_b(45.94, 5.44, 8.71, 0.5, 3.38, 1.44, "d6bf8f"))
	a.append(_b(45.94, 4.21, 5.89, 0.5, 0.94, 4.21, "d6bf8f"))
	a.append(_b(-0.58, 8.62, 17.78, 0.72, 1.91, 0.5, "d6bf8f"))
	a.append(_b(-0.58, 4.86, 17.78, 3.31, 2.66, 0.5, "b0826b"))
	a.append(_b(4.5, 0.45, 17.78, 0.94, 0.61, 0.5, "8f6f48"))
	a.append(_b(-9.94, 11.7, 30.53, 6.05, 0.5, 5.04, "c9b184"))
	a.append(_b(0.68, 11.7, 2.05, 4.25, 0.5, 4.25, "c9b184"))
	a.append(_b(-12.31, 11.7, 29.09, 1.3, 0.5, 3.02, "c9b184"))
	a.append(_b(23.72, 11.7, 23.94, 1.37, 0.5, 0.94, "c9b184"))
	a.append(_b(-23.51, 12.67, 18.5, 1.8, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-25.63, 12.67, 18.5, 1.15, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-22.46, 9.5, 10.87, 1.73, 0.58, 0.5, "b0826b"))
	a.append(_b(29.2, 6.05, 15.48, 1.22, 5.18, 0.5, "d6bf8f"))
	a.append(_b(30.53, 14.58, -27.76, 8.64, 0.5, 0.79, "c9b184"))
	a.append(_b(-22.9, 4.03, 17.93, 0.86, 0.86, 0.5, "d6bf8f"))
	a.append(_b(-22.9, 5.76, 17.93, 0.86, 2.59, 0.5, "d6bf8f"))
	a.append(_b(41.54, 3.6, 25.85, 0.65, 3.46, 0.5, "b0826b"))
	a.append(_b(3.38, 10.33, -31.9, 3.02, 0.5, 1.58, "c9b184"))
	a.append(_b(8.69, 10.33, -28.76, 6.37, 0.5, 3.67, "c9b184"))
	a.append(_b(8.93, 7.16, -29.23, 6.05, 7.13, 0.5, "b0826b"))
	a.append(_b(-9.22, 9.25, 10.73, 4.03, 0.5, 1.73, "c9b184"))
	a.append(_b(30.02, 10.98, 21.67, 5.33, 0.5, 4.9, "c9b184"))
	a.append(_b(-36.18, 10.98, 35.35, 4.25, 0.5, 8.06, "c9b184"))
	a.append(_b(27.65, 10.98, 47.09, 3.74, 0.5, 7.63, "c9b184"))
	a.append(_b(34.56, 7.27, -25.99, 1.08, 2.16, 0.5, "d6bf8f"))
	a.append(_b(23.62, 3.39, 18.23, 1.01, 0.5, 1.55, "c9b184"))
	a.append(_b(-15.77, 3.39, 14.94, 3.31, 0.5, 1.66, "cfc6b4"))
	a.append(_b(36.76, 3.1, 28.87, 4.25, 2.45, 0.5, "b0826b"))
	a.append(_b(26.21, 3.71, 28.87, 2.3, 3.67, 0.5, "b0826b"))
	a.append(_b(-21.6, 9.5, 9.72, 0.5, 0.58, 2.3, "b0826b"))
	a.append(_b(-33.98, 4.21, 32.47, 1.73, 0.5, 4.61, "cfc6b4"))
	a.append(_b(-26.39, 4.21, 36.32, 1.51, 0.5, 1.51, "cfc6b4"))
	a.append(_b(15.41, 4.21, 29.52, 3.17, 0.5, 1.87, "c9b184"))
	a.append(_b(20.16, 3.24, 7.13, 1.58, 0.72, 0.5, "d6bf8f"))
	a.append(_b(-15.7, 6.21, 6.98, 0.5, 0.54, 5.18, "d6bf8f"))
	a.append(_b(15.41, 4.93, 28.08, 3.17, 0.5, 1.87, "c9b184"))
	a.append(_b(14.4, 4.93, 10.98, 0.72, 0.5, 0.65, "c9b184"))
	a.append(_b(15.62, 4.93, 10.98, 0.72, 0.5, 0.65, "c9b184"))
	a.append(_b(23.62, 5.62, 25.56, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(23.61, 4.7, 23.11, 1.13, 0.5, 2.59, "c9b184"))
	a.append(_b(4.16, 4.47, -28.15, 1.67, 0.5, 1.3, "9a7b52"))
	a.append(_b(-27.43, 3.78, 26.06, 1.3, 0.5, 1.3, "c9b184"))
	a.append(_b(7.78, 9.18, 1.22, 2.3, 1.08, 0.5, "d6bf8f"))
	a.append(_b(3.24, 1.33, 5.47, 1.3, 0.5, 2.16, "c9b184"))
	a.append(_b(23.04, 11.59, 28.3, 0.5, 0.72, 1.3, "d6bf8f"))
	a.append(_b(23.04, 11.59, 30.89, 0.5, 0.72, 1.3, "d6bf8f"))
	a.append(_b(23.04, 8.42, 30.89, 0.5, 1.01, 1.3, "d6bf8f"))
	a.append(_b(23.04, 3.41, 24.19, 0.5, 3.08, 4.75, "b0826b"))
	a.append(_b(36.14, 4.28, -1.94, 1.44, 0.65, 0.5, "b0826b"))
	a.append(_b(35.28, 7.42, -1.94, 4.9, 1.58, 0.5, "d6bf8f"))
	a.append(_b(38.59, 5.62, -1.94, 1.73, 2.02, 0.5, "b0826b"))
	a.append(_b(38.16, 3.24, -1.94, 2.59, 2.74, 0.5, "b0826b"))
	a.append(_b(34.42, 3.24, -1.94, 2.02, 2.74, 0.5, "b0826b"))
	a.append(_b(1.44, 9.65, -17.06, 1.15, 2.02, 0.5, "93a8be"))
	a.append(_b(-0.29, 10.22, -17.06, 2.3, 0.86, 0.5, "93a8be"))
	a.append(_b(35.14, 9.54, 9.86, 5.76, 0.5, 2.88, "c9b184"))
	a.append(_b(38.84, 9.54, 9.45, 1.66, 0.5, 3.71, "c9b184"))
	a.append(_b(40, 9.54, 7.85, 0.65, 0.5, 1.15, "c9b184"))
	a.append(_b(-2.3, 5.37, -38.09, 8.64, 0.5, 5.18, "cfc6b4"))
	a.append(_b(-16.92, 5.37, -17.93, 1.01, 0.5, 3.46, "c9b184"))
	a.append(_b(52.81, 8.97, 33.08, 0.94, 0.5, 1.22, "c9b184"))
	a.append(_b(39.74, 8.97, 19.73, 1.44, 0.5, 2.16, "c9b184"))
	a.append(_b(-9.22, 9.07, 11.59, 4.03, 0.86, 0.5, "d6bf8f"))
	a.append(_b(-17.57, 8.93, 11.59, 1.15, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-15.98, 8.93, 11.59, 0.86, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-14.54, 8.93, 11.59, 0.86, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-12.96, 8.93, 11.59, 1.15, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-11.81, 9.07, 11.59, 1.15, 0.86, 0.5, "d6bf8f"))
	a.append(_b(-5.47, 6.12, -20.66, 0.5, 1.3, 1.15, "93a8be"))
	a.append(_b(-5.47, 6.12, -18.79, 0.5, 1.3, 2.59, "93a8be"))
	a.append(_b(-3.74, 8.93, -1.12, 0.5, 0.58, 4.97, "d6bf8f"))
	a.append(_b(-3.74, 9.22, -4.36, 0.5, 1.15, 1.51, "d6bf8f"))
	a.append(_b(-3.74, 8.93, -4.36, 0.5, 0.58, 1.51, "93a8be"))
	a.append(_b(-5.83, 9.5, -5.11, 0.72, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-10.01, 2.02, -5.11, 1.01, 2.3, 0.5, "b0826b"))
	a.append(_b(-4.68, 9.5, -11.45, 3.31, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-21.02, 6.55, -11.88, 0.5, 0.72, 1.15, "d6bf8f"))
	a.append(_b(-12.96, 8.39, 29.95, 0.5, 0.5, 3.6, "d6bf8f"))
	a.append(_b(-12.82, 6.19, 18.11, 0.5, 0.58, 2.09, "b0826b"))
	a.append(_b(-12.82, 4.75, 18.11, 0.5, 2.3, 2.09, "b0826b"))
	a.append(_b(-12.82, 4.75, 23.8, 0.5, 2.3, 2.09, "b0826b"))
	a.append(_b(-12.82, 6.19, 23.8, 0.5, 0.58, 2.09, "b0826b"))
	a.append(_b(-6.91, 3.96, -40.34, 0.5, 6.19, 0.68, "b0826b"))
	a.append(_b(-6.91, 4.9, -32.36, 0.5, 1.44, 6.26, "b0826b"))
	a.append(_b(-1.73, 8.05, 23.98, 0.5, 0.9, 1.01, "d6bf8f"))
	a.append(_b(-1.3, 10.69, 29.3, 0.86, 0.5, 1.73, "c9b184"))
	a.append(_b(9.5, 10.69, 41.69, 3.46, 0.5, 4.61, "c9b184"))
	a.append(_b(14.69, 10.69, -7.99, 5.47, 0.5, 5.47, "c9b184"))
	a.append(_b(0.47, 10.69, 23.83, 4.25, 0.5, 1.44, "c9b184"))
	a.append(_b(12.53, 10.69, 40.75, 2.59, 0.5, 3.6, "c9b184"))
	a.append(_b(1.98, 10.69, 0.76, 3.96, 0.5, 3.96, "c9b184"))
	a.append(_b(30.06, 10.69, 21.67, 5.11, 0.5, 4.75, "c9b184"))
	a.append(_b(-1.58, 5.76, 23.98, 0.5, 0.72, 1.01, "8f6f48"))
	a.append(_b(-2.02, 10.55, -19.37, 1.15, 0.5, 4.61, "c9b184"))
	a.append(_b(-2.23, 10.55, -18.22, 1.58, 0.5, 2.3, "c9b184"))
	a.append(_b(1.94, 10.55, -21.24, 2.16, 0.5, 0.86, "c9b184"))
	a.append(_b(1.73, 10.55, -19.37, 1.73, 0.5, 4.61, "c9b184"))
	a.append(_b(12.53, 10.55, 39.82, 2.59, 0.5, 1.73, "c9b184"))
	a.append(_b(-2.7, 5.47, 35.21, 3.24, 0.58, 0.5, "8f989e"))
	a.append(_b(41.54, 5.87, 29.81, 0.86, 0.5, 0.86, "c9b184"))
	a.append(_b(3.24, 5.71, -24.5, 1.52, 0.5, 0.73, "9a7b52"))
	a.append(_b(13.54, 8.93, -0.36, 0.5, 0.58, 0.86, "d6bf8f"))
	a.append(_b(43.56, 1.77, 28.08, 3.31, 0.5, 2.74, "cfc6b4"))
	a.append(_b(23.72, 1.77, 21.02, 1.08, 0.5, 1.3, "cfc6b4"))
	a.append(_b(-5.33, 7.06, -44.06, 0.5, 2.59, 2.45, "c99b82"))
	a.append(_b(-5.33, 3.24, -18.79, 0.5, 2.45, 2.3, "d6bf8f"))
	a.append(_b(20.23, 3.28, -10.73, 0.72, 0.5, 3.74, "cfc6b4"))
	a.append(_b(21.96, 3.28, -12.96, 4.18, 0.5, 0.72, "cfc6b4"))
	a.append(_b(4.84, 3.28, -26.19, 3.2, 0.5, 5.44, "cfc6b4"))
	a.append(_b(8.53, 3.28, -12.96, 4.97, 0.5, 0.72, "cfc6b4"))
	a.append(_b(34.63, 3.17, 28.8, 3.02, 2.02, 0.5, "d6bf8f"))
	a.append(_b(48.96, 3.6, 26.71, 7.49, 3.46, 0.5, "b0826b"))
	a.append(_b(22.25, 12.38, 26.71, 3.6, 0.58, 0.5, "d6bf8f"))
	a.append(_b(23.54, 4.9, 26.71, 1.01, 6.05, 0.5, "d6bf8f"))
	a.append(_b(17.42, 4.75, 26.71, 0.86, 1.15, 0.5, "b0826b"))
	a.append(_b(15.41, 4.79, 28.37, 3.17, 0.5, 1.87, "c9b184"))
	a.append(_b(23.62, 4.79, 25.49, 1.15, 0.5, 1.3, "c9b184"))
	a.append(_b(43.49, 4.79, 26.35, 2.3, 0.5, 0.72, "c9b184"))
	a.append(_b(13, 4.86, 30.67, 1.51, 0.5, 3.89, "c9b184"))
	a.append(_b(14.4, 4.86, 10.98, 0.72, 0.5, 0.65, "c9b184"))
	a.append(_b(15.62, 4.86, 10.98, 0.72, 0.5, 0.65, "c9b184"))
	a.append(_b(10.48, 10.66, 22.39, 0.79, 0.58, 0.5, "d6bf8f"))
	a.append(_b(20.23, 10.66, 22.39, 0.72, 0.58, 0.5, "d6bf8f"))
	a.append(_b(18.72, 10.64, 22.39, 1.15, 0.54, 0.5, "d6bf8f"))
	a.append(_b(16.99, 10.66, 22.39, 1.15, 0.58, 0.5, "d6bf8f"))
	a.append(_b(13.82, 10.66, 22.39, 4.03, 0.58, 0.5, "d6bf8f"))
	a.append(_b(8.35, 10.66, 22.39, 2.3, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-6.34, 9.5, -5.69, 0.5, 0.58, 0.86, "d6bf8f"))
	a.append(_b(-6.34, 9.5, -7.49, 0.5, 0.58, 1.01, "d6bf8f"))
	a.append(_b(-6.34, 9.5, -9.65, 0.5, 0.58, 1.58, "d6bf8f"))
	a.append(_b(2.88, 8.24, -7.38, 0.5, 5.69, 1.08, "d6bf8f"))
	a.append(_b(-18.72, 7.24, 36.72, 4.61, 0.5, 1.01, "c9b184"))
	a.append(_b(-0.65, 7.24, 23.04, 1.01, 0.5, 1.01, "c9b184"))
	a.append(_b(-22.46, 9.5, 8.57, 1.73, 0.58, 0.5, "b0826b"))
	a.append(_b(15.12, 6.98, -0.79, 3.17, 0.72, 0.5, "d6bf8f"))
	a.append(_b(30.31, 8.86, -0.79, 1.01, 2.16, 0.5, "d6bf8f"))
	a.append(_b(32.18, 8.86, -0.79, 1.01, 2.16, 0.5, "d6bf8f"))
	a.append(_b(31.39, 10.8, -0.79, 2.59, 1.44, 0.5, "d6bf8f"))
	a.append(_b(26.5, 9.61, -0.79, 2.16, 0.65, 0.5, "d6bf8f"))
	a.append(_b(39.31, 4.61, 12.38, 0.5, 2.02, 1.3, "c99b82"))
	a.append(_b(39.31, 9.09, -24.91, 0.5, 0.54, 2.45, "c9c3b4"))
	a.append(_b(40.03, 7.78, 19.15, 0.5, 1.44, 0.72, "d6bf8f"))
	a.append(_b(40.03, 8.86, 19.73, 0.5, 0.72, 1.87, "d6bf8f"))
	a.append(_b(40.03, 8.57, 9.04, 0.5, 2.16, 1.22, "d6bf8f"))
	a.append(_b(40.03, 9.32, 10.15, 0.5, 0.65, 1.01, "d6bf8f"))
	a.append(_b(40.03, 8.57, 10.96, 0.5, 2.16, 0.61, "d6bf8f"))
	a.append(_b(-4.61, 9.5, -11.59, 3.46, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-6.48, 9.5, -5.76, 0.5, 0.58, 0.72, "d6bf8f"))
	a.append(_b(-6.48, 9.5, -7.49, 0.5, 0.58, 1.01, "d6bf8f"))
	a.append(_b(-6.48, 9.5, -9.65, 0.5, 0.58, 1.58, "d6bf8f"))
	a.append(_b(3.89, 3.71, 8.82, 0.5, 0.5, 2.09, "d6bf8f"))
	a.append(_b(3.89, 7.63, -8.86, 0.5, 0.58, 1.73, "d6bf8f"))
	a.append(_b(3.89, 8.03, 2.16, 0.5, 3.24, 0.72, "c99b82"))
	a.append(_b(20.16, 3.24, 7.06, 1.58, 0.72, 0.5, "d6bf8f"))
	a.append(_b(3.38, 5.08, -30.82, 3.02, 0.5, 1.15, "c9b184"))
	a.append(_b(17.42, 5.08, 28.22, 0.86, 0.5, 3.02, "c9b184"))
	a.append(_b(41.54, 5.08, 27.63, 0.79, 0.5, 3.64, "c9b184"))
	a.append(_b(35.14, 7.2, -22.82, 0.5, 2.02, 1.08, "d6bf8f"))
	a.append(_b(35.14, 6.8, -28.15, 0.5, 3.24, 1.73, "b0826b"))
	a.append(_b(35.14, 7.27, -26.37, 0.5, 2.16, 0.68, "d6bf8f"))
	a.append(_b(35.14, 7.63, 21.67, 0.5, 3.46, 1.01, "b0826b"))
	a.append(_b(36.07, 5.65, -21.74, 0.5, 0.5, 0.86, "d6bf8f"))
	a.append(_b(40.03, 4.14, 28.73, 2.3, 0.5, 0.86, "c9b184"))
	a.append(_b(2.59, 9.65, -19.8, 0.5, 2.02, 2.02, "93a8be"))
	a.append(_b(2.59, 10.37, -18.22, 0.5, 0.58, 1.15, "93a8be"))
	a.append(_b(2.59, 9.07, -13.57, 0.5, 0.58, 1.22, "d6bf8f"))
	a.append(_b(37.3, 9.09, -23.54, 3.74, 0.54, 0.5, "c9c3b4"))
	a.append(_b(26.35, 9.09, -23.54, 1.44, 0.54, 0.5, "c9c3b4"))
	a.append(_b(31.25, 9.09, -23.54, 4.9, 0.54, 0.5, "c9c3b4"))
	a.append(_b(6.48, 10.08, -2.3, 0.5, 0.58, 3.89, "d6bf8f"))
	a.append(_b(6.01, 5.36, -4.1, 0.79, 2.38, 0.5, "d6bf8f"))
	a.append(_b(6.05, 3.89, -4.1, 0.86, 0.58, 0.5, "b0826b"))
	a.append(_b(-13.39, 6.19, 18.4, 0.5, 0.58, 1.51, "b0826b"))
	a.append(_b(-13.39, 4.82, 18.4, 0.5, 2.16, 1.51, "b0826b"))
	a.append(_b(-13.39, 4.82, 23.51, 0.5, 2.16, 1.51, "b0826b"))
	a.append(_b(-13.39, 6.19, 23.51, 0.5, 0.58, 1.51, "b0826b"))
	a.append(_b(-14, 5.11, 24.26, 1.22, 2.74, 0.5, "b0826b"))
	a.append(_b(-18.83, 5.11, 24.26, 1.22, 2.74, 0.5, "b0826b"))
	a.append(_b(-16.25, 7.45, -34.04, 1.21, 0.5, 0.95, "c9b184"))
	a.append(_b(-18.27, 7.45, -30.55, 1.21, 0.5, 0.95, "c9b184"))
	a.append(_b(30.24, 7.27, -6.77, 0.5, 1.87, 4.75, "d6bf8f"))
	a.append(_b(-10.66, 2.81, -9.5, 0.5, 1.15, 8.78, "b0826b"))
	a.append(_b(-11.81, 6.21, 5.54, 0.5, 0.54, 4.03, "d6bf8f"))
	a.append(_b(-11.23, 2.81, -14.47, 0.5, 1.15, 1.15, "b0826b"))
	a.append(_b(-16.42, 4.93, -17.93, 0.5, 1.22, 3.46, "b0826b"))
	a.append(_b(-16.42, 6.55, 0.43, 0.5, 1.87, 5.04, "b0826b"))
	a.append(_b(32.18, 7.34, -27, 0.72, 2.02, 0.5, "d6bf8f"))
	a.append(_b(30.31, 7.34, -27, 0.72, 2.02, 0.5, "d6bf8f"))
	a.append(_b(20.2, 5.69, -22.63, 0.86, 0.5, 0.68, "9a7b52"))
	a.append(_b(21.79, 5.69, -20.2, 3.23, 0.5, 1.45, "9a7b52"))
	a.append(_b(20.83, 5.69, -21.65, 2.98, 0.5, 1.52, "9a7b52"))
	a.append(_b(21.44, 5.69, -21.58, 1.62, 0.5, 3.13, "9a7b52"))
	a.append(_b(-7.06, 6.3, -6.91, 0.5, 0.94, 3.02, "93a8be"))
	a.append(_b(-7.06, 8.71, -6.91, 0.5, 0.72, 3.02, "93a8be"))
	a.append(_b(-13.97, 8.93, -3.6, 0.5, 0.58, 2.45, "d6bf8f"))
	a.append(_b(-14.26, 4.72, -8.86, 0.5, 2.09, 4.03, "d6bf8f"))
	a.append(_b(-14.26, 4.39, -5.98, 0.5, 1.58, 1.15, "d6bf8f"))
	a.append(_b(-2.3, 6.37, -40.34, 0.5, 1.37, 0.68, "b0826b"))
	a.append(_b(-2.3, 2.52, -40.34, 0.5, 3.31, 0.68, "b0826b"))
	a.append(_b(-42.12, 6.55, -14.76, 5.04, 5.62, 0.5, "d6bf8f"))
	a.append(_b(-22.75, 6.19, 16.7, 0.5, 0.58, 1.01, "d6bf8f"))
	a.append(_b(-22.75, 4.9, 16.7, 0.5, 2.02, 1.01, "8f6f48"))
	a.append(_b(40.03, 7.03, -5.47, 2.66, 0.92, 0.5, "8f6f48"))
	a.append(_b(5.18, 6.66, -22.82, 1.73, 0.5, 2.59, "c9b184"))
	a.append(_b(5.18, 6.66, -12.74, 1.73, 0.5, 2.59, "c9b184"))
	a.append(_b(25.63, 6.66, -39.78, 8.06, 0.5, 4.1, "c9b184"))
	a.append(_b(-4.9, 6.66, -19.37, 1.15, 0.5, 4.61, "c9b184"))
	a.append(_b(-15.39, 6.66, -31.21, 0.83, 0.5, 1.14, "c9b184"))
	a.append(_b(52.93, 6.66, 28.08, 0.7, 0.5, 2.59, "c9b184"))
	a.append(_b(-3.82, 10.51, -5.4, 1.87, 2.59, 0.5, "b0826b"))
	a.append(_b(40.04, 8.59, -5.4, 2.61, 1.11, 0.5, "8f6f48"))
	a.append(_b(37.75, 7.73, -5.4, 2.7, 0.73, 0.5, "8f6f48"))
	a.append(_b(39.31, 5.04, -8.42, 0.72, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-16.29, 7.09, -33.33, 4.36, 0.5, 3.37, "c9b184"))
	a.append(_b(-17.66, 7.09, -30.9, 4.21, 0.5, 3.51, "c9b184"))
	a.append(_b(-17.13, 7.09, -32.22, 2.82, 0.5, 2.29, "c9b184"))
	a.append(_b(2.38, 7.09, 2.95, 3.02, 0.5, 2.3, "c9b184"))
	a.append(_b(-11.23, 6.21, 5.54, 0.5, 0.54, 4.03, "d6bf8f"))
	a.append(_b(-11.23, 9.07, 10.66, 0.5, 0.86, 1.58, "d6bf8f"))
	a.append(_b(-1.22, 10.15, 8.42, 2.74, 2.45, 0.5, "b0826b"))
	a.append(_b(-11.81, 6.08, 11.88, 1.01, 4.54, 0.5, "b0826b"))
	a.append(_b(-7.31, 5.98, 11.88, 0.79, 4.75, 0.5, "b0826b"))
	a.append(_b(-16.42, 6.08, 11.88, 1.01, 4.54, 0.5, "b0826b"))
	a.append(_b(8.01, 5.53, 22.5, 1.62, 0.88, 0.5, "8f6f48"))
	a.append(_b(3.74, 9.22, 10.37, 0.5, 0.58, 0.72, "d6bf8f"))
	a.append(_b(3.74, 9.22, 11.75, 0.5, 0.58, 0.61, "d6bf8f"))
	a.append(_b(3.74, 9.22, 14.18, 0.5, 0.58, 1.73, "d6bf8f"))
	a.append(_b(3.74, 3.71, 8.82, 0.5, 0.5, 2.09, "d6bf8f"))
	a.append(_b(4.03, 10.04, 15.52, 0.5, 2.66, 0.65, "d6bf8f"))
	a.append(_b(1.22, 9.22, 9.86, 1.87, 0.58, 0.5, "d6bf8f"))
	a.append(_b(3.31, 9.22, 9.86, 0.86, 0.58, 0.5, "d6bf8f"))
	a.append(_b(1.22, 7.99, 3.74, 0.5, 1.01, 0.72, "93a8be"))
	a.append(_b(0.07, 10.22, 2.59, 0.5, 3.17, 3.02, "93a8be"))
	a.append(_b(2.74, 7.99, 2.95, 0.5, 1.01, 2.3, "93a8be"))
	a.append(_b(3.46, 9.77, 2.23, 0.5, 2.27, 0.86, "93a8be"))
	a.append(_b(2.16, 11.52, 3.53, 0.5, 0.58, 0.61, "93a8be"))
	a.append(_b(2.16, 9.16, 3.53, 0.5, 1.04, 0.61, "93a8be"))
	a.append(_b(10.08, 9.43, 10.44, 2.3, 1.58, 0.5, "93a8be"))
	a.append(_b(18.43, 7.85, 10.44, 0.86, 0.58, 0.5, "93a8be"))
	a.append(_b(10.3, 8.17, 10.44, 0.86, 0.65, 0.5, "93a8be"))
	a.append(_b(14.69, 8.35, 11.3, 4.61, 0.58, 0.5, "d6bf8f"))
	a.append(_b(10.94, 6.09, -4.23, 0.5, 0.78, 4.07, "8f6f48"))
	a.append(_b(25.34, 7.2, -22.82, 0.5, 2.02, 1.08, "d6bf8f"))
	a.append(_b(10.84, 3.89, -1.08, 1.08, 0.58, 0.5, "b0826b"))
	a.append(_b(10.84, 4.9, -1.08, 1.08, 1.44, 0.5, "d6bf8f"))
	a.append(_b(4.39, 0.45, 18.22, 0.72, 0.61, 0.5, "8f6f48"))
	a.append(_b(23.62, 4.97, 19.08, 1.15, 2.45, 0.5, "d6bf8f"))
	a.append(_b(-4.18, 5.44, -38.09, 5.47, 0.5, 5.18, "c9b184"))
	a.append(_b(-16.85, 9.65, 31.75, 0.86, 1.44, 0.5, "d6bf8f"))
	a.append(_b(-15.41, 9.65, 31.75, 0.86, 1.44, 0.5, "d6bf8f"))
	a.append(_b(-13.68, 9.65, 31.75, 1.44, 1.44, 0.5, "d6bf8f"))
	a.append(_b(-6.62, 4.9, -32.36, 0.5, 1.44, 6.26, "b0826b"))
	a.append(_b(37.01, 6.52, 47.23, 3.74, 0.5, 0.72, "c9b184"))
	a.append(_b(-4.61, 6.52, -41.18, 4.61, 0.5, 1.01, "c9b184"))
	a.append(_b(-9.22, 6.52, -39.53, 4.61, 0.5, 4.32, "c9b184"))
	a.append(_b(14.98, 6.52, 11.74, 4.03, 0.5, 2.02, "c9b184"))
	a.append(_b(-28.48, 3.85, 27.36, 1.94, 0.5, 2.16, "cfc6b4"))
	a.append(_b(3.6, 7.24, -7.99, 1.3, 3.67, 0.5, "d6bf8f"))
	a.append(_b(3.6, 10.73, -7.99, 0.72, 0.72, 0.5, "d6bf8f"))
	a.append(_b(35.28, 9.09, -24.91, 0.5, 0.54, 2.45, "c9c3b4"))
	a.append(_b(-9.29, 6.95, -39.6, 4.75, 0.5, 4.46, "c9b184"))
	a.append(_b(-12.88, 6.95, -35.12, 2.72, 0.5, 4.5, "c9b184"))
	a.append(_b(-2.66, 6.95, -40.32, 0.72, 0.5, 0.72, "c9b184"))
	a.append(_b(-6.55, 6.95, -40.32, 0.72, 0.5, 0.72, "c9b184"))
	a.append(_b(-15.89, 6.95, -31.5, 0.83, 0.5, 1.14, "c9b184"))
	a.append(_b(2.09, 6.95, 2.74, 2.45, 0.5, 1.87, "c9b184"))
	a.append(_b(-24.48, 6.95, 18.29, 4.03, 0.5, 0.72, "c9b184"))
	a.append(_b(39.46, 7.78, 20.23, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(39.46, 7.78, 19.66, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(23.68, 4.03, 19.66, 1.28, 4.32, 0.5, "b0826b"))
	a.append(_b(25.78, 6.48, -9.5, 0.5, 0.58, 0.72, "d6bf8f"))
	a.append(_b(25.78, 6.48, -14.4, 0.5, 0.58, 0.72, "d6bf8f"))
	a.append(_b(25.78, 12.4, -20.81, 0.5, 0.54, 7.49, "c9c3b4"))
	a.append(_b(37.73, 8.08, -8.86, 2.3, 0.54, 0.5, "d6bf8f"))
	a.append(_b(19.01, 10.12, -8.86, 0.86, 0.5, 0.5, "c99b82"))
	a.append(_b(14.64, 4.41, -21.36, 1.67, 0.5, 1.25, "9a7b52"))
	a.append(_b(14.67, 4.41, -21.41, 1.66, 0.5, 1.17, "9a7b52"))
	a.append(_b(4.2, 4.61, -28.15, 1.67, 0.5, 1.3, "9a7b52"))
	a.append(_b(34.85, 4.39, -10.73, 1.15, 0.5, 8.35, "cfc6b4"))
	a.append(_b(37.73, 4.39, -5.98, 6.91, 0.5, 1.15, "cfc6b4"))
	a.append(_b(14.64, 4.38, -21.36, 1.67, 0.5, 1.25, "9a7b52"))
	a.append(_b(-10.3, 7.49, -0.07, 0.5, 1.15, 0.86, "d6bf8f"))
	a.append(_b(-10.08, 7.16, -1.22, 0.5, 2.66, 1.15, "d6bf8f"))
	a.append(_b(-10.08, 6.3, -0.07, 0.5, 0.94, 1.15, "d6bf8f"))
	a.append(_b(22.18, 4.72, 0.36, 1.01, 2.23, 0.5, "b8b3a6"))
	a.append(_b(6.62, 10.08, -2.38, 0.5, 0.58, 4.03, "d6bf8f"))
	a.append(_b(6.62, 10.08, 2.02, 0.5, 0.58, 1.01, "d6bf8f"))
	a.append(_b(7.45, 5.8, -2.52, 0.5, 1.37, 7.49, "8f6f48"))
	a.append(_b(4.17, 4.57, -28.12, 1.67, 0.5, 1.34, "9a7b52"))
	a.append(_b(4.2, 4.57, -28.15, 1.67, 0.5, 1.3, "9a7b52"))
	a.append(_b(28.73, 4.29, 22.9, 1.37, 0.5, 1.37, "c9b184"))
	a.append(_b(32.54, 6.77, 21.53, 0.5, 1.73, 4.32, "b0826b"))
	a.append(_b(-24.91, 4.03, 26.28, 3.17, 0.86, 0.5, "d6bf8f"))
	a.append(_b(21.74, 3.64, 11.16, 3.74, 0.5, 2.02, "c9b184"))
	a.append(_b(38.52, 5.65, -21.74, 0.5, 0.5, 0.86, "d6bf8f"))
	a.append(_b(-4.18, 6.16, -1.92, 0.73, 0.5, 1.93, "9a7b52"))
	a.append(_b(4.43, 6.16, 2.12, 0.94, 0.5, 0.65, "c9b184"))
	a.append(_b(27.79, 9.07, -3.67, 0.86, 1.73, 0.5, "d6bf8f"))
	a.append(_b(31.39, 10.8, -3.67, 2.59, 1.44, 0.5, "d6bf8f"))
	a.append(_b(7.92, 9.18, -0.07, 2.02, 1.08, 0.5, "d6bf8f"))
	a.append(_b(-27.65, 4.86, 22.54, 0.5, 2.52, 4.32, "d6bf8f"))
	a.append(_b(-2.88, 9.5, -6.77, 0.5, 0.58, 2.45, "d6bf8f"))
	a.append(_b(-2.88, 9.5, -9.36, 0.5, 0.58, 1.01, "d6bf8f"))
	a.append(_b(-2.88, 9.5, -11.16, 0.5, 0.58, 0.86, "d6bf8f"))
	a.append(_b(-2.88, 9.65, -13.46, 0.5, 1.73, 1.87, "d6bf8f"))
	a.append(_b(37.75, 5.35, -6.7, 1.26, 1.12, 0.5, "d6bf8f"))
	a.append(_b(-45.86, 9.5, -6.7, 0.72, 1.15, 0.5, "c99b82"))
	a.append(_b(-45.86, 6.26, -6.7, 0.72, 5.04, 0.5, "b0826b"))
	a.append(_b(-49.1, 6.91, -6.7, 5.47, 6.34, 0.5, "c99b82"))
	a.append(_b(20.59, 9.5, 20.95, 0.5, 1.73, 2.88, "d6bf8f"))
	a.append(_b(20.59, 9.09, -25.56, 0.5, 0.54, 1.73, "c9c3b4"))
	a.append(_b(20.59, 10.66, 20.95, 0.5, 0.58, 2.88, "d6bf8f"))
	a.append(_b(42.7, 7.36, -8.71, 5.33, 0.54, 0.5, "c9c3b4"))
	a.append(_b(19.01, 7.67, -8.71, 0.86, 1.08, 0.5, "c99b82"))
	a.append(_b(26.86, 6.26, -14.4, 0.5, 0.58, 0.72, "d6bf8f"))
	a.append(_b(26.86, 6.26, -9.5, 0.5, 0.58, 0.72, "d6bf8f"))
	a.append(_b(11.23, 9.43, 12.82, 0.5, 1.58, 4.75, "93a8be"))
	a.append(_b(7.78, 9.18, -0.22, 2.3, 1.08, 0.5, "d6bf8f"))
	a.append(_b(-43.34, 7.67, -22.39, 4.9, 0.5, 3.74, "c9b184"))
	a.append(_b(-1.15, 7.81, 29.58, 0.5, 0.5, 3.19, "d6bf8f"))
	a.append(_b(-1.15, 6.62, -10.87, 0.5, 4.03, 1.15, "d6bf8f"))
	a.append(_b(-1.15, 4.07, -10.87, 0.5, 0.94, 1.15, "b0826b"))
	a.append(_b(3.31, 5.6, -24.54, 1.52, 0.5, 0.73, "9a7b52"))
	a.append(_b(3.27, 5.6, -24.61, 1.56, 0.5, 0.84, "9a7b52"))
	a.append(_b(5.87, 3.71, 7.2, 2.66, 0.5, 0.5, "d6bf8f"))
	a.append(_b(0.79, 7.06, 31.79, 0.5, 1.87, 1.08, "8f6f48"))
	a.append(_b(3.31, 7.63, -8.86, 0.5, 0.58, 1.73, "d6bf8f"))
	a.append(_b(-2.57, 2.63, -26.05, 2.34, 0.5, 5.08, "cfc6b4"))
	a.append(_b(0, 6.62, -10.87, 0.5, 4.03, 1.15, "d6bf8f"))
	a.append(_b(0, 4.07, -10.87, 0.5, 0.94, 1.15, "b0826b"))
	a.append(_b(0.29, 10.15, 12.53, 0.5, 2.45, 1.58, "d6bf8f"))
	a.append(_b(0.29, 10.15, 9.58, 0.5, 2.45, 2.02, "d6bf8f"))
	a.append(_b(12.1, 4.68, -10.87, 2.59, 2.16, 0.5, "b0826b"))
	a.append(_b(11.34, 2.52, 6.9, 4.97, 1.87, 0.5, "d6bf8f"))
	a.append(_b(7.88, 2.52, 6.97, 1.37, 1.87, 0.5, "d6bf8f"))
	a.append(_b(11.34, 3.71, 6.9, 4.97, 0.5, 0.5, "d6bf8f"))
	a.append(_b(7.88, 3.71, 6.97, 1.37, 0.5, 0.5, "d6bf8f"))
	a.append(_b(15.41, 4.65, 28.66, 3.17, 0.5, 1.87, "c9b184"))
	a.append(_b(-15.64, 6.81, -31.36, 0.83, 0.5, 1.14, "c9b184"))
	a.append(_b(39.31, 6.81, 13.68, 0.86, 0.5, 4.46, "c9b184"))
	a.append(_b(41.18, 3.19, -5.98, 0.5, 2.63, 1.15, "b0826b"))
	a.append(_b(41.18, 3.96, 29.81, 0.5, 4.18, 0.72, "b0826b"))
	a.append(_b(41.18, 3.6, 27.67, 0.5, 3.46, 3.56, "b0826b"))
	a.append(_b(22.61, 9.09, -24.55, 3.74, 0.54, 0.5, "c9c3b4"))
	a.append(_b(6.77, 4.9, 23.83, 0.5, 0.58, 2.88, "8f6f48"))
	a.append(_b(-18.4, 6.55, -13.61, 1.66, 0.72, 0.5, "d6bf8f"))
	a.append(_b(7.49, 7.34, 21.53, 0.5, 1.44, 0.86, "d6bf8f"))
	a.append(_b(22.75, 4.72, -0.25, 0.5, 2.23, 1.08, "b8b3a6"))
	a.append(_b(22.95, 8.82, 11.98, 0.76, 2.52, 0.5, "93a8be"))
	a.append(_b(33.98, 7.2, -22.82, 0.5, 2.02, 1.08, "d6bf8f"))
	a.append(_b(33.98, 6.8, -28.15, 0.5, 3.24, 1.73, "b0826b"))
	a.append(_b(33.98, 7.27, -26.37, 0.5, 2.16, 0.68, "d6bf8f"))
	a.append(_b(37.3, 9.09, -26.28, 3.74, 0.54, 0.5, "c9c3b4"))
	a.append(_b(26.35, 9.09, -26.28, 1.44, 0.54, 0.5, "c9c3b4"))
	a.append(_b(31.25, 9.09, -26.28, 4.9, 0.54, 0.5, "c9c3b4"))
	a.append(_b(31.68, 8.71, 7.42, 0.5, 1.87, 1.15, "d6bf8f"))
	a.append(_b(30.82, 2.66, -5.51, 0.5, 1.58, 1.37, "d6bf8f"))
	a.append(_b(30.82, 9, 50.9, 0.5, 7.92, 4.61, "d6bf8f"))
	a.append(_b(28.51, 7.2, -22.82, 0.5, 2.02, 1.08, "d6bf8f"))
	a.append(_b(28.51, 5.9, -14.4, 0.5, 0.58, 0.72, "d6bf8f"))
	a.append(_b(28.51, 5.9, -9.5, 0.5, 0.58, 0.72, "d6bf8f"))
	a.append(_b(26.35, 9.09, -18.79, 1.44, 0.54, 0.5, "c9c3b4"))
	a.append(_b(-14, 5.11, 17.64, 1.22, 2.74, 0.5, "b0826b"))
	a.append(_b(-18.83, 5.11, 17.64, 1.22, 2.74, 0.5, "b0826b"))
	a.append(_b(32.4, 9.97, 46.58, 5.76, 0.5, 4.03, "c9b184"))
	a.append(_b(30.1, 9.97, 49.75, 1.44, 0.5, 2.3, "c9b184"))
	a.append(_b(-23.98, 9.97, 38.16, 5.9, 0.5, 4.75, "c9b184"))
	a.append(_b(7.92, 9.97, 12.17, 2.02, 0.5, 3.46, "c9b184"))
	a.append(_b(32.76, 9.97, 30.46, 3.6, 0.5, 1.73, "c9b184"))
	a.append(_b(34.97, 9.07, 30.71, 0.5, 2.3, 1.66, "d6bf8f"))
	a.append(_b(34.97, 4.75, 30.71, 0.5, 6.05, 1.66, "b0826b"))
	a.append(_b(12.1, 4.68, -13.18, 2.02, 2.16, 0.5, "d6bf8f"))
	a.append(_b(16.99, 4.75, 27.79, 0.5, 1.15, 2.16, "b0826b"))
	a.append(_b(32.83, 8.86, -1.44, 0.5, 2.16, 1.01, "d6bf8f"))
	a.append(_b(32.83, 10.8, -1.37, 0.5, 1.44, 0.86, "d6bf8f"))
	a.append(_b(32.83, 10.8, -3.1, 0.5, 1.44, 0.86, "d6bf8f"))
	a.append(_b(-22.61, 12.67, 17.03, 0.5, 0.58, 0.94, "d6bf8f"))
	a.append(_b(5.87, 3.71, 6.98, 2.66, 0.5, 0.5, "d6bf8f"))
	a.append(_b(13.76, 4.28, -27.05, 1.85, 1.22, 0.5, "d6bf8f"))
	a.append(_b(2.3, 7.81, 29.58, 0.5, 0.5, 3.19, "d6bf8f"))
	a.append(_b(-1.15, 9.4, 37.37, 6.34, 0.5, 1.73, "c9b184"))
	a.append(_b(40, 9.4, 7.85, 0.65, 0.5, 1.15, "c9b184"))
	a.append(_b(38.92, 9.4, 14.83, 0.5, 0.5, 0.86, "c99b82"))
	a.append(_b(38.92, 7.63, 13.36, 0.5, 0.72, 2.09, "c99b82"))
	a.append(_b(38.92, 8.46, 11.88, 0.5, 2.38, 0.86, "c99b82"))
	a.append(_b(36.58, 10.08, 13.61, 0.5, 0.58, 4.61, "c99b82"))
	a.append(_b(22.32, 8.78, 13.61, 2.02, 2.59, 0.5, "b0826b"))
	a.append(_b(19.15, 9.36, 13.61, 4.32, 1.44, 0.5, "b0826b"))
	a.append(_b(6.98, 5.04, 21.91, 1.01, 3.17, 0.5, "b0826b"))
	a.append(_b(7.43, 5.33, 21.5, 0.5, 2.59, 0.81, "b0826b"))
	a.append(_b(33.12, 2.95, 27.94, 0.5, 2.16, 1.87, "d6bf8f"))
	a.append(_b(-1.73, 9.65, -14.47, 2.16, 1.73, 0.5, "d6bf8f"))
	a.append(_b(4.16, 4.5, -28.15, 1.67, 0.5, 1.3, "9a7b52"))
	a.append(_b(15.41, 4.5, 28.94, 3.17, 0.5, 1.87, "c9b184"))
	a.append(_b(4.22, 4.5, -28.1, 1.67, 0.5, 1.37, "9a7b52"))
	a.append(_b(37.22, 8.78, 22.25, 3.6, 0.86, 0.5, "d6bf8f"))
	a.append(_b(38.16, 3.74, 22.25, 1.73, 4.03, 0.5, "d6bf8f"))
	a.append(_b(-0.58, 6.62, -10.22, 1.01, 4.03, 0.5, "d6bf8f"))
	a.append(_b(-0.58, 4.07, -10.22, 1.01, 0.94, 0.5, "b0826b"))
	a.append(_b(14.68, 4.48, -21.41, 1.67, 0.5, 1.21, "9a7b52"))
	a.append(_b(14.73, 4.48, -21.43, 1.67, 0.5, 1.25, "9a7b52"))
	a.append(_b(-26.5, 9.72, 18.29, 0.5, 5.04, 0.72, "d6bf8f"))
	a.append(_b(39.42, 7.63, 15.84, 0.79, 0.72, 0.5, "8f989e"))
	a.append(_b(-3.02, 9.5, -6.77, 0.5, 0.58, 2.45, "d6bf8f"))
	a.append(_b(-3.02, 9.5, -9.36, 0.5, 0.58, 1.01, "d6bf8f"))
	a.append(_b(-3.02, 9.5, -11.09, 0.5, 0.58, 0.72, "d6bf8f"))
	a.append(_b(-3.02, 3.96, -40.34, 0.5, 6.19, 0.68, "b0826b"))
	a.append(_b(20.77, 5.62, -17.23, 1.51, 0.5, 1.26, "9a7b52"))
	a.append(_b(21.04, 5.62, -19.15, 3.13, 0.5, 1.15, "9a7b52"))
	a.append(_b(22.97, 5.62, -18.2, 1.01, 0.5, 0.68, "9a7b52"))
	a.append(_b(20.95, 5.62, -18.2, 2.74, 0.5, 0.68, "9a7b52"))
	a.append(_b(39.89, 7.36, -9.43, 0.5, 0.54, 1.15, "c9c3b4"))
	a.append(_b(39.89, 1.98, 21.35, 0.5, 0.5, 1.08, "d6bf8f"))
	a.append(_b(39.89, 10.39, -16.63, 0.5, 0.54, 2.3, "c9c3b4"))
	a.append(_b(40.04, 8.59, -5.36, 2.61, 1.11, 0.5, "8f6f48"))
	a.append(_b(37.75, 7.73, -5.36, 2.7, 0.73, 0.5, "8f6f48"))
	a.append(_b(40.03, 7.03, -5.51, 2.66, 0.92, 0.5, "8f6f48"))
	a.append(_b(-4.32, 12.82, 8.42, 0.5, 0.58, 1.73, "d6bf8f"))
	a.append(_b(13.39, 4.72, -11.88, 0.5, 2.09, 2.02, "d6bf8f"))
	a.append(_b(13.39, 8.93, -0.36, 0.5, 0.58, 0.86, "d6bf8f"))
	a.append(_b(-13.46, 8.93, -4.82, 1.01, 0.58, 0.5, "d6bf8f"))
	a.append(_b(42.05, 2.34, -4.82, 2.02, 0.94, 0.5, "d6bf8f"))
	a.append(_b(13.32, 5.72, 10.73, 1.44, 1.22, 0.5, "d6bf8f"))
	a.append(_b(16.38, 5.72, 10.73, 0.79, 1.22, 0.5, "d6bf8f"))
	a.append(_b(42.05, 2.66, 19.62, 0.5, 1.87, 1.08, "b0826b"))
	a.append(_b(42.05, 2.38, 20.95, 0.5, 1.3, 1.58, "b0826b"))
	a.append(_b(42.05, 2.09, 22.54, 0.5, 0.72, 1.58, "b0826b"))
	a.append(_b(-0.86, 7.81, 29.58, 0.5, 0.5, 3.19, "d6bf8f"))
	a.append(_b(8.78, 6.09, -4.23, 0.5, 0.78, 4.07, "8f6f48"))
	a.append(_b(-3.94, 2.34, -25.83, 2.2, 0.5, 4.64, "cfc6b4"))
	a.append(_b(47.23, 2.34, 28.08, 1.73, 0.5, 2.74, "cfc6b4"))
	a.append(_b(13.82, 9.29, 41.62, 0.5, 3.02, 1.87, "d6bf8f"))
	a.append(_b(13.82, 4.64, 30.64, 0.5, 0.94, 3.96, "b0826b"))
	a.append(_b(-1.89, 2.77, -26.15, 2.41, 0.5, 5.29, "cfc6b4"))
	a.append(_b(43.7, 2.77, 20.3, 2.74, 0.5, 0.72, "cfc6b4"))
	a.append(_b(-2.37, 2.77, 37.8, 3.89, 0.5, 1.44, "cfc6b4"))
	a.append(_b(42.34, 3.46, 26.35, 0.5, 3.17, 0.72, "d6bf8f"))
	a.append(_b(42.34, 2.66, 19.73, 0.5, 1.87, 0.86, "d6bf8f"))
	a.append(_b(42.34, 2.38, 21.31, 0.5, 1.3, 0.86, "d6bf8f"))
	a.append(_b(42.34, 2.09, 22.9, 0.5, 0.72, 0.86, "d6bf8f"))
	a.append(_b(45.07, 2.09, 22.82, 0.5, 0.72, 0.86, "d6bf8f"))
	a.append(_b(45.07, 2.41, 21.24, 0.5, 1.37, 0.86, "d6bf8f"))
	a.append(_b(45.07, 2.7, 19.66, 0.5, 1.94, 0.86, "d6bf8f"))
	a.append(_b(-5.22, 4.21, 21.74, 1.08, 1.08, 0.5, "b0826b"))
	a.append(_b(-5.22, 6.77, 21.74, 1.08, 3.74, 0.5, "b0826b"))
	a.append(_b(-5.22, 4.21, 22.46, 1.08, 1.08, 0.5, "b0826b"))
	a.append(_b(-5.22, 6.77, 22.46, 1.08, 3.74, 0.5, "b0826b"))
	a.append(_b(27.58, 2.63, -11.3, 3.02, 1.66, 0.5, "d6bf8f"))
	a.append(_b(27.58, 2.45, -13.79, 3.02, 0.5, 1.94, "c9b184"))
	a.append(_b(27.58, 2.63, -13.5, 3.02, 1.66, 0.5, "d6bf8f"))
	a.append(_b(5.11, 5.15, -14.04, 1.58, 3.24, 0.5, "b0826b"))
	a.append(_b(4.54, 3.36, 7.34, 0.5, 2.97, 0.72, "b0826b"))
	a.append(_b(-2.34, 5.04, -28.84, 8.42, 0.58, 0.5, "d6bf8f"))
	a.append(_b(0.68, 3.4, -29.84, 2.38, 0.68, 0.5, "d6bf8f"))
	a.append(_b(-3.42, 3.83, -28.48, 5.83, 2.47, 0.5, "b0826b"))
	a.append(_b(0.68, 4.46, -29.84, 2.38, 1.44, 0.5, "b0826b"))
	a.append(_b(3.38, 4.46, -30.74, 3.02, 1.44, 0.5, "b0826b"))
	a.append(_b(-3.42, 2.83, -28.48, 5.83, 1.83, 0.5, "d6bf8f"))
	a.append(_b(-3.26, 2.49, -25.94, 2.27, 0.5, 4.86, "cfc6b4"))
	a.append(_b(-7.16, 3.82, -29.23, 1.08, 3.89, 0.5, "b0826b"))
	a.append(_b(36.14, 5.65, -21.74, 0.5, 0.5, 0.86, "d6bf8f"))
	a.append(_b(38.45, 5.65, -21.74, 0.5, 0.5, 0.86, "d6bf8f"))
	a.append(_b(-5.06, 5.51, 28.58, 1.4, 0.5, 0.5, "d6bf8f"))
	a.append(_b(26.82, 4.61, -0.94, 1.15, 2.02, 0.5, "d6bf8f"))
	a.append(_b(27.43, 6.26, -14.4, 0.5, 0.58, 0.72, "b0826b"))
	a.append(_b(27.43, 6.26, -9.5, 0.5, 0.58, 0.72, "b0826b"))
	a.append(_b(10.87, 4.82, -9.52, 0.5, 2.16, 2.7, "b0826b"))
	a.append(_b(39.02, 8.5, 17.28, 0.5, 0.58, 2.74, "d6bf8f"))
	a.append(_b(39.02, 5.83, 17.28, 0.5, 4.46, 2.74, "b0826b"))
	a.append(_b(39.02, 7.56, 21.38, 0.5, 3.31, 1.73, "d6bf8f"))
	a.append(_b(39.02, 3.74, 21.38, 0.5, 4.03, 1.73, "d6bf8f"))
	a.append(_b(27.36, 7.2, -22.82, 0.5, 2.02, 1.08, "d6bf8f"))
	a.append(_b(30.67, 7.2, -22.82, 0.5, 2.02, 1.08, "d6bf8f"))
	a.append(_b(31.82, 7.2, -22.82, 0.5, 2.02, 1.08, "d6bf8f"))
	a.append(_b(-32.54, 7.56, 22.1, 2.3, 2.45, 0.5, "d6bf8f"))
	a.append(_b(29.52, 8.21, 30.74, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(43.92, 6.79, -7.27, 1.15, 0.54, 0.5, "d6bf8f"))
	a.append(_b(45.07, 6.79, -7.27, 1.15, 0.54, 0.5, "d6bf8f"))
	a.append(_b(12.24, 4.72, 30.46, 0.5, 1.08, 4.32, "b0826b"))
	a.append(_b(10.3, 6.09, -4.23, 0.5, 0.78, 4.07, "8f6f48"))
	a.append(_b(10.3, 3.89, 0.07, 0.5, 0.58, 2.3, "b0826b"))
	a.append(_b(10.3, 4.9, 0.07, 0.5, 1.44, 2.3, "d6bf8f"))
	a.append(_b(-22.9, 12.13, 16.49, 0.86, 0.5, 2.88, "c9b184"))
	a.append(_b(-24.48, 12.13, 18.29, 4.03, 0.5, 0.72, "c9b184"))
	a.append(_b(-22.61, 12.13, 15.19, 0.86, 0.5, 0.86, "c9b184"))
	a.append(_b(-27.94, 12.13, 18.29, 2.88, 0.5, 0.72, "c9b184"))
	a.append(_b(51.41, 12.13, 50.18, 3.74, 0.5, 6.05, "c9b184"))
	a.append(_b(39.74, 9.11, 19.73, 1.44, 0.5, 2.16, "c9b184"))
	a.append(_b(37.22, 9.11, 20.45, 3.6, 0.5, 3.6, "c9b184"))
	a.append(_b(-41.98, 9.11, -17.71, 5.33, 0.5, 6.19, "c9b184"))
	a.append(_b(-1.15, 11.27, 10.87, 2.88, 0.5, 4.9, "c9b184"))
	a.append(_b(2.02, 11.27, 14.18, 3.46, 0.5, 1.73, "c9b184"))
	a.append(_b(-5.33, 11.27, 12.31, 0.86, 0.5, 1.44, "c9b184"))
	a.append(_b(9.79, 11.27, 28.73, 4.03, 0.5, 2.02, "c9b184"))
	a.append(_b(31.39, 11.27, -2.23, 3.17, 0.5, 3.17, "c9b184"))
	a.append(_b(-7.78, 11.27, 10.84, 0.77, 0.5, 0.77, "c9b184"))
	a.append(_b(37.15, 12.4, -21.82, 0.5, 0.54, 6.62, "c9c3b4"))
	a.append(_b(36.36, 7.06, 23.98, 1.58, 2.3, 0.5, "d6bf8f"))
	a.append(_b(36.36, 3.74, 23.98, 1.58, 4.03, 0.5, "d6bf8f"))
	a.append(_b(30.28, 5.9, 23.98, 1.22, 3.46, 0.5, "c99b82"))
	a.append(_b(31.5, 9.36, 23.98, 1.94, 3.17, 0.5, "c99b82"))
	a.append(_b(30.1, 10.51, 23.98, 0.86, 0.86, 0.5, "c99b82"))
	a.append(_b(-36.58, 10.51, 31.32, 3.46, 0.86, 0.5, "c99b82"))
	a.append(_b(30.24, 9.07, 31.32, 2.88, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-12.46, 3.89, -5.26, 3.31, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-5.9, 9.5, -5.26, 0.86, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-6.19, 3.96, -40.34, 0.5, 6.19, 0.68, "b0826b"))
	a.append(_b(42.7, 7.36, -10.15, 5.33, 0.54, 0.5, "c9c3b4"))
	a.append(_b(14.69, 11.3, -10.15, 1.44, 0.72, 0.5, "d6bf8f"))
	a.append(_b(-18.4, 6.55, -10.15, 1.66, 0.72, 0.5, "d6bf8f"))
	a.append(_b(34.56, 7.2, -23.4, 1.08, 2.02, 0.5, "d6bf8f"))
	a.append(_b(31.25, 7.2, -23.4, 1.08, 2.02, 0.5, "d6bf8f"))
	a.append(_b(27.94, 7.2, -23.4, 1.08, 2.02, 0.5, "d6bf8f"))
	a.append(_b(40.32, 6.44, 7.85, 0.5, 6.41, 1.01, "b0826b"))
	a.append(_b(40.32, 5.92, 3.53, 0.5, 7.45, 1.01, "b0826b"))
	a.append(_b(39.42, 1.98, 22.03, 0.65, 0.5, 0.5, "d6bf8f"))
	a.append(_b(-0.58, 9.65, -13.46, 0.5, 1.73, 1.87, "d6bf8f"))
	a.append(_b(9.5, 9.29, 39.38, 3.46, 3.02, 0.5, "d6bf8f"))
	a.append(_b(52.85, 5.4, 32.47, 0.86, 7.06, 0.5, "b0826b"))
	a.append(_b(4.61, 8.86, 37.08, 4.03, 1.58, 0.5, "c99b82"))
	a.append(_b(37.01, 9.69, 1.51, 6.05, 0.5, 2.88, "c9b184"))
	a.append(_b(33.12, 9.69, 3.24, 1.73, 0.5, 6.34, "c9b184"))
	a.append(_b(-32.04, 9.69, 31.39, 1.87, 0.5, 1.87, "c9b184"))
	a.append(_b(-33.19, 9.69, 50.18, 6.48, 0.5, 3.74, "c9b184"))
	a.append(_b(25.42, 9.69, -4.1, 2.74, 0.5, 0.86, "c9b184"))
	a.append(_b(21.44, 5.73, -21.58, 1.62, 0.5, 3.13, "9a7b52"))
	a.append(_b(6.05, 3.89, -2.95, 0.86, 0.58, 0.5, "b0826b"))
	a.append(_b(6.01, 5.36, -2.95, 0.79, 2.38, 0.5, "d6bf8f"))
	a.append(_b(39.51, 5.51, 11.3, 0.97, 3.96, 0.5, "d6bf8f"))
	a.append(_b(39.51, 8.57, 11.3, 0.97, 2.16, 0.5, "d6bf8f"))
	a.append(_b(34.7, 10.08, 11.3, 3.74, 0.58, 0.5, "c99b82"))
	a.append(_b(1.44, 2.48, 3.82, 0.5, 1.22, 1.15, "b0826b"))
	a.append(_b(1.44, 8.1, -40.1, 0.5, 4.97, 1.15, "d6bf8f"))
	a.append(_b(9.58, 6.09, -4.23, 0.5, 0.78, 4.07, "8f6f48"))
	a.append(_b(-24.48, 9.72, 18.65, 4.03, 5.04, 0.5, "d6bf8f"))
	a.append(_b(35.28, 7.42, -1.8, 4.9, 1.58, 0.5, "d6bf8f"))
	a.append(_b(26.35, 9.09, -22.1, 1.44, 0.54, 0.5, "c9c3b4"))
	a.append(_b(-6.84, 1.66, -8.21, 0.72, 0.5, 6.19, "cfc6b4"))
	a.append(_b(43.49, 1.69, 26.35, 2.3, 0.5, 0.72, "cfc6b4"))
	a.append(_b(27.94, 1.69, 27.72, 2.3, 0.5, 2.3, "cfc6b4"))
	a.append(_b(33.77, 1.69, 25.13, 1.3, 0.5, 2.88, "cfc6b4"))
	a.append(_b(-7.78, 3.82, -28.3, 0.5, 3.89, 1.73, "b0826b"))
	a.append(_b(-22.25, 3.91, 26.42, 1.58, 0.9, 0.5, "b8b3a6"))
	a.append(_b(10.8, 4.75, -9.61, 0.5, 2.02, 2.52, "d6bf8f"))
	a.append(_b(10.8, 4.82, -9.52, 0.5, 2.16, 2.7, "d6bf8f"))
	a.append(_b(10.8, 4.72, -11.88, 0.5, 2.09, 2.02, "d6bf8f"))
	a.append(_b(23.72, 3.1, 20.38, 1.08, 2.16, 0.5, "d6bf8f"))
	a.append(_b(28.26, 3.35, 16.06, 0.65, 0.68, 0.5, "b0826b"))
	a.append(_b(6.41, 5.08, -3.53, 0.5, 2.95, 1.01, "b0826b"))
	a.append(_b(40.18, 9.13, 5.69, 0.5, 0.76, 3.17, "d6bf8f"))
	a.append(_b(40.18, 8.14, 4.45, 0.5, 1.22, 0.68, "d6bf8f"))
	a.append(_b(40.18, 8.14, 6.93, 0.5, 1.22, 0.68, "d6bf8f"))
	a.append(_b(40.18, 7.07, 5.69, 0.5, 0.9, 3.17, "d6bf8f"))
	a.append(_b(37.73, 8.08, -14.62, 2.3, 0.54, 0.5, "d6bf8f"))
	a.append(_b(39.46, 7.2, -22.82, 0.5, 2.02, 1.08, "d6bf8f"))
	a.append(_b(5.11, 5.15, -21.53, 1.58, 3.24, 0.5, "b0826b"))
	a.append(_b(38.45, 9.14, 0.07, 0.86, 1.3, 0.5, "d6bf8f"))
	a.append(_b(-17, 7.13, -33.39, 1.99, 0.5, 1.65, "9a7b52"))
	a.append(_b(-18.08, 7.13, -31.52, 1.99, 0.5, 1.65, "9a7b52"))
	a.append(_b(-13.54, 8.93, -4.97, 1.15, 0.58, 0.5, "d6bf8f"))
	a.append(_b(23.08, 15.73, -16.34, 2.52, 0.5, 2.45, "c9b184"))
	a.append(_b(23.72, 3.1, 21.67, 1.08, 2.16, 0.5, "d6bf8f"))
	a.append(_b(-2.59, 7.74, 32.87, 0.5, 0.5, 2.95, "d6bf8f"))
	a.append(_b(-2.59, 9.43, -20.52, 0.5, 2.45, 2.3, "93a8be"))
	a.append(_b(-2.59, 10.15, 10.87, 0.5, 2.45, 4.9, "b0826b"))
	a.append(_b(39.46, 1.98, 21.42, 0.86, 0.5, 1.22, "c9b184"))
	a.append(_b(5.18, 4.9, 23.83, 0.5, 0.58, 2.88, "8f6f48"))
	a.append(_b(20.83, 4.72, -17.89, 1.12, 2.09, 0.5, "8f6f48"))
	a.append(_b(37.73, 8.08, -15.19, 2.3, 0.54, 0.5, "d6bf8f"))
	a.append(_b(-1.73, 9.65, -12.46, 2.16, 1.73, 0.5, "d6bf8f"))
	a.append(_b(25.49, 9.09, -24.91, 0.5, 0.54, 2.45, "c9c3b4"))
	a.append(_b(25.49, 9.09, -20.45, 0.5, 0.54, 3.02, "c9c3b4"))
	a.append(_b(28.66, 9.09, -24.91, 0.5, 0.54, 2.45, "c9c3b4"))
	a.append(_b(-33.19, 9.83, 50.18, 6.48, 0.5, 3.74, "c9b184"))
	a.append(_b(23.54, 9.83, -2.23, 1.01, 0.5, 2.88, "c9b184"))
	a.append(_b(-34.7, 9.83, 28.73, 7.2, 0.5, 7.2, "c9b184"))
	a.append(_b(29.81, 9.83, -2.38, 6.05, 0.5, 3.17, "c9b184"))
	a.append(_b(25.42, 9.83, -2.66, 2.74, 0.5, 3.74, "c9b184"))
	a.append(_b(50.69, 9.83, 38.66, 5.18, 0.5, 6.05, "c9b184"))
	a.append(_b(29.16, 9.83, 22.5, 2.74, 0.5, 2.66, "c9b184"))
	a.append(_b(-6.77, 8.82, -7.63, 1.15, 0.5, 5.33, "c9b184"))
	a.append(_b(22.61, 9.09, -26.57, 3.74, 0.54, 0.5, "c9c3b4"))
	a.append(_b(38.3, 10.39, -15.34, 2.88, 0.54, 0.5, "c9c3b4"))
	a.append(_b(31.5, 4.07, -4.28, 2.52, 0.5, 1.37, "c9b184"))
	a.append(_b(-29.48, 4.07, 28.8, 2.52, 0.5, 2.74, "cfc6b4"))
	a.append(_b(-35.71, 4.07, 43.56, 4.32, 0.5, 3.74, "cfc6b4"))
	a.append(_b(-21.17, 4.07, 27.5, 3.74, 0.5, 2.16, "cdb588"))
	a.append(_b(15.5, 4.07, 29.81, 3.36, 0.5, 1.87, "c9b184"))
	a.append(_b(-8.71, 4.07, -36.38, 3.6, 0.5, 2.33, "c9b184"))
	a.append(_b(42.12, 3.31, -5.9, 1.8, 1.01, 0.5, "d6bf8f"))
	a.append(_b(42.12, 2.56, -5.44, 1.87, 0.5, 0.94, "cfc6b4"))
	a.append(_b(-16.99, 0.76, -17.93, 1.15, 0.5, 3.46, "cfc6b4"))
	a.append(_b(7.63, 6.48, 19.44, 0.5, 2.59, 0.72, "d6bf8f"))
	a.append(_b(20.83, 4.72, -16.7, 1.12, 2.09, 0.5, "8f6f48"))
	a.append(_b(1.22, 1.39, 17.28, 0.5, 2.12, 1.44, "8f989e"))
	a.append(_b(1.22, 1.39, 19.94, 0.5, 2.12, 1.58, "8f989e"))
	a.append(_b(-45.79, 4.72, -5.54, 0.5, 1.94, 1.15, "d6bf8f"))
	a.append(_b(-39.46, 7.7, -17.64, 0.5, 3.31, 5.18, "d6bf8f"))
	a.append(_b(31.39, 5.47, 23.83, 0.86, 2.3, 0.5, "c99b82"))
	a.append(_b(18.58, 12.38, 23.83, 0.86, 0.58, 0.5, "d6bf8f"))
	a.append(_b(20.52, 12.38, 23.83, 1.01, 0.58, 0.5, "d6bf8f"))
	a.append(_b(22.46, 12.38, 23.83, 1.15, 0.58, 0.5, "d6bf8f"))
	a.append(_b(34.85, 12.71, 50.76, 8.64, 0.5, 4.9, "c9b184"))
	a.append(_b(24.62, 9.09, -25.56, 0.5, 0.54, 1.73, "c9c3b4"))
	a.append(_b(5.18, 5.22, -23.69, 1.73, 3.1, 0.5, "b0826b"))
	a.append(_b(5.18, 5.22, -11.88, 1.73, 3.1, 0.5, "b0826b"))
	a.append(_b(-7.2, 8.39, 29.95, 0.5, 0.5, 3.6, "d6bf8f"))
	a.append(_b(-10.08, 10.55, 3.1, 1.15, 0.79, 0.5, "d6bf8f"))
	a.append(_b(-8.35, 10.55, 3.1, 1.15, 0.79, 0.5, "d6bf8f"))
	a.append(_b(-30.24, 6.77, 50.33, 0.5, 6.34, 3.46, "93a8be"))
	a.append(_b(27.22, 9.09, -24.91, 0.5, 0.54, 2.45, "c9c3b4"))
	a.append(_b(27.22, 9.09, -20.45, 0.5, 0.54, 3.02, "c9c3b4"))
	a.append(_b(25.92, 8.14, 47.23, 0.5, 6.19, 7.34, "93a8be"))
	a.append(_b(34.56, 9.07, 32.76, 0.5, 2.3, 1.44, "d6bf8f"))
	a.append(_b(52.7, 8.03, 28.08, 0.5, 1.8, 2.59, "b0826b"))
	a.append(_b(52.7, 5.4, 26.17, 0.5, 7.06, 1.22, "b0826b"))
	a.append(_b(52.34, 10.51, 47.59, 1.01, 2.02, 0.5, "8f6f48"))
	a.append(_b(40.03, 6.12, 47.45, 2.3, 2.16, 0.5, "d6bf8f"))
	a.append(_b(52.34, 11.95, 47.45, 1.01, 0.86, 0.5, "b0826b"))
	a.append(_b(50.9, 10.94, 47.45, 1.87, 2.88, 0.5, "b0826b"))
	a.append(_b(33.05, 9, 48.6, 4.18, 7.92, 0.5, "d6bf8f"))
	a.append(_b(-31.03, 6.77, 48.6, 1.58, 6.34, 0.5, "93a8be"))
	a.append(_b(-34.13, 9.43, 48.6, 4.32, 1.01, 0.5, "b0826b"))
	a.append(_b(-23.4, 4.82, 35.93, 4.46, 2.74, 0.5, "b0826b"))
	a.append(_b(49.68, 11.09, 38.09, 0.5, 2.02, 3.17, "c99b82"))
	a.append(_b(47.95, 11.16, 39.82, 0.5, 1.87, 3.17, "c99b82"))
	a.append(_b(10.26, 10.8, 28.96, 0.94, 1.44, 0.5, "c99b82"))
	a.append(_b(8.89, 9.83, 28.28, 1.8, 3.38, 0.5, "c99b82"))
	a.append(_b(11.16, 9.83, 29.41, 0.86, 3.38, 0.5, "c99b82"))
	a.append(_b(37.73, 5.44, -31.75, 2.3, 0.5, 0.5, "d6bf8f"))
	a.append(_b(34.7, 5.44, -31.75, 2.59, 0.5, 0.5, "d6bf8f"))
	a.append(_b(31.54, 5.44, -31.75, 2.59, 0.5, 0.5, "d6bf8f"))
	a.append(_b(28.37, 5.44, -31.75, 2.59, 0.5, 0.5, "d6bf8f"))
	a.append(_b(25.2, 5.44, -31.75, 2.59, 0.5, 0.5, "d6bf8f"))
	a.append(_b(22.54, 5.44, -31.75, 1.58, 0.5, 0.5, "d6bf8f"))
	a.append(_b(-28.87, 7.56, 26.21, 0.5, 2.45, 1.58, "d6bf8f"))
	a.append(_b(-31.82, 8.14, 30.02, 0.5, 3.6, 0.86, "d6bf8f"))
	a.append(_b(-31.75, 4.9, 30.1, 0.5, 2.59, 0.72, "b0826b"))
	a.append(_b(-29.74, 7.56, 23.76, 0.5, 2.45, 3.31, "d6bf8f"))
	a.append(_b(-28.22, 3.85, 27, 0.5, 0.5, 1.44, "d6bf8f"))
	a.append(_b(-36.65, 8.28, 43.56, 2.45, 7.92, 0.5, "d6bf8f"))
	a.append(_b(27.65, 8.14, 43.56, 3.46, 6.19, 0.5, "93a8be"))
	a.append(_b(-24.91, 4.03, 26.57, 3.17, 0.86, 0.5, "d6bf8f"))
	a.append(_b(23.61, 3.41, 26.57, 1.13, 3.08, 0.5, "b0826b"))
	a.append(_b(31.1, 2.95, 26.57, 4.03, 2.16, 0.5, "b0826b"))
	a.append(_b(33.77, 3.02, 26.57, 1.3, 2.16, 0.5, "b0826b"))
	a.append(_b(35.28, 2.59, 26.57, 1.73, 1.44, 0.5, "b0826b"))
	a.append(_b(-26.78, 8.28, 38.81, 0.5, 3.89, 3.46, "d6bf8f"))
	a.append(_b(-26.78, 4.82, 38.81, 0.5, 2.74, 3.46, "d6bf8f"))
	a.append(_b(-2.3, 4.57, -35.5, 8.64, 0.79, 0.5, "d6bf8f"))
	a.append(_b(5.33, 4.9, 23.83, 0.5, 0.58, 2.88, "8f6f48"))
	a.append(_b(-19.44, 6.19, 23.51, 0.5, 0.58, 1.51, "b0826b"))
	a.append(_b(-19.44, 4.82, 23.51, 0.5, 2.16, 1.51, "b0826b"))
	a.append(_b(-19.44, 6.19, 18.4, 0.5, 0.58, 1.51, "b0826b"))
	a.append(_b(-19.44, 4.82, 18.4, 0.5, 2.16, 1.51, "b0826b"))
	a.append(_b(28.66, 10.51, 22.97, 0.5, 0.86, 2.02, "c99b82"))
	a.append(_b(28.84, 6.12, 23.15, 0.5, 3.02, 1.66, "c99b82"))
	a.append(_b(28.51, 7.27, 21.1, 0.5, 0.72, 1.15, "c99b82"))
	a.append(_b(28.08, 10.51, 21.53, 0.5, 0.86, 0.86, "c99b82"))
	a.append(_b(28.94, 8.93, 21.53, 0.5, 2.3, 0.72, "d6bf8f"))
	a.append(_b(29.66, 8.78, 22.25, 0.5, 2.02, 0.72, "d6bf8f"))
	a.append(_b(33.84, 8.5, 21.82, 2.59, 0.58, 0.5, "d6bf8f"))
	a.append(_b(33.84, 6.98, 21.82, 2.59, 2.16, 0.5, "d6bf8f"))
	a.append(_b(23.61, 4.63, 21.82, 1.13, 0.63, 0.5, "b0826b"))
	a.append(_b(9.22, 9.43, 15.19, 4.03, 1.58, 0.5, "93a8be"))
	a.append(_b(23.76, 14.04, -20.38, 0.5, 1.58, 5.18, "d6bf8f"))
	a.append(_b(-14.11, 4.64, -8.86, 0.5, 2.09, 4.03, "d6bf8f"))
	a.append(_b(-14.11, 4.61, -8.71, 0.5, 2.02, 4.32, "b0826b"))
	a.append(_b(-14.11, 8.93, -3.67, 0.5, 0.58, 2.59, "d6bf8f"))
	a.append(_b(44.64, 3.46, 26.35, 0.5, 3.17, 0.72, "d6bf8f"))
	a.append(_b(40.03, 3.1, 28.58, 2.3, 2.45, 0.5, "b0826b"))
	a.append(_b(41.54, 5.72, 29.45, 0.72, 0.65, 0.5, "b0826b"))
	a.append(_b(24.05, 3.71, 28.73, 2.02, 3.67, 0.5, "b0826b"))
	a.append(_b(-34.49, 10.84, 33.05, 0.72, 0.5, 3.46, "c9b184"))
	a.append(_b(-36.22, 10.84, 37.08, 4.18, 0.5, 4.61, "c9b184"))
	a.append(_b(29.95, 10.8, -2.23, 0.5, 1.44, 2.59, "d6bf8f"))
	a.append(_b(4.1, 3.36, 7.78, 0.72, 2.97, 0.5, "b0826b"))
	a.append(_b(30.53, 8.93, 23.47, 0.5, 2.3, 0.72, "d6bf8f"))
	a.append(_b(-31.9, 5.76, -4.54, 5.62, 4.03, 0.5, "d6bf8f"))
	a.append(_b(-20.02, 6.19, 23.8, 0.5, 0.58, 2.09, "b0826b"))
	a.append(_b(-20.02, 4.75, 23.8, 0.5, 2.3, 2.09, "b0826b"))
	a.append(_b(-20.02, 6.19, 18.11, 0.5, 0.58, 2.09, "b0826b"))
	a.append(_b(-20.02, 4.75, 18.11, 0.5, 2.3, 2.09, "b0826b"))
	a.append(_b(-13.72, 4.75, 24.84, 1.8, 2.3, 0.5, "b0826b"))
	a.append(_b(-13.72, 6.19, 24.84, 1.8, 0.58, 0.5, "b0826b"))
	a.append(_b(-19.12, 6.19, 24.84, 1.8, 0.58, 0.5, "b0826b"))
	a.append(_b(-19.12, 4.75, 24.84, 1.8, 2.3, 0.5, "b0826b"))
	a.append(_b(-13.72, 6.19, 17.06, 1.8, 0.58, 0.5, "b0826b"))
	a.append(_b(-13.72, 4.75, 17.06, 1.8, 2.3, 0.5, "b0826b"))
	a.append(_b(-19.12, 6.19, 17.06, 1.8, 0.58, 0.5, "b0826b"))
	a.append(_b(-19.12, 4.75, 17.06, 1.8, 2.3, 0.5, "b0826b"))
	a.append(_b(-16.85, 9.65, 35.64, 0.5, 1.44, 1.73, "d6bf8f"))
	a.append(_b(-38.45, 4.18, -13.68, 0.5, 0.86, 2.74, "b8b3a6"))
	a.append(_b(-8.52, 12.31, 10.27, 0.5, 1.58, 0.81, "c99b82"))
	a.append(_b(-19.44, 3.53, -14.18, 3.74, 5.04, 0.5, "b0826b"))
	a.append(_b(-11.66, 3.02, -27.43, 7.2, 2.3, 0.5, "b0826b"))
	a.append(_b(1.73, 9.07, -16.2, 0.5, 0.58, 1.73, "d6bf8f"))
	a.append(_b(7.92, 9.18, 1.08, 2.02, 1.08, 0.5, "d6bf8f"))
	a.append(_b(0.07, 8.93, 3.78, 1.58, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-4.9, 6.12, -21.46, 1.15, 1.3, 0.5, "93a8be"))
	a.append(_b(41.54, 5.15, 27.63, 0.79, 0.5, 3.64, "c9b184"))
	a.append(_b(48.96, 5.15, 26.37, 7.49, 0.5, 0.76, "c9b184"))
	a.append(_b(2.09, 5.53, 23.44, 0.5, 0.68, 0.79, "8f6f48"))
	a.append(_b(9.5, 6.09, -4.23, 0.5, 0.78, 4.07, "8f6f48"))
	a.append(_b(12.38, 8.14, 37.66, 6.91, 1.01, 0.5, "d6bf8f"))
	a.append(_b(10.3, 5.83, 10.58, 0.72, 1.87, 0.5, "93a8be"))
	a.append(_b(8.06, 9.43, 12.17, 0.5, 1.58, 3.46, "93a8be"))
	a.append(_b(23.18, 3.02, 21.02, 0.5, 2.02, 1.01, "8f6f48"))
	a.append(_b(23.62, 12.38, 24.12, 1.15, 0.58, 0.5, "d6bf8f"))
	a.append(_b(35.28, 6.95, -0.86, 4.9, 0.5, 1.87, "cfc6b4"))
	a.append(_b(13.61, 8.93, -1.51, 0.5, 0.58, 1.44, "d6bf8f"))
	a.append(_b(13.93, 8.89, -2.59, 0.5, 0.5, 0.72, "d6bf8f"))
	a.append(_b(13.75, 8.93, -1.51, 0.5, 0.58, 1.44, "d6bf8f"))
	a.append(_b(14.08, 8.89, -2.59, 0.5, 0.5, 0.72, "d6bf8f"))
	a.append(_b(14.69, 8.03, 11.45, 4.61, 0.5, 2.59, "c9b184"))
	a.append(_b(17.5, 9.79, -7.99, 0.5, 1.73, 5.76, "b0826b"))
	a.append(_b(33.48, 8.98, -12.1, 1.22, 0.68, 0.5, "8f6f48"))
	a.append(_b(34.72, 8.98, -12.1, 1.19, 0.68, 0.5, "8f6f48"))
	a.append(_b(14.73, 4.52, -21.43, 1.67, 0.5, 1.25, "9a7b52"))
	a.append(_b(14.7, 4.52, -21.35, 1.65, 0.5, 1.11, "9a7b52"))
	a.append(_b(28.26, 3.44, 14.99, 0.65, 0.5, 2.12, "c9b184"))
	a.append(_b(20.56, 6.59, 32.28, 3.96, 0.5, 0.5, "d6bf8f"))
	a.append(_b(20.56, 6.59, 29.78, 3.96, 0.5, 0.5, "d6bf8f"))
	a.append(_b(11.88, 6.7, 31.9, 0.5, 2.74, 1.44, "b0826b"))
	a.append(_b(-11.63, 5, -27.79, 0.65, 1.66, 0.5, "d6bf8f"))
	a.append(_b(14.4, 9.65, 43.27, 0.5, 3.74, 1.44, "d6bf8f"))
	a.append(_b(6.19, 4.9, 23.83, 0.5, 0.58, 2.88, "8f6f48"))
	a.append(_b(11.99, 10.58, 29.81, 0.65, 1.87, 0.5, "8f6f48"))
	a.append(_b(7.51, 3.46, 11.97, 2.77, 0.5, 3.56, "cfc6b4"))
	a.append(_b(8.35, 3.53, 11.95, 1.01, 0.5, 1.58, "c9b184"))
	a.append(_b(4.61, 4.9, 23.83, 0.5, 0.58, 2.88, "8f6f48"))
	a.append(_b(3.31, 5.56, -24.54, 1.52, 0.5, 0.73, "9a7b52"))
	a.append(_b(20.97, 5.56, -20.52, 2.63, 0.5, 4.03, "9a7b52"))
	a.append(_b(8.14, 6.09, -4.23, 0.5, 0.78, 4.07, "8f6f48"))
	a.append(_b(16.26, 4.54, -20.51, 0.5, 2.02, 0.88, "8f6f48"))
	a.append(_b(16.25, 4.54, -20.53, 0.5, 2.02, 0.88, "8f6f48"))
	a.append(_b(0.5, 4.57, 3.08, 0.5, 1.94, 0.86, "8f989e"))
	a.append(_b(0.47, 4.57, 3.08, 0.5, 1.94, 0.86, "8f989e"))
	a.append(_b(4.1, 4.66, 7.34, 0.86, 0.5, 0.86, "c9b184"))
	a.append(_b(8.86, 6.09, -4.23, 0.5, 0.78, 4.07, "8f6f48"))
	a.append(_b(14.67, 4.45, -21.41, 1.66, 0.5, 1.17, "9a7b52"))
	a.append(_b(14.68, 4.45, -21.41, 1.67, 0.5, 1.21, "9a7b52"))
	a.append(_b(3.38, 5.67, -24.58, 1.54, 0.5, 0.79, "9a7b52"))
	a.append(_b(3.24, 5.67, -24.5, 1.52, 0.5, 0.73, "9a7b52"))
	a.append(_b(-4.18, 6.18, -1.92, 0.73, 0.5, 1.93, "9a7b52"))
	a.append(_b(3.27, 5.64, -24.61, 1.56, 0.5, 0.84, "9a7b52"))
	a.append(_b(3.38, 5.64, -24.58, 1.54, 0.5, 0.79, "9a7b52"))
	a.append(_b(8.01, 5.53, 22.52, 1.62, 0.88, 0.5, "8f6f48"))
	a.append(_b(14.7, 4.56, -21.35, 1.65, 0.5, 1.11, "9a7b52"))
	a.append(_b(4.22, 4.54, -28.1, 1.67, 0.5, 1.37, "9a7b52"))
	a.append(_b(4.17, 4.54, -28.12, 1.67, 0.5, 1.34, "9a7b52"))
	a.append(_b(0.25, 9.97, 11.16, 0.5, 2.09, 1.01, "d6bf8f"))
	a.append(_b(24.17, 3.41, 24.19, 0.5, 3.08, 4.75, "b0826b"))
	a.append(_b(23.68, 4.03, 19.94, 1.28, 4.32, 0.5, "b0826b"))
	a.append(_b(7.52, 5.8, -2.52, 0.5, 1.37, 7.49, "8f6f48"))
	a.append(_b(-21.95, 6.14, 12.19, 1.24, 0.5, 1.19, "c9b184"))
	a.append(_b(-19.6, 6.14, 12.19, 1.15, 0.5, 1.19, "c9b184"))
	a.append(_b(-18.14, 6.14, 12.19, 0.61, 0.5, 1.19, "c9b184"))
	a.append(_b(-21.95, 6.62, 12.19, 1.24, 0.5, 1.19, "b8a171"))
	a.append(_b(-19.6, 6.62, 12.19, 1.15, 0.5, 1.19, "b8a171"))
	a.append(_b(-18.14, 6.62, 12.19, 0.61, 0.5, 1.19, "b8a171"))
	a.append(_b(39.82, 7.63, 13.57, 0.5, 0.72, 4.54, "8f989e"))
	a.append(_b(39.85, 7.63, 13.59, 0.5, 0.72, 4.57, "8f989e"))
	a.append(_b(39.44, 7.63, 15.88, 0.83, 0.72, 0.5, "8f989e"))
	a.append(_b(26.16, 4.55, 4.91, 0.5, 0.97, 1.12, "8f6f48"))
	a.append(_b(26.16, 4.55, 4.9, 0.5, 0.97, 1.12, "8f6f48"))
	a.append(_b(14.95, 4.62, -25.55, 1.37, 0.5, 1.67, "9a7b52"))
	a.append(_b(14.91, 4.62, -25.48, 1.43, 0.5, 1.66, "9a7b52"))
	a.append(_b(14.95, 4.59, -25.55, 1.37, 0.5, 1.67, "9a7b52"))
	a.append(_b(14.91, 4.66, -25.48, 1.43, 0.5, 1.66, "9a7b52"))
	a.append(_b(14.89, 4.66, -25.59, 1.4, 0.5, 1.67, "9a7b52"))
	a.append(_b(15.02, 4.73, -25.51, 1.37, 0.5, 1.67, "9a7b52"))
	a.append(_b(14.89, 4.69, -25.59, 1.4, 0.5, 1.67, "9a7b52"))
	a.append(_b(15.02, 4.69, -25.51, 1.37, 0.5, 1.67, "9a7b52"))
	a.append(_b(10.36, 4.41, -20.37, 1.54, 0.5, 0.77, "9a7b52"))
	a.append(_b(10.36, 4.41, -20.4, 1.54, 0.5, 0.77, "9a7b52"))
	a.append(_b(10.36, 4.37, -20.37, 1.54, 0.5, 0.77, "9a7b52"))
	a.append(_b(10.36, 4.44, -20.4, 1.54, 0.5, 0.77, "9a7b52"))
	a.append(_b(10.37, 4.44, -20.3, 1.51, 0.5, 0.72, "9a7b52"))
	a.append(_b(10.51, 4.51, -20.38, 1.54, 0.5, 0.77, "9a7b52"))
	a.append(_b(10.37, 4.48, -20.3, 1.51, 0.5, 0.72, "9a7b52"))
	a.append(_b(10.51, 4.48, -20.38, 1.54, 0.5, 0.77, "9a7b52"))
	a.append(_b(-15.05, 5, 17.59, 0.61, 2.52, 0.5, "8f6f48"))
	a.append(_b(-15.05, 5, 17.55, 0.61, 2.52, 0.5, "8f6f48"))
	a.append(_b(22.7, 7.42, 17.71, 0.5, 0.95, 0.76, "d6bf8f"))
	a.append(_b(37.91, 2.83, 23.22, 0.5, 2.2, 0.79, "d6bf8f"))
	a.append(_b(38.09, 4.84, 23.04, 0.5, 1.84, 1.58, "b0826b"))
	a.append(_b(37.3, 3.74, 22.25, 0.5, 4.03, 3.46, "d6bf8f"))
	a.append(_b(29.21, 8.52, -22.82, 0.76, 0.5, 1.08, "b8a171"))
	a.append(_b(29.97, 8.52, -22.82, 0.76, 0.5, 1.08, "b8a171"))
	a.append(_b(32.53, 8.52, -22.82, 0.76, 0.5, 1.08, "b8a171"))
	a.append(_b(33.28, 8.52, -22.82, 0.76, 0.5, 1.08, "b8a171"))
	a.append(_b(26.01, 8.52, -22.82, 0.68, 0.5, 1.08, "b8a171"))
	a.append(_b(26.69, 8.52, -22.82, 0.68, 0.5, 1.08, "b8a171"))
	a.append(_b(-22.94, 6.66, 29.52, 0.5, 0.61, 1.3, "8f989e"))
	a.append(_b(-22.92, 6.64, 29.52, 0.5, 0.58, 1.3, "8f989e"))
	a.append(_b(19.37, 9.5, 18.29, 0.5, 1.73, 2.16, "d6bf8f"))
	a.append(_b(19.44, 10.66, 18.36, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(31.39, 9.86, 19.37, 2.3, 2.16, 0.5, "c99b82"))
	a.append(_b(-1.15, 4.32, 37.94, 6.34, 2.88, 0.5, "b0826b"))
	a.append(_b(-1.01, 5.47, 33.52, 0.5, 0.58, 3.24, "8f989e"))
	a.append(_b(-0.97, 5.47, 33.52, 0.5, 0.58, 3.24, "8f989e"))
	a.append(_b(36.72, 10.39, -16.63, 0.5, 0.54, 2.3, "c9c3b4"))
	a.append(_b(36.14, 2.95, -1.84, 1.15, 1.58, 0.5, "d6bf8f"))
	a.append(_b(-19.44, 3.53, -9.58, 3.74, 5.04, 0.5, "b0826b"))
	a.append(_b(-2.02, 9.43, -18.22, 0.5, 2.45, 2.3, "93a8be"))
	a.append(_b(25.42, 8.86, -3.96, 2.74, 2.16, 0.5, "d6bf8f"))
	a.append(_b(41.76, 6.01, -30.89, 1.15, 0.5, 0.5, "d6bf8f"))
	a.append(_b(-0.43, 6.98, -40.68, 3.74, 0.57, 0.5, "d6bf8f"))
	a.append(_b(-0.14, 4.07, -40.68, 4.32, 6.41, 0.5, "b0826b"))
	a.append(_b(-4.61, 3.78, -40.68, 4.61, 5.83, 0.5, "b0826b"))
	a.append(_b(-11.09, 7.06, -41.69, 2.3, 2.59, 0.5, "c99b82"))
	a.append(_b(-0.14, 7.27, -41.69, 4.32, 1.01, 0.5, "d6bf8f"))
	a.append(_b(-36.14, 4.9, 20.38, 0.5, 2.59, 8.06, "d6bf8f"))
	a.append(_b(-10.87, 8.93, 0.29, 0.5, 0.58, 1.01, "d6bf8f"))
	a.append(_b(-10.87, 8.93, 1.8, 0.5, 0.58, 2.02, "d6bf8f"))
	a.append(_b(14.69, 8.17, 11.45, 4.61, 0.5, 2.59, "c9b184"))
	a.append(_b(14.69, 8.17, 13.82, 4.61, 0.5, 6.77, "c9b184"))
	a.append(_b(39.53, 7.56, 20.81, 0.72, 3.31, 0.5, "d6bf8f"))
	a.append(_b(39.53, 4, 20.81, 0.72, 3.53, 0.5, "d6bf8f"))
	a.append(_b(38.21, 8.52, -22.82, 1.84, 0.5, 1.08, "b8a171"))
	a.append(_b(36.38, 8.52, -22.82, 1.84, 0.5, 1.08, "b8a171"))
	a.append(_b(3.28, 2.59, 12.02, 1.22, 0.5, 2.02, "b8a171"))
	a.append(_b(16.7, 2.52, 6.91, 5.18, 1.87, 0.5, "d6bf8f"))
	a.append(_b(16.7, 3.71, 6.91, 5.18, 0.5, 0.5, "d6bf8f"))
	a.append(_b(-12.38, 5.04, 8.71, 0.5, 2.88, 2.3, "d6bf8f"))
	a.append(_b(0.47, 9.79, 23.82, 4.25, 2.3, 0.5, "d6bf8f"))
	a.append(_b(24.43, 4.43, 4.52, 0.5, 1.44, 0.76, "8f6f48"))
	a.append(_b(24.46, 4.43, 4.52, 0.5, 1.44, 0.76, "8f6f48"))
	a.append(_b(-9.5, 2.02, -4.18, 0.5, 2.3, 1.87, "b0826b"))
	a.append(_b(20.83, 4.72, -17.86, 1.12, 2.09, 0.5, "8f6f48"))
	a.append(_b(21.64, 5.23, -17.86, 1.35, 3.26, 0.5, "8f6f48"))
	a.append(_b(3.56, -0.18, 12.02, 0.65, 0.5, 2.02, "cfc6b4"))
	a.append(_b(33.84, 9.09, -24.91, 0.5, 0.54, 2.45, "c9c3b4"))
	a.append(_b(41.9, 5.72, 29.81, 0.5, 0.65, 0.72, "b0826b"))
	a.append(_b(41.9, 3.6, 27.67, 0.5, 3.46, 3.56, "b0826b"))
	a.append(_b(45.5, 7.36, -9.43, 0.5, 0.54, 1.15, "c9c3b4"))
	a.append(_b(31.21, 2.23, -5.4, 0.5, 0.72, 1.15, "d6bf8f"))
	a.append(_b(2.6, 1.05, 25.25, 1.42, 2.11, 0.5, "8f6f48"))
	a.append(_b(-41.18, 5.83, -21.02, 0.5, 4.18, 1.01, "b0826b"))
	a.append(_b(-45.5, 7.42, -5.54, 0.5, 2.74, 1.73, "b0826b"))
	a.append(_b(-45.5, 9.5, -5.54, 0.5, 1.15, 2.3, "c99b82"))
	a.append(_b(-47.45, 9.22, -7.78, 0.5, 0.58, 2.16, "d6bf8f"))
	a.append(_b(-47.95, 9.22, -9.43, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(-38.59, 4.18, -20.16, 0.5, 0.86, 0.72, "b8b3a6"))
	a.append(_b(-39.17, 4.18, -20.88, 0.86, 0.86, 0.5, "b8b3a6"))
	a.append(_b(-38.52, 4.18, -10.94, 0.5, 0.86, 2.74, "b8b3a6"))
	a.append(_b(-38.52, 4.18, -7.78, 0.5, 0.86, 3.6, "b8b3a6"))
	a.append(_b(3.67, 3.36, 7.34, 0.5, 2.97, 0.72, "b0826b"))
	a.append(_b(-11.34, 3.94, 6.71, 0.5, 0.68, 1.69, "8f6f48"))
	a.append(_b(-10.84, 3.94, 6.71, 0.5, 0.68, 1.69, "8f6f48"))
	a.append(_b(-12.24, 7.06, -43.63, 0.5, 2.59, 3.89, "c99b82"))
	a.append(_b(-7.63, 7.06, -42.26, 4.61, 2.59, 0.5, "c99b82"))
	a.append(_b(-0.14, 7.31, -41.18, 4.32, 0.5, 1.01, "b8a171"))
	a.append(_b(-27.47, 1.66, -8.14, 5.54, 1.3, 0.5, "d6bf8f"))
	a.append(_b(-34.27, 1.66, -7.92, 8.06, 1.3, 0.5, "d6bf8f"))
	a.append(_b(-32.54, 1.66, -38.81, 4.61, 1.3, 0.5, "d6bf8f"))
	a.append(_b(-36.58, 1.66, -38.88, 3.46, 1.3, 0.5, "d6bf8f"))
	a.append(_b(-42.34, 1.66, -38.74, 8.06, 1.3, 0.5, "d6bf8f"))
	a.append(_b(-49.82, 2.2, -38.38, 6.91, 0.5, 1.15, "c9b184"))
	a.append(_b(-49.82, 1.73, -38.23, 6.91, 1.44, 0.5, "d6bf8f"))
	a.append(_b(-25.57, 0.87, -10.44, 2.55, 0.5, 2.55, "cfc6b4"))
	a.append(_b(-36.84, 0.87, -10.45, 2.55, 0.5, 2.55, "cfc6b4"))
	a.append(_b(-22.99, 4.84, 27.11, 0.5, 1.04, 1.08, "d6bf8f"))
	a.append(_b(-22.54, 5.11, 30.82, 0.5, 3.02, 0.72, "d6bf8f"))
	a.append(_b(52.42, 5.4, 33.05, 0.5, 7.06, 1.15, "b0826b"))
	a.append(_b(52.99, 6.41, 28.08, 0.5, 1.01, 1.44, "d6bf8f"))
	a.append(_b(52.99, 4.82, 28.08, 0.5, 2.16, 1.44, "d6bf8f"))
	a.append(_b(29.38, 8.14, 47.23, 0.5, 6.19, 7.34, "93a8be"))
	a.append(_b(31.54, 5.98, 44.57, 4.03, 1.87, 0.5, "d6bf8f"))
	a.append(_b(37.01, 5.9, 47.16, 3.74, 1.73, 0.5, "d6bf8f"))
	a.append(_b(42.62, 6.19, 49.82, 0.5, 2.3, 4.46, "d6bf8f"))
	a.append(_b(51.98, 9.79, 45.72, 2.59, 0.58, 0.5, "d6bf8f"))
	a.append(_b(50.54, 9.79, 46.87, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(-34.49, 3.96, 41.69, 1.87, 0.72, 0.5, "c9c3b4"))
	a.append(_b(47.23, 11.09, 37.37, 0.5, 2.02, 1.73, "c99b82"))
	a.append(_b(47.38, 9.83, 37.51, 2.02, 0.5, 2.02, "b8a171"))
	a.append(_b(49.9, 10.51, 36.72, 2.45, 0.58, 0.5, "d6bf8f"))
	a.append(_b(10.24, 9.07, 29, 0.94, 2.02, 0.5, "d6bf8f"))
	a.append(_b(-2.34, 4.86, -28.91, 8.42, 0.5, 2.95, "c9b184"))
	a.append(_b(-6.55, 3.82, -28.3, 0.5, 3.89, 1.73, "b0826b"))
	a.append(_b(-4.32, 4.9, -38.09, 0.5, 1.44, 5.18, "b0826b"))
	a.append(_b(-8.71, 3.1, -36.29, 3.6, 2.45, 0.5, "d6bf8f"))
	a.append(_b(-18.72, 5.9, 36.58, 4.61, 2.59, 0.5, "b0826b"))
	a.append(_b(-29.66, 9.22, 24.26, 0.5, 0.58, 1.44, "d6bf8f"))
	a.append(_b(-28.94, 9.22, 25.42, 0.5, 0.58, 0.86, "d6bf8f"))
	a.append(_b(-29.52, 9.22, 26.42, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(-28.94, 3.96, 28.04, 2.3, 0.5, 2.52, "cfc6b4"))
	a.append(_b(-32.18, 4.9, 31.25, 0.5, 2.59, 1.58, "b0826b"))
	a.append(_b(0.43, 9.79, -0.79, 0.5, 2.3, 0.86, "93a8be"))
	a.append(_b(-0.86, 10.22, 0.5, 0.5, 3.17, 1.15, "93a8be"))
	a.append(_b(-32.22, 9.65, 31.21, 0.5, 0.58, 0.65, "d6bf8f"))
	a.append(_b(-34.78, 5.47, 32.54, 0.5, 2.02, 1.01, "8f6f48"))
	a.append(_b(-34.99, 11.52, 37.01, 0.5, 0.58, 3.89, "d6bf8f"))
	a.append(_b(-36.86, 11.74, 38.66, 2.88, 1.01, 0.5, "d6bf8f"))
	a.append(_b(-35.86, 7.06, 42.91, 0.5, 1.44, 1.01, "b0826b"))
	a.append(_b(-35.86, 6.05, 42.05, 0.5, 3.46, 0.72, "b0826b"))
	a.append(_b(-35.86, 5.33, 42.91, 0.5, 2.02, 1.01, "8f6f48"))
	a.append(_b(12.82, 9.65, 42.55, 3.17, 3.74, 0.5, "d6bf8f"))
	a.append(_b(-33.55, 3.96, 43.56, 0.5, 0.72, 3.74, "c9c3b4"))
	a.append(_b(-26.21, 8.28, 36.5, 0.5, 3.89, 1.15, "d6bf8f"))
	a.append(_b(-26.21, 4.82, 36.5, 0.5, 2.74, 1.15, "b0826b"))
	a.append(_b(6.91, 4.9, 23.83, 0.5, 0.58, 2.88, "8f6f48"))
	a.append(_b(10.22, 6.09, -4.23, 0.5, 0.78, 4.07, "8f6f48"))
	a.append(_b(12.53, 9.29, 40.03, 2.59, 3.02, 0.5, "d6bf8f"))
	a.append(_b(40.03, 5.8, -31.5, 2.3, 0.5, 1.08, "c9b184"))
	a.append(_b(40.03, 5.72, -30.67, 2.3, 0.5, 2.16, "b8a171"))
	a.append(_b(40.03, 5.72, -31.32, 2.3, 1.08, 0.5, "d6bf8f"))
	a.append(_b(2.57, 5.88, 24.34, 0.5, 1.39, 1.01, "c9c3b4"))
	a.append(_b(2.57, 6.24, 23.19, 0.5, 0.67, 1.28, "c9c3b4"))
	a.append(_b(1.57, 6.24, 22.55, 2, 0.67, 0.5, "c9c3b4"))
	a.append(_b(1.33, 5.53, 23.04, 1.51, 0.68, 0.5, "8f6f48"))
	a.append(_b(4.62, 4.27, 7.78, 0.5, 1.33, 1.1, "8f989e"))
	a.append(_b(4.63, 4.27, 7.8, 0.5, 1.33, 1.1, "8f989e"))
	a.append(_b(-0.36, 9.29, -6.77, 0.72, 1.3, 0.5, "d6bf8f"))
	a.append(_b(4.97, 7.16, -30.13, 0.86, 6.84, 0.5, "d6bf8f"))
	a.append(_b(12.02, 7.16, -26.6, 0.86, 6.84, 0.5, "d6bf8f"))
	a.append(_b(12.53, 11.3, -7.99, 0.5, 0.72, 1.44, "d6bf8f"))
	a.append(_b(33.62, 6.16, 23.6, 2.16, 0.5, 0.5, "d6bf8f"))
	a.append(_b(35.06, 6.16, 23.74, 0.72, 0.5, 0.5, "d6bf8f"))
	a.append(_b(31.39, 7.13, 23.9, 0.86, 1.01, 0.5, "c99b82"))
	a.append(_b(28.94, 3.1, 22.97, 0.5, 2.02, 0.72, "8f6f48"))
	a.append(_b(28.69, 9.76, 22.93, 1.94, 0.5, 1.94, "9a7b52"))
	a.append(_b(17.57, 8.14, 35.93, 0.5, 1.01, 3.46, "d6bf8f"))
	a.append(_b(28.69, 8.06, 22.93, 0.5, 0.58, 1.87, "8f989e"))
	a.append(_b(28.13, 8.06, 21.55, 0.5, 0.58, 0.76, "8f989e"))
	a.append(_b(17.42, 4.75, 29.3, 0.5, 1.15, 0.86, "b0826b"))
	a.append(_b(-20.38, 3.89, 27.5, 0.5, 0.86, 2.16, "b8b3a6"))
	a.append(_b(-2.66, 6.37, -39.96, 0.65, 1.37, 0.5, "b0826b"))
	a.append(_b(-2.66, 2.52, -39.96, 0.65, 3.31, 0.5, "b0826b"))
	a.append(_b(-6.55, 3.96, -39.96, 0.65, 6.19, 0.5, "b0826b"))
	a.append(_b(-7.16, 3.82, -27.36, 1.08, 3.89, 0.5, "b0826b"))
	a.append(_b(14.69, 11.3, -5.83, 1.44, 0.72, 0.5, "d6bf8f"))
	a.append(_b(-22.9, 11.23, 15.98, 0.86, 2.02, 0.5, "d6bf8f"))
	a.append(_b(12.46, 5.49, 25.38, 3.31, 0.61, 0.5, "8f6f48"))
	a.append(_b(9, 5.49, 25.38, 3.31, 0.61, 0.5, "8f6f48"))
	a.append(_b(-8.71, 3.78, -39.02, 3.6, 5.83, 0.5, "b0826b"))
	a.append(_b(43.49, 5.04, 26.35, 2.3, 0.5, 0.79, "c9b184"))
	a.append(_b(43.49, 5.11, 26.35, 2.3, 0.5, 0.79, "c9b184"))
	a.append(_b(51.7, 3.78, 28.08, 0.86, 0.5, 2.74, "b8a171"))
	a.append(_b(32.83, 6.88, -13.61, 5.18, 0.5, 2.59, "c9b184"))
	a.append(_b(33.12, 9.07, 30.6, 2.88, 2.3, 0.5, "d6bf8f"))
	a.append(_b(23.62, 2.75, 17.64, 1.15, 1.76, 0.5, "b0826b"))
	a.append(_b(21.55, 8.78, 11.28, 0.61, 2.59, 0.5, "93a8be"))
	a.append(_b(20.88, 7.85, 10.94, 0.72, 0.72, 0.5, "93a8be"))
	a.append(_b(22.21, 7.85, 11.61, 0.72, 0.72, 0.5, "93a8be"))
	a.append(_b(21.74, 3.46, 11.09, 3.74, 0.72, 0.5, "d6bf8f"))
	a.append(_b(16.7, 3.71, 7.13, 5.18, 0.5, 0.5, "d6bf8f"))
	a.append(_b(11.34, 3.71, 7.11, 4.97, 0.5, 0.5, "d6bf8f"))
	a.append(_b(7.88, 3.71, 7.19, 1.37, 0.5, 0.5, "d6bf8f"))
	a.append(_b(4.1, 3.36, 6.91, 0.72, 2.97, 0.5, "b0826b"))
	a.append(_b(8.35, 4.79, 11.95, 0.5, 2.02, 1.01, "d6bf8f"))
	a.append(_b(8.35, 6.08, 11.95, 0.5, 0.58, 1.01, "d6bf8f"))
	a.append(_b(8.06, 6.09, -4.23, 0.5, 0.78, 4.07, "8f6f48"))
	a.append(_b(7.67, 5.58, 18.72, 0.5, 0.79, 0.72, "d6bf8f"))
	a.append(_b(7.67, 5.58, 20.16, 0.5, 0.79, 0.72, "d6bf8f"))
	a.append(_b(7.2, 3.71, 20.85, 0.5, 0.5, 2.11, "b0826b"))
	a.append(_b(12.46, 5.49, 25.31, 3.31, 0.61, 0.5, "8f6f48"))
	a.append(_b(9, 5.49, 25.31, 3.31, 0.61, 0.5, "8f6f48"))
	a.append(_b(31.1, 9.07, 15.34, 0.5, 2.59, 1.15, "c99b82"))
	a.append(_b(20.23, 4.68, -17.3, 0.5, 2.02, 1.12, "8f6f48"))
	a.append(_b(0.58, 7.56, -10.87, 0.5, 2.16, 1.15, "d6bf8f"))
	a.append(_b(3.6, 7.94, -10.58, 0.65, 0.5, 1.73, "b8a171"))
	a.append(_b(3.6, 7.51, -10.58, 0.72, 0.5, 1.73, "c9b184"))
	a.append(_b(3.6, 8.08, -8.86, 0.65, 0.5, 1.73, "b8a171"))
	a.append(_b(3.6, 7.65, -8.86, 0.72, 0.5, 1.73, "c9b184"))
	a.append(_b(-22.46, 9.61, 9.72, 1.73, 0.5, 2.3, "c9b184"))
	a.append(_b(-0.36, 10.87, -6.8, 2.16, 1.87, 0.5, "d6bf8f"))
	a.append(_b(5.4, 9.29, -5.62, 0.5, 1.3, 1.15, "d6bf8f"))
	a.append(_b(12.28, 3.89, 22.43, 3.96, 2.59, 0.5, "d6bf8f"))
	a.append(_b(7.06, 1.3, 22.43, 3.89, 2.59, 0.5, "d6bf8f"))
	a.append(_b(11.52, 9.79, 34.78, 0.5, 3.46, 0.86, "c99b82"))
	a.append(_b(3.96, 8.96, 16.49, 0.5, 0.5, 1.15, "d6bf8f"))
	a.append(_b(1.22, 11.52, 1.44, 0.5, 0.58, 3.02, "93a8be"))
	a.append(_b(2.38, 9.79, 0.29, 0.5, 2.3, 3.02, "93a8be"))
	a.append(_b(5.26, 5.89, 2.12, 2.59, 0.5, 0.65, "c9b184"))
	a.append(_b(14.69, 11.3, -5.33, 1.44, 0.72, 0.5, "d6bf8f"))
	a.append(_b(17.35, 11.3, -7.99, 0.5, 0.72, 1.44, "d6bf8f"))
	a.append(_b(12.02, 11.3, -7.99, 0.5, 0.72, 1.44, "d6bf8f"))
	a.append(_b(14.69, 11.3, -10.66, 1.44, 0.72, 0.5, "d6bf8f"))
	a.append(_b(20.74, 8.1, 14.76, 0.5, 1.08, 2.3, "b0826b"))
	a.append(_b(20.83, 4.72, -16.67, 1.12, 2.09, 0.5, "8f6f48"))
	a.append(_b(20.2, 4.68, -17.3, 0.5, 2.02, 1.12, "8f6f48"))
	a.append(_b(-15.26, 6.55, -2.66, 2.3, 1.87, 0.5, "b0826b"))
	a.append(_b(12.28, 3.89, 25.24, 3.96, 2.59, 0.5, "d6bf8f"))
	a.append(_b(7.06, 1.3, 25.24, 3.89, 2.59, 0.5, "d6bf8f"))
	a.append(_b(5.83, 5.29, 23.83, 2.74, 0.5, 2.88, "b8a171"))
	a.append(_b(-7.78, 11.34, 10.85, 0.77, 0.5, 0.77, "c9b184"))
	a.append(_b(-22.9, 5.33, 15.26, 0.86, 3.46, 0.5, "d6bf8f"))
	a.append(_b(-22.9, 9.72, 15.26, 0.86, 5.04, 0.5, "d6bf8f"))
	a.append(_b(-27.5, 4.86, 19.26, 0.5, 2.52, 2.23, "d6bf8f"))
	a.append(_b(-10.58, 1.55, -9.58, 0.5, 1.08, 8.93, "b0826b"))
	a.append(_b(-14.04, 1.55, -15.12, 4.75, 1.08, 0.5, "b0826b"))
	a.append(_b(-11.16, 1.55, -14.54, 0.5, 1.08, 1.3, "b0826b"))
	a.append(_b(-9.5, 2.05, -23.98, 0.5, 2.09, 6.91, "b0826b"))
	a.append(_b(-18.13, 4.07, 31.67, 1.12, 0.94, 0.5, "d6bf8f"))
	a.append(_b(-20.52, 4.86, 31.39, 1.3, 2.52, 0.5, "d6bf8f"))
	a.append(_b(-21.82, 5.04, 31.25, 1.3, 2.88, 0.5, "d6bf8f"))
	a.append(_b(-19.28, 4.97, 31.53, 1.19, 2.74, 0.5, "d6bf8f"))
	a.append(_b(5.1, 4.72, -29.9, 0.99, 2.23, 0.5, "8f6f48"))
	a.append(_b(5.08, 4.79, -29.82, 0.99, 2.09, 0.5, "8f6f48"))
	a.append(_b(5.57, 4.72, -29.23, 0.5, 2.23, 0.99, "8f6f48"))
	a.append(_b(5.5, 4.72, -29.24, 0.5, 2.23, 0.99, "8f6f48"))
	a.append(_b(4.91, 4.07, -28.76, 0.99, 0.65, 0.5, "8f6f48"))
	a.append(_b(4.49, 4.72, -29.41, 0.5, 1.94, 0.85, "8f989e"))
	a.append(_b(4.47, 4.72, -29.42, 0.5, 1.94, 0.85, "8f989e"))
	a.append(_b(-20.88, 6.55, -14.11, 0.86, 0.72, 0.5, "d6bf8f"))
	a.append(_b(-18.43, 6.55, -14.11, 1.73, 0.72, 0.5, "d6bf8f"))
	a.append(_b(-18.43, 6.55, -9.65, 1.73, 0.72, 0.5, "d6bf8f"))
	a.append(_b(-20.88, 6.55, -9.65, 0.86, 0.72, 0.5, "d6bf8f"))
	a.append(_b(-20.2, 5.98, -12.96, 1.8, 0.5, 0.86, "9a7b52"))
	a.append(_b(-20.2, 5.98, -10.8, 1.8, 0.5, 0.86, "9a7b52"))
	a.append(_b(-18.26, 7.7, -32.87, 0.5, 0.72, 1, "d6bf8f"))
	a.append(_b(-15.12, 7.7, -33.05, 1.43, 0.72, 0.5, "d6bf8f"))
	a.append(_b(-15.73, 4.68, -34.07, 3.24, 5.04, 0.5, "b0826b"))
	a.append(_b(-16.98, 7.7, -34.73, 0.75, 0.72, 0.5, "d6bf8f"))
	a.append(_b(-14.9, 7.7, -33.54, 1.57, 0.72, 0.5, "d6bf8f"))
	a.append(_b(-15.98, 4.54, -29.89, 0.5, 4.75, 1.5, "b0826b"))
	a.append(_b(-16.85, 7.7, -30.06, 1.43, 0.72, 0.5, "d6bf8f"))
	a.append(_b(-18.04, 4.68, -30.08, 3.24, 5.04, 0.5, "b0826b"))
	a.append(_b(-17.16, 7.7, -29.64, 1.5, 0.72, 0.5, "d6bf8f"))
	a.append(_b(-19.25, 7.7, -30.83, 0.82, 0.72, 0.5, "d6bf8f"))
	a.append(_b(29.23, 3.48, 11.81, 1.15, 0.5, 7.34, "cfc6b4"))
	a.append(_b(29.23, 3.48, 3.67, 1.15, 0.5, 8.93, "cfc6b4"))
	a.append(_b(45.07, 4.75, 32.94, 6.05, 0.86, 0.5, "d6bf8f"))
	a.append(_b(37.58, 4.75, 34.09, 8.93, 0.86, 0.5, "d6bf8f"))
	a.append(_b(-15.81, 3.78, -24.7, 0.5, 5.83, 8.93, "b0826b"))
	a.append(_b(-15.8, 6.2, -24.73, 0.5, 1.15, 8.86, "d6bf8f"))
	a.append(_b(-12.75, 3.78, -33.5, 0.5, 5.83, 7.73, "b0826b"))
	a.append(_b(49.59, 4.18, 36.05, 0.5, 2.02, 6.35, "d6bf8f"))
	a.append(_b(-19.44, 1.58, -38.91, 3.74, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-25.78, 1.58, -38.77, 8.93, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-41.99, 2.23, -22.79, 7.37, 2.74, 0.5, "d6bf8f"))
	a.append(_b(-49.48, 2.23, -27.4, 7.6, 2.74, 0.5, "d6bf8f"))
	a.append(_b(-17.38, 5.87, -20, 0.5, 0.51, 0.69, "d6bf8f"))
	a.append(_b(-16.81, 6.45, -24.73, 0.5, 1.5, 8.86, "d6bf8f"))
	a.append(_b(-16.95, 5.91, -20.05, 1.23, 0.5, 0.78, "b8a171"))
	a.append(_b(-16.37, 6.48, -24.73, 2.21, 0.5, 8.86, "b8a171"))
	a.append(_b(-16.88, 6.41, -24.73, 1.22, 0.5, 8.86, "c9b184"))
	a.append(_b(47.34, 7.23, -38.09, 1.51, 0.52, 0.5, "d6bf8f"))
	a.append(_b(42.74, 6.94, -40.75, 7.73, 0.91, 0.5, "d6bf8f"))
	a.append(_b(40, 6.8, -41.69, 2.24, 0.5, 2.59, "b8a171"))
	a.append(_b(44.23, 7.06, -38.81, 7.73, 0.5, 5.76, "b8a171"))
	a.append(_b(42.74, 6.9, -40.84, 7.73, 0.5, 4.58, "c9b184"))
	a.append(_b(22.66, 16.99, -27.79, 2.77, 1.73, 0.5, "d6bf8f"))
	a.append(_b(16.81, 16.99, -27.79, 8.93, 1.73, 0.5, "d6bf8f"))
	a.append(_b(44.23, 6.74, -38.16, 7.73, 0.63, 0.5, "d6bf8f"))
	a.append(_b(43.13, 5.15, 29.79, 2.45, 0.5, 0.76, "c9b184"))
	a.append(_b(48.82, 5.15, 29.79, 8.93, 0.5, 0.76, "c9b184"))
	a.append(_b(43.13, 3.6, 29.45, 2.45, 3.46, 0.5, "b0826b"))
	a.append(_b(48.82, 3.6, 29.45, 8.93, 3.46, 0.5, "b0826b"))
	a.append(_b(22.28, 1.73, -35.5, 0.79, 1.73, 0.5, "b0826b"))
	a.append(_b(22.28, 7.06, -35.5, 0.79, 8.93, 0.5, "b0826b"))
	a.append(_b(-5.33, 5.15, -31.75, 2.59, 0.79, 0.5, "b0826b"))
	a.append(_b(0.43, 5.18, -31.75, 8.93, 0.73, 0.5, "b0826b"))
	a.append(_b(46.6, 4.18, 33.28, 0.5, 2.02, 0.74, "d6bf8f"))
	a.append(_b(50.12, 4.18, 36.8, 0.5, 2.02, 6.31, "d6bf8f"))
	a.append(_b(46.81, 9.83, 38.82, 0.89, 0.5, 1.17, "c9b184"))
	a.append(_b(50.12, 9.83, 42.42, 6.31, 0.5, 6.6, "c9b184"))
	a.append(_b(-25.2, 2.23, -4.68, 8.35, 2.74, 0.5, "d6bf8f"))
	a.append(_b(-33.84, 2.23, -4.68, 8.93, 2.74, 0.5, "d6bf8f"))
	a.append(_b(22.75, 1.73, -36.07, 0.5, 1.73, 1.01, "b0826b"))
	a.append(_b(22.75, 7.06, -36.07, 0.5, 8.93, 1.01, "b0826b"))
	a.append(_b(35.21, 12.4, -24.55, 3.89, 0.54, 0.5, "c9c3b4"))
	a.append(_b(28.8, 12.4, -24.55, 8.93, 0.54, 0.5, "c9c3b4"))
	a.append(_b(38.88, 1.58, -28.44, 0.5, 1.44, 2.3, "b0826b"))
	a.append(_b(38.88, 6.77, -28.44, 0.5, 8.93, 2.3, "b0826b"))
	a.append(_b(-15.7, 6.52, -29.65, 1.42, 0.5, 0.98, "c9b184"))
	a.append(_b(-13.18, 6.52, -33.5, 5.33, 0.5, 7.73, "c9b184"))
	a.append(_b(-16.42, 3.2, -6.19, 0.5, 4.68, 2.16, "b0826b"))
	a.append(_b(-16.42, 3.2, -11.74, 0.5, 4.68, 8.93, "b0826b"))
	a.append(_b(45.06, 5.08, 33.01, 6.07, 0.5, 1.07, "c9b184"))
	a.append(_b(37.58, 5.08, 34.16, 8.93, 0.5, 1.51, "c9b184"))
	a.append(_b(50.12, 5.08, 36.74, 6.31, 0.5, 6.44, "c9b184"))
	a.append(_b(16.94, 3.28, -22.12, 1.62, 0.5, 2.27, "cfc6b4"))
	a.append(_b(14.45, 3.28, -17.31, 4.64, 0.5, 7.99, "cfc6b4"))
	a.append(_b(7.62, 3.28, -27.59, 2.99, 0.5, 1.98, "cfc6b4"))
	a.append(_b(12.95, 3.28, -24.93, 8.31, 0.5, 4.64, "cfc6b4"))
	a.append(_b(-38.3, 2.23, -7.99, 0.5, 2.74, 7.2, "d6bf8f"))
	a.append(_b(-38.3, 2.23, -16.06, 0.5, 2.74, 8.93, "d6bf8f"))
	a.append(_b(-16.99, 5.37, -6.19, 1.15, 0.5, 2.16, "c9b184"))
	a.append(_b(-16.99, 5.37, -11.74, 1.15, 0.5, 8.93, "c9b184"))
	a.append(_b(3.6, 5.37, -33.62, 2.59, 0.5, 3.74, "cfc6b4"))
	a.append(_b(-2.16, 5.37, -33.62, 8.93, 0.5, 3.74, "cfc6b4"))
	a.append(_b(34.78, 4.93, -29.66, 8.21, 0.5, 4.75, "cfc6b4"))
	a.append(_b(26.21, 4.93, -29.66, 8.93, 0.5, 4.75, "cfc6b4"))
	a.append(_b(46.84, 14.29, 4.97, 2.52, 0.5, 8.93, "c9b184"))
	a.append(_b(46.84, 14.29, -11.34, 2.52, 0.5, 5.83, "c9b184"))
	a.append(_b(46.84, 14.29, -3.96, 2.52, 0.5, 8.93, "c9b184"))
	a.append(_b(43.06, 2.66, 5.54, 0.5, 1.87, 6.34, "d6bf8f"))
	a.append(_b(43.06, 2.66, -2.09, 0.5, 1.87, 8.93, "d6bf8f"))
	a.append(_b(25.67, 6.23, -39.37, 7.99, 0.5, 4.91, "c9b184"))
	a.append(_b(34.41, 6.23, -41.92, 8.95, 0.5, 2.42, "c9b184"))
	a.append(_b(16.13, 3.21, -22.12, 1.3, 0.5, 1.63, "cfc6b4"))
	a.append(_b(13.9, 3.21, -17.47, 4.44, 0.5, 8.31, "cfc6b4"))
	a.append(_b(7.29, 3.21, -26.94, 1.7, 0.5, 1.34, "cfc6b4"))
	a.append(_b(11.97, 3.21, -24.6, 8.31, 0.5, 4.64, "cfc6b4"))
	a.append(_b(-13.54, 3.35, -5.62, 5.76, 0.5, 1.01, "cfc6b4"))
	a.append(_b(-13.54, 3.35, -10.58, 5.76, 0.5, 8.93, "cfc6b4"))
	a.append(_b(17.8, 3.35, -21.42, 1.84, 0.5, 3.67, "cfc6b4"))
	a.append(_b(15.57, 3.35, -15.12, 6.3, 0.5, 8.93, "cfc6b4"))
	a.append(_b(17.55, 3.35, -21.72, 2.34, 0.5, 3.71, "cfc6b4"))
	a.append(_b(14.8, 3.35, -16.03, 4.44, 0.5, 8.31, "cfc6b4"))
	a.append(_b(7.94, 3.35, -28.24, 4.29, 0.5, 2.63, "cfc6b4"))
	a.append(_b(13.92, 3.35, -25.25, 8.31, 0.5, 4.64, "cfc6b4"))
	a.append(_b(44.57, 3.35, 5.54, 2.74, 0.5, 6.34, "cfc6b4"))
	a.append(_b(44.57, 3.35, -2.09, 2.74, 0.5, 8.93, "cfc6b4"))
	a.append(_b(34.7, 8.25, -28.44, 8.35, 0.5, 2.3, "c9b184"))
	a.append(_b(26.06, 8.25, -28.44, 8.93, 0.5, 2.3, "c9b184"))
	a.append(_b(-0.14, 1.4, 16.34, 2.59, 2.23, 0.5, "d6bf8f"))
	a.append(_b(49.82, 6.12, 25.99, 6.91, 0.72, 0.5, "d6bf8f"))
	a.append(_b(49.82, 3.74, 25.99, 6.91, 4.03, 0.5, "d6bf8f"))
	a.append(_b(45.79, 4.1, 25.99, 1.15, 4.75, 0.5, "d6bf8f"))
	a.append(_b(42.62, 3.35, 17.64, 0.86, 0.5, 2.59, "cfc6b4"))
	a.append(_b(44.28, 3.35, 18.43, 1.87, 0.5, 1.01, "cfc6b4"))
	a.append(_b(44.86, 3.35, 17.14, 3.02, 0.5, 1.58, "cfc6b4"))
	a.append(_b(42.05, 2.66, 19.08, 6.34, 1.87, 0.5, "b0826b"))
	a.append(_b(23.04, 6.55, 31.03, 0.5, 1.01, 1.44, "d6bf8f"))
	a.append(_b(23.04, 9.94, 29.59, 0.5, 4.03, 1.3, "d6bf8f"))
	a.append(_b(27.79, 3.93, 30.89, 1.15, 0.5, 2.3, "cfc6b4"))
	a.append(_b(25.34, 3.93, 31.03, 3.46, 0.5, 2.59, "cfc6b4"))
	a.append(_b(30.53, 3.93, 31.03, 4.03, 0.5, 2.59, "cfc6b4"))
	a.append(_b(26.35, 4.46, 29.74, 0.86, 0.58, 0.5, "d6bf8f"))
	a.append(_b(24.48, 4.46, 29.74, 0.86, 0.58, 0.5, "d6bf8f"))
	a.append(_b(31.03, 6.77, 29.74, 1.3, 0.58, 0.5, "d6bf8f"))
	a.append(_b(25.42, 5.68, 29.74, 1.01, 2.75, 0.5, "d6bf8f"))
	a.append(_b(32.11, 5.68, 29.74, 0.86, 2.75, 0.5, "d6bf8f"))
	a.append(_b(28.58, 5.68, 29.74, 3.6, 2.75, 0.5, "d6bf8f"))
	a.append(_b(28.08, 6.81, 31.03, 8.93, 0.5, 2.59, "9a7b52"))
	a.append(_b(27.5, 7.67, 31.68, 8.93, 0.5, 3.89, "c9b184"))
	a.append(_b(33.26, 7.67, 31.68, 2.59, 0.5, 3.89, "c9b184"))
	a.append(_b(34.56, 7.42, 32.83, 0.5, 0.72, 1.58, "d6bf8f"))
	a.append(_b(29.02, 5.46, 32.62, 1.3, 2.32, 0.5, "d6bf8f"))
	a.append(_b(31.68, 5.46, 32.62, 1.73, 2.32, 0.5, "d6bf8f"))
	a.append(_b(34.56, 6.41, 33.12, 0.5, 1.3, 1.01, "d6bf8f"))
	a.append(_b(34.56, 4.97, 33.12, 0.5, 1.58, 1.01, "d6bf8f"))
	a.append(_b(30.24, 4.97, 32.69, 1.15, 1.58, 0.5, "d6bf8f"))
	a.append(_b(24.48, 6.62, 32.33, 1.15, 0.86, 0.5, "d6bf8f"))
	a.append(_b(26.14, 5.68, 32.33, 2.16, 2.75, 0.5, "d6bf8f"))
	a.append(_b(23.47, 5.68, 32.33, 0.86, 2.75, 0.5, "d6bf8f"))
	a.append(_b(24.48, 4.97, 32.4, 1.15, 1.58, 0.5, "d6bf8f"))
	a.append(_b(32.54, 5.68, 31.03, 0.5, 2.75, 2.59, "d6bf8f"))
	a.append(_b(34.56, 2.95, 32.83, 0.5, 2.45, 1.58, "d6bf8f"))
	a.append(_b(31.03, 7.34, 28.87, 1.44, 0.86, 0.5, "d6bf8f"))
	a.append(_b(29.52, 5.98, 28.87, 1.44, 3.6, 0.5, "d6bf8f"))
	a.append(_b(33.12, 5.54, 28.87, 2.59, 4.46, 0.5, "d6bf8f"))
	a.append(_b(31.03, 6.41, 29.02, 1.01, 0.72, 0.5, "b0826b"))
	a.append(_b(27.86, 6.77, 29.45, 1.87, 2.02, 0.5, "d6bf8f"))
	a.append(_b(25.42, 6.77, 29.45, 0.72, 2.02, 0.5, "d6bf8f"))
	a.append(_b(23.47, 6.7, 29.45, 0.86, 2.16, 0.5, "d6bf8f"))
	a.append(_b(28.51, 6.66, 19.87, 1.15, 0.5, 3.31, "c9b184"))
	a.append(_b(33.55, 8.53, 19.01, 8.93, 0.5, 5.33, "c9b184"))
	a.append(_b(38.45, 8.53, 19.01, 0.86, 0.5, 5.33, "c9b184"))
	a.append(_b(22.75, 6.84, 31.03, 0.5, 1.58, 1.44, "b0826b"))
	a.append(_b(21.6, 5.26, 29.74, 2.3, 1.87, 0.5, "b0826b"))
	a.append(_b(21.6, 11.85, 31.68, 2.3, 0.5, 3.89, "c9b184"))
	a.append(_b(21.6, 5.26, 32.33, 2.3, 1.87, 0.5, "b0826b"))
	a.append(_b(21.6, 3.93, 31.03, 2.3, 0.5, 2.59, "cfc6b4"))
	a.append(_b(21.6, 11.85, 26.78, 2.3, 0.5, 5.9, "c9b184"))
	a.append(_b(21.24, 8.39, 22.75, 1.58, 0.5, 2.16, "c9b184"))
	a.append(_b(21.24, 8.39, 19.01, 1.58, 0.5, 5.33, "c9b184"))
	a.append(_b(16.42, 10.08, 22.39, 1.15, 0.58, 0.5, "d6bf8f"))
	a.append(_b(2.66, 3.82, 22.39, 1.3, 1.58, 0.5, "b0826b"))
	a.append(_b(8.06, 7.6, 22.39, 1.73, 2.09, 0.5, "d6bf8f"))
	a.append(_b(19.8, 9.5, 22.39, 1.3, 1.73, 0.5, "d6bf8f"))
	a.append(_b(3.89, 2.38, 22.39, 1.15, 4.46, 0.5, "b0826b"))
	a.append(_b(5.83, 2.66, 22.39, 2.74, 5.04, 0.5, "b0826b"))
	a.append(_b(18, 9.5, 22.39, 2.02, 1.73, 0.5, "d6bf8f"))
	a.append(_b(17.86, 7.92, 33.12, 0.5, 0.58, 1.01, "d6bf8f"))
	a.append(_b(17.86, 10.44, 31.03, 0.5, 3.31, 2.59, "d6bf8f"))
	a.append(_b(17.86, 10.15, 32.98, 0.5, 3.89, 1.3, "d6bf8f"))
	a.append(_b(17.86, 11.66, 27, 0.5, 0.86, 2.88, "d6bf8f"))
	a.append(_b(19.51, 5.26, 29.74, 1.87, 1.87, 0.5, "b0826b"))
	a.append(_b(19.51, 3.93, 31.03, 1.87, 0.5, 2.59, "cfc6b4"))
	a.append(_b(19.51, 5.26, 32.33, 1.87, 1.87, 0.5, "b0826b"))
	a.append(_b(19.15, 11.85, 32.98, 2.59, 0.5, 1.3, "c9b184"))
	a.append(_b(18, 8.14, 31.03, 0.5, 1.01, 2.3, "d6bf8f"))
	a.append(_b(19.22, 11.85, 31.03, 2.45, 0.5, 2.59, "c9b184"))
	a.append(_b(19.8, 11.85, 26.78, 1.3, 0.5, 5.9, "c9b184"))
	a.append(_b(18.58, 11.85, 27, 1.15, 0.5, 5.47, "c9b184"))
	a.append(_b(19.15, 9.5, 23.11, 0.5, 1.73, 1.44, "8f6f48"))
	a.append(_b(19.8, 8.39, 23.11, 1.3, 0.5, 1.44, "c9b184"))
	a.append(_b(19.01, 9.5, 23.11, 0.5, 1.73, 1.44, "8f6f48"))
	a.append(_b(2.59, 7.49, 26.57, 0.5, 0.86, 1.73, "d6bf8f"))
	a.append(_b(2.59, 6.55, 23.98, 0.5, 2.74, 2.88, "d6bf8f"))
	a.append(_b(2.59, 7.78, 34.24, 0.5, 0.58, 1.08, "d6bf8f"))
	a.append(_b(2.59, 6.66, 29.59, 0.5, 2.81, 3.17, "d6bf8f"))
	a.append(_b(2.59, 5.44, 32.51, 0.5, 5.11, 2.23, "d6bf8f"))
	a.append(_b(9.5, 11.41, 31.39, 3.46, 0.5, 3.31, "c9b184"))
	a.append(_b(9.58, 11.41, 33.91, 3.31, 0.5, 1.73, "c9b184"))
	a.append(_b(3.17, 11.23, 30.38, 0.5, 0.58, 5.33, "d6bf8f"))
	a.append(_b(5.47, 11.41, 30.38, 4.61, 0.5, 5.33, "c9b184"))
	a.append(_b(6.77, 6.95, 28.3, 1.01, 0.5, 0.86, "c9b184"))
	a.append(_b(6.77, 5.01, 28.33, 1.01, 0.5, 0.79, "9a7b52"))
	a.append(_b(6.26, 6.48, 28.3, 0.5, 1.44, 0.86, "d6bf8f"))
	a.append(_b(7.27, 6.48, 28.3, 0.5, 1.44, 0.86, "d6bf8f"))
	a.append(_b(6.77, 6.48, 28.73, 1.01, 1.44, 0.5, "8f6f48"))
	a.append(_b(7.27, 5.51, 28.3, 0.5, 0.5, 0.86, "d6bf8f"))
	a.append(_b(6.26, 5.51, 28.3, 0.5, 0.5, 0.86, "d6bf8f"))
	a.append(_b(6.77, 5.51, 28.73, 1.01, 0.5, 0.5, "8f6f48"))
	a.append(_b(2.88, 7.56, 26.57, 0.5, 1.01, 1.73, "d6bf8f"))
	a.append(_b(11.43, 3.78, 25.27, 4.86, 2.38, 0.5, "b0826b"))
	a.append(_b(3.53, 2.38, 25.27, 1.87, 4.46, 0.5, "b0826b"))
	a.append(_b(8.51, 2.56, 25.27, 8.1, 4.82, 0.5, "b0826b"))
	a.append(_b(3.85, -0.25, 23.83, 2.52, 0.5, 2.88, "cfc6b4"))
	a.append(_b(9.65, 2.34, 23.83, 1.3, 0.5, 2.88, "cfc6b4"))
	a.append(_b(3.46, 4.36, 23.83, 1.73, 0.5, 2.88, "c9b184"))
	a.append(_b(2.66, 2.77, 22.25, 1.3, 0.5, 0.5, "d6bf8f"))
	a.append(_b(19.37, 8.39, 17.93, 2.16, 0.5, 3.17, "c9b184"))
	a.append(_b(9.94, 8.39, 16.78, 4.9, 0.5, 0.86, "c9b184"))
	a.append(_b(19.37, 10.12, 20.88, 2.16, 0.5, 2.74, "c9b184"))
	a.append(_b(12.24, 10.12, 19.8, 8.93, 0.5, 4.9, "c9b184"))
	a.append(_b(17.5, 10.12, 19.8, 1.58, 0.5, 4.9, "c9b184"))
	a.append(_b(10.08, 9.5, 17.21, 4.61, 1.73, 0.5, "d6bf8f"))
	a.append(_b(2.88, 11.27, 17.14, 1.73, 0.5, 1.58, "c9b184"))
	a.append(_b(3.31, 1.26, 21.74, 0.5, 2.52, 0.72, "d6bf8f"))
	a.append(_b(5.11, 1.3, 21.38, 3.02, 2.3, 0.5, "d6bf8f"))
	a.append(_b(6.62, 1.3, 18.86, 0.5, 2.3, 5.04, "d6bf8f"))
	a.append(_b(5.11, -0.11, 18.86, 3.02, 0.5, 5.04, "cfc6b4"))
	a.append(_b(5.11, 2.2, 18.86, 3.02, 0.5, 5.04, "c9b184"))
	a.append(_b(2.66, 2.27, 18.65, 1.3, 0.5, 4.61, "c9b184"))
	a.append(_b(2.66, -0.25, 19.22, 1.3, 0.5, 5.76, "cfc6b4"))
	a.append(_b(-9.05, 8.35, 28.01, 1.4, 0.58, 0.5, "93a8be"))
	a.append(_b(-11.66, 8.35, 28.01, 1.44, 0.58, 0.5, "93a8be"))
	a.append(_b(-5.04, 5.54, 28.01, 1.44, 0.58, 0.5, "c9c3b4"))
	a.append(_b(-5.33, 6.95, 28.01, 2.02, 2.23, 0.5, "d6bf8f"))
	a.append(_b(-10.35, 7.2, 28.01, 1.19, 2.88, 0.5, "93a8be"))
	a.append(_b(-13.18, 7.2, 28.01, 1.58, 2.88, 0.5, "93a8be"))
	a.append(_b(-2.74, 6.66, 28.01, 3.17, 2.81, 0.5, "d6bf8f"))
	a.append(_b(-6.62, 8.35, 30.24, 0.5, 0.58, 3.02, "d6bf8f"))
	a.append(_b(-6.62, 6.95, 31.32, 0.5, 2.23, 1.73, "d6bf8f"))
	a.append(_b(-2.16, 7.81, 29.59, 8.35, 0.5, 3.17, "9a7b52"))
	a.append(_b(-1.73, 9.79, 29.09, 0.5, 2.3, 2.16, "d6bf8f"))
	a.append(_b(-1.73, 9.79, 31.61, 0.5, 2.3, 2.88, "d6bf8f"))
	a.append(_b(0.14, 10.69, 30.53, 3.74, 0.5, 5.04, "c9b184"))
	a.append(_b(-6.19, 9.54, 30.53, 0.86, 0.5, 5.04, "c9b184"))
	a.append(_b(-5.76, 8.93, 30.53, 0.5, 1.15, 5.04, "b0826b"))
	a.append(_b(1.15, 6.7, 31.18, 1.73, 1.87, 0.5, "d6bf8f"))
	a.append(_b(-2.09, 5.51, 31.18, 1.58, 0.5, 0.5, "d6bf8f"))
	a.append(_b(0.65, 5.51, 31.18, 2.74, 0.5, 0.5, "d6bf8f"))
	a.append(_b(-5.47, 6.73, 31.18, 1.73, 1.8, 0.5, "d6bf8f"))
	a.append(_b(-5.18, 5.54, 31.18, 1.15, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-1.8, 4.93, 32.8, 1.87, 0.5, 2.81, "c9b184"))
	a.append(_b(-3.74, 6.19, 31.39, 1.15, 2.02, 0.5, "d6bf8f"))
	a.append(_b(0.72, 7.74, 31.93, 2.59, 0.5, 1.08, "9a7b52"))
	a.append(_b(-1.66, 7.74, 33.08, 2.16, 0.5, 3.38, "9a7b52"))
	a.append(_b(-2.74, 7.6, 32.8, 0.5, 0.79, 2.81, "d6bf8f"))
	a.append(_b(-2.74, 6.48, 32.8, 0.5, 1.44, 2.81, "d6bf8f"))
	a.append(_b(-2.74, 5.47, 32.8, 0.5, 0.58, 2.81, "d6bf8f"))
	a.append(_b(-6.34, 6.95, 30.82, 0.5, 2.23, 0.72, "d6bf8f"))
	a.append(_b(-6.34, 6.95, 28.37, 0.5, 2.23, 0.72, "d6bf8f"))
	a.append(_b(-1.87, 4.93, 29.59, 7.78, 0.5, 3.17, "cfc6b4"))
	a.append(_b(-10.08, 5.51, 29.99, 6.91, 0.5, 3.53, "cfc6b4"))
	a.append(_b(-10.08, 8.39, 29.99, 6.91, 0.5, 3.53, "9a7b52"))
	a.append(_b(-10.44, 8.68, 29.88, 7.06, 0.5, 3.74, "c9b184"))
	a.append(_b(-10.35, 6.95, 28.22, 1.19, 2.23, 0.5, "d6bf8f"))
	a.append(_b(-7.49, 7.02, 28.22, 1.73, 2.38, 0.5, "d6bf8f"))
	a.append(_b(-12.96, 7.24, 28.22, 1.15, 2.81, 0.5, "d6bf8f"))
	a.append(_b(-13.54, 8.35, 29.99, 0.5, 0.58, 3.53, "d6bf8f"))
	a.append(_b(-13.54, 6.95, 31.18, 0.5, 2.23, 1.15, "d6bf8f"))
	a.append(_b(-13.54, 6.95, 28.55, 0.5, 2.23, 0.65, "d6bf8f"))
	a.append(_b(-8.21, 6.95, 32.18, 3.17, 2.23, 0.5, "d6bf8f"))
	a.append(_b(-10.37, 6.77, 32.26, 1.15, 2.02, 0.5, "d6bf8f"))
	a.append(_b(-12.38, 6.95, 31.75, 2.3, 2.23, 0.5, "d6bf8f"))
	a.append(_b(0.29, 8.39, 23.4, 3.46, 0.5, 2.3, "c9b184"))
	a.append(_b(0.29, 10.69, 26.28, 3.46, 0.5, 3.46, "c9b184"))
	a.append(_b(-1.15, 6.59, 26.03, 0.5, 2.66, 2.81, "d6bf8f"))
	a.append(_b(0.43, 7.67, 24.98, 3.17, 0.5, 4.9, "9a7b52"))
	a.append(_b(0.86, 6.84, 22.54, 2.3, 2.16, 0.5, "d6bf8f"))
	a.append(_b(-0.72, 6.84, 22.97, 0.5, 2.16, 0.86, "d6bf8f"))
	a.append(_b(0.86, 5.51, 22.54, 2.3, 0.5, 0.5, "d6bf8f"))
	a.append(_b(-0.72, 5.51, 22.97, 0.5, 0.5, 0.86, "d6bf8f"))
	a.append(_b(-1.3, 7.83, 24.05, 0.5, 0.76, 1.01, "d6bf8f"))
	a.append(_b(-1.3, 6.79, 24.05, 0.5, 1.33, 1.01, "d6bf8f"))
	a.append(_b(-1.26, 6.61, 24.05, 0.5, 0.99, 1.01, "d6bf8f"))
	a.append(_b(-1.3, 5.64, 24.05, 0.5, 0.77, 1.15, "8f6f48"))
	a.append(_b(1.66, 4.03, 25.27, 0.72, 1.15, 0.5, "b0826b"))
	a.append(_b(0.43, 4.93, 26.42, 3.17, 0.5, 2.02, "cfc6b4"))
	a.append(_b(1.66, 4.03, 22.39, 0.72, 1.15, 0.5, "b0826b"))
	a.append(_b(0.43, 4.93, 23.9, 3.17, 0.5, 2.74, "cfc6b4"))
	a.append(_b(1.66, 4.36, 23.83, 0.72, 0.5, 2.88, "c9b184"))
	a.append(_b(0.86, 7.27, 21.96, 1.73, 2.45, 0.5, "d6bf8f"))
	a.append(_b(-0.14, 10.58, 17.93, 2.59, 1.58, 0.5, "d6bf8f"))
	a.append(_b(0.29, 11.27, 17.14, 3.46, 0.5, 1.58, "c9b184"))
	a.append(_b(-6.34, 5.11, 17.93, 1.15, 3.31, 0.5, "b0826b"))
	a.append(_b(-3.6, 10.58, 17.93, 4.32, 1.58, 0.5, "d6bf8f"))
	a.append(_b(-1.73, 4.18, 23.98, 0.5, 1.44, 1.01, "d6bf8f"))
	a.append(_b(-1.73, 9.04, 27.07, 0.5, 0.79, 0.72, "d6bf8f"))
	a.append(_b(-1.73, 10.69, 27.07, 0.5, 0.5, 0.72, "d6bf8f"))
	a.append(_b(-1.73, 9.79, 25.63, 0.5, 2.3, 2.16, "d6bf8f"))
	a.append(_b(-5.76, 7.56, 24.55, 0.5, 1.58, 3.46, "b0826b"))
	a.append(_b(-5.76, 9.07, 20.38, 0.5, 0.86, 4.9, "b0826b"))
	a.append(_b(-5.76, 7.7, 19.66, 0.5, 1.87, 3.46, "b0826b"))
	a.append(_b(-5.76, 8.93, 25.42, 0.5, 1.15, 5.18, "b0826b"))
	a.append(_b(-5.76, 6.16, 22.1, 0.5, 4.97, 1.44, "b0826b"))
	a.append(_b(-6.91, 7.7, 24.55, 0.5, 1.87, 3.46, "b0826b"))
	a.append(_b(-6.91, 7.7, 19.66, 0.5, 1.87, 3.46, "b0826b"))
	a.append(_b(-6.91, 6.48, 27.14, 0.5, 6.05, 1.73, "b0826b"))
	a.append(_b(-6.91, 6.16, 22.1, 0.5, 4.97, 1.44, "b0826b"))
	a.append(_b(-6.91, 9.07, 22.1, 0.5, 0.86, 8.35, "b0826b"))
	a.append(_b(-6.34, 5.11, 26.28, 1.15, 3.31, 0.5, "b0826b"))
	a.append(_b(-6.34, 9.54, 27.14, 1.15, 0.5, 1.73, "c9b184"))
	a.append(_b(-6.34, 9.54, 22.1, 1.15, 0.5, 8.35, "c9b184"))
	a.append(_b(-6.34, 5.22, 21.38, 1.15, 3.1, 0.5, "b0826b"))
	a.append(_b(-6.34, 5.22, 22.82, 1.15, 3.1, 0.5, "b0826b"))
	a.append(_b(-6.37, 9.54, 17.14, 1.22, 0.5, 1.58, "c9b184"))
	a.append(_b(-3.6, 11.27, 17.14, 4.32, 0.5, 1.58, "c9b184"))
	a.append(_b(-6.95, 9.07, 17.14, 0.5, 0.86, 1.58, "b0826b"))
	a.append(_b(-6.95, 6.98, 17.14, 0.5, 2.45, 1.58, "b0826b"))
	a.append(_b(-6.95, 4.61, 17.14, 0.5, 2.3, 1.58, "b0826b"))
	a.append(_b(-0.86, 2.27, 17.21, 1.15, 0.5, 1.73, "c9b184"))
	a.append(_b(0.86, 2.27, 18.65, 2.3, 0.5, 4.61, "c9b184"))
	a.append(_b(1.66, 2.77, 22.25, 0.72, 0.5, 0.5, "d6bf8f"))
	a.append(_b(1.66, 2.99, 25.27, 0.72, 0.94, 0.5, "b0826b"))
	a.append(_b(1.66, -0.25, 19.22, 0.72, 0.5, 5.76, "cfc6b4"))
	a.append(_b(1.58, -0.25, 23.83, 0.86, 0.5, 2.88, "cfc6b4"))
	a.append(_b(1.3, 1.26, 21.53, 0.5, 2.52, 1.15, "d6bf8f"))
	a.append(_b(1.66, 1.33, 25.27, 0.72, 2.38, 0.5, "b0826b"))
	a.append(_b(-0.29, 1.4, 19.51, 0.5, 2.23, 2.88, "d6bf8f"))
	a.append(_b(0.43, 1.4, 20.95, 1.44, 2.23, 0.5, "d6bf8f"))
	a.append(_b(0.5, 0.04, 18.61, 1.58, 0.5, 4.54, "cfc6b4"))
	a.append(_b(-1.44, 1.3, 16.99, 0.5, 2.02, 1.01, "8f6f48"))
	a.append(_b(-0.86, 0.04, 17.21, 1.15, 0.5, 1.73, "cfc6b4"))
	a.append(_b(-0.86, 1.4, 18.07, 1.15, 2.23, 0.5, "d6bf8f"))
	a.append(_b(-16.85, 8.5, 35.64, 0.5, 0.58, 1.73, "d6bf8f"))
	a.append(_b(-16.85, 6.98, 35.64, 0.5, 2.45, 1.73, "d6bf8f"))
	a.append(_b(-16.85, 4.61, 35.64, 0.5, 2.3, 1.73, "d6bf8f"))
	a.append(_b(-17.28, 8.5, 33.26, 0.5, 0.58, 3.02, "d6bf8f"))
	a.append(_b(-17.28, 6.98, 33.26, 0.5, 2.45, 3.02, "d6bf8f"))
	a.append(_b(-17.28, 4.61, 33.26, 0.5, 2.3, 3.02, "d6bf8f"))
	a.append(_b(-26.35, 12.13, 17.14, 6.05, 0.5, 1.58, "c9b184"))
	a.append(_b(-26.35, 9.72, 17.93, 6.05, 5.04, 0.5, "b0826b"))
	a.append(_b(-26.35, 6.41, 17.93, 6.05, 1.3, 0.5, "d6bf8f"))
	a.append(_b(-26.35, 5.11, 17.93, 6.05, 1.3, 0.5, "d6bf8f"))
	a.append(_b(-26.35, 4.03, 17.93, 6.05, 0.86, 0.5, "d6bf8f"))
	a.append(_b(46.94, 6.77, 13.6, 0.5, 1.3, 1.31, "d6bf8f"))
	a.append(_b(42.62, 3.35, 14.58, 0.86, 0.5, 3.53, "cfc6b4"))
	a.append(_b(44.71, 3.35, 12.53, 3.31, 0.5, 7.63, "cfc6b4"))
	a.append(_b(45.79, 7.02, 5.11, 1.15, 0.5, 8.64, "c9b184"))
	a.append(_b(45.79, 7.02, -0.65, 1.15, 0.5, 2.88, "c9b184"))
	a.append(_b(35.86, 9.54, 11.45, 6.05, 0.5, 8.93, "c9b184"))
	a.append(_b(35.86, 9.54, 3.89, 6.05, 0.5, 6.19, "c9b184"))
	a.append(_b(35.86, 6.37, -0.65, 6.05, 0.5, 2.3, "cfc6b4"))
	a.append(_b(31.1, 7.53, 5.69, 2.3, 0.5, 8.93, "cfc6b4"))
	a.append(_b(31.39, 7.53, -0.36, 2.88, 0.5, 3.17, "cfc6b4"))
	a.append(_b(31.39, 7.53, 13.1, 2.88, 0.5, 4.75, "cfc6b4"))
	a.append(_b(31.39, 8.28, 15.48, 2.88, 1.01, 0.5, "d6bf8f"))
	a.append(_b(30.24, 6.42, 7.27, 0.5, 0.88, 1.44, "d6bf8f"))
	a.append(_b(30.31, 4.86, 7.45, 0.5, 2.09, 0.94, "d6bf8f"))
	a.append(_b(29.81, 7.49, 7.27, 0.5, 0.58, 2.3, "b0826b"))
	a.append(_b(29.81, 5.76, 3.6, 0.5, 4.03, 4.75, "b0826b"))
	a.append(_b(21.74, 4.79, -1.51, 2.59, 0.5, 1.15, "c9b184"))
	a.append(_b(38.88, 6.41, -11.54, 0.5, 1.3, 1.62, "d6bf8f"))
	a.append(_b(38.88, 4.18, -11.25, 0.5, 0.58, 1.33, "d6bf8f"))
	a.append(_b(38.88, 7.63, -11.47, 0.5, 1.15, 1.76, "d6bf8f"))
	a.append(_b(38.88, 6.98, -13.63, 0.5, 2.45, 2.56, "d6bf8f"))
	a.append(_b(38.88, 4.18, -11.75, 0.5, 1.15, 1.4, "d6bf8f"))
	a.append(_b(38.88, 5.18, -13.72, 0.5, 0.86, 2.74, "d6bf8f"))
	a.append(_b(38.88, 5.04, -11.54, 0.5, 1.15, 1.62, "d6bf8f"))
	a.append(_b(38.88, 7.2, -9.43, 0.5, 2.02, 2.3, "d6bf8f"))
	a.append(_b(38.88, 5.04, -14.49, 0.5, 1.15, 1.4, "d6bf8f"))
	a.append(_b(41.11, 3.35, -9.43, 4.46, 0.5, 2.16, "cfc6b4"))
	a.append(_b(44.5, 3.35, -8.14, 2.16, 0.5, 1.58, "cfc6b4"))
	a.append(_b(44.46, 3.35, -9.72, 2.23, 0.5, 1.58, "cfc6b4"))
	a.append(_b(44.5, 3.35, -6.91, 2.3, 0.5, 0.72, "cfc6b4"))
	a.append(_b(41.98, 6.81, -11.88, 1.01, 0.5, 2.3, "9a7b52"))
	a.append(_b(44.5, 6.81, -7.78, 2.3, 0.5, 1.01, "c9b184"))
	a.append(_b(44.5, 6.81, -6.91, 2.3, 0.5, 0.72, "c9b184"))
	a.append(_b(42.34, 8.82, -15.48, 3.46, 2.95, 0.5, "d6bf8f"))
	a.append(_b(39.46, 9.36, -15.19, 1.15, 1.44, 0.5, "d6bf8f"))
	a.append(_b(44.96, 8.53, -10.23, 3.53, 0.5, 7.35, "c9b184"))
	a.append(_b(44.24, 7.96, -6.55, 1.94, 1.37, 0.5, "d6bf8f"))
	a.append(_b(45.86, 7.02, -4.32, 1.3, 0.5, 4.46, "c9b184"))
	a.append(_b(42.7, 7.38, -9.43, 5.9, 0.5, 1.73, "9a7b52"))
	a.append(_b(41.47, 7.42, -13.54, 0.5, 0.72, 1.01, "d6bf8f"))
	a.append(_b(42.26, 7.53, -13.54, 1.58, 0.5, 1.01, "9a7b52"))
	a.append(_b(42.26, 7.42, -14.04, 1.58, 0.72, 0.5, "d6bf8f"))
	a.append(_b(39.46, 7.7, -15.19, 1.15, 1.3, 0.5, "d6bf8f"))
	a.append(_b(40.03, 10.34, -16.78, 0.5, 0.63, 2.59, "d6bf8f"))
	a.append(_b(40.03, 7.92, -19.3, 0.5, 1.73, 1.3, "d6bf8f"))
	a.append(_b(41.47, 10.12, -16.63, 1.73, 0.5, 2.3, "9a7b52"))
	a.append(_b(43.2, 10.12, -17.42, 1.73, 0.5, 3.89, "9a7b52"))
	a.append(_b(41.47, 7.09, -16.63, 1.73, 0.5, 2.3, "cfc6b4"))
	a.append(_b(43.2, 7.09, -17.42, 1.73, 0.5, 3.89, "cfc6b4"))
	a.append(_b(44.06, 9.25, -17.42, 0.5, 2.09, 3.89, "d6bf8f"))
	a.append(_b(44.06, 7.78, -17.42, 0.5, 0.86, 3.89, "d6bf8f"))
	a.append(_b(41.47, 9.25, -17.78, 1.73, 2.09, 0.5, "d6bf8f"))
	a.append(_b(41.47, 7.78, -17.78, 1.73, 0.86, 0.5, "d6bf8f"))
	a.append(_b(39.46, 10.41, -16.78, 1.15, 0.5, 2.59, "9a7b52"))
	a.append(_b(39.46, 8.53, -18.65, 1.15, 0.5, 0.5, "d6bf8f"))
	a.append(_b(39.46, 8.53, -18.07, 1.15, 0.5, 0.5, "d6bf8f"))
	a.append(_b(39.46, 9.43, -18.07, 1.15, 1.3, 0.5, "d6bf8f"))
	a.append(_b(39.46, 8.82, -19.58, 1.15, 0.5, 1.87, "9a7b52"))
	a.append(_b(41.98, 6.77, -10.58, 1.01, 0.58, 0.5, "d6bf8f"))
	a.append(_b(40.57, 5.47, -10.58, 1.66, 3.17, 0.5, "d6bf8f"))
	a.append(_b(39.31, 5.04, -10.58, 0.72, 2.3, 0.5, "d6bf8f"))
	a.append(_b(44.1, 5.47, -10.58, 3.1, 3.17, 0.5, "d6bf8f"))
	a.append(_b(43.34, 5.47, -7.78, 0.5, 3.17, 1.01, "d6bf8f"))
	a.append(_b(43.34, 5.33, -6.91, 0.5, 3.46, 0.72, "d6bf8f"))
	a.append(_b(45.65, 5.47, -8.1, 0.5, 3.17, 1.66, "d6bf8f"))
	a.append(_b(45.65, 5.33, -6.91, 0.5, 3.46, 0.72, "d6bf8f"))
	a.append(_b(45.65, 6.41, -9.43, 0.5, 1.3, 1.01, "d6bf8f"))
	a.append(_b(45.65, 6.41, -10.26, 0.5, 1.3, 0.65, "d6bf8f"))
	a.append(_b(46.08, 4.9, -9.43, 0.5, 1.58, 1.01, "d6bf8f"))
	a.append(_b(45.65, 4.79, -10.26, 0.5, 1.8, 0.65, "d6bf8f"))
	a.append(_b(42.12, 4.1, -6.55, 1.87, 1.01, 0.5, "d6bf8f"))
	a.append(_b(41.54, 6.62, -8.28, 3.6, 0.86, 0.5, "d6bf8f"))
	a.append(_b(41.11, 5.04, -8.28, 4.46, 2.3, 0.5, "d6bf8f"))
	a.append(_b(39.31, 5.94, -9.43, 0.72, 0.5, 2.3, "c9b184"))
	a.append(_b(39.74, 6.62, -9.43, 0.5, 0.86, 2.3, "d6bf8f"))
	a.append(_b(40.03, 6.48, -19.3, 0.5, 1.15, 1.3, "d6bf8f"))
	a.append(_b(40.03, 6.41, -16.49, 0.5, 1.01, 2.59, "d6bf8f"))
	a.append(_b(41.47, 5.9, -13.54, 0.5, 2.3, 1.01, "d6bf8f"))
	a.append(_b(41.47, 5.33, -11.88, 0.5, 3.46, 2.3, "d6bf8f"))
	a.append(_b(42.48, 5.33, -11.88, 0.5, 3.46, 2.3, "d6bf8f"))
	a.append(_b(42.26, 4.5, -13.54, 1.58, 0.5, 1.01, "cfc6b4"))
	a.append(_b(42.26, 6.41, -14.04, 1.58, 1.3, 0.5, "d6bf8f"))
	a.append(_b(42.26, 5.26, -14.04, 1.58, 1.01, 0.5, "d6bf8f"))
	a.append(_b(39.28, 5.08, -17.89, 0.79, 0.5, 5.26, "cfc6b4"))
	a.append(_b(39.46, 6.48, -15.19, 1.15, 1.15, 0.5, "d6bf8f"))
	a.append(_b(42.12, 2.66, -6.55, 1.87, 1.87, 0.5, "d6bf8f"))
	a.append(_b(24.05, 6.91, -10.87, 0.5, 1.73, 3.46, "b0826b"))
	a.append(_b(24.05, 8.71, -4.18, 0.5, 1.87, 0.72, "c99b82"))
	a.append(_b(24.05, 10.01, -4.61, 0.5, 0.72, 1.58, "c99b82"))
	a.append(_b(30.24, 7.06, -10.44, 0.5, 1.44, 8.93, "b0826b"))
	a.append(_b(30.24, 5.47, -8.93, 0.5, 1.73, 4.75, "b0826b"))
	a.append(_b(30.24, 3.17, -8.93, 0.5, 2.88, 4.75, "b0826b"))
	a.append(_b(30.24, 5.47, -13.03, 0.5, 1.73, 3.46, "b0826b"))
	a.append(_b(36.58, 4.03, -11.75, 0.5, 0.86, 1.4, "d6bf8f"))
	a.append(_b(36.58, 4.98, -14.35, 0.5, 1.03, 1.12, "d6bf8f"))
	a.append(_b(36.58, 4.32, -10.31, 0.5, 0.86, 4.07, "d6bf8f"))
	a.append(_b(36.58, 6.55, -11.59, 0.5, 3.6, 6.62, "d6bf8f"))
	a.append(_b(37.73, 5, -8.28, 1.01, 1.08, 0.5, "d6bf8f"))
	a.append(_b(37.4, 4.18, -8.28, 1.66, 0.58, 0.5, "d6bf8f"))
	a.append(_b(37.73, 7.92, -8.28, 1.01, 0.86, 0.5, "d6bf8f"))
	a.append(_b(36.9, 6.41, -8.28, 0.65, 3.89, 0.5, "d6bf8f"))
	a.append(_b(38.56, 6.12, -8.28, 0.65, 4.46, 0.5, "d6bf8f"))
	a.append(_b(37.73, 4.21, -13.18, 2.16, 0.5, 1.3, "cfc6b4"))
	a.append(_b(37.73, 8.1, -11.45, 2.3, 0.5, 6.34, "9a7b52"))
	a.append(_b(37.76, 3.35, -9.43, 2.23, 0.5, 2.16, "cfc6b4"))
	a.append(_b(35.42, 6.19, -14.4, 0.5, 3.17, 1.01, "d6bf8f"))
	a.append(_b(35.42, 6.62, -13.07, 0.5, 4.03, 1.66, "d6bf8f"))
	a.append(_b(25.49, 7.53, -10.44, 2.59, 0.5, 8.93, "cfc6b4"))
	a.append(_b(25.49, 7.53, -4.82, 2.59, 0.5, 2.3, "cfc6b4"))
	a.append(_b(28.22, 7.53, -12.02, 2.88, 0.5, 5.76, "cfc6b4"))
	a.append(_b(29.09, 4.82, -9.86, 0.5, 2.74, 1.73, "d6bf8f"))
	a.append(_b(29.59, 6.09, -4.03, 1.01, 0.5, 0.72, "cfc6b4"))
	a.append(_b(29.66, 6.81, -6.77, 1.15, 0.5, 4.75, "cfc6b4"))
	a.append(_b(29.74, 3.24, -11.3, 1.01, 2.74, 0.5, "b0826b"))
	a.append(_b(29.66, 3.24, -14.76, 1.15, 2.74, 0.5, "b0826b"))
	a.append(_b(29.66, 1.62, -13.03, 1.15, 0.5, 3.46, "cfc6b4"))
	a.append(_b(25.2, 5.11, -13.75, 0.5, 3.31, 2.3, "d6bf8f"))
	a.append(_b(26.32, 4.61, -9, 2.23, 2.3, 0.5, "d6bf8f"))
	a.append(_b(27.11, 6.05, -9, 0.65, 0.58, 0.5, "d6bf8f"))
	a.append(_b(27.97, 4.9, -9, 1.08, 2.88, 0.5, "d6bf8f"))
	a.append(_b(25.99, 6.26, -9, 1.58, 1.01, 0.5, "d6bf8f"))
	a.append(_b(26.78, 6.98, -6.17, 0.5, 1.3, 5, "b0826b"))
	a.append(_b(27.94, 6.09, -4.03, 2.3, 0.5, 0.72, "cfc6b4"))
	a.append(_b(27.94, 6.78, -6.7, 2.3, 0.5, 4.61, "cfc6b4"))
	a.append(_b(27.43, 1.62, -12.82, 3.31, 0.5, 4.18, "cfc6b4"))
	a.append(_b(27.65, 6.62, -10.54, 1.73, 0.5, 3.07, "b8a171"))
	a.append(_b(27.65, 6.62, -13.2, 1.73, 0.5, 3.41, "b8a171"))
	a.append(_b(26.28, 6.91, -11.95, 1.01, 0.5, 5.9, "b8a171"))
	a.append(_b(27.43, 2.63, -10.73, 3.31, 1.51, 0.5, "d6bf8f"))
	a.append(_b(27.14, 3.21, -9.86, 3.89, 0.5, 1.73, "cfc6b4"))
	a.append(_b(24.55, 4.75, -9.14, 1.01, 2.59, 0.5, "b0826b"))
	a.append(_b(24.55, 3.21, -10.87, 1.01, 0.5, 3.46, "cfc6b4"))
	a.append(_b(24.55, 4.75, -12.6, 1.01, 2.59, 0.5, "b0826b"))
	a.append(_b(22.25, 10.26, -5.4, 3.6, 0.5, 3.46, "c9b184"))
	a.append(_b(21.74, 10.26, -3.17, 2.59, 0.5, 1.01, "c9b184"))
	a.append(_b(22.46, 7.53, -7.92, 3.17, 0.5, 1.58, "cfc6b4"))
	a.append(_b(21.89, 8.93, -3.82, 1.73, 1.73, 0.5, "d6bf8f"))
	a.append(_b(21.6, 9.83, -3.31, 2.3, 0.5, 1.01, "9a7b52"))
	a.append(_b(22.75, 8.93, -3.31, 0.5, 1.73, 1.01, "d6bf8f"))
	a.append(_b(21.74, 6.41, -2.66, 2.59, 2.74, 0.5, "c99b82"))
	a.append(_b(27.94, 7.2, -18.65, 1.15, 2.02, 0.5, "d6bf8f"))
	a.append(_b(31.25, 7.2, -18.65, 1.15, 2.02, 0.5, "d6bf8f"))
	a.append(_b(34.56, 7.2, -18.65, 1.15, 2.02, 0.5, "d6bf8f"))
	a.append(_b(35.89, 7.13, -18.65, 1.37, 3.02, 0.5, "d6bf8f"))
	a.append(_b(31.46, 10.58, -18.65, 6.77, 3.6, 0.5, "d6bf8f"))
	a.append(_b(27.07, 5.65, -16.49, 2.88, 0.5, 1.44, "cfc6b4"))
	a.append(_b(26.28, 5.65, -17.78, 1.01, 0.5, 1.15, "cfc6b4"))
	a.append(_b(24.48, 5.65, -18.32, 0.86, 0.5, 0.65, "cfc6b4"))
	a.append(_b(36.58, 11.16, -18.5, 2.3, 3.02, 0.5, "d6bf8f"))
	a.append(_b(36.58, 9.36, -16.63, 0.5, 1.44, 2.88, "d6bf8f"))
	a.append(_b(37.73, 10.41, -16.63, 2.3, 0.5, 2.88, "9a7b52"))
	a.append(_b(37.73, 9.43, -18.07, 2.3, 1.3, 0.5, "d6bf8f"))
	a.append(_b(37.73, 9.36, -15.19, 2.3, 1.44, 0.5, "d6bf8f"))
	a.append(_b(32.9, 11.85, -15.7, 4.18, 0.5, 1.58, "9a7b52"))
	a.append(_b(32.9, 10.37, -16.49, 4.18, 3.46, 0.5, "d6bf8f"))
	a.append(_b(34.99, 10.94, -15.7, 0.5, 2.3, 1.58, "d6bf8f"))
	a.append(_b(34.99, 9.22, -15.7, 0.5, 1.15, 1.58, "d6bf8f"))
	a.append(_b(26.35, 12.42, -17.86, 2.3, 0.5, 1.58, "9a7b52"))
	a.append(_b(26.35, 11.23, -17.06, 2.3, 2.88, 0.5, "d6bf8f"))
	a.append(_b(25.2, 11.23, -17.86, 0.5, 2.88, 1.58, "d6bf8f"))
	a.append(_b(29.59, 7.13, -18.36, 2.16, 2.45, 0.5, "d6bf8f"))
	a.append(_b(32.9, 7.13, -18.36, 2.16, 2.45, 0.5, "d6bf8f"))
	a.append(_b(36.58, 7.13, -16.06, 0.5, 2.45, 2.3, "d6bf8f"))
	a.append(_b(25.63, 7.2, -16.49, 0.5, 2.59, 1.44, "d6bf8f"))
	a.append(_b(27.07, 8.25, -16.49, 2.88, 0.5, 1.44, "c9b184"))
	a.append(_b(27.07, 7.06, -15.77, 2.88, 2.3, 0.5, "d6bf8f"))
	a.append(_b(25.78, 7.2, -17.71, 0.5, 2.59, 1.01, "d6bf8f"))
	a.append(_b(26.28, 8.25, -17.71, 1.01, 0.5, 1.01, "c9b184"))
	a.append(_b(36.58, 7.06, -17.71, 0.5, 2.3, 1.01, "d6bf8f"))
	a.append(_b(26.78, 7.06, -17.71, 0.5, 2.3, 1.01, "d6bf8f"))
	a.append(_b(24.48, 7.06, -18, 0.86, 2.3, 0.5, "d6bf8f"))
	a.append(_b(37.76, 5.08, -16.96, 2.23, 0.5, 3.38, "cfc6b4"))
	a.append(_b(29.88, 12.57, -19.8, 2.74, 0.5, 1.44, "9a7b52"))
	a.append(_b(33.05, 12.57, -19.8, 2.74, 0.5, 1.44, "9a7b52"))
	a.append(_b(36.58, 12.42, -19.58, 2.3, 0.5, 1.87, "9a7b52"))
	a.append(_b(37.73, 11.23, -19.87, 0.5, 2.88, 1.3, "d6bf8f"))
	a.append(_b(37.01, 8.82, -19.87, 3.74, 0.5, 1.3, "9a7b52"))
	a.append(_b(25.2, 11.16, -19.58, 0.5, 3.02, 1.87, "d6bf8f"))
	a.append(_b(26.35, 9.11, -19.58, 2.02, 0.5, 1.87, "9a7b52"))
	a.append(_b(26.35, 12.42, -19.58, 2.3, 0.5, 1.87, "9a7b52"))
	a.append(_b(29.59, 5.65, -19.62, 8.93, 0.5, 1.8, "cfc6b4"))
	a.append(_b(34.6, 5.65, -19.62, 1.08, 0.5, 1.8, "cfc6b4"))
	a.append(_b(24.48, 5.65, -19.58, 0.86, 0.5, 1.87, "cfc6b4"))
	a.append(_b(34.78, 8.1, -19.58, 0.72, 0.5, 1.87, "c9b184"))
	a.append(_b(24.05, 7.13, -19.58, 0.5, 2.45, 1.87, "d6bf8f"))
	a.append(_b(25.06, 7.27, -19.58, 0.5, 2.16, 1.87, "d6bf8f"))
	a.append(_b(27.94, 8.1, -19.58, 1.15, 0.5, 1.87, "c9b184"))
	a.append(_b(24.91, 7.13, -19.58, 0.5, 2.45, 1.87, "d6bf8f"))
	a.append(_b(24.48, 8.1, -19.58, 0.86, 0.5, 1.87, "c9b184"))
	a.append(_b(37.76, 5.08, -19.58, 2.23, 0.5, 1.87, "cfc6b4"))
	a.append(_b(36.18, 5.08, -19.62, 0.94, 0.5, 1.8, "cfc6b4"))
	a.append(_b(-0.36, 10.22, -2.09, 2.45, 3.17, 0.5, "d6bf8f"))
	a.append(_b(2.02, 10.8, -2.09, 2.3, 2.02, 0.5, "d6bf8f"))
	a.append(_b(6.95, 3.38, 1.8, 0.65, 3.6, 0.5, "d6bf8f"))
	a.append(_b(3.74, 2.66, 8.82, 0.5, 1.58, 2.09, "d6bf8f"))
	a.append(_b(11.52, 8.39, 15.12, 1.73, 0.5, 2.45, "c9b184"))
	a.append(_b(9.07, 8.39, 15.77, 3.17, 0.5, 1.15, "c9b184"))
	a.append(_b(19.22, 8.39, 14.69, 1.87, 0.5, 2.45, "c9b184"))
	a.append(_b(10.66, 8.39, 12.31, 3.46, 0.5, 3.17, "c9b184"))
	a.append(_b(6.62, 1.15, 14.98, 0.5, 2.02, 1.01, "8f6f48"))
	a.append(_b(6.62, 1.3, 15.91, 0.5, 2.3, 0.86, "d6bf8f"))
	a.append(_b(11.09, 2.52, 6.98, 8.93, 1.87, 0.5, "d6bf8f"))
	a.append(_b(17.42, 2.52, 6.98, 3.74, 1.87, 0.5, "d6bf8f"))
	a.append(_b(5.54, 2.66, 6.98, 2.16, 1.58, 0.5, "d6bf8f"))
	a.append(_b(3.89, 1.26, 12.02, 0.5, 2.52, 2.02, "d6bf8f"))
	a.append(_b(5.26, 1.3, 13.9, 2.74, 2.3, 0.5, "d6bf8f"))
	a.append(_b(5.26, 2.2, 15.12, 2.74, 0.5, 2.45, "c9b184"))
	a.append(_b(5.26, -0.11, 15.12, 2.74, 0.5, 2.45, "cfc6b4"))
	a.append(_b(4.57, 1.62, 4.54, 1.66, 0.5, 3.31, "cfc6b4"))
	a.append(_b(4.77, 1.62, 6.59, 2.05, 0.5, 0.79, "cfc6b4"))
	a.append(_b(4.1, 1.19, 5.58, 0.72, 0.5, 1.8, "cfc6b4"))
	a.append(_b(2.59, 3.35, 13.9, 1.15, 0.5, 3.46, "cfc6b4"))
	a.append(_b(2.59, 7.96, 13.9, 1.15, 0.5, 3.46, "9a7b52"))
	a.append(_b(2.88, 11.27, 15.7, 1.73, 0.5, 1.3, "c9b184"))
	a.append(_b(2.88, 8.68, 12.46, 1.73, 0.5, 5.18, "c9b184"))
	a.append(_b(2.59, 5.9, 15.62, 1.15, 4.61, 0.5, "d6bf8f"))
	a.append(_b(3.17, 7.06, 14.47, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(2.59, 5.9, 12.17, 1.15, 4.61, 0.5, "d6bf8f"))
	a.append(_b(3.17, 7.06, 13.03, 0.5, 2.3, 1.73, "b0826b"))
	a.append(_b(3.17, 4.68, 13.03, 0.5, 2.16, 1.73, "b0826b"))
	a.append(_b(2.66, -0.25, 13.25, 1.3, 0.5, 6.19, "cfc6b4"))
	a.append(_b(2.66, 2.77, 10.01, 1.3, 0.5, 0.5, "d6bf8f"))
	a.append(_b(3.31, 1.26, 10.58, 0.5, 2.52, 0.86, "d6bf8f"))
	a.append(_b(3.31, 1.26, 13.46, 0.5, 2.52, 0.86, "d6bf8f"))
	a.append(_b(2.88, 3.31, 9.86, 1.73, 0.58, 0.5, "d6bf8f"))
	a.append(_b(2.72, 1.62, 3.27, 1.4, 0.5, 2.93, "cfc6b4"))
	a.append(_b(3.31, 0.86, 8.42, 0.5, 1.73, 2.88, "d6bf8f"))
	a.append(_b(2.66, 1.19, 5.51, 1.3, 0.5, 2.66, "cfc6b4"))
	a.append(_b(6.44, 3.89, 1.22, 1.66, 0.58, 0.5, "b0826b"))
	a.append(_b(6.44, 4.68, 1.22, 1.66, 1.01, 0.5, "d6bf8f"))
	a.append(_b(10.55, 4.68, 1.22, 1.66, 1.01, 0.5, "d6bf8f"))
	a.append(_b(10.55, 3.89, 1.22, 1.66, 0.58, 0.5, "b0826b"))
	a.append(_b(6.53, 5.83, 1.22, 1.84, 1.3, 0.5, "d6bf8f"))
	a.append(_b(10.37, 6.16, 1.58, 3.17, 0.5, 0.5, "d6bf8f"))
	a.append(_b(6.41, 3.35, -0.43, 1.58, 0.5, 3.31, "cfc6b4"))
	a.append(_b(10.58, 3.35, -0.43, 1.58, 0.5, 3.31, "cfc6b4"))
	a.append(_b(16.99, 4.79, -1.51, 6.91, 0.5, 1.15, "c9b184"))
	a.append(_b(5.62, 3.89, 0.07, 0.5, 0.58, 2.3, "b0826b"))
	a.append(_b(5.62, 5.04, 0.07, 0.5, 1.73, 2.3, "d6bf8f"))
	a.append(_b(10.08, 8.39, -0.43, 6.91, 0.5, 3.31, "c9b184"))
	a.append(_b(6.12, 9.54, -0.43, 1.01, 0.5, 3.31, "c9b184"))
	a.append(_b(6.62, 9.14, -0.43, 0.5, 1.01, 3.31, "c99b82"))
	a.append(_b(11.38, 3.89, -0.43, 0.5, 0.58, 3.31, "b0826b"))
	a.append(_b(11.38, 4.68, -0.43, 0.5, 1.01, 3.31, "d6bf8f"))
	a.append(_b(6.71, 6.23, -0.43, 1.48, 0.5, 3.31, "9a7b52"))
	a.append(_b(7.45, 5.83, -0.43, 0.5, 1.3, 3.31, "d6bf8f"))
	a.append(_b(9.23, 5.72, -0.43, 3.56, 0.5, 3.31, "b8a171"))
	a.append(_b(3.82, 9.54, -0.43, 3.6, 0.5, 3.31, "c9b184"))
	a.append(_b(9.79, 2.3, 0.07, 0.5, 0.86, 2.3, "b0826b"))
	a.append(_b(9.79, 3.13, -0.43, 0.5, 0.79, 3.31, "b0826b"))
	a.append(_b(7.2, 2.3, 0.07, 0.5, 0.86, 2.3, "b0826b"))
	a.append(_b(7.2, 3.13, -0.43, 0.5, 0.79, 3.31, "b0826b"))
	a.append(_b(8.5, 2.49, -1.58, 2.59, 0.5, 1.01, "cfc6b4"))
	a.append(_b(-15.7, 3.35, 6.05, 1.44, 0.5, 3.31, "cfc6b4"))
	a.append(_b(-0.29, 3.35, 1.8, 1.73, 0.5, 1.15, "cfc6b4"))
	a.append(_b(-13.39, 3.35, 5.62, 3.17, 0.5, 4.18, "cfc6b4"))
	a.append(_b(-9.58, 3.35, 5.54, 4.46, 0.5, 4.03, "cfc6b4"))
	a.append(_b(-16.06, 3.35, 8.64, 0.72, 0.5, 1.87, "cfc6b4"))
	a.append(_b(-14.33, 3.35, 9.43, 2.74, 0.5, 3.46, "cfc6b4"))
	a.append(_b(-12.38, 3.35, 8.78, 1.15, 0.5, 2.16, "cfc6b4"))
	a.append(_b(-1.44, 3.35, -1.15, 4.03, 0.5, 1.87, "cfc6b4"))
	a.append(_b(-0.86, 3.35, 0.5, 2.88, 0.5, 1.44, "cfc6b4"))
	a.append(_b(1.51, 3.35, 13.9, 1.01, 0.5, 3.46, "cfc6b4"))
	a.append(_b(-0.22, 3.35, 13.9, 2.45, 0.5, 3.46, "cfc6b4"))
	a.append(_b(-0.86, 3.35, 5.4, 2.88, 0.5, 6.05, "cfc6b4"))
	a.append(_b(-12.38, 8.39, 0.43, 3.46, 0.5, 5.04, "c9b184"))
	a.append(_b(-3.02, 8.39, 4.1, 1.44, 0.5, 1.44, "c9b184"))
	a.append(_b(-13.82, 8.39, 10.73, 5.18, 0.5, 1.73, "c9b184"))
	a.append(_b(-14.11, 8.39, 3.89, 4.61, 0.5, 1.87, "c9b184"))
	a.append(_b(-1.44, 8.39, 0.65, 4.61, 0.5, 5.47, "c9b184"))
	a.append(_b(-14.18, 9.04, 9.86, 1.87, 0.79, 0.5, "c99b82"))
	a.append(_b(-10.3, 10.08, 9.86, 2.45, 1.15, 0.5, "c99b82"))
	a.append(_b(-12.42, 10.08, 9.86, 1.51, 2.88, 0.5, "c99b82"))
	a.append(_b(-3.17, 10.08, 9.86, 1.15, 2.88, 0.5, "b0826b"))
	a.append(_b(1.15, 8.68, 12.02, 1.73, 0.5, 4.32, "c9b184"))
	a.append(_b(1.15, 11.27, 15.7, 1.73, 0.5, 1.3, "c9b184"))
	a.append(_b(-2.74, 11.27, 14.83, 6.05, 0.5, 3.02, "c9b184"))
	a.append(_b(-3.74, 11.27, 12.31, 2.3, 0.5, 1.44, "c9b184"))
	a.append(_b(-1.15, 8.68, 12.31, 2.88, 0.5, 1.44, "c9b184"))
	a.append(_b(-6.48, 9.54, 13.97, 1.44, 0.5, 4.75, "c9b184"))
	a.append(_b(-7.02, 9.07, 15.55, 0.5, 0.86, 1.58, "b0826b"))
	a.append(_b(-4.32, 12.31, 10.73, 0.5, 1.58, 1.73, "d6bf8f"))
	a.append(_b(-3.46, 11.27, 10.73, 1.73, 0.5, 1.73, "c9b184"))
	a.append(_b(-1.15, 8.68, 10.73, 2.88, 0.5, 1.73, "c9b184"))
	a.append(_b(-5.76, 13, 10.73, 2.88, 0.5, 1.73, "c9b184"))
	a.append(_b(-8.06, 13, 6.41, 7.49, 0.5, 6.91, "c9b184"))
	a.append(_b(-9.22, 9.22, 2.95, 2.88, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-6.88, 10.87, 2.95, 1.66, 4.46, 0.5, "d6bf8f"))
	a.append(_b(-11.27, 10.87, 2.95, 1.08, 4.46, 0.5, "d6bf8f"))
	a.append(_b(-4.32, 10.37, 8.42, 0.5, 1.15, 1.73, "d6bf8f"))
	a.append(_b(-4.32, 9.5, 8.64, 0.5, 0.58, 2.16, "d6bf8f"))
	a.append(_b(-4.32, 11.16, 6.98, 0.5, 3.89, 1.15, "d6bf8f"))
	a.append(_b(-0.86, 8.68, 9.07, 3.46, 0.5, 1.3, "c9b184"))
	a.append(_b(-5.18, 8.97, 4.68, 1.73, 0.5, 3.46, "c9b184"))
	a.append(_b(-9.72, 11.63, 8.28, 1.3, 1.94, 0.5, "d6bf8f"))
	a.append(_b(-10.87, 11.48, 8.28, 1.01, 1.66, 0.5, "d6bf8f"))
	a.append(_b(-11.52, 11.63, 9, 0.5, 1.94, 1.44, "d6bf8f"))
	a.append(_b(-9.07, 11.63, 9, 0.5, 1.94, 1.44, "d6bf8f"))
	a.append(_b(-10.3, 12.35, 9, 2.45, 0.5, 1.44, "9a7b52"))
	a.append(_b(-11.81, 12.38, 9, 0.5, 1.44, 1.44, "c99b82"))
	a.append(_b(-14.11, 11.41, 9, 4.61, 0.5, 1.44, "c9b184"))
	a.append(_b(-11.81, 12.38, 6.55, 0.5, 1.44, 3.46, "c99b82"))
	a.append(_b(-11.81, 10.87, 3.82, 0.5, 4.46, 1.73, "d6bf8f"))
	a.append(_b(-14.11, 11.41, 6.55, 4.61, 0.5, 3.46, "c9b184"))
	a.append(_b(-14.11, 10.08, 4.82, 4.61, 2.88, 0.5, "c99b82"))
	a.append(_b(1.44, 9.54, -0.14, 1.15, 0.5, 3.89, "c9b184"))
	a.append(_b(0.86, 4.94, 7.52, 0.5, 1.64, 0.65, "93a8be"))
	a.append(_b(0.86, 4.87, 2.66, 0.5, 1.49, 1.73, "b0826b"))
	a.append(_b(0.86, 6.55, 5.69, 0.5, 1.58, 4.32, "93a8be"))
	a.append(_b(0.86, 6.38, 9.14, 0.5, 4.52, 1.44, "d6bf8f"))
	a.append(_b(1.44, 7.96, 13.9, 1.15, 0.5, 3.46, "9a7b52"))
	a.append(_b(1.44, 6.16, 15.62, 1.15, 4.09, 0.5, "d6bf8f"))
	a.append(_b(1.44, 6.98, 12.17, 1.15, 2.45, 0.5, "d6bf8f"))
	a.append(_b(1.44, 4.94, 12.17, 1.15, 1.64, 0.5, "d6bf8f"))
	a.append(_b(0.86, 3.86, 9.14, 0.5, 0.52, 1.44, "d6bf8f"))
	a.append(_b(0.86, 3.86, 7.81, 0.5, 0.52, 1.22, "93a8be"))
	a.append(_b(0.86, 3.86, 3.78, 0.5, 0.52, 1.08, "b0826b"))
	a.append(_b(1.44, 3.86, 12.17, 1.15, 0.52, 0.5, "d6bf8f"))
	a.append(_b(1.44, 3.86, 15.62, 1.15, 0.52, 0.5, "d6bf8f"))
	a.append(_b(-3.74, 7.49, -0.36, 0.5, 2.02, 3.46, "93a8be"))
	a.append(_b(-3.74, 8.06, 7.34, 0.5, 1.15, 5.04, "b0826b"))
	a.append(_b(-3.74, 5.04, 0.43, 0.5, 2.88, 1.87, "93a8be"))
	a.append(_b(-3.74, 5.69, -1.3, 0.5, 1.58, 1.58, "93a8be"))
	a.append(_b(-0.58, 4.68, 8.42, 1.73, 1.87, 0.5, "d6bf8f"))
	a.append(_b(-1.87, 5.4, 8.42, 0.86, 3.31, 0.5, "d6bf8f"))
	a.append(_b(-0.94, 8.06, 8.42, 3.31, 1.15, 0.5, "d6bf8f"))
	a.append(_b(-1.44, 5.9, 13.9, 0.5, 4.61, 3.46, "d6bf8f"))
	a.append(_b(-1.44, 6.91, 10.44, 0.5, 2.59, 3.46, "d6bf8f"))
	a.append(_b(0.29, 6.91, 10.37, 0.5, 2.59, 3.31, "d6bf8f"))
	a.append(_b(-0.58, 7.56, 8.71, 1.73, 1.3, 0.5, "d6bf8f"))
	a.append(_b(-0.58, 7.96, 12.17, 1.73, 0.5, 6.91, "9a7b52"))
	a.append(_b(-0.58, 5.37, 10.44, 1.73, 0.5, 3.46, "9a7b52"))
	a.append(_b(-0.58, 6.98, 15.62, 1.73, 2.45, 0.5, "d6bf8f"))
	a.append(_b(-0.58, 4.61, 12.17, 1.73, 2.02, 0.5, "d6bf8f"))
	a.append(_b(-0.58, 4.61, 15.62, 1.73, 2.02, 0.5, "d6bf8f"))
	a.append(_b(-2.59, 7.85, 9.22, 0.5, 0.72, 1.3, "d6bf8f"))
	a.append(_b(-3.17, 7.85, 9.86, 1.15, 0.72, 0.5, "b0826b"))
	a.append(_b(0.58, 6.12, 0.36, 0.5, 0.72, 1.15, "d6bf8f"))
	a.append(_b(0.58, 4.94, 7.27, 0.5, 1.64, 1.15, "b0826b"))
	a.append(_b(0.58, 6.26, 1.66, 0.5, 1.01, 0.86, "d6bf8f"))
	a.append(_b(0.58, 6.26, 7.45, 0.5, 1.01, 1.51, "d6bf8f"))
	a.append(_b(0.58, 6.34, 5.11, 0.5, 0.86, 3.17, "d6bf8f"))
	a.append(_b(0.58, 5.11, -1.15, 0.5, 2.74, 1.87, "d6bf8f"))
	a.append(_b(0.58, 4.75, 0.94, 0.5, 2.02, 2.3, "d6bf8f"))
	a.append(_b(0.58, 4.61, 2.81, 0.5, 1.73, 1.44, "b0826b"))
	a.append(_b(0.58, 6.12, 2.81, 0.5, 1.3, 1.44, "d6bf8f"))
	a.append(_b(-2.3, 4.75, 0.5, 0.5, 2.02, 1.44, "d6bf8f"))
	a.append(_b(-2.3, 6.12, 0.36, 0.5, 0.72, 1.15, "d6bf8f"))
	a.append(_b(-2.3, 5.4, 5.4, 0.5, 3.31, 6.05, "d6bf8f"))
	a.append(_b(-1.73, 6.81, 5.4, 1.15, 0.5, 6.05, "9a7b52"))
	a.append(_b(-0.29, 6.81, 4.82, 1.73, 0.5, 7.2, "9a7b52"))
	a.append(_b(-0.86, 7.24, 5.9, 2.88, 0.5, 5.04, "c9b184"))
	a.append(_b(-1.73, 4.97, 1.22, 1.15, 2.45, 0.5, "d6bf8f"))
	a.append(_b(-0.29, 6.62, 1.22, 1.73, 0.86, 0.5, "d6bf8f"))
	a.append(_b(-1.15, 6.41, 1.8, 0.5, 1.3, 1.15, "b0826b"))
	a.append(_b(-1.73, 6.41, 2.38, 1.15, 1.3, 0.5, "d6bf8f"))
	a.append(_b(-1.15, 4.55, 1.54, 0.5, 1.62, 0.63, "d6bf8f"))
	a.append(_b(-1.73, 4.75, 2.38, 1.15, 2.02, 0.5, "d6bf8f"))
	a.append(_b(-0.86, 6.23, -0.58, 2.88, 0.5, 3.02, "9a7b52"))
	a.append(_b(-2.88, 6.23, -1.15, 1.15, 0.5, 1.87, "9a7b52"))
	a.append(_b(-3.02, 7.24, 6.62, 1.44, 0.5, 3.6, "c9b184"))
	a.append(_b(-3.46, 5.69, -1.04, 0.5, 1.58, 1.66, "d6bf8f"))
	a.append(_b(-2.95, 6.12, -0.22, 1.01, 0.72, 0.5, "d6bf8f"))
	a.append(_b(-2.95, 4.75, -0.22, 1.01, 2.02, 0.5, "d6bf8f"))
	a.append(_b(-14.11, 3.89, 11.3, 1.15, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-8.1, 5.98, 11.59, 0.65, 4.75, 0.5, "d6bf8f"))
	a.append(_b(-12.92, 5.98, 11.59, 1.08, 4.75, 0.5, "d6bf8f"))
	a.append(_b(-7.02, 6.98, 15.55, 0.5, 2.45, 1.58, "b0826b"))
	a.append(_b(-7.02, 4.68, 15.55, 0.5, 2.16, 1.58, "b0826b"))
	a.append(_b(-9.65, 7.49, 11.52, 2.3, 1.44, 0.5, "d6bf8f"))
	a.append(_b(-14.11, 7.38, 11.52, 1.15, 1.66, 0.5, "d6bf8f"))
	a.append(_b(-9.65, 6.16, 11.38, 2.3, 0.79, 0.5, "d6bf8f"))
	a.append(_b(-9.65, 4.72, 11.38, 2.3, 2.09, 0.5, "d6bf8f"))
	a.append(_b(-15.26, 7.06, 2.95, 2.3, 2.88, 0.5, "d6bf8f"))
	a.append(_b(-8.35, 7.2, 2.95, 1.73, 2.88, 0.5, "d6bf8f"))
	a.append(_b(-6.77, 6.12, 2.95, 1.44, 5.04, 0.5, "d6bf8f"))
	a.append(_b(-15.7, 6.23, 6.05, 1.44, 0.5, 3.31, "c9b184"))
	a.append(_b(-13.39, 6.23, 5.62, 3.17, 0.5, 4.18, "c9b184"))
	a.append(_b(-9.58, 6.23, 5.54, 4.46, 0.5, 4.03, "c9b184"))
	a.append(_b(-16.06, 6.23, 8.64, 0.72, 0.5, 1.87, "c9b184"))
	a.append(_b(-12.38, 6.23, 8.78, 1.15, 0.5, 2.16, "c9b184"))
	a.append(_b(-14.33, 6.23, 9.43, 2.74, 0.5, 3.46, "c9b184"))
	a.append(_b(-9.5, 4.61, 7.7, 1.01, 2.02, 0.5, "8f989e"))
	a.append(_b(-15.23, 5.04, 11.16, 0.94, 2.88, 0.5, "d6bf8f"))
	a.append(_b(-12.96, 5.04, 10.51, 0.5, 2.88, 1.3, "d6bf8f"))
	a.append(_b(-15.7, 5.04, 10.37, 0.5, 2.88, 1.58, "d6bf8f"))
	a.append(_b(-16.06, 6.12, 9.58, 0.72, 0.72, 0.5, "d6bf8f"))
	a.append(_b(-16.06, 4.68, 9.58, 0.72, 2.16, 0.5, "d6bf8f"))
	a.append(_b(-8.35, 6.19, 3.53, 2.02, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-12.17, 5.04, 3.53, 5.62, 2.88, 0.5, "d6bf8f"))
	a.append(_b(-8.71, 6.19, 7.56, 2.74, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-8.14, 4.75, 7.56, 1.58, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-7.34, 6.12, 5.54, 0.5, 0.72, 4.03, "d6bf8f"))
	a.append(_b(-7.34, 4.68, 5.54, 0.5, 2.16, 4.03, "d6bf8f"))
	a.append(_b(-10.94, 6.12, 7.56, 1.73, 0.72, 0.5, "d6bf8f"))
	a.append(_b(-10.94, 4.68, 7.56, 1.73, 2.16, 0.5, "d6bf8f"))
	a.append(_b(-14.98, 5.04, 3.96, 0.5, 2.88, 0.86, "d6bf8f"))
	a.append(_b(-15.7, 6.12, 4.39, 1.44, 0.72, 0.5, "d6bf8f"))
	a.append(_b(-15.7, 4.68, 4.39, 1.44, 2.16, 0.5, "d6bf8f"))
	a.append(_b(-10.66, 4.68, -1.22, 0.5, 2.16, 1.73, "d6bf8f"))
	a.append(_b(-10.66, 6.05, 1.3, 0.5, 4.9, 3.31, "b0826b"))
	a.append(_b(-14.11, 7.13, 0.43, 0.5, 2.74, 5.04, "d6bf8f"))
	a.append(_b(0.86, 2.74, 3.78, 0.5, 1.73, 1.08, "b0826b"))
	a.append(_b(0.86, 2.74, 9.14, 0.5, 1.73, 1.44, "d6bf8f"))
	a.append(_b(0.86, 2.74, 7.81, 0.5, 1.73, 1.22, "93a8be"))
	a.append(_b(1.44, 3.31, 9.86, 1.15, 0.58, 0.5, "d6bf8f"))
	a.append(_b(1.3, 1.26, 13.25, 0.5, 2.52, 6.19, "d6bf8f"))
	a.append(_b(1.66, 2.77, 10.01, 0.72, 0.5, 0.5, "d6bf8f"))
	a.append(_b(1.66, -0.25, 13.25, 0.72, 0.5, 6.19, "cfc6b4"))
	a.append(_b(1.62, 1.62, 3.46, 0.79, 0.5, 3.33, "cfc6b4"))
	a.append(_b(1.3, 0.86, 8.42, 0.5, 1.73, 2.88, "d6bf8f"))
	a.append(_b(1.66, 1.19, 5.83, 0.72, 0.5, 2.02, "cfc6b4"))
	a.append(_b(0.83, 2.74, 2.66, 0.5, 1.73, 1.01, "d6bf8f"))
	a.append(_b(-10.66, 2.23, 1.3, 0.5, 2.74, 3.31, "b0826b"))
	a.append(_b(-10.66, 2.05, -1.22, 0.5, 2.38, 1.73, "d6bf8f"))
	a.append(_b(-6.05, 2.7, -0.43, 0.5, 1.66, 3.31, "d6bf8f"))
	a.append(_b(10.32, 3.83, -6.84, 1.21, 0.74, 0.5, "b0826b"))
	a.append(_b(3.6, 11.52, -6.84, 1.44, 0.58, 0.5, "d6bf8f"))
	a.append(_b(4.9, 11.45, -6.84, 1.15, 0.72, 0.5, "d6bf8f"))
	a.append(_b(11.37, 3.83, -6.84, 0.88, 0.76, 0.5, "b0826b"))
	a.append(_b(10.76, 6.02, -6.84, 2.09, 0.92, 0.5, "b0826b"))
	a.append(_b(2.45, 10.15, -6.84, 0.86, 3.31, 0.5, "d6bf8f"))
	a.append(_b(6.44, 3.89, -6.26, 1.66, 0.58, 0.5, "b0826b"))
	a.append(_b(6.44, 5.33, -6.26, 1.66, 2.3, 0.5, "d6bf8f"))
	a.append(_b(10.55, 6.03, -6.26, 1.66, 0.9, 0.5, "d6bf8f"))
	a.append(_b(10.55, 3.89, -6.26, 1.66, 0.58, 0.5, "b0826b"))
	a.append(_b(12.67, 8.39, -3.89, 1.73, 0.5, 2.45, "c9b184"))
	a.append(_b(6.05, 8.39, -5.33, 1.15, 0.5, 1.87, "c9b184"))
	a.append(_b(9.22, 8.39, -4.46, 5.18, 0.5, 3.6, "c9b184"))
	a.append(_b(3.74, 11.7, -4.18, 3.46, 0.5, 4.18, "c9b184"))
	a.append(_b(16.92, 10.26, -3.96, 1.01, 0.5, 2.59, "c9b184"))
	a.append(_b(18.94, 10.26, -4.46, 3.02, 0.5, 3.6, "c9b184"))
	a.append(_b(19.58, 9.36, -3.31, 0.5, 1.44, 1.01, "d6bf8f"))
	a.append(_b(20.02, 9.83, -3.31, 0.86, 0.5, 1.01, "9a7b52"))
	a.append(_b(6.62, 9.29, -3.24, 0.5, 0.72, 2.3, "c99b82"))
	a.append(_b(16.42, 10.08, -3.96, 0.5, 0.58, 2.59, "d6bf8f"))
	a.append(_b(16.42, 9.36, -3.96, 0.5, 0.86, 2.59, "d6bf8f"))
	a.append(_b(6.05, 9.54, -3.24, 1.15, 0.5, 2.3, "c9b184"))
	a.append(_b(6.05, 9.29, -4.39, 1.15, 0.72, 0.5, "c99b82"))
	a.append(_b(4.32, 9.54, -3.24, 2.3, 0.5, 2.3, "c9b184"))
	a.append(_b(4.32, 10.8, -3.24, 0.5, 2.02, 2.3, "d6bf8f"))
	a.append(_b(11.38, 3.89, -4.18, 0.5, 0.58, 4.18, "b0826b"))
	a.append(_b(11.38, 5.04, -4.18, 0.5, 1.73, 4.18, "d6bf8f"))
	a.append(_b(14.98, 4.79, -3.6, 2.88, 0.5, 3.02, "c9b184"))
	a.append(_b(15.62, 8.35, -5.11, 1.58, 0.58, 0.5, "b0826b"))
	a.append(_b(19.58, 8.35, -3.31, 0.5, 0.58, 1.01, "d6bf8f"))
	a.append(_b(16.42, 6.55, -3.89, 0.5, 3.02, 2.45, "d6bf8f"))
	a.append(_b(19.87, 6.91, -2.66, 1.15, 2.3, 0.5, "c99b82"))
	a.append(_b(19.87, 5.4, -2.66, 1.15, 0.72, 0.5, "c99b82"))
	a.append(_b(15.62, 6.91, -5.11, 1.58, 2.3, 0.5, "b0826b"))
	a.append(_b(15.62, 5.4, -5.11, 1.58, 0.72, 0.5, "b0826b"))
	a.append(_b(6.41, 3.35, -4.18, 1.58, 0.5, 4.18, "cfc6b4"))
	a.append(_b(10.58, 3.35, -4.18, 1.58, 0.5, 4.18, "cfc6b4"))
	a.append(_b(8.5, 3.35, -5.4, 2.59, 0.5, 1.73, "cfc6b4"))
	a.append(_b(5.62, 3.89, -4.18, 0.5, 0.58, 4.18, "b0826b"))
	a.append(_b(5.62, 5.04, -4.18, 0.5, 1.73, 4.18, "d6bf8f"))
	a.append(_b(7.45, 6.12, -4.18, 0.5, 0.72, 4.18, "d6bf8f"))
	a.append(_b(10.37, 6.37, -4.18, 1.3, 0.5, 4.16, "b8a171"))
	a.append(_b(8.59, 6.37, -4.18, 2.27, 0.5, 4.16, "b8a171"))
	a.append(_b(6.71, 6.23, -4.18, 1.48, 0.5, 4.18, "9a7b52"))
	a.append(_b(9.79, 3.13, -3.24, 0.5, 0.79, 2.3, "b0826b"))
	a.append(_b(7.2, 3.13, -3.24, 0.5, 0.79, 2.3, "b0826b"))
	a.append(_b(8.5, 2.49, -2.45, 2.45, 0.5, 0.72, "cfc6b4"))
	a.append(_b(10.57, 4.92, -6.55, 1.35, 1.28, 0.5, "8f6f48"))
	a.append(_b(10.52, 4.93, -6.5, 1.24, 1.3, 0.5, "8f6f48"))
	a.append(_b(10.52, 4.93, -6.48, 1.24, 1.3, 0.5, "8f6f48"))
	a.append(_b(10.6, 4.89, -6.59, 1.55, 1.35, 0.5, "8f6f48"))
	a.append(_b(16.92, 4.68, -10.87, 1.3, 2.16, 0.5, "b0826b"))
	a.append(_b(16.85, 6.19, -10.87, 1.15, 0.86, 0.5, "b0826b"))
	a.append(_b(15.41, 7.42, -10.87, 4.03, 1.58, 0.5, "b0826b"))
	a.append(_b(12.74, 8.06, -10.87, 1.15, 1.15, 0.5, "b0826b"))
	a.append(_b(18.94, 10.26, -7.85, 3.02, 0.5, 2.02, "c9b184"))
	a.append(_b(19.98, 10.08, -8.86, 0.94, 0.58, 0.5, "c99b82"))
	a.append(_b(19.98, 9, -8.86, 0.94, 1.58, 0.5, "c99b82"))
	a.append(_b(19.98, 7.63, -8.86, 0.94, 1.15, 0.5, "c99b82"))
	a.append(_b(17.96, 10.08, -8.86, 1.08, 0.58, 0.5, "c99b82"))
	a.append(_b(17.96, 9.36, -8.86, 1.08, 0.86, 0.5, "c99b82"))
	a.append(_b(18.04, 8.57, -8.86, 0.94, 0.72, 0.5, "c99b82"))
	a.append(_b(18.04, 7.63, -8.86, 0.94, 1.15, 0.5, "c99b82"))
	a.append(_b(11.81, 4.68, -8.64, 0.5, 2.16, 3.6, "b0826b"))
	a.append(_b(11.81, 7.2, -8.57, 0.5, 2.88, 3.46, "b0826b"))
	a.append(_b(14.83, 4.64, -10.3, 1.01, 1.94, 0.5, "d6bf8f"))
	a.append(_b(12.74, 6.95, -10.73, 1.15, 1.08, 0.5, "d6bf8f"))
	a.append(_b(14.58, 6.08, -10.44, 1.8, 0.65, 0.5, "d6bf8f"))
	a.append(_b(12.74, 6.16, -10.73, 1.15, 0.5, 0.5, "d6bf8f"))
	a.append(_b(4.32, 5.08, -17.28, 0.5, 3.38, 6.48, "b0826b"))
	a.append(_b(4.32, 7.63, -15.98, 0.5, 1.44, 9.07, "b0826b"))
	a.append(_b(13.82, 3.13, -17.28, 4.03, 0.5, 6.48, "cfc6b4"))
	a.append(_b(8.06, 3.13, -17.28, 7.49, 0.5, 6.48, "cfc6b4"))
	a.append(_b(3.46, 5.22, -11.45, 1.73, 3.1, 0.5, "b0826b"))
	a.append(_b(3.46, 7.63, -11.45, 1.73, 1.44, 0.5, "b0826b"))
	a.append(_b(3.46, 8.39, -15.98, 1.73, 0.5, 9.07, "c9b184"))
	a.append(_b(1.58, 8.28, -11.45, 0.86, 0.72, 0.5, "d6bf8f"))
	a.append(_b(-4.61, 9.5, -5.11, 1.73, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-3.31, 8.93, -5.11, 0.86, 0.58, 0.5, "93a8be"))
	a.append(_b(-12.38, 2.63, -5.11, 3.17, 3.53, 0.5, "b0826b"))
	a.append(_b(-4.97, 3.89, -5.11, 2.45, 0.58, 0.5, "d6bf8f"))
	a.append(_b(0.07, 5.11, -5.11, 1.01, 2.74, 0.5, "d6bf8f"))
	a.append(_b(-12.38, 6.48, -5.11, 3.17, 4.03, 0.5, "d6bf8f"))
	a.append(_b(-2.95, 5.11, -5.11, 1.01, 2.74, 0.5, "d6bf8f"))
	a.append(_b(-5.04, 8.5, -5.11, 2.59, 1.44, 0.5, "93a8be"))
	a.append(_b(-10.66, 2.05, -2.88, 0.5, 2.38, 1.58, "d6bf8f"))
	a.append(_b(-10.66, 2.05, -4.18, 0.5, 2.38, 1.01, "d6bf8f"))
	a.append(_b(-10.66, 6.73, -4.18, 0.5, 2.95, 1.01, "d6bf8f"))
	a.append(_b(-10.66, 7.13, -2.66, 0.5, 2.74, 1.15, "d6bf8f"))
	a.append(_b(-10.66, 4.5, -2.88, 0.5, 2.52, 1.58, "d6bf8f"))
	a.append(_b(-0.43, 11.7, -3.6, 4.9, 0.5, 3.02, "c9b184"))
	a.append(_b(-2.23, 10.8, -3.38, 0.5, 2.02, 2.59, "d6bf8f"))
	a.append(_b(-2.23, 9.22, -3.38, 0.5, 1.15, 2.59, "d6bf8f"))
	a.append(_b(-1.44, 3.35, -3.6, 4.03, 0.5, 3.02, "cfc6b4"))
	a.append(_b(-3.46, 5.11, -3.6, 0.5, 2.74, 3.02, "d6bf8f"))
	a.append(_b(-1.44, 6.23, -3.6, 4.03, 0.5, 3.02, "9a7b52"))
	a.append(_b(0.58, 5.11, -3.6, 0.5, 2.74, 3.02, "d6bf8f"))
	a.append(_b(-6.05, 2.7, -3.6, 0.5, 1.66, 3.02, "d6bf8f"))
	a.append(_b(-12.38, 8.39, -3.6, 3.46, 0.5, 3.02, "c9b184"))
	a.append(_b(-14.11, 7.13, -3.6, 0.5, 2.74, 3.02, "d6bf8f"))
	a.append(_b(-10.69, 4.21, -4.18, 0.5, 1.94, 1.01, "8f6f48"))
	a.append(_b(-2.88, 8.93, -9.14, 0.5, 0.58, 4.61, "93a8be"))
	a.append(_b(-2.88, 5.54, -6.26, 0.5, 3.89, 1.15, "d6bf8f"))
	a.append(_b(-2.88, 10.51, -5.98, 0.5, 2.59, 1.73, "d6bf8f"))
	a.append(_b(-0.14, 4.68, -5.69, 0.86, 2.16, 0.5, "b0826b"))
	a.append(_b(-1.3, 6.62, -5.69, 3.17, 1.73, 0.5, "b0826b"))
	a.append(_b(-1.37, 6.12, -5.4, 1.87, 0.72, 0.5, "d6bf8f"))
	a.append(_b(-0.43, 11.7, -6.26, 4.9, 0.5, 1.15, "c9b184"))
	a.append(_b(-2.2, 10.15, -6.84, 1.37, 3.31, 0.5, "d6bf8f"))
	a.append(_b(1.4, 10.15, -6.84, 1.22, 3.31, 0.5, "d6bf8f"))
	a.append(_b(-1.44, 3.35, -6.26, 2.88, 0.5, 1.15, "cfc6b4"))
	a.append(_b(-1.3, 7.24, -6.26, 3.17, 0.5, 1.15, "c9b184"))
	a.append(_b(-3.02, 7.63, -9.72, 0.5, 2.02, 2.3, "93a8be"))
	a.append(_b(-6.48, 7.49, -10.8, 0.5, 3.46, 1.3, "93a8be"))
	a.append(_b(-4.32, 4.9, -12.82, 0.5, 6.05, 1.01, "b0826b"))
	a.append(_b(-3.74, 7.81, -12.46, 1.15, 0.5, 1.73, "c9b184"))
	a.append(_b(1.44, 8.39, -18.22, 1.15, 0.5, 4.61, "c9b184"))
	a.append(_b(1.44, 8.53, -14.26, 1.15, 0.5, 5.62, "c9b184"))
	a.append(_b(-0.29, 9.29, -17.06, 2.3, 1.01, 0.5, "93a8be"))
	a.append(_b(-1.01, 8.53, -14.26, 3.74, 0.5, 5.62, "c9b184"))
	a.append(_b(-3.6, 8.53, -14.33, 1.44, 0.5, 5.47, "c9b184"))
	a.append(_b(-2.88, 7.96, -18.79, 2.88, 0.5, 3.46, "c9b184"))
	a.append(_b(-5.76, 5.33, -15.19, 0.5, 2.3, 3.74, "d6bf8f"))
	a.append(_b(-5.76, 7.34, -16.06, 0.5, 1.73, 2.02, "d6bf8f"))
	a.append(_b(-5.04, 8.71, -11.59, 1.44, 1.01, 0.5, "93a8be"))
	a.append(_b(-5.04, 8.53, -15.19, 1.44, 0.5, 3.74, "c9b184"))
	a.append(_b(-5.62, 2.84, -15.91, 0.5, 1.94, 1.15, "d6bf8f"))
	a.append(_b(-4.97, 6.91, -13.32, 1.3, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-4.97, 6.91, -11.59, 1.3, 2.3, 0.5, "93a8be"))
	a.append(_b(-4.97, 7.34, -17.06, 1.3, 1.44, 0.5, "b0826b"))
	a.append(_b(-4.97, 6.19, -17.06, 1.3, 0.86, 0.5, "b0826b"))
	a.append(_b(-4.97, 4.97, -13.32, 1.3, 1.58, 0.5, "d6bf8f"))
	a.append(_b(-4.97, 5.47, -17.06, 1.3, 0.58, 0.5, "b0826b"))
	a.append(_b(-4.97, 3.53, -17.06, 1.3, 3.31, 0.5, "b0826b"))
	a.append(_b(20.45, 7.27, -23.83, 0.5, 2.16, 1.15, "d6bf8f"))
	a.append(_b(20.45, 7.49, -25.42, 0.5, 2.59, 2.02, "d6bf8f"))
	a.append(_b(40.03, 7.49, -26.03, 0.5, 2.59, 0.79, "d6bf8f"))
	a.append(_b(40.03, 8.42, -25.06, 0.5, 0.72, 1.01, "d6bf8f"))
	a.append(_b(40.03, 7.49, -23.94, 0.5, 2.59, 1.08, "d6bf8f"))
	a.append(_b(40.03, 7.34, -21.6, 0.5, 2.88, 1.3, "d6bf8f"))
	a.append(_b(40.68, 8.25, -25.06, 1.01, 0.5, 1.01, "c9b184"))
	a.append(_b(42.05, 8.25, -24.26, 1.73, 0.5, 2.88, "c9b184"))
	a.append(_b(40.68, 5.65, -25.06, 1.01, 0.5, 1.01, "cfc6b4"))
	a.append(_b(42.05, 5.65, -24.26, 1.73, 0.5, 2.88, "cfc6b4"))
	a.append(_b(42.91, 7.24, -24.26, 0.5, 2.52, 2.88, "d6bf8f"))
	a.append(_b(42.05, 7.09, -25.7, 1.73, 2.23, 0.5, "d6bf8f"))
	a.append(_b(40.68, 7.09, -25.56, 1.01, 2.23, 0.5, "d6bf8f"))
	a.append(_b(40.68, 7.09, -24.55, 1.01, 2.23, 0.5, "d6bf8f"))
	a.append(_b(39.42, 5.65, -24.34, 1.08, 0.5, 4.18, "cfc6b4"))
	a.append(_b(39.46, 9.11, -24.91, 1.15, 0.5, 3.02, "9a7b52"))
	a.append(_b(39.46, 8.82, -21.38, 1.15, 0.5, 1.73, "9a7b52"))
	a.append(_b(39.28, 5.08, -21.31, 0.79, 0.5, 1.58, "cfc6b4"))
	a.append(_b(24.77, 11.16, -22.82, 0.86, 3.02, 0.5, "d6bf8f"))
	a.append(_b(29.88, 12.57, -21.17, 2.74, 0.5, 1.3, "9a7b52"))
	a.append(_b(33.05, 12.57, -21.17, 2.74, 0.5, 1.3, "9a7b52"))
	a.append(_b(31.46, 10.58, -22.25, 1.3, 3.6, 0.5, "d6bf8f"))
	a.append(_b(34.85, 11.02, -21.89, 0.5, 2.74, 0.72, "d6bf8f"))
	a.append(_b(36.58, 12.42, -21.38, 2.3, 0.5, 1.73, "9a7b52"))
	a.append(_b(37.73, 11.23, -21.38, 0.5, 2.88, 1.73, "d6bf8f"))
	a.append(_b(26.35, 12.42, -21.38, 2.3, 0.5, 1.73, "9a7b52"))
	a.append(_b(28.08, 11.09, -21.89, 0.5, 2.59, 0.72, "d6bf8f"))
	a.append(_b(25.2, 11.09, -21.38, 0.5, 2.59, 1.73, "d6bf8f"))
	a.append(_b(34.85, 9.22, -21.89, 0.5, 0.86, 0.72, "d6bf8f"))
	a.append(_b(37.01, 8.82, -21.02, 3.74, 0.5, 1.01, "9a7b52"))
	a.append(_b(37.15, 8.82, -21.89, 3.46, 0.5, 0.72, "9a7b52"))
	a.append(_b(26.35, 9.11, -21.38, 2.02, 0.5, 1.73, "9a7b52"))
	a.append(_b(26.35, 9.11, -24.91, 2.02, 0.5, 3.02, "9a7b52"))
	a.append(_b(31.25, 9.11, -24.91, 5.47, 0.5, 3.02, "9a7b52"))
	a.append(_b(37.01, 9.11, -24.91, 3.74, 0.5, 3.02, "9a7b52"))
	a.append(_b(22.61, 9.11, -25.56, 4.32, 0.5, 2.3, "9a7b52"))
	a.append(_b(33.26, 12.42, -23.98, 8.93, 0.5, 2.3, "9a7b52"))
	a.append(_b(27, 12.42, -23.98, 3.6, 0.5, 2.3, "9a7b52"))
	a.append(_b(24.77, 12.42, -23.98, 0.86, 0.5, 2.3, "c9b184"))
	a.append(_b(28.8, 12.24, -25.13, 8.93, 0.86, 0.5, "d6bf8f"))
	a.append(_b(35.5, 12.24, -25.13, 4.46, 0.86, 0.5, "d6bf8f"))
	a.append(_b(37.73, 12.24, -23.98, 0.5, 0.86, 2.3, "d6bf8f"))
	a.append(_b(24.34, 12.24, -23.98, 0.5, 0.86, 2.3, "d6bf8f"))
	a.append(_b(28.8, 10.73, -25.13, 8.93, 2.16, 0.5, "d6bf8f"))
	a.append(_b(35.5, 10.73, -25.13, 4.46, 2.16, 0.5, "d6bf8f"))
	a.append(_b(24.34, 10.8, -23.98, 0.5, 2.02, 2.3, "d6bf8f"))
	a.append(_b(37.73, 10.8, -23.98, 0.5, 2.02, 2.3, "d6bf8f"))
	a.append(_b(22.25, 11.99, -25.27, 3.6, 0.5, 4.61, "c9b184"))
	a.append(_b(29.59, 5.65, -24.88, 8.93, 0.5, 2.81, "cfc6b4"))
	a.append(_b(34.63, 5.65, -24.88, 1.15, 0.5, 2.81, "cfc6b4"))
	a.append(_b(29.59, 5.65, -21.35, 8.93, 0.5, 1.66, "cfc6b4"))
	a.append(_b(34.6, 5.65, -21.35, 1.08, 0.5, 1.66, "cfc6b4"))
	a.append(_b(24.48, 5.65, -21.17, 0.86, 0.5, 1.3, "cfc6b4"))
	a.append(_b(23.58, 5.65, -25.38, 2.38, 0.5, 1.8, "cfc6b4"))
	a.append(_b(32.9, 5.65, -22.82, 2.02, 0.5, 1.3, "cfc6b4"))
	a.append(_b(29.59, 5.65, -22.82, 2.02, 0.5, 1.3, "cfc6b4"))
	a.append(_b(26.35, 5.65, -22.82, 1.87, 0.5, 1.3, "cfc6b4"))
	a.append(_b(21.58, 5.65, -24.8, 1.62, 0.5, 2.95, "cfc6b4"))
	a.append(_b(37.04, 5.65, -24.44, 3.67, 0.5, 4.39, "cfc6b4"))
	a.append(_b(34.56, 7.13, -26.71, 1.15, 2.45, 0.5, "d6bf8f"))
	a.append(_b(22.75, 7.49, -26.71, 4.03, 2.59, 0.5, "d6bf8f"))
	a.append(_b(37.3, 7.27, -26.71, 0.72, 2.16, 0.5, "d6bf8f"))
	a.append(_b(35.46, 7.27, -26.71, 0.65, 2.16, 0.5, "d6bf8f"))
	a.append(_b(25.06, 7.27, -23.9, 0.5, 2.16, 1.01, "d6bf8f"))
	a.append(_b(34.78, 8.1, -21.38, 0.72, 0.5, 1.73, "c9b184"))
	a.append(_b(27.94, 8.1, -21.38, 1.15, 0.5, 1.73, "c9b184"))
	a.append(_b(27.94, 8.1, -24.84, 1.15, 0.5, 2.88, "c9b184"))
	a.append(_b(34.56, 8.1, -25.06, 1.15, 0.5, 3.31, "c9b184"))
	a.append(_b(27.94, 7.2, -26.28, 1.15, 2.02, 0.5, "d6bf8f"))
	a.append(_b(21.46, 8.35, -22.97, 2.02, 0.58, 0.5, "d6bf8f"))
	a.append(_b(24.48, 8.1, -21.17, 0.86, 0.5, 1.3, "c9b184"))
	a.append(_b(24.05, 7.13, -21.17, 0.5, 2.45, 1.3, "d6bf8f"))
	a.append(_b(24.48, 7.06, -21.82, 0.86, 2.3, 0.5, "d6bf8f"))
	a.append(_b(21.46, 8.1, -23.83, 2.02, 0.5, 1.15, "c9b184"))
	a.append(_b(22.9, 7.27, -24.41, 0.72, 2.16, 0.5, "d6bf8f"))
	a.append(_b(23.76, 7.2, -23.83, 1.01, 1.58, 0.5, "d6bf8f"))
	a.append(_b(22.46, 7.09, -23.8, 0.5, 1.8, 1.08, "d6bf8f"))
	a.append(_b(37.3, 5.08, -21.31, 3.17, 0.5, 1.58, "cfc6b4"))
	a.append(_b(21.46, 4.57, -22.97, 2.02, 2.38, 0.5, "d6bf8f"))
	a.append(_b(4.32, 5.08, -21.02, 0.5, 3.38, 1.01, "b0826b"))
	a.append(_b(4.32, 7.63, -22.32, 0.5, 1.44, 3.6, "b0826b"))
	a.append(_b(19.69, 11.99, -25.27, 1.51, 0.5, 4.61, "c9b184"))
	a.append(_b(8.78, 3.13, -23.76, 8.93, 0.5, 6.48, "cfc6b4"))
	a.append(_b(14.54, 3.13, -23.76, 2.59, 0.5, 6.48, "cfc6b4"))
	a.append(_b(2.59, 7.56, -23.54, 0.5, 1.3, 1.15, "b0826b"))
	a.append(_b(3.46, 5.22, -24.12, 1.73, 3.1, 0.5, "b0826b"))
	a.append(_b(3.46, 7.63, -24.12, 1.73, 1.44, 0.5, "b0826b"))
	a.append(_b(3.46, 8.39, -22.32, 1.73, 0.5, 3.6, "c9b184"))
	a.append(_b(-4.32, 5.44, -22.32, 0.5, 2.09, 1.3, "93a8be"))
	a.append(_b(-1.15, 7.49, -22.97, 6.34, 1.15, 0.5, "93a8be"))
	a.append(_b(-2.81, 7.96, -21.74, 2.74, 0.5, 2.45, "c9b184"))
	a.append(_b(-0.29, 7.96, -22.32, 2.3, 0.5, 1.3, "c9b184"))
	a.append(_b(1.44, 7.96, -22.03, 1.15, 0.5, 1.87, "c9b184"))
	a.append(_b(-0.29, 9, -21.67, 2.3, 1.58, 0.5, "93a8be"))
	a.append(_b(-4.28, 3.35, -22.25, 0.5, 1.94, 1.01, "d6bf8f"))
	a.append(_b(-1.42, 3.02, -23.54, 5.8, 1.44, 0.5, "d6bf8f"))
	a.append(_b(-1.42, 4.68, -23.54, 5.8, 4.18, 0.5, "b0826b"))
	a.append(_b(-20.74, 8.93, 11.59, 5.18, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-26.42, 10.73, 11.59, 5.9, 3.02, 0.5, "d6bf8f"))
	a.append(_b(-21.46, 7.06, 11.59, 1.73, 2.59, 0.5, "d6bf8f"))
	a.append(_b(-22.79, 5.98, 11.59, 0.94, 4.75, 0.5, "d6bf8f"))
	a.append(_b(-19.33, 5.98, 11.59, 2.52, 4.75, 0.5, "d6bf8f"))
	a.append(_b(-23.33, 10.44, 13.39, 0.5, 3.6, 3.31, "d6bf8f"))
	a.append(_b(-26.35, 12.13, 13.97, 6.05, 0.5, 4.75, "c9b184"))
	a.append(_b(-23.33, 7.78, 13.46, 0.5, 1.15, 3.17, "d6bf8f"))
	a.append(_b(-22.03, 3.35, 6.26, 0.86, 0.5, 3.74, "cfc6b4"))
	a.append(_b(-21.46, 3.35, 9.72, 2.02, 0.5, 3.17, "cfc6b4"))
	a.append(_b(-16.85, 3.35, 6.98, 0.86, 0.5, 5.18, "cfc6b4"))
	a.append(_b(-19.44, 3.35, 5.83, 4.32, 0.5, 4.61, "cfc6b4"))
	a.append(_b(-22.03, 6.23, 7.85, 0.86, 0.5, 6.91, "c9b184"))
	a.append(_b(-21.02, 6.23, 7.42, 1.15, 0.5, 7.78, "c9b184"))
	a.append(_b(-18.86, 6.23, 5.83, 3.17, 0.5, 4.61, "c9b184"))
	a.append(_b(-16.85, 6.23, 6.98, 0.86, 0.5, 5.18, "c9b184"))
	a.append(_b(-17.28, 8.39, 10.73, 1.73, 0.5, 1.73, "c9b184"))
	a.append(_b(-17.28, 8.39, 3.89, 1.73, 0.5, 1.87, "c9b184"))
	a.append(_b(-21.02, 8.97, 4.46, 5.18, 0.5, 3.89, "c9b184"))
	a.append(_b(-21.02, 8.97, 9.94, 5.18, 0.5, 3.31, "c9b184"))
	a.append(_b(-18.43, 9.5, 5.76, 0.5, 0.58, 1.3, "c99b82"))
	a.append(_b(-18.43, 9.5, 8.93, 0.5, 0.58, 1.3, "c99b82"))
	a.append(_b(-18.43, 10.66, 7.34, 0.5, 1.73, 4.46, "c99b82"))
	a.append(_b(-17.42, 11.41, 7.34, 2.02, 0.5, 5.04, "c9b184"))
	a.append(_b(-17.28, 10.66, 4.82, 1.73, 1.73, 0.5, "c99b82"))
	a.append(_b(-17.28, 9.5, 4.82, 1.73, 0.58, 0.5, "c99b82"))
	a.append(_b(-21.02, 9.54, 7.34, 5.18, 0.5, 1.87, "c9b184"))
	a.append(_b(-21.02, 9.5, 6.41, 5.18, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-21.02, 9.5, 8.28, 5.18, 0.58, 0.5, "b0826b"))
	a.append(_b(-18.14, 8.93, 3.67, 0.5, 0.58, 2.3, "d6bf8f"))
	a.append(_b(-18.14, 8.93, 10.73, 0.5, 0.58, 1.73, "d6bf8f"))
	a.append(_b(-17.28, 8.93, 4.82, 1.73, 0.58, 0.5, "c99b82"))
	a.append(_b(-20.88, 8.93, 2.52, 5.47, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-17.28, 7.34, 2.95, 1.73, 1.73, 0.5, "d6bf8f"))
	a.append(_b(-20.88, 7.34, 2.52, 5.47, 1.73, 0.5, "d6bf8f"))
	a.append(_b(-21.46, 6.12, 11.3, 1.73, 0.72, 0.5, "d6bf8f"))
	a.append(_b(-17.28, 6.05, 2.95, 1.73, 0.86, 0.5, "d6bf8f"))
	a.append(_b(-17.28, 5.04, 3.96, 0.5, 2.88, 0.86, "d6bf8f"))
	a.append(_b(-17.28, 5.04, 8.86, 0.5, 2.88, 1.44, "d6bf8f"))
	a.append(_b(-16.85, 5.04, 9.58, 0.86, 2.88, 0.5, "d6bf8f"))
	a.append(_b(-16.85, 6.12, 4.39, 0.86, 0.72, 0.5, "d6bf8f"))
	a.append(_b(-16.85, 4.68, 4.39, 0.86, 2.16, 0.5, "d6bf8f"))
	a.append(_b(-22.46, 5.04, 7.85, 0.5, 2.88, 6.91, "d6bf8f"))
	a.append(_b(-19.44, 5.04, 3.53, 4.32, 2.88, 0.5, "d6bf8f"))
	a.append(_b(-20.45, 5.04, 9.79, 0.5, 2.88, 3.02, "d6bf8f"))
	a.append(_b(-18.86, 6.12, 8.14, 3.17, 0.72, 0.5, "d6bf8f"))
	a.append(_b(-18.86, 4.68, 8.14, 3.17, 2.16, 0.5, "d6bf8f"))
	a.append(_b(-21.6, 6.12, 3.96, 0.5, 0.72, 0.86, "d6bf8f"))
	a.append(_b(-22.03, 6.12, 4.39, 0.86, 0.72, 0.5, "d6bf8f"))
	a.append(_b(-21.6, 4.68, 3.96, 0.5, 2.16, 0.86, "d6bf8f"))
	a.append(_b(-22.03, 4.68, 4.39, 0.86, 2.16, 0.5, "d6bf8f"))
	a.append(_b(-20.88, 6.12, 2.52, 5.47, 0.72, 0.5, "d6bf8f"))
	a.append(_b(14.83, 4.97, 32.62, 6.05, 1.58, 0.5, "b8b3a6"))
	a.append(_b(14.83, 6.91, 32.9, 6.05, 2.3, 0.5, "b8b3a6"))
	a.append(_b(14.83, 6.91, 32.62, 6.05, 2.3, 0.5, "b8b3a6"))
	a.append(_b(9.67, 8.46, 27.83, 3.35, 0.65, 0.5, "d6bf8f"))
	a.append(_b(9.68, 8.46, 27.76, 3.38, 0.65, 0.5, "d6bf8f"))
	a.append(_b(11.7, 8.46, 28.91, 0.5, 0.65, 1.44, "d6bf8f"))
	a.append(_b(11.77, 8.46, 28.89, 0.5, 0.65, 1.48, "d6bf8f"))
	a.append(_b(13.07, 15.26, -27.41, 2.09, 1.73, 0.5, "d6bf8f"))
	a.append(_b(13, 13.25, -27.29, 2.23, 2.3, 0.5, "d6bf8f"))
	a.append(_b(12.94, 11.23, -27.16, 2.34, 1.73, 0.5, "d6bf8f"))
	a.append(_b(14.54, 13.25, -27.29, 0.86, 2.3, 0.5, "d6bf8f"))
	a.append(_b(14.54, 11.23, -27.16, 0.86, 1.73, 0.5, "d6bf8f"))
	a.append(_b(15.48, 13.25, -27.29, 1.01, 2.3, 0.5, "d6bf8f"))
	a.append(_b(15.48, 11.23, -27.16, 1.01, 1.73, 0.5, "d6bf8f"))
	a.append(_b(15.48, 15.26, -27.41, 1.01, 1.73, 0.5, "d6bf8f"))
	a.append(_b(16.42, 11.23, -27.16, 0.86, 1.73, 0.5, "d6bf8f"))
	a.append(_b(16.42, 13.25, -27.29, 0.86, 2.3, 0.5, "d6bf8f"))
	a.append(_b(18.14, 13.25, -27.29, 2.59, 2.3, 0.5, "d6bf8f"))
	a.append(_b(18.14, 11.23, -27.16, 2.59, 1.73, 0.5, "d6bf8f"))
	a.append(_b(18.14, 15.26, -27.41, 2.59, 1.73, 0.5, "d6bf8f"))
	a.append(_b(21.74, 13.25, -27.29, 4.61, 2.3, 0.5, "d6bf8f"))
	a.append(_b(21.74, 15.26, -27.41, 4.61, 1.73, 0.5, "d6bf8f"))
	a.append(_b(9.05, 15.26, -28.93, 6.16, 1.73, 0.5, "d6bf8f"))
	a.append(_b(8.93, 13.25, -28.8, 6.19, 2.3, 0.5, "d6bf8f"))
	a.append(_b(8.81, 11.38, -28.68, 6.14, 1.44, 0.5, "d6bf8f"))
	a.append(_b(9.16, 16.99, -29.03, 6.16, 1.73, 0.5, "d6bf8f"))
	a.append(_b(5.99, 16.99, -41.72, 0.5, 1.73, 7.85, "d6bf8f"))
	a.append(_b(5.99, 16.99, -34.22, 0.5, 1.73, 7.16, "d6bf8f"))
	a.append(_b(5.89, 15.26, -41.72, 0.5, 1.73, 7.85, "d6bf8f"))
	a.append(_b(5.89, 15.26, -34.16, 0.5, 1.73, 7.27, "d6bf8f"))
	a.append(_b(5.76, 13.25, -41.72, 0.5, 2.3, 7.85, "d6bf8f"))
	a.append(_b(5.76, 13.25, -34.09, 0.5, 2.3, 7.42, "d6bf8f"))
	a.append(_b(5.63, 11.23, -41.72, 0.5, 1.73, 7.85, "d6bf8f"))
	a.append(_b(5.63, 11.23, -34.04, 0.5, 1.73, 7.52, "d6bf8f"))
	a.append(_b(4.97, 12.24, -45.58, 2.16, 11.23, 0.5, "d6bf8f"))
	a.append(_b(25.13, 15.55, -27.43, 2.16, 1.15, 0.5, "d6bf8f"))
	a.append(_b(25.13, 16.99, -27.52, 2.16, 1.73, 0.5, "d6bf8f"))
	a.append(_b(30.53, 16.99, -27.81, 8.64, 1.73, 0.5, "d6bf8f"))
	a.append(_b(30.53, 15.55, -27.72, 8.64, 1.15, 0.5, "d6bf8f"))
	a.append(_b(25.13, 14.33, -27.4, 2.16, 1.3, 0.5, "d6bf8f"))
	a.append(_b(30.53, 14.33, -27.68, 8.64, 1.3, 0.5, "d6bf8f"))
	a.append(_b(23.18, 13.32, -21.24, 1.3, 2.16, 0.5, "d6bf8f"))
	a.append(_b(23.18, 10.44, -21.24, 1.3, 3.6, 0.5, "d6bf8f"))
	a.append(_b(22.46, 13.32, -22.1, 0.5, 2.16, 1.58, "d6bf8f"))
	a.append(_b(22.46, 10.44, -22.1, 0.5, 3.6, 1.58, "d6bf8f"))
	a.append(_b(23.18, 13.32, -22.97, 1.3, 2.16, 0.5, "d6bf8f"))
	a.append(_b(23.69, 12.74, -25.13, 0.5, 1.01, 4.32, "d6bf8f"))
	a.append(_b(23.76, 11.66, -19.51, 0.5, 5.47, 3.46, "d6bf8f"))
	a.append(_b(21.69, 11.09, -15.59, 0.5, 4.32, 1.08, "d6bf8f"))
	a.append(_b(21.69, 11.09, -17.1, 0.5, 4.32, 1.08, "d6bf8f"))
	a.append(_b(21.82, 14.11, -17.01, 0.5, 1.73, 0.9, "d6bf8f"))
	a.append(_b(21.82, 14.11, -15.68, 0.5, 1.73, 0.9, "d6bf8f"))
	a.append(_b(21.87, 15.41, -15.71, 0.5, 0.86, 0.83, "d6bf8f"))
	a.append(_b(21.87, 15.41, -16.97, 0.5, 0.86, 0.83, "d6bf8f"))
	a.append(_b(23.74, 14.11, -15.12, 0.83, 1.73, 0.5, "d6bf8f"))
	a.append(_b(23.83, 11.09, -14.99, 1.01, 4.32, 0.5, "d6bf8f"))
	a.append(_b(23.71, 15.41, -15.17, 0.76, 0.86, 0.5, "d6bf8f"))
	a.append(_b(22.45, 15.41, -15.17, 0.9, 0.86, 0.5, "d6bf8f"))
	a.append(_b(22.41, 14.11, -15.12, 0.97, 1.73, 0.5, "d6bf8f"))
	a.append(_b(22.32, 11.09, -14.99, 1.15, 4.32, 0.5, "d6bf8f"))
	a.append(_b(24.26, 14.11, -16.34, 0.5, 1.73, 2.23, "d6bf8f"))
	a.append(_b(24.21, 15.41, -16.34, 0.5, 0.86, 2.09, "d6bf8f"))
	a.append(_b(23.83, 11.09, -17.69, 1.01, 4.32, 0.5, "d6bf8f"))
	a.append(_b(23.74, 14.11, -17.57, 0.83, 1.73, 0.5, "d6bf8f"))
	a.append(_b(23.71, 15.41, -17.51, 0.76, 0.86, 0.5, "d6bf8f"))
	a.append(_b(22.45, 15.41, -17.51, 0.9, 0.86, 0.5, "d6bf8f"))
	a.append(_b(22.32, 11.09, -17.69, 1.15, 4.32, 0.5, "d6bf8f"))
	a.append(_b(22.41, 14.11, -17.57, 0.97, 1.73, 0.5, "d6bf8f"))
	a.append(_b(23.47, 6.12, -19.51, 0.5, 5.04, 3.46, "d6bf8f"))
	a.append(_b(22.9, 5.98, -14.9, 2.3, 5.33, 0.5, "d6bf8f"))
	a.append(_b(22.61, 5.98, -17.78, 1.73, 5.33, 0.5, "d6bf8f"))
	a.append(_b(21.6, 5.98, -16.34, 0.5, 5.33, 2.74, "d6bf8f"))
	a.append(_b(22.46, 6.12, -22.1, 0.5, 5.04, 1.73, "d6bf8f"))
	a.append(_b(22.97, 6.12, -21.24, 1.01, 5.04, 0.5, "d6bf8f"))
	a.append(_b(35.42, 13.1, -14.18, 0.86, 2.59, 0.5, "d6bf8f"))
	a.append(_b(35.42, 10.22, -14, 0.86, 3.17, 0.5, "d6bf8f"))
	a.append(_b(33.7, 13.1, -14.18, 2.59, 2.59, 0.5, "d6bf8f"))
	a.append(_b(31.03, 13.1, -14.18, 2.74, 2.59, 0.5, "d6bf8f"))
	a.append(_b(31.03, 10.22, -14, 2.74, 3.17, 0.5, "d6bf8f"))
	a.append(_b(27.07, 10.22, -14.5, 5.18, 3.17, 0.5, "d6bf8f"))
	a.append(_b(27.07, 13.1, -14.68, 5.18, 2.59, 0.5, "d6bf8f"))
	a.append(_b(27.07, 8.21, -14.4, 5.18, 0.86, 0.5, "d6bf8f"))
	a.append(_b(35.83, 15.93, -8.57, 0.5, 0.97, 0.86, "d6bf8f"))
	a.append(_b(35.57, 11.23, -8.57, 0.5, 5.18, 0.86, "d6bf8f"))
	a.append(_b(35.57, 11.23, -11.81, 0.5, 5.18, 5.62, "d6bf8f"))
	a.append(_b(35.76, 14.63, -11.66, 0.5, 1.62, 5.33, "d6bf8f"))
	a.append(_b(35.83, 15.93, -11.62, 0.5, 0.97, 5.24, "d6bf8f"))
	a.append(_b(35.83, 15.93, -7.61, 0.5, 0.97, 1.06, "d6bf8f"))
	a.append(_b(35.76, 14.63, -7.56, 0.5, 1.62, 1.15, "d6bf8f"))
	a.append(_b(35.57, 11.23, -7.42, 0.5, 5.18, 1.44, "d6bf8f"))
	a.append(_b(43.08, 15.93, -12.41, 0.5, 0.97, 3.65, "d6bf8f"))
	a.append(_b(43.08, 15.93, -8.83, 0.5, 0.97, 3.51, "d6bf8f"))
	a.append(_b(43.15, 14.63, -12.46, 0.5, 1.62, 3.74, "d6bf8f"))
	a.append(_b(43.15, 14.63, -8.78, 0.5, 1.62, 3.6, "d6bf8f"))
	a.append(_b(43.34, 11.23, -12.6, 0.5, 5.18, 4.03, "d6bf8f"))
	a.append(_b(43.34, 11.23, -8.64, 0.5, 5.18, 3.89, "d6bf8f"))
	a.append(_b(37.74, 15.93, -6.96, 3.58, 0.97, 0.5, "d6bf8f"))
	a.append(_b(41.25, 15.93, -6.96, 3.44, 0.97, 0.5, "d6bf8f"))
	a.append(_b(37.69, 14.63, -6.88, 3.67, 1.62, 0.5, "d6bf8f"))
	a.append(_b(41.29, 14.63, -6.88, 3.53, 1.62, 0.5, "d6bf8f"))
	a.append(_b(37.55, 11.23, -6.7, 3.96, 5.18, 0.5, "d6bf8f"))
	a.append(_b(41.44, 11.23, -6.7, 3.82, 5.18, 0.5, "d6bf8f"))
	a.append(_b(35.42, 6.55, -11.38, 0.5, 3.89, 1.3, "d6bf8f"))
	a.append(_b(35.42, 6.62, -7.06, 0.5, 4.03, 1.01, "d6bf8f"))
	a.append(_b(36.16, 6.62, -6.55, 1.48, 4.03, 0.5, "d6bf8f"))
	a.append(_b(40.82, 6.62, -6.55, 4.46, 4.03, 0.5, "d6bf8f"))
	a.append(_b(45.53, 13.82, 0.07, 0.5, 1.44, 0.86, "d6bf8f"))
	a.append(_b(45.31, 10.22, 0.07, 0.5, 2.88, 0.86, "d6bf8f"))
	a.append(_b(44.35, 11.02, -8.03, 2.3, 4.46, 0.5, "d6bf8f"))
	a.append(_b(45.53, 13.82, -11.23, 0.5, 1.44, 6.05, "d6bf8f"))
	a.append(_b(45.53, 13.82, -4.28, 0.5, 1.44, 7.85, "d6bf8f"))
	a.append(_b(45.44, 12.38, -4.28, 0.5, 1.44, 7.85, "d6bf8f"))
	a.append(_b(45.31, 10.22, -4.22, 0.5, 2.88, 7.72, "d6bf8f"))
	a.append(_b(46.09, 12.38, 9.43, 1.1, 1.44, 0.5, "d6bf8f"))
	a.append(_b(45.95, 10.22, 9.43, 1.19, 2.88, 0.5, "d6bf8f"))
	a.append(_b(46.18, 13.82, 9.43, 1.1, 1.44, 0.5, "d6bf8f"))
	a.append(_b(45.53, 13.82, 2.66, 0.5, 1.44, 4.32, "d6bf8f"))
	a.append(_b(45.53, 13.82, 7.06, 0.5, 1.44, 4.46, "d6bf8f"))
	a.append(_b(45.44, 12.38, 2.66, 0.5, 1.44, 4.32, "d6bf8f"))
	a.append(_b(45.44, 12.38, 7.06, 0.5, 1.44, 4.46, "d6bf8f"))
	a.append(_b(45.31, 10.22, 2.66, 0.5, 2.88, 4.32, "d6bf8f"))
	a.append(_b(45.31, 10.22, 7.06, 0.5, 2.88, 4.46, "d6bf8f"))
	a.append(_b(45.22, 7.96, -2.59, 0.5, 1.37, 7.92, "d6bf8f"))
	a.append(_b(45.22, 7.96, 5.4, 0.5, 1.37, 8.06, "d6bf8f"))
	a.append(_b(45.79, 7.96, 9.43, 1.15, 1.37, 0.5, "d6bf8f"))
	a.append(_b(44.24, 7.96, -6.55, 1.94, 1.37, 0.5, "d6bf8f"))
	a.append(_b(45.94, 5.44, -4.63, 0.5, 3.38, 3.85, "d6bf8f"))
	a.append(_b(45.94, 5.44, 2.75, 0.5, 3.38, 1.62, "d6bf8f"))
	a.append(_b(46.37, 8.14, 13.61, 0.5, 1.01, 2.45, "d6bf8f"))
	a.append(_b(46.37, 6.19, 16.42, 0.5, 4.9, 2.74, "d6bf8f"))
	a.append(_b(46.37, 6.19, 10.87, 0.5, 4.9, 2.59, "d6bf8f"))
	a.append(_b(46.52, 11.23, 17.42, 0.5, 1.44, 2.16, "d6bf8f"))
	a.append(_b(46.52, 11.23, 12.89, 0.5, 1.44, 2.3, "d6bf8f"))
	a.append(_b(46.52, 11.23, 10.15, 0.5, 1.44, 1.44, "d6bf8f"))
	a.append(_b(46.63, 12.96, 17.42, 0.5, 1.44, 2.16, "d6bf8f"))
	a.append(_b(46.63, 12.96, 12.89, 0.5, 1.44, 2.3, "d6bf8f"))
	a.append(_b(46.63, 12.96, 11.3, 0.5, 1.44, 0.86, "d6bf8f"))
	a.append(_b(46.63, 12.96, 10.15, 0.5, 1.44, 1.44, "d6bf8f"))
	a.append(_b(46.7, 14.11, 10.15, 0.5, 0.86, 1.44, "d6bf8f"))
	a.append(_b(46.7, 14.11, 11.3, 0.5, 0.86, 0.86, "d6bf8f"))
	a.append(_b(46.7, 14.11, 12.89, 0.5, 0.86, 2.3, "d6bf8f"))
	a.append(_b(46.7, 14.11, 14.47, 0.5, 0.86, 0.86, "d6bf8f"))
	a.append(_b(46.7, 14.11, 15.91, 0.5, 0.86, 0.86, "d6bf8f"))
	a.append(_b(46.7, 14.11, 17.42, 0.5, 0.86, 2.16, "d6bf8f"))
	a.append(_b(46.42, 9.65, 17.42, 0.5, 1.73, 2.16, "d6bf8f"))
	a.append(_b(46.52, 11.23, 15.91, 0.5, 1.44, 0.86, "d6bf8f"))
	a.append(_b(46.52, 11.23, 14.47, 0.5, 1.44, 0.86, "d6bf8f"))
	a.append(_b(46.42, 9.65, 15.91, 0.5, 1.73, 0.86, "d6bf8f"))
	a.append(_b(46.42, 9.65, 14.47, 0.5, 1.73, 0.86, "d6bf8f"))
	a.append(_b(46.42, 9.65, 12.89, 0.5, 1.73, 2.3, "d6bf8f"))
	a.append(_b(46.42, 9.65, 11.3, 0.5, 1.73, 0.86, "d6bf8f"))
	a.append(_b(46.42, 9.65, 10.15, 0.5, 1.73, 1.44, "d6bf8f"))
	a.append(_b(46.04, 10.66, 18.19, 1.37, 8.35, 0.5, "d6bf8f"))
	a.append(_b(45.5, 10.66, 21.96, 0.5, 8.35, 7.78, "d6bf8f"))
	a.append(_b(45.58, 10.66, 25.66, 0.5, 8.35, 0.67, "d6bf8f"))
	a.append(_b(45.58, 10.66, 18.26, 0.5, 8.35, 0.67, "d6bf8f"))
	a.append(_b(49.32, 10.66, 25.73, 7.92, 8.35, 0.5, "d6bf8f"))
	a.append(_b(45.22, 5.04, 21.96, 0.5, 2.88, 8.06, "d6bf8f"))
	a.append(_b(45.79, 5.04, 17.93, 1.15, 2.88, 0.5, "d6bf8f"))
	a.append(_b(49.25, 4.18, 25.99, 8.06, 4.61, 0.5, "d6bf8f"))
	a.append(_b(45.22, 2.74, 21.96, 0.5, 1.73, 8.06, "d6bf8f"))
	a.append(_b(2.02, 7.78, -36.11, 0.5, 5.62, 6.84, "d6bf8f"))
	a.append(_b(3.46, 7.78, -31.97, 2.88, 5.62, 0.5, "d6bf8f"))
	a.append(_b(4.03, 12.24, -49.46, 0.5, 11.23, 7.49, "d6bf8f"))
	a.append(_b(18.75, 9.07, -23.9, 0.5, 0.86, 1.87, "d6bf8f"))
	a.append(_b(18.83, 10.37, -23.9, 0.5, 1.73, 1.87, "d6bf8f"))
	a.append(_b(18.91, 11.66, -23.9, 0.5, 0.86, 1.87, "d6bf8f"))
	a.append(_b(18.91, 11.66, -25.27, 0.5, 0.86, 0.86, "d6bf8f"))
	a.append(_b(18.75, 9.07, -25.27, 0.5, 0.86, 0.86, "d6bf8f"))
	a.append(_b(18.91, 11.66, -26.42, 0.5, 0.86, 0.86, "d6bf8f"))
	a.append(_b(18.75, 9.07, -26.42, 0.5, 0.86, 0.86, "d6bf8f"))
	a.append(_b(18.75, 9.07, -27.22, 0.5, 0.86, 0.72, "d6bf8f"))
	a.append(_b(18.83, 10.37, -27.22, 0.5, 1.73, 0.72, "d6bf8f"))
	a.append(_b(18.91, 11.66, -27.22, 0.5, 0.86, 0.72, "d6bf8f"))
	a.append(_b(20.71, 11.66, -22.97, 3.65, 0.86, 0.5, "d6bf8f"))
	a.append(_b(20.65, 10.37, -22.97, 3.76, 1.73, 0.5, "d6bf8f"))
	a.append(_b(20.63, 9.07, -22.97, 3.82, 0.86, 0.5, "d6bf8f"))
	a.append(_b(17.86, 7.34, 29.09, 0.5, 4.32, 1.3, "d6bf8f"))
	a.append(_b(17.86, 10.8, 29.09, 0.5, 2.59, 1.3, "d6bf8f"))
	a.append(_b(17.86, 7.34, 24.84, 0.5, 4.32, 1.44, "d6bf8f"))
	a.append(_b(17.86, 10.8, 24.84, 0.5, 2.59, 1.44, "d6bf8f"))
	a.append(_b(35.08, 10.12, 30.47, 1.33, 0.5, 2.12, "c9b184"))
	a.append(_b(35.08, 9.97, 30.47, 1.33, 0.5, 2.12, "c9b184"))
	a.append(_b(38.92, 9.25, 13.36, 0.5, 0.79, 2.09, "c99b82"))
	a.append(_b(37.73, 9.14, 15.91, 2.3, 1.01, 0.5, "c99b82"))
	a.append(_b(15.34, 10.66, 17.21, 5.9, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-4.32, 7.85, 37.66, 0.5, 3.89, 1.15, "c99b82"))
	a.append(_b(-5.18, 7.85, 37.08, 1.73, 3.89, 0.5, "c99b82"))
	a.append(_b(-4.32, 4.32, 37.8, 0.5, 2.88, 1.44, "c99b82"))
	a.append(_b(-5.18, 4.32, 37.08, 1.73, 2.88, 0.5, "c99b82"))
	a.append(_b(2.59, 5.47, 36.22, 0.5, 5.18, 1.73, "d6bf8f"))
	a.append(_b(2.66, 4.21, 34.49, 0.5, 2.66, 1.58, "d6bf8f"))
	a.append(_b(-1.15, 7.78, 37.66, 6.34, 4.03, 0.5, "c99b82"))
	a.append(_b(-0.86, 4.03, 33.37, 0.5, 2.3, 3.96, "d6bf8f"))
	a.append(_b(0.86, 2.63, 35.39, 3.46, 0.5, 7.99, "cfc6b4"))
	a.append(_b(-3.46, 2.63, 37.37, 5.18, 0.5, 4.03, "cfc6b4"))
	a.append(_b(26.32, 4.82, -14.9, 1.08, 3.6, 0.5, "b0826b"))
	a.append(_b(27.97, 4.28, -14.9, 1.08, 4.1, 0.5, "b0826b"))
	a.append(_b(4.86, 4.86, -17.78, 1.08, 0.5, 7.49, "cfc6b4"))
	a.append(_b(32.69, 3.02, -4.25, 0.5, 2.3, 1.15, "d6bf8f"))
	a.append(_b(30.82, 3.02, -4.82, 1.15, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-43.49, 5.83, -22.82, 4.61, 4.18, 0.5, "d6bf8f"))
	a.append(_b(-39.46, 4.82, -17.64, 0.5, 2.16, 5.18, "d6bf8f"))
	a.append(_b(-47.74, 6.26, -9.43, 0.5, 5.04, 5.47, "c99b82"))
	a.append(_b(-50.47, 6.26, -12.17, 2.74, 5.04, 0.5, "c99b82"))
	a.append(_b(-7.06, 7.45, -9.29, 0.5, 3.24, 1.73, "93a8be"))
	a.append(_b(-6.62, 7.45, -10.15, 0.86, 3.24, 0.5, "93a8be"))
	a.append(_b(-15.26, 7.27, -42.41, 0.5, 2.74, 4.61, "d6bf8f"))
	a.append(_b(-15.7, 7.27, -39.31, 3.17, 2.74, 0.5, "d6bf8f"))
	a.append(_b(-18.43, 7.27, -40.82, 0.5, 2.74, 4.61, "d6bf8f"))
	a.append(_b(-35.42, 2.34, -42.41, 35.71, 0.5, 6.34, "cfc6b4"))
	a.append(_b(-21.13, 0.76, -15.73, 7.13, 0.5, 9.58, "cfc6b4"))
	a.append(_b(-21.13, 0.76, -29.74, 7.13, 0.5, 18.43, "cdb588"))
	a.append(_b(-31.5, 0.76, -14.18, 13.61, 0.5, 12.67, "cdb588"))
	a.append(_b(-45.79, 0.76, -29.74, 14.98, 0.5, 18.43, "cdb588"))
	a.append(_b(-31.5, 0.76, -29.74, 13.61, 0.5, 18.43, "cdb588"))
	a.append(_b(-34.27, 2.85, -6.05, 8.06, 0.5, 3.31, "cfc6b4"))
	a.append(_b(52.7, 5.4, 30.92, 0.5, 7.06, 3.1, "b0826b"))
	a.append(_b(43.2, 4.72, 38.45, 20.16, 0.5, 11.09, "cdb588"))
	a.append(_b(43.2, 4.72, 46.58, 20.16, 0.5, 13.25, "cdb588"))
	a.append(_b(35.14, 7.63, 47.81, 0.5, 5.18, 6.19, "93a8be"))
	a.append(_b(30.53, 7.63, 44.71, 9.22, 5.18, 0.5, "93a8be"))
	a.append(_b(49.82, 8.64, 50.33, 0.5, 7.49, 5.47, "d6bf8f"))
	a.append(_b(52.13, 7.13, 45.14, 2.3, 4.46, 0.5, "d6bf8f"))
	a.append(_b(50.4, 7.13, 46.3, 0.5, 4.46, 2.3, "d6bf8f"))
	a.append(_b(35.93, 9, 48.6, 1.3, 7.92, 0.5, "d6bf8f"))
	a.append(_b(37.73, 9, 50.9, 0.5, 7.92, 4.61, "d6bf8f"))
	a.append(_b(48.82, 6.62, 36.36, 0.5, 6.91, 0.86, "c99b82"))
	a.append(_b(51.26, 6.62, 35.93, 4.03, 6.91, 0.5, "c99b82"))
	a.append(_b(49.97, 6.62, 41.83, 0.5, 6.91, 6.62, "c99b82"))
	a.append(_b(47.52, 6.62, 37.66, 0.5, 6.91, 1.73, "c99b82"))
	a.append(_b(-0.86, 4.65, -29.65, 11.52, 0.5, 4.21, "cfc6b4"))
	a.append(_b(-34.49, 9.36, 27.36, 0.5, 1.15, 4.46, "d6bf8f"))
	a.append(_b(-30.96, 4.9, 28.3, 0.5, 2.59, 5.76, "d6bf8f"))
	a.append(_b(-29.74, 4.9, 23.76, 0.5, 2.59, 3.31, "d6bf8f"))
	a.append(_b(-32.54, 4.9, 22.1, 2.3, 2.59, 0.5, "d6bf8f"))
	a.append(_b(-30.82, 7.56, 27.86, 0.5, 2.45, 2.02, "d6bf8f"))
	a.append(_b(-34.85, 7.63, 33.05, 0.5, 6.62, 3.46, "c99b82"))
	a.append(_b(-27.79, 3.78, 26.57, 2.3, 0.5, 2.3, "cfc6b4"))
	a.append(_b(-31.25, 4.07, 31.21, 5.18, 0.5, 6.26, "cfc6b4"))
	a.append(_b(-32.98, 4.07, 35.06, 4.9, 0.5, 7.78, "cfc6b4"))
	a.append(_b(-33.37, 3.75, 43.49, 4.1, 0.5, 9.07, "cfc6b4"))
	a.append(_b(-36.14, 6.19, 44.57, 3.46, 5.18, 0.5, "93a8be"))
	a.append(_b(-33.19, 6.19, 46.15, 0.5, 5.18, 4.9, "93a8be"))
	a.append(_b(-21.02, 6.84, 38.23, 0.5, 6.77, 4.32, "d6bf8f"))
	a.append(_b(-35.42, 10.08, 41.47, 0.5, 4.32, 4.18, "d6bf8f"))
	a.append(_b(-35.42, 6.05, 40.46, 0.5, 3.46, 2.16, "d6bf8f"))
	a.append(_b(-34.27, 7.63, 37.15, 0.5, 6.62, 4.46, "c99b82"))
	a.append(_b(-23.33, 8.28, 35.93, 4.32, 3.89, 0.5, "d6bf8f"))
	a.append(_b(-20.95, 4.15, 34.7, 9.07, 0.5, 6.48, "cfc6b4"))
	a.append(_b(-25.63, 4.15, 28.87, 6.05, 0.5, 4.61, "cdb588"))
	a.append(_b(-26.57, 4.15, 33.12, 7.92, 0.5, 5.62, "cdb588"))
	a.append(_b(-28.4, 4.15, 36.65, 5.83, 0.5, 4.61, "cdb588"))
	a.append(_b(-29.05, 3.79, 43.49, 4.54, 0.5, 9.07, "cdb588"))
	a.append(_b(21.74, 6.34, -33.77, 0.5, 10.94, 3.46, "b0826b"))
	a.append(_b(22.25, 8.5, -29.66, 0.5, 6.62, 4.75, "b0826b"))
	a.append(_b(5.47, 4.25, -17.78, 0.5, 1.44, 7.49, "b0826b"))
	a.append(_b(-7.63, 7.2, 28.01, 1.44, 2.88, 0.5, "93a8be"))
	a.append(_b(29.38, 9.36, 20.23, 0.5, 3.17, 1.73, "c99b82"))
	a.append(_b(32.54, 9.29, 21.6, 0.5, 3.31, 4.46, "c99b82"))
	a.append(_b(31.07, 2.95, 23.98, 2.81, 2.45, 0.5, "c99b82"))
	a.append(_b(33.98, 3.74, 23.76, 2.88, 4.03, 0.5, "d6bf8f"))
	a.append(_b(39.38, 6.41, 18.65, 1.01, 5.62, 0.5, "d6bf8f"))
	a.append(_b(40.03, 4.54, 19.73, 0.5, 5.04, 1.87, "d6bf8f"))
	a.append(_b(39.74, 5.33, 14.76, 0.5, 3.46, 2.3, "c99b82"))
	a.append(_b(39.31, 5.33, 15.91, 0.86, 3.46, 0.5, "c99b82"))
	a.append(_b(-18.22, 4.07, 30.17, 2.16, 0.5, 3.17, "cdb588"))
	a.append(_b(-19.8, 3.73, 27.36, 5.33, 0.5, 2.45, "cdb588"))
	a.append(_b(-21.17, 4.07, 30.1, 3.74, 0.5, 3.02, "cdb588"))
	a.append(_b(15.91, 3.93, 30.82, 4.18, 0.5, 3.6, "cfc6b4"))
	a.append(_b(14.26, 4.93, 26.57, 5.47, 0.5, 2.3, "cfc6b4"))
	a.append(_b(14.26, 4.86, 27.94, 5.47, 0.5, 1.58, "cfc6b4"))
	a.append(_b(-14.11, 3.89, -14.9, 4.46, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-14.08, 3.89, -15.05, 4.54, 0.58, 0.5, "d6bf8f"))
	a.append(_b(-11.34, 3.89, -14.36, 0.5, 0.58, 1.08, "d6bf8f"))
	a.append(_b(-11.23, 3.89, -14.47, 0.5, 0.58, 1.15, "d6bf8f"))
	a.append(_b(-10.8, 3.89, -9.54, 0.5, 0.58, 8.57, "d6bf8f"))
	a.append(_b(-10.66, 3.89, -9.5, 0.5, 0.58, 8.78, "d6bf8f"))
	a.append(_b(23.04, 7.49, -1.87, 0.5, 4.9, 1.58, "d6bf8f"))
	a.append(_b(-9.94, 6.12, 2.95, 1.44, 5.04, 0.5, "d6bf8f"))
	a.append(_b(-23.33, 5.33, 12.56, 0.5, 3.46, 1.37, "d6bf8f"))
	a.append(_b(-23.33, 4.72, 14.15, 0.5, 2.23, 1.8, "d6bf8f"))
	a.append(_b(-16.42, 3.35, 16.45, 7.2, 0.5, 1.22, "cfc6b4"))
	a.append(_b(-12.2, 3.35, 20.95, 1.22, 0.5, 10.22, "cfc6b4"))
	a.append(_b(-16.42, 3.35, 25.45, 7.2, 0.5, 1.22, "cfc6b4"))
	a.append(_b(-12.89, 3.35, 13.72, 2.59, 0.5, 4.25, "cfc6b4"))
	a.append(_b(-9.25, 3.35, 13.72, 4.68, 0.5, 4.25, "cfc6b4"))
	a.append(_b(-9.25, 3.35, 27.04, 4.68, 0.5, 1.94, "cfc6b4"))
	a.append(_b(-14.36, 3.35, 27.04, 5.54, 0.5, 1.94, "cfc6b4"))
	a.append(_b(-15.8, 3.35, 12.85, 3.24, 0.5, 2.52, "cfc6b4"))
	a.append(_b(-20.38, 3.35, 14.98, 5.9, 0.5, 1.73, "cfc6b4"))
	a.append(_b(-20.38, 3.35, 12.85, 5.9, 0.5, 2.52, "cfc6b4"))
	a.append(_b(-16.67, 10.08, 9.86, 2.95, 2.88, 0.5, "c99b82"))
	a.append(_b(-8.06, 10.51, 10.73, 0.5, 2.02, 1.73, "c99b82"))
	a.append(_b(-7.13, 6.55, 13.18, 0.5, 5.9, 3.17, "b0826b"))
	a.append(_b(17.93, 7.7, -2.23, 2.45, 5.33, 0.5, "c99b82"))
	a.append(_b(4.9, 12.33, 25.45, 4.68, 2.2, 0.5, "b0826b"))
	a.append(_b(4.9, 12.33, 21.92, 4.68, 2.2, 0.5, "b0826b"))
	a.append(_b(2.57, 12.33, 23.69, 0.5, 2.2, 3.53, "b0826b"))
	a.append(_b(7.22, 12.33, 23.69, 0.5, 2.2, 3.53, "b0826b"))
	a.append(_b(2.52, 5.04, 1.8, 2.74, 2.02, 0.5, "d6bf8f"))
	a.append(_b(5.26, 5.04, 1.8, 2.74, 2.02, 0.5, "d6bf8f"))
	a.append(_b(2.52, 6.7, 1.8, 2.74, 1.3, 0.5, "d6bf8f"))
	a.append(_b(1.15, 2.38, 23.83, 0.5, 4.46, 2.88, "b0826b"))
	a.append(_b(40.54, 3.35, 15.88, 3.31, 0.5, 6.12, "cfc6b4"))
	a.append(_b(-15.77, 0.92, -17.78, 1.3, 0.5, 5.47, "cfc6b4"))
	a.append(_b(-14.4, 1.23, -17.78, 1.44, 0.5, 5.47, "cfc6b4"))
	a.append(_b(-12.78, 1.48, -17.78, 1.8, 0.5, 5.47, "cfc6b4"))
	a.append(_b(-5.4, 1.62, -12.31, 2.16, 0.5, 2.02, "cfc6b4"))
	a.append(_b(-8.06, 1.62, -24.55, 7.49, 0.5, 7.49, "cfc6b4"))
	a.append(_b(-8.57, 1.62, -15.48, 6.48, 0.5, 4.32, "cfc6b4"))
	a.append(_b(-8.06, 1.62, -19.87, 7.49, 0.5, 4.46, "cfc6b4"))
	a.append(_b(-12.24, 2.85, -24.12, 8.35, 0.5, 6.62, "cfc6b4"))
	a.append(_b(-25.06, 3.35, 22.39, 5.18, 0.5, 8.93, "cfc6b4"))
	a.append(_b(-15.84, 4.68, 28.01, 2.88, 2.16, 0.5, "d6bf8f"))
	a.append(_b(-12.89, 4.68, 28.01, 2.74, 2.16, 0.5, "93a8be"))
	a.append(_b(-9.22, 4.68, 28.01, 4.61, 2.16, 0.5, "93a8be"))
	a.append(_b(-7.92, 1.91, -4.18, 3.74, 0.5, 1.87, "cfc6b4"))
	a.append(_b(-7.92, 2.41, -2.11, 3.74, 0.5, 2.27, "cfc6b4"))
	a.append(_b(-7.87, 3.01, 0.13, 3.64, 0.5, 2.2, "cfc6b4"))
	a.append(_b(-17.28, 4.68, 29.81, 0.5, 2.16, 3.6, "d6bf8f"))
	a.append(_b(-15.77, 7.27, 31.97, 2.74, 3.02, 0.5, "93a8be"))
	a.append(_b(-4.82, 3.35, -1.08, 2.16, 0.5, 8.06, "cfc6b4"))
	a.append(_b(40.03, 3.78, 29.38, 2.3, 0.5, 1.58, "cfc6b4"))
	a.append(_b(36.72, 3.78, 29.66, 4.32, 0.5, 1.01, "cfc6b4"))
	a.append(_b(36.72, 3.78, 32.4, 4.32, 0.5, 4.46, "cfc6b4"))
	a.append(_b(40.03, 3.78, 32.4, 2.3, 0.5, 4.46, "cfc6b4"))
	a.append(_b(44.64, 3.78, 32.4, 6.91, 0.5, 4.46, "cfc6b4"))
	a.append(_b(36.65, 1.62, 25.99, 4.46, 0.5, 5.76, "cfc6b4"))
	a.append(_b(41.33, 1.62, 21.1, 7.78, 0.5, 4.03, "cfc6b4"))
	a.append(_b(41.33, 1.62, 25.99, 7.78, 0.5, 5.76, "cfc6b4"))
	a.append(_b(25.49, 1.62, 24.12, 4.9, 0.5, 4.9, "cfc6b4"))
	a.append(_b(28.8, 1.62, 24.12, 2.88, 0.5, 4.9, "cfc6b4"))
	a.append(_b(26.14, 1.62, 20.7, 3.6, 0.5, 1.94, "cfc6b4"))
	a.append(_b(31.68, 1.62, 25.06, 2.88, 0.5, 3.02, "cfc6b4"))
	a.append(_b(28.08, 3.71, 28.87, 1.44, 3.67, 0.5, "b0826b"))
	a.append(_b(25.2, 1.62, 27.72, 4.32, 0.5, 2.3, "cfc6b4"))
	a.append(_b(29.81, 5.76, 12.02, 0.5, 4.03, 6.91, "b0826b"))
	a.append(_b(29.81, 5.76, 0.22, 0.5, 4.03, 2.02, "b0826b"))
	a.append(_b(26.57, 1.91, 18.94, 2.74, 0.5, 1.58, "cfc6b4"))
	a.append(_b(26.44, 2.47, 17.1, 2.99, 0.5, 1.94, "cfc6b4"))
	a.append(_b(26.42, 2.99, 14.98, 3.53, 0.5, 2.09, "cfc6b4"))
	a.append(_b(24.34, 4.68, 19.8, 0.5, 3.02, 1.15, "d6bf8f"))
	a.append(_b(24.34, 2.52, 19.8, 0.5, 1.3, 1.15, "d6bf8f"))
	a.append(_b(2.45, 3.28, 19.8, 9.65, 0.5, 4.32, "cfc6b4"))
	a.append(_b(-3.6, 3.35, 24.12, 4.32, 0.5, 4.32, "cfc6b4"))
	a.append(_b(-3.6, 3.35, 19.8, 4.32, 0.5, 4.32, "cfc6b4"))
	a.append(_b(7.42, 4.86, 26.57, 8.21, 0.5, 2.3, "cfc6b4"))
	a.append(_b(16.2, 4.93, 23.9, 3.89, 0.5, 3.02, "cfc6b4"))
	a.append(_b(16.2, 4.93, 25.63, 3.89, 0.5, 3.02, "cfc6b4"))
	a.append(_b(21.08, 3.04, 9.72, 1.4, 0.5, 2.88, "cfc6b4"))
	a.append(_b(20.5, 3.19, 9.72, 1.4, 0.5, 2.88, "cfc6b4"))
	a.append(_b(19.96, 3.37, 9.72, 1.33, 0.5, 2.88, "cfc6b4"))
	a.append(_b(10.66, 3.35, 8.71, 6.91, 0.5, 3.46, "cfc6b4"))
	a.append(_b(16.7, 3.35, 8.71, 5.18, 0.5, 3.46, "cfc6b4"))
	a.append(_b(5.98, 3.35, 8.78, 4.46, 0.5, 3.31, "cfc6b4"))
	a.append(_b(7.29, 1.44, 6.59, 4.57, 0.5, 0.79, "cfc6b4"))
	a.append(_b(8.17, 1.62, 2.2, 4.54, 0.5, 0.79, "cfc6b4"))
	a.append(_b(6.73, 1.33, 4.19, 5.69, 0.5, 4.79, "cfc6b4"))
	a.append(_b(12.71, 1.33, 4.19, 6.26, 0.5, 4.79, "cfc6b4"))
	a.append(_b(18.36, 2.57, 1.8, 9.94, 1.69, 0.5, "b0826b"))
	a.append(_b(5.98, 3.35, 14.04, 4.46, 0.5, 7.2, "cfc6b4"))
	a.append(_b(21.31, 2.99, 9.58, 4.03, 0.5, 5.18, "cfc6b4"))
	a.append(_b(16.52, 1.82, 4.19, 1.37, 0.5, 4.79, "cfc6b4"))
	a.append(_b(17.77, 2.11, 4.39, 1.12, 0.5, 3.89, "cfc6b4"))
	a.append(_b(19.06, 2.4, 4.39, 1.48, 0.5, 3.74, "cfc6b4"))
	a.append(_b(20.36, 2.68, 4.39, 1.12, 0.5, 3.74, "cfc6b4"))
	a.append(_b(21.51, 2.97, 4.39, 1.19, 0.5, 3.74, "cfc6b4"))
	a.append(_b(22.72, 3.22, 4.39, 1.22, 0.5, 3.74, "cfc6b4"))
	a.append(_b(21.31, 2.99, 6.62, 4.03, 0.5, 0.72, "cfc6b4"))
	a.append(_b(16.7, 2.04, 6.62, 5.18, 0.5, 0.72, "cfc6b4"))
	a.append(_b(20.47, 2.86, 2.16, 4.48, 0.5, 0.72, "cfc6b4"))
	a.append(_b(23.02, 3.35, 2.16, 0.61, 0.5, 0.72, "cfc6b4"))
	a.append(_b(16.19, 1.91, 2.16, 4.09, 0.5, 0.72, "cfc6b4"))
	a.append(_b(0.86, 3, 6.41, 0.5, 2.25, 4.03, "93a8be"))
	a.append(_b(-1.44, 7.99, 4.54, 4.61, 1.01, 0.5, "93a8be"))
	a.append(_b(-3.74, 6.05, -3.6, 0.5, 4.9, 3.02, "93a8be"))
	a.append(_b(0.86, 6.48, 2.81, 0.5, 1.73, 1.44, "93a8be"))
	a.append(_b(-5.47, 6.05, 2.2, 0.5, 4.9, 1.51, "93a8be"))
	a.append(_b(1.73, 9.43, -21.24, 1.73, 2.45, 0.5, "93a8be"))
	a.append(_b(-4.9, 3.67, -21.46, 1.15, 3.6, 0.5, "93a8be"))
	a.append(_b(-5.47, 3.67, -20.66, 0.5, 3.6, 1.15, "93a8be"))
	a.append(_b(-5.47, 5.69, -18.79, 0.5, 2.16, 2.59, "93a8be"))
	a.append(_b(1.44, 5.47, -6.84, 2.88, 4.03, 0.5, "d6bf8f"))
	a.append(_b(3.6, 4.5, -7.99, 1.3, 1.8, 0.5, "d6bf8f"))
	a.append(_b(4.32, 4.5, -7.38, 0.5, 1.8, 1.08, "d6bf8f"))
	a.append(_b(2.88, 4.5, -7.38, 0.5, 1.8, 1.08, "d6bf8f"))
	a.append(_b(4.32, 8.24, -7.38, 0.5, 5.69, 1.08, "d6bf8f"))
	a.append(_b(4.9, 7.34, -6.84, 1.15, 7.49, 0.5, "d6bf8f"))
	a.append(_b(-2.02, 6.12, -11.45, 1.73, 5.04, 0.5, "d6bf8f"))
	a.append(_b(1.26, 4.97, -11.45, 2.52, 2.74, 0.5, "d6bf8f"))
	a.append(_b(-5.76, 3.02, -14.18, 0.5, 2.3, 1.73, "d6bf8f"))
	a.append(_b(-5.04, 3.02, -13.32, 1.44, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-4.32, 7.49, -19.37, 0.5, 1.15, 4.61, "93a8be"))
	a.append(_b(0, 7.99, -6.84, 5.76, 1.01, 0.5, "d6bf8f"))
	a.append(_b(15.34, 9.22, 17.21, 5.9, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-5.76, 11.3, 11.59, 2.88, 3.6, 0.5, "c99b82"))
	a.append(_b(-17.53, 5.98, 11.59, 1.08, 4.75, 0.5, "d6bf8f"))
	a.append(_b(-15.3, 5.98, 11.59, 1.08, 4.75, 0.5, "d6bf8f"))
	a.append(_b(-5.33, 10.58, 12.31, 0.5, 1.58, 1.44, "d6bf8f"))
	a.append(_b(-5.76, 10.58, 15.48, 0.5, 1.58, 4.9, "d6bf8f"))
	a.append(_b(2.3, 6.12, 9.86, 2.88, 5.04, 0.5, "d6bf8f"))
	a.append(_b(-4.03, 6.7, 17.93, 3.46, 6.19, 0.5, "d6bf8f"))
	a.append(_b(2.3, 7.45, 17.93, 2.3, 7.85, 0.5, "d6bf8f"))
	a.append(_b(3.74, 4.82, 12.1, 0.5, 2.45, 3.31, "d6bf8f"))
	a.append(_b(3.74, 7.34, 14.04, 0.5, 2.59, 7.2, "d6bf8f"))
	a.append(_b(3.74, 4.82, 16.7, 0.5, 2.45, 1.87, "d6bf8f"))
	a.append(_b(-1.73, 4.72, 25.27, 0.5, 2.23, 1.44, "d6bf8f"))
	a.append(_b(-1.73, 7.24, 25.27, 0.5, 2.81, 1.44, "d6bf8f"))
	a.append(_b(-1.73, 3.96, 22.82, 0.5, 0.72, 1.15, "d6bf8f"))
	a.append(_b(-1.73, 6.41, 22.82, 0.5, 4.18, 1.15, "d6bf8f"))
	a.append(_b(-0.72, 4.68, 21.96, 1.44, 2.3, 0.5, "d6bf8f"))
	a.append(_b(-0.72, 6.41, 21.96, 1.44, 4.18, 0.5, "d6bf8f"))
	a.append(_b(11.81, 9.79, 30.42, 0.5, 3.46, 1.37, "c99b82"))
	a.append(_b(6.77, 9.58, 27.72, 2.02, 3.89, 0.5, "d6bf8f"))
	a.append(_b(11.81, 8.75, 31.68, 0.5, 1.37, 3.89, "c99b82"))
	a.append(_b(11.81, 6.55, 31.18, 0.5, 3.02, 2.88, "c99b82"))
	a.append(_b(4.46, 8.28, 27.72, 2.59, 6.48, 0.5, "d6bf8f"))
	a.append(_b(10.51, 6.55, 27.72, 2.02, 3.02, 0.5, "c99b82"))
	a.append(_b(8.44, 6.55, 27.72, 0.97, 3.02, 0.5, "c99b82"))
	a.append(_b(11.81, 6.55, 28.58, 0.5, 3.02, 1.15, "c99b82"))
	a.append(_b(14.11, 7.38, 35.28, 10.37, 0.5, 4.75, "cfc6b4"))
	a.append(_b(4.9, 9.79, 21.96, 4.61, 2.3, 0.5, "b0826b"))
	a.append(_b(2.59, 9.79, 22.54, 0.5, 2.3, 1.15, "b0826b"))
	a.append(_b(7.2, 8.14, 23.9, 0.5, 5.62, 3.02, "b0826b"))
	a.append(_b(5.04, 8.14, 25.42, 4.32, 5.62, 0.5, "b0826b"))
	a.append(_b(3.17, 9.61, 26.57, 0.5, 2.66, 2.3, "d6bf8f"))
	a.append(_b(5.04, 6.05, 21.96, 4.9, 5.18, 0.5, "b0826b"))
	a.append(_b(23.04, 9.94, 32.58, 0.5, 4.03, 2.09, "d6bf8f"))
	a.append(_b(7.2, 9.5, 18.61, 0.5, 1.73, 2.81, "d6bf8f"))
	a.append(_b(7.49, 6.05, 16.63, 0.5, 4.03, 2.3, "d6bf8f"))
	a.append(_b(8.75, 3.28, 22.39, 3.1, 3.82, 0.5, "b0826b"))
	a.append(_b(12.28, 3.89, 22.39, 3.96, 2.59, 0.5, "b0826b"))
	a.append(_b(11.52, 9.5, 22.39, 8.64, 1.73, 0.5, "d6bf8f"))
	a.append(_b(16.42, 6.62, 22.39, 1.15, 2.88, 0.5, "d6bf8f"))
	a.append(_b(17.57, 6.91, 22.39, 1.15, 3.46, 0.5, "d6bf8f"))
	a.append(_b(13.97, 6.91, 22.39, 3.74, 3.46, 0.5, "d6bf8f"))
	a.append(_b(10.3, 4.25, 10.51, 0.72, 1.3, 0.5, "93a8be"))
	a.append(_b(11.56, 6.41, 10.44, 1.66, 4.18, 0.5, "93a8be"))
	a.append(_b(11.56, 3.96, 10.44, 1.66, 0.72, 0.5, "d6bf8f"))
	a.append(_b(9.4, 6.26, 10.44, 0.94, 4.46, 0.5, "93a8be"))
	a.append(_b(8.75, 6.26, 10.8, 0.5, 4.46, 0.72, "93a8be"))
	a.append(_b(7.52, 6.26, 13.25, 0.5, 4.46, 1.3, "93a8be"))
	a.append(_b(7.2, 6.26, 14.54, 0.5, 4.46, 1.3, "93a8be"))
	a.append(_b(23.33, 4.32, 14.76, 0.5, 2.45, 2.3, "93a8be"))
	a.append(_b(16.99, 7.13, 12.02, 0.5, 0.72, 3.17, "93a8be"))
	a.append(_b(14.69, 4.36, 10.73, 4.18, 1.51, 0.5, "d6bf8f"))
	a.append(_b(21.6, 5.69, 11.3, 3.46, 3.6, 0.5, "93a8be"))
	a.append(_b(23.33, 5.69, 12.89, 0.5, 3.6, 1.44, "93a8be"))
	a.append(_b(23.04, 7.38, 18.65, 0.5, 2.09, 0.86, "93a8be"))
	a.append(_b(23.04, 7.38, 16.56, 0.5, 2.09, 1.3, "93a8be"))
	a.append(_b(23.04, 5.18, 17.5, 0.5, 2.3, 3.17, "93a8be"))
	a.append(_b(23.04, 2.88, 17.5, 0.5, 2.3, 3.17, "d6bf8f"))
	a.append(_b(23.62, 7.49, 24.12, 1.15, 2.3, 0.5, "d6bf8f"))
	a.append(_b(23.62, 10.37, 24.12, 1.15, 3.46, 0.5, "d6bf8f"))
	a.append(_b(22.54, 7.49, 23.83, 1.01, 2.3, 0.5, "d6bf8f"))
	a.append(_b(20.09, 10.37, 23.83, 3.89, 3.46, 0.5, "d6bf8f"))
	a.append(_b(22.54, 10.37, 23.83, 1.01, 3.46, 0.5, "d6bf8f"))
	a.append(_b(24.19, 8.06, 25.49, 0.5, 3.46, 2.16, "d6bf8f"))
	a.append(_b(23.54, 10.94, 26.71, 1.01, 2.3, 0.5, "d6bf8f"))
	a.append(_b(23.54, 8.86, 26.71, 1.01, 1.87, 0.5, "d6bf8f"))
	a.append(_b(23.04, 6.41, 28.08, 0.5, 3.02, 2.74, "b0826b"))
	a.append(_b(23.04, 3.38, 28.08, 0.5, 3.02, 2.74, "b0826b"))
	a.append(_b(23.04, 8.86, 27.18, 0.5, 1.87, 0.94, "d6bf8f"))
	a.append(_b(23.04, 10.87, 27.18, 0.5, 2.16, 0.94, "d6bf8f"))
	a.append(_b(23.04, 8.42, 27.83, 0.5, 1.01, 2.23, "d6bf8f"))
	a.append(_b(24.26, 2.52, 23.04, 0.5, 1.3, 2.74, "d6bf8f"))
	a.append(_b(24.26, 4.68, 23.04, 0.5, 3.02, 2.74, "d6bf8f"))
	a.append(_b(24.19, 2.52, 25.49, 0.5, 1.3, 2.16, "d6bf8f"))
	a.append(_b(24.19, 4.03, 25.49, 0.5, 1.73, 2.16, "d6bf8f"))
	a.append(_b(24.34, 5.18, 21.02, 0.5, 2.02, 1.3, "d6bf8f"))
	a.append(_b(18.14, 6.84, 23.11, 0.5, 3.31, 1.44, "b0826b"))
	a.append(_b(22.54, 7.38, 21.46, 0.5, 2.09, 4.75, "93a8be"))
	a.append(_b(21.6, 7.96, 15.91, 2.88, 0.94, 0.5, "93a8be"))
	a.append(_b(33.84, 9.5, 15.91, 5.47, 1.73, 0.5, "c99b82"))
	a.append(_b(27.94, 2.95, 19.87, 0.5, 2.16, 3.31, "d6bf8f"))
	a.append(_b(27.94, 4.54, 17.14, 0.5, 3.02, 2.16, "d6bf8f"))
	a.append(_b(27.94, 2.95, 17.14, 0.5, 2.16, 2.16, "d6bf8f"))
	a.append(_b(28.51, 7.78, 19.37, 0.5, 1.73, 2.3, "d6bf8f"))
	a.append(_b(27.94, 5.4, 19.87, 0.5, 2.74, 3.31, "d6bf8f"))
	a.append(_b(-6.48, 3.02, -10.8, 0.5, 2.3, 1.3, "d6bf8f"))
	a.append(_b(-6.48, 3.02, -6.84, 0.5, 2.3, 3.17, "d6bf8f"))
	a.append(_b(-2.88, 7.49, -7.7, 0.5, 2.3, 1.73, "93a8be"))
	a.append(_b(-2.88, 4.9, -10.01, 0.5, 2.88, 2.88, "93a8be"))
	a.append(_b(-2.88, 4.9, -7.7, 0.5, 2.88, 1.73, "93a8be"))
	a.append(_b(-6.48, 4.18, -6.84, 0.5, 3.17, 3.17, "93a8be"))
	a.append(_b(-6.48, 4.97, -9.94, 0.5, 1.58, 3.02, "93a8be"))
	a.append(_b(-5.33, 3.82, -11.59, 2.02, 3.89, 0.5, "93a8be"))
	a.append(_b(-5.04, 7.2, -5.11, 2.59, 2.88, 0.5, "93a8be"))
	a.append(_b(-5.04, 4.97, -5.11, 2.59, 1.58, 0.5, "93a8be"))
	a.append(_b(29.45, 5.44, -0.79, 0.72, 3.67, 0.5, "d6bf8f"))
	a.append(_b(28.37, 4.64, -0.79, 1.44, 2.09, 0.5, "d6bf8f"))
	a.append(_b(28.37, 6.23, -0.79, 1.44, 2.09, 0.5, "d6bf8f"))
	a.append(_b(26.82, 6.48, -0.79, 1.66, 1.58, 0.5, "d6bf8f"))
	a.append(_b(29.23, 8.14, -3.67, 2.02, 3.6, 0.5, "d6bf8f"))
	a.append(_b(28.73, 8.6, -0.79, 2.16, 2.66, 0.5, "d6bf8f"))
	a.append(_b(24.34, 8.6, -0.79, 2.02, 2.66, 0.5, "d6bf8f"))
	a.append(_b(24.66, 5.44, -0.79, 2.66, 3.67, 0.5, "d6bf8f"))
	a.append(_b(31.46, 7.13, -3.67, 2.45, 5.62, 0.5, "d6bf8f"))
	a.append(_b(35.28, 6.19, -1.94, 4.9, 3.17, 0.5, "b0826b"))
	a.append(_b(32.83, 5.9, -2.74, 0.5, 8.06, 1.58, "d6bf8f"))
	a.append(_b(2.52, 2.95, 1.8, 2.74, 2.16, 0.5, "d6bf8f"))
	a.append(_b(5.26, 2.95, 1.8, 2.74, 2.16, 0.5, "d6bf8f"))
	a.append(_b(10.08, 3.46, 1.8, 0.72, 3.46, 0.5, "d6bf8f"))
	a.append(_b(11.92, 3.46, 1.8, 2.95, 3.46, 0.5, "d6bf8f"))
	a.append(_b(15.12, 5.26, -0.79, 3.17, 3.31, 0.5, "b0826b"))
	a.append(_b(20.02, 5.26, -0.79, 6.62, 3.31, 0.5, "b0826b"))
	a.append(_b(6.62, 7.99, 2.16, 0.5, 3.31, 0.72, "c99b82"))
	a.append(_b(6.26, 7.99, 2.52, 0.72, 3.31, 0.5, "c99b82"))
	a.append(_b(12.71, 7.16, 1.8, 1.37, 2.66, 0.5, "d6bf8f"))
	a.append(_b(7.67, 7.16, 1.8, 2.09, 2.66, 0.5, "d6bf8f"))
	a.append(_b(13.54, 7.16, 0.43, 0.5, 2.66, 2.45, "d6bf8f"))
	a.append(_b(22.21, 5.62, -8.86, 3.24, 4.32, 0.5, "b0826b"))
	a.append(_b(40.03, 8.21, 1.51, 0.5, 3.17, 2.88, "d6bf8f"))
	a.append(_b(39.46, 8.21, 0.07, 1.15, 3.17, 0.5, "d6bf8f"))
	a.append(_b(35.42, 8.21, 0.07, 5.18, 3.17, 0.5, "d6bf8f"))
	a.append(_b(32.26, 8.78, 3.82, 0.5, 2.02, 5.18, "d6bf8f"))
	a.append(_b(32.54, 8.78, 0.65, 0.5, 2.02, 1.15, "d6bf8f"))
	a.append(_b(32.26, 8.71, 9.58, 0.5, 1.87, 2.3, "d6bf8f"))
	a.append(_b(40.03, 4.25, 1.51, 0.5, 4.75, 2.88, "d6bf8f"))
	a.append(_b(35.14, 10.94, 8.42, 5.76, 2.3, 0.5, "d6bf8f"))
	a.append(_b(39.17, 10.94, 7.85, 2.3, 2.3, 0.5, "d6bf8f"))
	a.append(_b(40.32, 10.94, 5.11, 0.5, 2.3, 4.32, "d6bf8f"))
	a.append(_b(37.15, 10.94, 2.95, 6.34, 2.3, 0.5, "d6bf8f"))
	a.append(_b(33.12, 10.94, 4.68, 0.5, 2.3, 3.46, "d6bf8f"))
	a.append(_b(40.03, 4.46, 5.69, 0.5, 3.74, 3.17, "d6bf8f"))
	a.append(_b(40.03, 5.47, 9.85, 0.5, 4.03, 2.84, "d6bf8f"))
	a.append(_b(6.37, 7.56, -6.84, 1.8, 2.16, 0.5, "b0826b"))
	a.append(_b(6.16, 5.04, -6.84, 1.37, 2.88, 0.5, "b0826b"))
	a.append(_b(19.08, 5.26, -8.86, 3.02, 3.6, 0.5, "c99b82"))
	a.append(_b(24.05, 9.07, -6.26, 0.5, 2.59, 1.73, "c99b82"))
	a.append(_b(22.32, 9.07, -7.99, 3.46, 2.59, 0.5, "c99b82"))
	a.append(_b(41.54, 1.62, -3.38, 3.02, 0.5, 4.03, "cfc6b4"))
	a.append(_b(40.03, 3.24, -0.65, 0.5, 2.74, 1.44, "b0826b"))
	a.append(_b(40.03, 5.62, -0.65, 0.5, 2.02, 1.44, "b0826b"))
	a.append(_b(34.27, 3.24, -13.1, 0.5, 2.74, 3.6, "b0826b"))
	a.append(_b(34.27, 3.24, -8.42, 0.5, 2.74, 5.76, "b0826b"))
	a.append(_b(36.43, 1.62, -3.46, 7.2, 0.5, 4.18, "cfc6b4"))
	a.append(_b(37.8, 3.24, -5.4, 6.77, 2.74, 0.5, "b0826b"))
	a.append(_b(32.83, 5.54, -14.9, 5.18, 1.87, 0.5, "b0826b"))
	a.append(_b(32.26, 3.24, -14.9, 4.03, 2.74, 0.5, "b0826b"))
	a.append(_b(32.26, 1.62, -13.1, 4.03, 0.5, 3.6, "cfc6b4"))
	a.append(_b(32.26, 1.62, -4.25, 4.03, 0.5, 4.61, "cfc6b4"))
	a.append(_b(32.26, 1.62, -8.42, 4.03, 0.5, 5.76, "cfc6b4"))
	a.append(_b(30.24, 3.24, -5.11, 0.5, 2.74, 2.88, "b0826b"))
	a.append(_b(30.24, 5.47, -5.11, 0.5, 1.73, 2.88, "b0826b"))
	a.append(_b(29.09, 5.54, -13.1, 0.5, 1.87, 3.6, "b0826b"))
	a.append(_b(-9.25, 3.35, 20.95, 4.68, 0.5, 10.22, "cfc6b4"))
	a.append(_b(-21.24, 3.35, 20.95, 2.45, 0.5, 10.22, "cfc6b4"))
	a.append(_b(-5.18, 11.16, 4.68, 0.5, 3.89, 3.46, "d6bf8f"))
	a.append(_b(-4.75, 5.98, 26.28, 2.02, 4.75, 0.5, "b0826b"))
	a.append(_b(-2.74, 5.98, 26.14, 2.02, 4.75, 0.5, "b0826b"))
	a.append(_b(-0.58, 6.97, 17.78, 3.46, 1.4, 0.5, "d6bf8f"))
	a.append(_b(8.21, 7.58, 11.88, 0.5, 2.12, 1.44, "93a8be"))
	a.append(_b(7.56, 4.61, 19.44, 0.5, 1.15, 3.02, "d6bf8f"))
	a.append(_b(2.02, 10.15, 14.18, 3.46, 2.45, 0.5, "d6bf8f"))
	a.append(_b(10.51, 8.28, 22.39, 3.17, 0.72, 0.5, "d6bf8f"))
	a.append(_b(9.65, 5.87, 22.39, 4.9, 1.37, 0.5, "d6bf8f"))
	a.append(_b(18.72, 6.7, 10.44, 2.3, 1.58, 0.5, "93a8be"))
	a.append(_b(17.86, 7.34, 27, 0.5, 4.32, 2.88, "d6bf8f"))
	a.append(_b(17.57, 6.12, -9.86, 0.5, 5.04, 2.02, "b0826b"))
	a.append(_b(16.99, 8.82, 12.02, 0.5, 2.52, 3.17, "93a8be"))
	a.append(_b(19.37, 8.78, 10.44, 1.01, 2.59, 0.5, "93a8be"))
	a.append(_b(17.5, 8.82, 10.44, 1.01, 2.52, 0.5, "93a8be"))
	a.append(_b(20.2, 8.78, 10.6, 0.65, 2.59, 0.5, "93a8be"))
	a.append(_b(-12.96, 10.37, 31.82, 0.5, 2.88, 2.45, "93a8be"))
	a.append(_b(-6.91, 10.37, 30.53, 0.5, 2.88, 5.04, "93a8be"))
	a.append(_b(-9.29, 10.37, 28.01, 4.75, 2.88, 0.5, "93a8be"))
	a.append(_b(-12.31, 10.37, 29.3, 0.5, 2.88, 2.59, "93a8be"))
	a.append(_b(14.18, 6.77, -2.95, 0.5, 3.46, 4.32, "d6bf8f"))
	a.append(_b(31.97, 9.07, 13.03, 0.5, 2.59, 3.46, "c99b82"))
	a.append(_b(14.69, 7.63, 11.59, 4.61, 1.73, 0.5, "93a8be"))
	a.append(_b(40.97, 3.35, 10.84, 4.18, 0.5, 3.96, "cfc6b4"))
	a.append(_b(24.12, 2.49, 16.85, 2.16, 0.5, 5.76, "cfc6b4"))
	a.append(_b(18.43, 3.35, 0.43, 9.79, 0.5, 2.45, "cfc6b4"))
	a.append(_b(25.92, 3.35, 6.55, 5.18, 0.5, 14.69, "cfc6b4"))
	a.append(_b(41.54, 2.52, 5.26, 3.02, 0.5, 6.91, "cfc6b4"))
	a.append(_b(41.54, 1.62, 0.22, 3.02, 0.5, 3.17, "cfc6b4"))
	a.append(_b(-10.08, 2.49, -1.94, 1.15, 0.5, 6.34, "cfc6b4"))
	a.append(_b(-8.35, 3.35, 2.09, 4.61, 0.5, 1.73, "cfc6b4"))
	a.append(_b(-8.57, 1.62, -8.21, 4.18, 0.5, 6.19, "cfc6b4"))
	a.append(_b(-8.57, 1.62, -13.18, 6.48, 0.5, 3.74, "cfc6b4"))
	a.append(_b(0, 3.35, -9.14, 5.76, 0.5, 4.61, "cfc6b4"))
	a.append(_b(18.72, 6.05, -24.98, 0.5, 5.18, 4.03, "b0826b"))
	a.append(_b(19.58, 6.05, -22.97, 1.73, 5.18, 0.5, "b0826b"))
	a.append(_b(9.54, 7.38, -6.84, 4.54, 1.8, 0.5, "b0826b"))
	a.append(_b(24.05, 5.98, -13.75, 0.5, 5.04, 2.3, "b0826b"))
	a.append(_b(0, 5.47, -6.26, 0.5, 4.03, 1.15, "d6bf8f"))
	a.append(_b(-27.72, 6.01, 28.3, 2.16, 0.5, 4.03, "c9b184"))
	a.append(_b(-27.79, 4.93, 28.3, 0.5, 2.66, 4.03, "d6bf8f"))
	a.append(_b(-27.58, 4.93, 28.44, 0.5, 2.66, 3.74, "d6bf8f"))
	a.append(_b(43.49, 3.89, -38.59, 9.22, 6.05, 0.5, "b0826b"))
	a.append(_b(34.27, 3.6, -40.97, 9.22, 5.47, 0.5, "b0826b"))
	a.append(_b(25.63, 3.6, -38.66, 8.06, 5.47, 0.5, "b0826b"))
	a.append(_b(11.88, 9.79, -7.99, 0.5, 1.73, 5.76, "b0826b"))
	a.append(_b(14.69, 9.79, -5.18, 5.76, 1.73, 0.5, "b0826b"))
	a.append(_b(14.69, 9.79, -10.8, 5.76, 1.73, 0.5, "b0826b"))
	return a


func _map_train() -> Array:
	var a := []
	a.append(_b(0, -0.5, 0, 50, 1, 60, "9aa39c"))
	a.append(_b(0, 3.5, -30.5, 50, 7, 1, "8c9a92"))
	a.append(_b(0, 3.5, 30.5, 50, 7, 1, "8c9a92"))
	a.append(_b(-25.5, 3.5, 0, 1, 7, 60, "8c9a92"))
	a.append(_b(25.5, 3.5, 0, 1, 7, 60, "8c9a92"))
	# дорожки стрельбища
	for row in range(3):
		var z: float = -14.0 + row * 14.0
		for i in range(6):
			var x: float = -14.0 + i * 5.6
			a.append(_b(x, 1.2, z, 1.6, 2.4, 0.35, "c85a4a"))
			a.append(_b(x, 0.25, z + 1.4, 2.0, 0.5, 1.2, "7d8984"))
	# барьеры
	a.append(_b(0, 0.7, 24, 22, 1.4, 0.6, "6f7b79"))
	a.append(_b(-20, 0.55, 8, 0.7, 1.1, 16, "6f7b79"))
	a.append(_b(20, 0.55, 8, 0.7, 1.1, 16, "6f7b79"))
	# стол со складом
	a.append(_b(-21, 0.5, -24, 4, 1.0, 2, "8a6134"))
	return a


func _map_arena1v1() -> Array:
	var a := []
	a.append(_b(0, -0.5, 0, 28, 1, 28, "b9c2bb"))
	a.append(_b(0, 3.5, -13.5, 28, 7, 1, "a7b2aa"))
	a.append(_b(0, 3.5, 13.5, 28, 7, 1, "a7b2aa"))
	a.append(_b(-13.5, 3.5, 0, 1, 7, 28, "a7b2aa"))
	a.append(_b(13.5, 3.5, 0, 1, 7, 28, "a7b2aa"))
	a.append(_b(0, 0.8, 0, 4, 1.6, 4, "8c9a92"))
	a.append(_b(-8, 0.6, -6, 2, 1.2, 2, "8c9a92"))
	a.append(_b(8, 0.6, 6, 2, 1.2, 2, "8c9a92"))
	a.append(_b(-10, 1.1, 8, 1, 2.2, 6, "7d8984"))
	a.append(_b(10, 1.1, -8, 1, 2.2, 6, "7d8984"))
	return a


func _map_dust_night() -> Array:
	var a := _map_dust()
	var out := []
	for b in a:
		out.append([b[0], b[1], b[2], b[3], b[4], b[5], _night_color(str(b[6]))])
	return out


func _night_color(hex: String) -> String:
	var c := Color(hex)
	var n := c.darkened(0.55)
	return n.to_html(false)

func _map_arena() -> Array:
	var a := []
	a.append(_b(0, -0.5, 0, 64, 1, 64, "cfd6cd"))
	a.append(_b(0, 3.5, -30.5, 62, 7, 1, "cfd6cd"))
	a.append(_b(0, 3.5, 30.5, 62, 7, 1, "cfd6cd"))
	a.append(_b(-30.5, 3.5, 0, 1, 7, 62, "cfd6cd"))
	a.append(_b(30.5, 3.5, 0, 1, 7, 62, "cfd6cd"))
	a.append(_b(0, 0.3, 0, 14, 0.6, 14, "6f7b79"))
	a.append(_b(0, 0.8, 0, 8, 0.4, 8, "cfd6cd"))
	a.append(_b(0, 1.3, 0, 3, 0.6, 3, "6f7b79"))
	a.append(_b(-18, 1.1, 0, 1, 2.2, 14, "6f7b79"))
	a.append(_b(18, 1.1, 0, 1, 2.2, 14, "6f7b79"))
	a.append(_b(0, 1.1, -18, 14, 2.2, 1, "6f7b79"))
	a.append(_b(0, 1.1, 18, 14, 2.2, 1, "6f7b79"))
	a.append(_b(-22, 2.4, 22, 1.6, 4.8, 1.6, "cfd6cd"))
	a.append(_b(22, 2.4, 22, 1.6, 4.8, 1.6, "cfd6cd"))
	a.append(_b(-22, 2.4, -22, 1.6, 4.8, 1.6, "cfd6cd"))
	a.append(_b(22, 2.4, -22, 1.6, 4.8, 1.6, "cfd6cd"))
	a.append(_b(-12, 0.8, 12, 1.6, 1.6, 1.6, "6f7b79"))
	a.append(_b(12, 0.8, -12, 1.6, 1.6, 1.6, "6f7b79"))
	a.append(_b(-12, 0.8, -12, 1.6, 1.6, 1.6, "cfd6cd"))
	a.append(_b(12, 0.8, 12, 1.6, 1.6, 1.6, "cfd6cd"))
	a.append(_b(-8, 0.55, 22, 6, 1.1, 0.7, "6f7b79"))
	a.append(_b(8, 0.55, -22, 6, 1.1, 0.7, "6f7b79"))
	return a


func _map_maze() -> Array:
	var a := []
	a.append(_b(0, -0.5, 0, 64, 1, 64, "6d7c72"))
	a.append(_b(0, 3.5, -30.5, 62, 7, 1, "6d7c72"))
	a.append(_b(0, 3.5, 30.5, 62, 7, 1, "6d7c72"))
	a.append(_b(-30.5, 3.5, 0, 1, 7, 62, "6d7c72"))
	a.append(_b(30.5, 3.5, 0, 1, 7, 62, "6d7c72"))
	a.append(_b(-14, 1.75, -16, 16, 3.5, 1, "6d7c72"))
	a.append(_b(14, 1.75, -16, 16, 3.5, 1, "6d7c72"))
	a.append(_b(-14, 1.75, -4, 16, 3.5, 1, "6d7c72"))
	a.append(_b(14, 1.75, -4, 16, 3.5, 1, "6d7c72"))
	a.append(_b(-14, 1.75, 8, 16, 3.5, 1, "6d7c72"))
	a.append(_b(14, 1.75, 8, 16, 3.5, 1, "6d7c72"))
	a.append(_b(0, 1.75, 16, 1, 3.5, 8, "6d7c72"))
	a.append(_b(-8, 1.75, -24, 1, 3.5, 10, "6d7c72"))
	a.append(_b(8, 1.75, -24, 1, 3.5, 10, "6d7c72"))
	a.append(_b(-24, 1.75, 20, 1, 3.5, 10, "6d7c72"))
	a.append(_b(24, 1.75, 20, 1, 3.5, 10, "6d7c72"))
	a.append(_b(-20, 0.8, 2, 1.6, 1.6, 1.6, "71502b"))
	a.append(_b(20, 0.8, 2, 1.6, 1.6, 1.6, "71502b"))
	a.append(_b(0, 0.8, -8, 1.6, 1.6, 1.6, "8a6134"))
	a.append(_b(-6, 0.55, 24, 5, 1.1, 0.7, "6f7b79"))
	a.append(_b(6, 0.55, 24, 5, 1.1, 0.7, "6f7b79"))
	return a


func _map_inferno() -> Array:
	var a := []
	a.append(_b(0, -0.5, 0, 60, 1, 60, "b9a98b"))
	a.append(_b(0, 3.5, -30.5, 60, 7, 1, "d6bf8f"))
	a.append(_b(0, 3.5, 30.5, 60, 7, 1, "d6bf8f"))
	a.append(_b(-30.5, 3.5, 0, 1, 7, 60, "d6bf8f"))
	a.append(_b(30.5, 3.5, 0, 1, 7, 60, "d6bf8f"))
	a.append(_b(-8, 2.2, 0, 1, 4.4, 26, "c99b82"))
	a.append(_b(10, 2.2, -6, 1, 4.4, 30, "c99b82"))
	a.append(_b(0, 0.8, 8, 3, 1.6, 3, "8f6f48"))
	a.append(_b(-18, 0.8, -14, 3, 1.6, 3, "9a7b52"))
	a.append(_b(20, 0.8, 18, 2.4, 1.6, 2.4, "8f6f48"))
	a.append(_b(-20, 1.5, 16, 5, 3, 1, "d6bf8f"))
	return a


func _map_overpass() -> Array:
	var a := []
	a.append(_b(0, -0.5, 0, 64, 1, 64, "aeb6b2"))
	a.append(_b(0, 3.5, -30.5, 64, 7, 1, "b8b3a6"))
	a.append(_b(0, 3.5, 30.5, 64, 7, 1, "b8b3a6"))
	a.append(_b(-30.5, 3.5, 0, 1, 7, 64, "b8b3a6"))
	a.append(_b(30.5, 3.5, 0, 1, 7, 64, "b8b3a6"))
	a.append(_b(0, 0.5, 0, 18, 1.0, 18, "8f989e"))
	a.append(_b(0, 1.2, 0, 10, 2.4, 10, "c9c3b4"))
	a.append(_b(-16, 1.2, -10, 6, 2.4, 1, "8f989e"))
	a.append(_b(16, 1.2, 10, 6, 2.4, 1, "8f989e"))
	a.append(_b(-20, 0.8, 18, 3, 1.6, 3, "8f989e"))
	a.append(_b(20, 0.8, -18, 3, 1.6, 3, "8f989e"))
	return a


func _map_vertigo() -> Array:
	var a := []
	a.append(_b(0, -0.5, 0, 50, 1, 50, "c9c3b4"))
	a.append(_b(0, 3.5, -25.5, 50, 7, 1, "cfc6b4"))
	a.append(_b(0, 3.5, 25.5, 50, 7, 1, "cfc6b4"))
	a.append(_b(-25.5, 3.5, 0, 1, 7, 50, "cfc6b4"))
	a.append(_b(25.5, 3.5, 0, 1, 7, 50, "cfc6b4"))
	a.append(_b(0, 1.5, 0, 10, 3, 10, "b8b3a6"))
	a.append(_b(-12, 0.8, -8, 3, 1.6, 3, "cfc6b4"))
	a.append(_b(12, 0.8, 8, 3, 1.6, 3, "cfc6b4"))
	a.append(_b(-15, 0.8, 12, 1, 1.6, 8, "8f989e"))
	a.append(_b(15, 0.8, -12, 1, 1.6, 8, "8f989e"))
	return a


func _map_nuke() -> Array:
	var a := []
	a.append(_b(0, -0.5, 0, 64, 1, 64, "99875b"))
	a.append(_b(0, 5, -30.5, 62, 10, 1, "c2ae7d"))
	a.append(_b(0, 5, 30.5, 62, 10, 1, "c2ae7d"))
	a.append(_b(-30.5, 5, 0, 1, 10, 62, "c2ae7d"))
	a.append(_b(30.5, 5, -11.5, 1, 10, 39, "c2ae7d"))
	a.append(_b(30.5, 5, 23.5, 1, 10, 15, "c2ae7d"))
	a.append(_b(-12, 3, -18, 1, 6, 22, "cfd6cd"))
	a.append(_b(12, 3, -18, 1, 6, 22, "cfd6cd"))
	a.append(_b(0, 3, -29, 24, 6, 1, "cfd6cd"))
	a.append(_b(-8, 3, -7, 8, 6, 1, "cfd6cd"))
	a.append(_b(8, 3, -7, 8, 6, 1, "cfd6cd"))
	a.append(_b(0, 6.5, -18, 24, 1, 22, "cfd6cd"))
	a.append(_b(18, 0.6, 10, 12, 1.2, 10, "6f7b79"))
	a.append(_b(18, 0.2, 16.3, 6, 0.4, 1.2, "6f7b79"))
	a.append(_b(18, 0.4, 15.3, 6, 0.8, 1.0, "6f7b79"))
	a.append(_b(0, 0.8, -14, 2, 1.6, 2, "8a6134"))
	a.append(_b(-2.6, 0.8, -14, 1.4, 1.6, 1.4, "71502b"))
	a.append(_b(2.6, 0.8, -14, 1.4, 1.6, 1.4, "71502b"))
	a.append(_b(-22, 4, -20, 5, 8, 5, "6f7b79"))
	a.append(_b(22, 4, -20, 5, 8, 5, "6f7b79"))
	a.append(_b(26, 0.6, 6, 3, 1.2, 14, "6f7b79"))
	a.append(_b(23, 0.3, 6, 2, 0.6, 2, "6f7b79"))
	a.append(_b(-18, 0.6, 6, 8, 1.2, 1, "a59266"))
	a.append(_b(8, 0.6, 6, 8, 1.2, 1, "a59266"))
	a.append(_b(-6, 0.8, 20, 1.6, 1.6, 1.6, "8a6134"))
	a.append(_b(6, 0.8, 20, 1.6, 1.6, 1.6, "71502b"))

	# === новая часть карты: проход в восточной стене ===
	# восточная стена (x=30.5) снимается в пролёте z=8..16 — это вход
	a.append(_b(30.5, 5, -22, 1, 10, 17, "c2ae7d"))
	a.append(_b(30.5, 5, 23.5, 1, 10, 15, "c2ae7d"))
	# проём оформлен аркой
	a.append(_b(30.5, 10, 12, 1.6, 1, 9, "cfd6cd"))
	# порог в проёме убран, мост только под стыком, чтобы не перекрывать проход
	a.append(_b(31.6, -0.5, 12, 6.2, 1, 8.4, "8a7f5e"))

	# новый зал за стеной
	var nx := 33.5
	a.append(_b(nx + 15, -0.5, 12, 30, 1, 34, "8a7f5e"))
	a.append(_b(nx + 15, 5, -5, 30, 10, 1, "bfae84"))
	a.append(_b(nx + 15, 5, 29, 30, 10, 1, "bfae84"))
	a.append(_b(nx + 30, 5, 12, 1, 10, 34, "bfae84"))

	# внутренние перегородки зала — коридор в обход
	a.append(_b(nx + 5, 3, 6, 1, 6, 14, "cfd6cd"))
	a.append(_b(nx + 5, 3, 22, 1, 6, 12, "cfd6cd"))
	a.append(_b(nx + 17, 4, 12, 1, 8, 10, "cfd6cd"))

	# ящики и укрытия
	a.append(_b(nx + 11, 0.7, 2, 2, 1.4, 2, "8a6134"))
	a.append(_b(nx + 11, 0.7, 16, 2.2, 1.4, 2, "71502b"))
	a.append(_b(nx + 24, 0.6, 4, 3, 1.2, 3, "6f7b79"))
	a.append(_b(nx + 24, 0.9, 20, 2.4, 1.8, 2.4, "6f7b79"))
	a.append(_b(nx + 20, 0.5, 26, 5, 1, 2, "a59266"))
	# подъём по ступеням к площадке
	a.append(_b(nx + 26, 0.5, 26, 4, 1, 4, "99875b"))
	a.append(_b(nx + 26, 1.4, 26, 3, 1, 3, "99875b"))
	return a


func _spawn_points(name: String) -> Array:
	if MAPS.has(name) and FileAccess.file_exists(_asset_path("maps", name + ".txt")):
		var pts := _read_spawn_points_from_file(name)
		if pts.size() > 0:
			return pts
	match name:
		"dust": return [Vector3(-8.06, 5.76, -32.83), Vector3(-8.06, 5.76, -34.56), Vector3(-8.06, 5.98, -36.29), Vector3(-6.34, 5.98, -36.29), Vector3(-6.34, 5.76, -34.56), Vector3(-6.34, 5.76, -32.83), Vector3(-4.61, 5.98, -36.29), Vector3(-4.61, 5.76, -34.56)]
		"arena": return [Vector3(-22, 0, 18), Vector3(22, 0, 18), Vector3(-22, 0, -18), Vector3(22, 0, -18), Vector3(0, 0, -24)]
		"maze": return [Vector3(-20, 0, 26), Vector3(20, 0, 26), Vector3(-20, 0, -26), Vector3(20, 0, -26), Vector3(0, 0, -27)]
		"nuke": return [Vector3(-20, 0, 18), Vector3(20, 0, 18), Vector3(-20, 0, -26), Vector3(20, 0, -26), Vector3(0, 0, -24)]
		"mirage": return [Vector3(-11.52, 1.87, -19.22), Vector3(-15.12, 1.48, -16.27), Vector3(-15.05, 1.48, -19.44), Vector3(-11.52, 1.87, -16.06), Vector3(-13.79, 1.48, -16.34), Vector3(-13.79, 1.48, -19.22), Vector3(-14.78, 1.48, -17.82), Vector3(-8.93, 1.87, -20.95), Vector3(-8.32, 1.87, -14.83), Vector3(-8.5, 1.87, -17.64), Vector3(-12.49, 1.73, -17.78), Vector3(-7.49, 1.87, -16.2), Vector3(-10.51, 1.87, -17.78), Vector3(-9.36, 1.87, -16.06), Vector3(-9.36, 1.87, -19.22), Vector3(-7.49, 1.87, -19.08)]
		"train": return [Vector3(-24, 0, 14), Vector3(18, 0, -18), Vector3(-16, 0, -24), Vector3(20, 0, 16), Vector3(0, 0, -26)]
		"arena1v1": return [Vector3(-10, 0, 10), Vector3(10, 0, 10), Vector3(-10, 0, -10), Vector3(10, 0, -10), Vector3(0, 0, -11)]
		"dust_night": return [Vector3(-8.06, 2.88, -32.83), Vector3(-8.06, 2.88, -34.56), Vector3(-8.06, 2.88, -36.29), Vector3(-6.34, 2.88, -36.29), Vector3(-6.34, 2.88, -34.56), Vector3(-6.34, 2.88, -32.83), Vector3(-4.61, 2.88, -36.29), Vector3(-4.61, 2.88, -34.56)]
		"inferno": return [Vector3(-20, 0, -20), Vector3(20, 0, -20), Vector3(-20, 0, 20), Vector3(20, 0, 20), Vector3(0, 0, -24)]
		"overpass": return [Vector3(-22, 0, -22), Vector3(22, 0, -22), Vector3(-22, 0, 22), Vector3(22, 0, 22), Vector3(0, 0, -26)]
		"vertigo": return [Vector3(-16, 0, -16), Vector3(16, 0, -16), Vector3(-16, 0, 16), Vector3(16, 0, 16), Vector3(0, 0, -22)]
	return []


func _read_spawn_points_from_file(name: String) -> Array:
	var path := _asset_path("maps", name + ".txt")
	if not FileAccess.file_exists(path):
		return []
	var fh := FileAccess.open(path, FileAccess.READ)
	if fh == null:
		return []
	var pts: Array = []
	while not fh.eof_reached():
		var ln := fh.get_line().strip_edges()
		if ln.begins_with("# bot") or ln.begins_with("#bot"):
			var sp := ln.replace("#", "").strip_edges().split(" ")
			var sp2: Array = []
			for s in sp:
				if s != "":
					sp2.append(s)
			if sp2.size() >= 4:
				pts.append(Vector3(float(str(sp2[1])), float(str(sp2[2])), float(str(sp2[3]))))
	fh.close()
	return pts


func _player_spawn(name: String) -> Vector3:
	if MAPS.has(name) and FileAccess.file_exists(_asset_path("maps", name + ".txt")):
		var s := _read_spawn_from_file(name)
		if s != Vector3.ZERO or _file_has_player_spawn(name):
			return s
	if map_spawns.has(name):
		return map_spawns[name]
	match name:
		"dust": return Vector3(14.98, 1.65, 24.19)
		"arena": return Vector3(0, 0, 24)
		"maze": return Vector3(0, 0, 26)
		"nuke": return Vector3(0, 0, 22)
		"mirage": return Vector3(45.22, 3.6, 10.87)
		"train": return Vector3(0, 0, 28)
		"arena1v1": return Vector3(0, 0, 11)
		"dust_night": return Vector3(0, 0, 22)
		"inferno": return Vector3(0, 0, 25)
		"overpass": return Vector3(0, 0, 28)
		"vertigo": return Vector3(0, 0, 20)
	return Vector3(0, 0, 22)



func _select_team(team: String) -> void:
	if team != "t" and team != "ct":
		return
	state["team"] = team
	_update_team_buttons()
	if state["mode"] == "playing":
		has_bomb = team == "t" and state["game_mode"] == "buy"
		if bomb != null and is_instance_valid(bomb.get("node")):
			bomb["node"].queue_free()
		bomb = null
		player.global_position = _spawn_for_team(state["map"], team) + Vector3(0, 0.05, 0)
		player.velocity = Vector3.ZERO
		_show_hint("сторона: " + ("T — атака" if team == "t" else "CT — оборона"))
	_log("сторона: %s" % ("T" if team == "t" else "CT"), "8ff2a4")


func _update_team_buttons() -> void:
	var is_t: bool = str(state["team"]) == "t"
	for b in [btn_team_t, btn_pause_team_t]:
		if b != null and is_instance_valid(b):
			b.modulate = Color("ffd479") if is_t else Color(0.75, 0.78, 0.8)
	for b in [btn_team_ct, btn_pause_team_ct]:
		if b != null and is_instance_valid(b):
			b.modulate = Color("7fb2ff") if not is_t else Color(0.75, 0.78, 0.8)


func _ct_spawn(name: String) -> Vector3:
	match name:
		"dust": return Vector3(14.98, 1.65, 24.19)
		"arena": return Vector3(0, 0, -24)
		"maze": return Vector3(0, 0, -26)
		"nuke": return Vector3(0, 0, -22)
		"mirage": return Vector3(-11.52, 1.87, -19.22)
		"train": return Vector3(0, 0, -28)
		"arena1v1": return Vector3(0, 0, -11)
		"dust_night": return Vector3(0, 0, -22)
		"inferno": return Vector3(0, 0, -25)
		"overpass": return Vector3(0, 0, -28)
		"vertigo": return Vector3(0, 0, -20)
	return Vector3(0, 0, -22)


func _spawn_for_team(name: String, team: String) -> Vector3:
	if team == "ct":
		var c := _read_team_spawn_from_file(name, "ctspawn")
		if c != Vector3.ZERO:
			return c
		return _ct_spawn(name)
	var t := _read_team_spawn_from_file(name, "tspawn")
	if t != Vector3.ZERO:
		return t
	return _player_spawn(name)


func _read_team_spawn_from_file(name: String, tag: String) -> Vector3:
	var path := _asset_path("maps", name + ".txt")
	if not FileAccess.file_exists(path):
		return Vector3.ZERO
	var fh := FileAccess.open(path, FileAccess.READ)
	if fh == null:
		return Vector3.ZERO
	var pos := Vector3.ZERO
	while not fh.eof_reached():
		var ln := fh.get_line().strip_edges().to_lower()
		if ln.begins_with("# " + tag) or ln.begins_with("#" + tag):
			var sp := ln.replace("#", "").strip_edges().split(" ", false)
			if sp.size() >= 4:
				pos = Vector3(float(sp[1]), float(sp[2]), float(sp[3]))
			break
	fh.close()
	return pos

func _read_spawn_from_file(name: String) -> Vector3:
	var path := _asset_path("maps", name + ".txt")
	if not FileAccess.file_exists(path):
		return Vector3.ZERO
	var fh := FileAccess.open(path, FileAccess.READ)
	if fh == null:
		return Vector3.ZERO
	var spawn_pos := Vector3.ZERO
	while not fh.eof_reached():
		var ln := fh.get_line().strip_edges()
		if ln.to_lower().begins_with("# spawn") or ln.to_lower().begins_with("#spawn"):
			var sp := ln.replace("#", "").strip_edges().split(" ", false)
			if sp.size() >= 4:
				spawn_pos = Vector3(float(sp[1]), float(sp[2]), float(sp[3]))
			break
	fh.close()
	return spawn_pos


func _read_bomb_zones(name: String) -> Array:
	var zones: Array = []
	if name == "mirage":
		return [Vector3(12.53, -22.68, 3.17), Vector3(-16.42, 20.95, 3.31)]
	var path := _asset_path("maps", name + ".txt")
	if not FileAccess.file_exists(path):
		return zones
	var fh := FileAccess.open(path, FileAccess.READ)
	if fh == null:
		return zones
	while not fh.eof_reached():
		var ln := fh.get_line().strip_edges()
		if ln.to_lower().begins_with("# bombzone") or ln.to_lower().begins_with("#bombzone"):
			var sp := ln.replace("#", "").strip_edges().split(" ", false)
			if sp.size() >= 4:
				zones.append(Vector3(float(sp[1]), float(sp[2]), float(sp[3])))
	fh.close()
	return zones


func _in_plant_zone(pos: Vector3) -> bool:
	if bomb_zones.is_empty():
		return true
	for z in bomb_zones:
		if Vector2(pos.x - z.x, pos.z - z.y).length() <= z.z:
			return true
	return false

func _file_has_player_spawn(name: String) -> bool:
	var path := _asset_path("maps", name + ".txt")
	if not FileAccess.file_exists(path):
		return false
	var fh := FileAccess.open(path, FileAccess.READ)
	if fh == null:
		return false
	while not fh.eof_reached():
		var ln := fh.get_line().strip_edges()
		if ln.to_lower().begins_with("# spawn") or ln.to_lower().begins_with("#spawn"):
			fh.close()
			return true
	fh.close()
	return false


func load_map(name: String) -> void:
	if not MAPS.has(name):
		name = "dust"
	state["map"] = name
	for c in level_root.get_children():
		if c != level_body:
			c.queue_free()
	for c in level_body.get_children():
		c.queue_free()
	for b in bots:
		if is_instance_valid(b.node):
			b.node.queue_free()
	bots.clear()
	for a in ally_bots:
		if is_instance_valid(a.get("node")):
			a["node"].queue_free()
	ally_bots.clear()
	for e in enemies:
		if is_instance_valid(e.node):
			e.node.queue_free()
	enemies.clear()
	for p in props:
		if is_instance_valid(p.node):
			p.node.queue_free()
	props.clear()
	for p in pickups:
		if is_instance_valid(p.node):
			p.node.queue_free()
	pickups.clear()
	portals.clear()
	bomb = null
	carried = null
	minimap_blocks.clear()
	hostage_node = null
	hostage_progress = 0.0
	for b in _map_boxes(name):
		add_box(b[0], b[1], b[2], b[3], b[4], b[5], b[6])
		minimap_blocks.append([float(b[0]), float(b[2]), float(b[3]), float(b[5]), str(b[6])])
	minimap_zones = _map_zone_labels(name)
	if bool(state.get("hostage_mode", false)):
		_spawn_hostage(name)
	player.global_position = _player_spawn(name) + Vector3(0, 0.05, 0)
	player.rotation = Vector3.ZERO
	yaw = 0.0
	pitch = -0.02
	cam.rotation.x = pitch
	player.velocity = Vector3.ZERO
	state["hint"] = ""
	bomb_zones = _read_bomb_zones(name)
	_spawn_stash()
	if state["mode"] == "playing" and state["game_mode"] != "free" and net_mode == "off":
		var cap: int = int(state.get("bot_count", 5))
		if bool(state.get("duel", false)) and cap > 0:
			spawn_bot(_duel_bot_spawn(name), "ЧИПС-1")
		else:
			for sp in _spawn_points(name):
				if bots.size() >= cap:
					break
				spawn_bot(sp, "ЧИПС-%d" % (bots.size() + 1))
		_spawn_allies(name)


func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.collision_layer = 2
	player.collision_mask = 1 | 4 | 8
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.36
	cap.height = 1.75
	cs.shape = cap
	cs.position.y = 0.9
	player.add_child(cs)
	player.position = Vector3(0, 0.05, 22)
	add_child(player)
	cam = Camera3D.new()
	cam.position = Vector3(0, EYE, 0)
	cam.fov = 75.0
	cam.near = 0.03
	cam.current = true
	player.add_child(cam)
	vm = Node3D.new()
	vm.position = Vector3(0.26, -0.26, -0.55)
	cam.add_child(vm)
	_build_player_model()
	var shadow := MeshInstance3D.new()
	var sq := QuadMesh.new()
	sq.size = Vector2(0.9, 0.9)
	shadow.mesh = sq
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0, 0, 0, 0.35)
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow.material_override = sm
	shadow.rotation_degrees.x = -90.0
	shadow.position = Vector3(0, 0.03, 0)
	player.add_child(shadow)


func _add_player_part(pos: Vector3, size: Vector3, hex: String) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.position = pos
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(hex)
	mi.material_override = m
	mi.layers = 2
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	player.add_child(mi)


func _add_player_sphere(pos: Vector3, radius: float, hex: String) -> void:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = radius
	sm.height = radius * 2.0
	mi.mesh = sm
	mi.position = pos
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(hex)
	mi.material_override = m
	mi.layers = 2
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	player.add_child(mi)


func _build_player_model() -> void:
	_add_player_part(Vector3(-0.13, 0.36, 0), Vector3(0.18, 0.72, 0.22), "3a4a35")
	_add_player_part(Vector3(0.13, 0.36, 0), Vector3(0.18, 0.72, 0.22), "3a4a35")
	_add_player_part(Vector3(0, 1.02, 0), Vector3(0.52, 0.66, 0.34), "5f7a4b")
	_add_player_sphere(Vector3(0, 1.56, 0), 0.19, "d2a06a")
	_add_player_part(Vector3(-0.34, 1.02, 0), Vector3(0.14, 0.5, 0.16), "527044")
	_add_player_part(Vector3(0.34, 1.02, 0), Vector3(0.14, 0.5, 0.16), "527044")
	_add_player_part(Vector3(0.16, 1.12, -0.36), Vector3(0.08, 0.1, 0.52), "33373d")
	cam.cull_mask = 0xFFFFF ^ 2


func set_third_person(v: bool) -> void:
	third_person = v
	vm.visible = not v
	cam.cull_mask = 0xFFFFF if v else (0xFFFFF ^ 2)
	if v:
		if cam.get_parent() == player:
			player.remove_child(cam)
			add_child(cam)
		cam.top_level = true
	else:
		if cam.get_parent() != player:
			remove_child(cam)
			player.add_child(cam)
		cam.top_level = false
		cam.transform = Transform3D.IDENTITY
	_log("thirdperson = " + ("1" if v else "0"), "8ff2a4")


func _update_camera() -> void:
	if killcam_t > 0.0:
		var eye: Vector3 = player.global_position + Vector3(0, 1.8, 0)
		var dir: Vector3 = killcam_look - eye
		if dir.length() > 0.5:
			cam.global_position = eye - dir.normalized() * 2.2
			cam.look_at(killcam_look + Vector3(0, 1.0, 0), Vector3.UP)
		return
	if not third_person:
		tp_init = false
		var reload_tilt := 0.0
		if reload_t > 0:
			reload_tilt = sin((1.0 - reload_t / weapons[weapon]["reload"]) * PI) * 0.12
		cam.position = Vector3(0, 1.62 if not crouch else 1.1, 0)
		cam.rotation = Vector3(clamp(pitch + recoil_p + reload_tilt, -1.5, 1.5), recoil_y, 0)
		return
	var cp := cos(pitch)
	var view_dir := Vector3(-sin(yaw) * cp, sin(pitch), -cos(yaw) * cp)
	var head := player.global_position + Vector3(0, 1.6 if not crouch else 1.1, 0)
	var desired := head - view_dir * tp_dist + Vector3(0, 0.25, 0)
	var q := PhysicsRayQueryParameters3D.create(head, desired, 1, [player.get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if hit:
		desired = hit["position"] + hit["normal"] * 0.25
	if not tp_init or tp_pos.distance_to(desired) > 12.0:
		tp_pos = desired
		tp_init = true
	else:
		tp_pos = tp_pos.lerp(desired, 0.45)
	cam.global_position = tp_pos
	cam.look_at(head + view_dir * 10.0, Vector3.UP)


func tp_zoom(step: float) -> void:
	tp_dist = clampf(tp_dist + step, 1.4, 7.0)


func _hud_label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


func _build_ui() -> void:
	ui_layer = CanvasLayer.new()
	add_child(ui_layer)
	fade_layer = CanvasLayer.new()
	fade_layer.layer = 20
	add_child(fade_layer)
	fade_rect = ColorRect.new()
	fade_rect.color = Color(0, 0, 0, 0)
	fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_layer.add_child(fade_rect)
	hud = Control.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(hud)

	lbl_hp = _hud_label("", 30, Color("eef3f6"))
	lbl_hp.position = Vector2(28, 620)
	hud.add_child(lbl_hp)
	lbl_p2hp = _hud_label("", 26, Color("ffd479"))
	lbl_p2hp.position = Vector2(1040, 620)
	lbl_p2hp.visible = false
	hud.add_child(lbl_p2hp)
	cross2 = _hud_label("+", 22, Color("ffd479"))
	cross2.position = Vector2(952, 350)
	cross2.visible = false
	hud.add_child(cross2)
	lbl_ammo = _hud_label("", 30, Color("eef3f6"))
	lbl_ammo.position = Vector2(1150, 620)
	lbl_ammo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hud.add_child(lbl_ammo)
	lbl_money = _hud_label("", 18, Color("8ff2a4"))
	lbl_money.position = Vector2(1020, 652)
	lbl_money.size = Vector2(236, 30)
	lbl_money.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lbl_money.visible = false
	hud.add_child(lbl_money)
	lbl_wname = _hud_label("", 13, Color("96a2a8"))
	lbl_wname.position = Vector2(1080, 600)
	hud.add_child(lbl_wname)
	var top_panel := Panel.new()
	top_panel.position = Vector2(490, 10)
	top_panel.size = Vector2(300, 46)
	top_panel.add_theme_stylebox_override("panel", _cs_flat(Color(0.05, 0.06, 0.07, 0.82), Color("2c3438")))
	hud.add_child(top_panel)
	lbl_map = _hud_label("", 11, Color("e08c2e"))
	lbl_map.position = Vector2(10, 4)
	lbl_map.size = Vector2(280, 16)
	lbl_map.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top_panel.add_child(lbl_map)
	lbl_kills = _hud_label("", 15, Color("eef3f6"))
	lbl_kills.position = Vector2(10, 20)
	lbl_kills.size = Vector2(280, 22)
	lbl_kills.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top_panel.add_child(lbl_kills)
	lbl_speedo = _hud_label("", 14, Color("8ff2a4"))
	lbl_speedo.position = Vector2(1000, 18)
	hud.add_child(lbl_speedo)
	lbl_fps = _hud_label("", 12, Color("7f8b91"))
	lbl_fps.position = Vector2(1150, 18)
	hud.add_child(lbl_fps)

	var mm_panel := Panel.new()
	mm_panel.position = Vector2(1132, 44)
	mm_panel.size = Vector2(136, 136)
	mm_panel.add_theme_stylebox_override("panel", _cs_flat(Color(0.04, 0.05, 0.05, 0.78), Color("2c3438")))
	hud.add_child(mm_panel)
	minimap = Control.new()
	minimap.position = Vector2(4, 4)
	minimap.size = Vector2(128, 128)
	minimap.clip_contents = true
	minimap.draw.connect(_draw_minimap)
	mm_panel.add_child(minimap)
	lbl_hint = _hud_label("", 14, Color("ffd479"))
	lbl_hint.position = Vector2(560, 420)
	hud.add_child(lbl_hint)
	lbl_feed = _hud_label("", 13, Color("d6dde2"))
	lbl_feed.position = Vector2(1016, 30)
	lbl_feed.size = Vector2(240, 190)
	lbl_feed.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lbl_feed.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_feed.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	lbl_feed.add_theme_constant_override("shadow_offset_x", 1)
	lbl_feed.add_theme_constant_override("shadow_offset_y", 1)
	lbl_feed.visible = false
	hud.add_child(lbl_feed)
	lbl_killfeed = _hud_label("", 14, Color("eef3f6"))
	lbl_killfeed.position = Vector2(430, 22)
	lbl_killfeed.size = Vector2(420, 110)
	lbl_killfeed.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_killfeed.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_killfeed.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	lbl_killfeed.add_theme_constant_override("shadow_offset_x", 1)
	lbl_killfeed.add_theme_constant_override("shadow_offset_y", 1)
	lbl_killfeed.visible = false
	hud.add_child(lbl_killfeed)
	death_bg = ColorRect.new()
	death_bg.color = Color(0.35, 0.02, 0.02, 0.0)
	death_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	death_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	death_bg.visible = false
	hud.add_child(death_bg)
	death_panel = Panel.new()
	death_panel.position = Vector2(390, 190)
	death_panel.size = Vector2(500, 150)
	death_panel.add_theme_stylebox_override("panel", _cs_flat(Color(0.06, 0.02, 0.02, 0.9), Color("7a2020")))
	death_panel.visible = false
	hud.add_child(death_panel)
	death_label = _hud_label("", 26, Color("ff6a56"))
	death_label.position = Vector2(20, 16)
	death_label.size = Vector2(460, 120)
	death_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	death_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	death_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	death_panel.add_child(death_label)
	hit_label = _hud_label("×", 26, Color("ff4a3a"))
	hit_label.position = Vector2(642, 340)
	hit_label.visible = false
	hud.add_child(hit_label)

	var hp_panel := Panel.new()
	hp_panel.position = Vector2(20, 610)
	hp_panel.size = Vector2(200, 62)
	hp_panel.add_theme_stylebox_override("panel", _cs_flat(Color(0.05, 0.06, 0.07, 0.82), Color("2c3438")))
	hud.add_child(hp_panel)
	var hp_txt := _hud_label("HP", 12, Color("e08c2e"))
	hp_txt.position = Vector2(12, 6)
	hp_panel.add_child(hp_txt)
	lbl_hp.reparent(hp_panel)
	lbl_hp.position = Vector2(12, 22)

	var am_panel := Panel.new()
	am_panel.position = Vector2(1060, 610)
	am_panel.size = Vector2(200, 62)
	am_panel.add_theme_stylebox_override("panel", _cs_flat(Color(0.05, 0.06, 0.07, 0.82), Color("2c3438")))
	hud.add_child(am_panel)
	var am_txt := _hud_label("AMMO", 12, Color("e08c2e"))
	am_txt.position = Vector2(12, 6)
	am_panel.add_child(am_txt)
	lbl_ammo.reparent(am_panel)
	lbl_ammo.position = Vector2(60, 22)
	lbl_ammo.size = Vector2(130, 34)
	lbl_wname.reparent(am_panel)
	lbl_wname.position = Vector2(60, 6)
	lbl_wname.size = Vector2(130, 20)
	lbl_wname.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	cross = Control.new()
	cross.position = Vector2(632, 352)
	hud.add_child(cross)
	scope = Control.new()
	scope.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scope.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scope.visible = false
	hud.add_child(scope)
	for i in range(4):
		var bar := ColorRect.new()
		bar.color = Color(0.02, 0.02, 0.02, 1.0)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		scope.add_child(bar)
		scope_bars.append(bar)
	for axis in range(2):
		var ln := ColorRect.new()
		ln.color = Color("1a1a1a")
		ln.mouse_filter = Control.MOUSE_FILTER_IGNORE
		scope.add_child(ln)
		scope_cross.append(ln)
	respawn_big = _hud_label("", 96, Color("ff7a6e"))
	respawn_big.position = Vector2(600, 260)
	respawn_big.visible = false
	hud.add_child(respawn_big)
	blind_overlay = ColorRect.new()
	blind_overlay.color = Color(1, 1, 1, 0)
	blind_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	blind_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(blind_overlay)
	for r in [Rect2(-1, -12, 2, 8), Rect2(-1, 4, 2, 8), Rect2(-12, -1, 8, 2), Rect2(4, -1, 8, 2)]:
		var cr := ColorRect.new()
		cr.color = cross_color
		cr.position = r.position
		cr.size = r.size
		cross.add_child(cr)
		cross_lines.append(cr)
	cross_dot_rect = ColorRect.new()
	cross_dot_rect.color = cross_color
	cross_dot_rect.size = Vector2(2, 2)
	cross_dot_rect.position = Vector2(-1, -1)
	cross_dot_rect.visible = false
	cross.add_child(cross_dot_rect)
	_apply_crosshair()
	for seg in [[Vector2(-9, -9), -45.0], [Vector2(9, -9), 45.0], [Vector2(-9, 9), 45.0], [Vector2(9, 9), -45.0]]:
		var hp := ColorRect.new()
		hp.color = Color("ffd84a")
		hp.size = Vector2(2, 9)
		hp.pivot_offset = Vector2(1, 4.5)
		hp.rotation = deg_to_rad(seg[1])
		hp.position = seg[0] - Vector2(1, 4.5)
		hp.visible = false
		hp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cross.add_child(hp)
		hm_parts.append(hp)

	_build_menu()
	_build_pause()
	_build_console()
	_build_mod_menu()
	_build_cmd_editor()
	_build_workshop()
	_build_servers()
	_build_accounts()
	_build_store_panel()
	_build_records_panel()
	_build_result_screen()
	_build_scoreboard()


func _cs_flat(bg: Color, border: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(1)
	s.set_corner_radius_all(2)
	return s


func _cs_theme() -> Theme:
	var th := Theme.new()
	th.set_stylebox("normal", "Button", _cs_flat(Color("1d2226"), Color("3a4348")))
	th.set_stylebox("hover", "Button", _cs_flat(Color("2b3338"), Color("e08c2e")))
	th.set_stylebox("pressed", "Button", _cs_flat(Color("e08c2e"), Color("f5b25a")))
	th.set_stylebox("focus", "Button", _cs_flat(Color(0, 0, 0, 0), Color("e08c2e")))
	th.set_color("font_color", "Button", Color("d6dde2"))
	th.set_color("font_hover_color", "Button", Color("ffffff"))
	th.set_color("font_pressed_color", "Button", Color("12171a"))
	th.set_font_size("font_size", "Button", 15)
	th.set_stylebox("panel", "Panel", _cs_flat(Color(0.07, 0.085, 0.093, 0.95), Color("2c3438")))
	th.set_stylebox("panel", "PanelContainer", _cs_flat(Color(0.07, 0.085, 0.093, 0.95), Color("2c3438")))
	th.set_color("font_color", "Label", Color("cfd8dd"))
	th.set_font_size("font_size", "Label", 14)
	th.set_stylebox("normal", "LineEdit", _cs_flat(Color("12161a"), Color("3a4348")))
	th.set_stylebox("focus", "LineEdit", _cs_flat(Color("12161a"), Color("e08c2e")))
	th.set_color("font_color", "LineEdit", Color("dfe6ea"))
	th.set_stylebox("normal", "OptionButton", _cs_flat(Color("1d2226"), Color("3a4348")))
	th.set_stylebox("hover", "OptionButton", _cs_flat(Color("2b3338"), Color("e08c2e")))
	th.set_stylebox("pressed", "OptionButton", _cs_flat(Color("2b3338"), Color("e08c2e")))
	th.set_color("font_color", "OptionButton", Color("d6dde2"))
	return th


func _cs_section(text: String) -> Label:
	var l := _hud_label(text, 13, Color("e08c2e"))
	return l


func _cs_row(label_text: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var l := _hud_label(label_text, 13, Color("96a2a8"))
	l.custom_minimum_size = Vector2(150, 0)
	row.add_child(l)
	return row


func _build_menu() -> void:
	var th := _cs_theme()
	menu = Control.new()
	menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu.theme = th
	ui_layer.add_child(menu)

	var bg := ColorRect.new()
	bg.color = Color(0.043, 0.052, 0.058, 0.98)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu.add_child(bg)

	var top := Panel.new()
	top.position = Vector2(0, 0)
	top.size = Vector2(1280, 56)
	top.add_theme_stylebox_override("panel", _cs_flat(Color("121619"), Color("2c3438")))
	menu.add_child(top)
	var logo := _hud_label("YARIK STRIKE", 22, Color("eef3f6"))
	logo.position = Vector2(24, 12)
	top.add_child(logo)
	var ver := _hud_label("v" + _game_version() + " · YARIK PROJECTS", 12, Color("7f8b91"))
	ver.position = Vector2(1080, 20)
	top.add_child(ver)

	var nav_scroll := ScrollContainer.new()
	nav_scroll.position = Vector2(24, 68)
	nav_scroll.size = Vector2(344, 590)
	nav_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	nav_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	menu.add_child(nav_scroll)
	var nav := VBoxContainer.new()
	nav.custom_minimum_size = Vector2(320, 0)
	nav.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nav.add_theme_constant_override("separation", 4)
	nav_scroll.add_child(nav)
	nav.add_child(_cs_section("ГЛАВНОЕ МЕНЮ"))
	var lbl_play := _hud_label("ИГРА", 11, Color("6f7b81"))
	nav.add_child(lbl_play)
	var b1 := Button.new()
	b1.text = "ИГРАТЬ"
	b1.custom_minimum_size = Vector2(0, 32)
	b1.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b1.pressed.connect(func(): start_game())
	nav.add_child(b1)
	var bsplit := Button.new()
	bsplit.text = "ИГРАТЬ ВДВОЁМ"
	bsplit.custom_minimum_size = Vector2(0, 32)
	bsplit.alignment = HORIZONTAL_ALIGNMENT_LEFT
	bsplit.pressed.connect(func(): start_game(true))
	nav.add_child(bsplit)
	var bws := Button.new()
	bws.text = _t("МАСТЕРСКАЯ", "WORKSHOP")
	bws.custom_minimum_size = Vector2(0, 32)
	bws.alignment = HORIZONTAL_ALIGNMENT_LEFT
	bws.pressed.connect(func(): _ws_open())
	nav.add_child(bws)
	var lbl_cat := _hud_label("КАТАЛОГ", 11, Color("6f7b81"))
	nav.add_child(lbl_cat)
	var bcat := Button.new()
	bcat.text = _t("КАТАЛОГ КАРТ", "MAP CATALOG")
	bcat.custom_minimum_size = Vector2(0, 32)
	bcat.alignment = HORIZONTAL_ALIGNMENT_LEFT
	bcat.pressed.connect(func(): _maps_catalog_open())
	nav.add_child(bcat)
	var lbl_prog := _hud_label("ПРОГРЕСС", 11, Color("6f7b81"))
	nav.add_child(lbl_prog)
	var bprofile := Button.new()
	bprofile.text = _t("ПРОФИЛЬ", "PROFILE")
	bprofile.custom_minimum_size = Vector2(0, 32)
	bprofile.alignment = HORIZONTAL_ALIGNMENT_LEFT
	bprofile.pressed.connect(func(): _records_open())
	nav.add_child(bprofile)
	var bdaily := Button.new()
	bdaily.text = _t("ИСПЫТАНИЯ И СЕЗОН", "QUESTS & SEASON")
	bdaily.custom_minimum_size = Vector2(0, 32)
	bdaily.alignment = HORIZONTAL_ALIGNMENT_LEFT
	bdaily.pressed.connect(func(): _daily_open())
	nav.add_child(bdaily)
	var btutor := Button.new()
	btutor.text = _t("ОБУЧЕНИЕ", "TUTORIAL")
	btutor.custom_minimum_size = Vector2(0, 32)
	btutor.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btutor.pressed.connect(func(): _tutorial_open())
	nav.add_child(btutor)
	var lbl_set := _hud_label("НАСТРОЙКИ", 11, Color("6f7b81"))
	nav.add_child(lbl_set)
	var bcmd := Button.new()
	bcmd.text = _t("КОМАНДЫ / НАСТРОЙКИ", "COMMANDS / SETTINGS")
	bcmd.custom_minimum_size = Vector2(0, 32)
	bcmd.alignment = HORIZONTAL_ALIGNMENT_LEFT
	bcmd.pressed.connect(func(): _toggle_cmd_editor(true))
	nav.add_child(bcmd)
	var bacc := Button.new()
	bacc.text = "АККАУНТ"
	bacc.custom_minimum_size = Vector2(0, 32)
	bacc.alignment = HORIZONTAL_ALIGNMENT_LEFT
	bacc.pressed.connect(func(): _accounts_open())
	nav.add_child(bacc)
	var bquit := Button.new()
	bquit.text = "ВЫХОД"
	bquit.custom_minimum_size = Vector2(0, 32)
	bquit.alignment = HORIZONTAL_ALIGNMENT_LEFT
	bquit.pressed.connect(func(): _save_account(); get_tree().quit())
	nav.add_child(bquit)

	var navhint := _hud_label("` (Ё) — консоль\nEsc — пауза\n1-3 — оружие · 4 — граната · 5 — C4\nE — подобрать предмет", 12, Color("6f7b81"))
	nav.add_child(navhint)

	var foot := Panel.new()
	foot.position = Vector2(0, 664)
	foot.size = Vector2(1280, 56)
	foot.add_theme_stylebox_override("panel", _cs_flat(Color("121619"), Color("2c3438")))
	menu.add_child(foot)
	var foot_txt := _hud_label("Yarik Strike · Yarik Projects  |  античит активен  |  sv_anticheat 0 — отключить", 12, Color("7f8b91"))
	foot_txt.position = Vector2(24, 18)
	foot.add_child(foot_txt)

	var right := Panel.new()
	right.position = Vector2(380, 88)
	right.size = Vector2(864, 560)
	menu.add_child(right)

	var scroll := ScrollContainer.new()
	scroll.position = Vector2(26, 16)
	scroll.size = Vector2(812, 528)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	right.add_child(scroll)

	var vb := VBoxContainer.new()
	vb.custom_minimum_size = Vector2(780, 0)
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 8)
	scroll.add_child(vb)

	vb.add_child(_cs_section("АККАУНТ"))
	var rownick := _cs_row("Игрок")
	var nick_lbl := _hud_label(my_nick, 14, Color("cfe0d4"))
	nick_lbl.text = my_nick
	rownick.add_child(nick_lbl)
	var baccm := Button.new()
	baccm.text = _t("СМЕНИТЬ / ВОЙТИ", "SWITCH / LOGIN")
	baccm.custom_minimum_size = Vector2(190, 30)
	baccm.pressed.connect(func(): _accounts_open())
	rownick.add_child(baccm)
	var rowlang := _cs_row("Язык / Language")
	var cf_en := CheckBox.new()
	cf_en.text = "English"
	cf_en.button_pressed = str(state.get("lang", "ru")) == "en"
	cf_en.toggled.connect(_on_lang)
	rowlang.add_child(cf_en)
	vb.add_child(rowlang)
	vb.add_child(rownick)

	vb.add_child(_cs_section("СЕТЬ · LAN 4242"))
	var rowip := _cs_row("IP сервера")
	net_ip_input = LineEdit.new()
	net_ip_input.text = "127.0.0.1"
	net_ip_input.custom_minimum_size = Vector2(220, 30)
	rowip.add_child(net_ip_input)
	vb.add_child(rowip)
	var rowmp := HBoxContainer.new()
	rowmp.add_theme_constant_override("separation", 8)
	var bhost := Button.new()
	bhost.text = "СОЗДАТЬ СЕРВЕР"
	bhost.custom_minimum_size = Vector2(200, 34)
	bhost.pressed.connect(host_game)
	rowmp.add_child(bhost)
	var bjoin := Button.new()
	bjoin.text = "ПОДКЛЮЧИТЬСЯ"
	bjoin.custom_minimum_size = Vector2(200, 34)
	bjoin.pressed.connect(join_game)
	rowmp.add_child(bjoin)
	vb.add_child(rowmp)
	var rowmp2 := HBoxContainer.new()
	rowmp2.add_theme_constant_override("separation", 8)
	var bsrvs := Button.new()
	bsrvs.text = "СПИСОК СЕРВЕРОВ"
	bsrvs.custom_minimum_size = Vector2(200, 34)
	bsrvs.pressed.connect(func(): _servers_open())
	rowmp2.add_child(bsrvs)
	var brefresh := Button.new()
	brefresh.text = "ОБНОВИТЬ"
	brefresh.custom_minimum_size = Vector2(200, 34)
	brefresh.pressed.connect(func(): _servers_reload(true))
	rowmp2.add_child(brefresh)
	vb.add_child(rowmp2)

	vb.add_child(_cs_section("ДРУЗЬЯ"))
	var rowfr := _cs_row("Друг")
	fr_name_input = LineEdit.new()
	fr_name_input.placeholder_text = "ник"
	fr_name_input.max_length = 16
	fr_name_input.custom_minimum_size = Vector2(160, 30)
	rowfr.add_child(fr_name_input)
	fr_ip_input = LineEdit.new()
	fr_ip_input.placeholder_text = "ip"
	fr_ip_input.text = "127.0.0.1"
	fr_ip_input.custom_minimum_size = Vector2(150, 30)
	rowfr.add_child(fr_ip_input)
	var bfradd := Button.new()
	bfradd.text = "ДОБАВИТЬ"
	bfradd.custom_minimum_size = Vector2(120, 30)
	bfradd.pressed.connect(_friends_add)
	rowfr.add_child(bfradd)
	vb.add_child(rowfr)
	friends_box = VBoxContainer.new()
	friends_box.add_theme_constant_override("separation", 4)
	vb.add_child(friends_box)
	_refresh_friends()
	_friends_sync()

	vb.add_child(_cs_section("МАТЧ"))
	var rowm := _cs_row("Режим")
	menu_mode = OptionButton.new()
	menu_mode.add_item("дезматч — 20 фрагов", 0)
	menu_mode.add_item("свободный режим", 1)
	menu_mode.add_item("обычный — закупки, бомба", 2)
	menu_mode.add_item("дуэль 1x1 — один фраг", 3)
	menu_mode.add_item("выживание — волны ботов", 4)
	menu_mode.add_item("захват точки — 30 сек", 5)
	menu_mode.add_item("один выстрел — 1 hp", 6)
	menu_mode.add_item("снайперская дуэль", 7)
	menu_mode.add_item("пистолетный дэзматч", 8)
	menu_mode.add_item("тренировка — боты не стреляют", 9)
	menu_mode.add_item("босс-волны", 10)
	menu_mode.add_item("королевская — 10 ботов", 11)
	menu_mode.add_item("оружейная гонка — цепочка оружия", 12)
	menu_mode.add_item("соревновательный 5x5 с ботами", 13)
	menu_mode.add_item("захват заложника — спасти за 3 с", 14)
	menu_mode.add_item("турнир — сетка 4 ботов", 15)
	menu_mode.custom_minimum_size = Vector2(300, 30)
	rowm.add_child(menu_mode)
	vb.add_child(rowm)

	var rowteam := _cs_row("Сторона")
	var team_row := HBoxContainer.new()
	team_row.add_theme_constant_override("separation", 6)
	btn_team_t = Button.new()
	btn_team_t.text = "T · АТАКА"
	btn_team_t.custom_minimum_size = Vector2(140, 34)
	btn_team_t.pressed.connect(func(): _select_team("t"))
	team_row.add_child(btn_team_t)
	btn_team_ct = Button.new()
	btn_team_ct.text = "CT · ОБОРОНА"
	btn_team_ct.custom_minimum_size = Vector2(140, 34)
	btn_team_ct.pressed.connect(func(): _select_team("ct"))
	team_row.add_child(btn_team_ct)
	rowteam.add_child(team_row)
	vb.add_child(rowteam)
	var rowmap := _cs_row("Карта")
	menu_map = OptionButton.new()
	menu_map.add_item("Пыльная картофелина", 0)
	menu_map.add_item("Арена Aperture", 1)
	menu_map.add_item("Лабиринт Чёрной Мезы", 2)
	menu_map.add_item("Nuke", 3)
	menu_map.add_item("Mirage", 4)
	menu_map.add_item("Стрельбище", 5)
	menu_map.add_item("Арена 1 на 1", 6)
	menu_map.add_item("Dust ночью", 7)
	menu_map.add_item("Inferno (серые коробки)", 8)
	menu_map.add_item("Overpass (серые коробки)", 9)
	menu_map.add_item("Vertigo (серые коробки)", 10)
	menu_map.custom_minimum_size = Vector2(300, 30)
	rowmap.add_child(menu_map)
	vb.add_child(rowmap)

	var rowbots := _cs_row("Ботов")
	sp_bots = SpinBox.new()
	sp_bots.min_value = 1
	sp_bots.max_value = 12
	sp_bots.value = 5
	sp_bots.custom_minimum_size = Vector2(300, 30)
	sp_bots.value_changed.connect(func(v): state["bot_count"] = int(v))
	rowbots.add_child(sp_bots)
	vb.add_child(rowbots)

	var rowdiff := _cs_row("Сложность")
	opt_diff = OptionButton.new()
	opt_diff.add_item("легко", 0)
	opt_diff.add_item("обычная", 1)
	opt_diff.add_item("сложно", 2)
	opt_diff.select(1)
	opt_diff.custom_minimum_size = Vector2(300, 30)
	opt_diff.item_selected.connect(func(i): state["difficulty"] = ["easy", "normal", "hard"][i])
	rowdiff.add_child(opt_diff)
	vb.add_child(rowdiff)

	var rowmk := _cs_row("Фрагов до победы")
	sp_mk = SpinBox.new()
	sp_mk.min_value = 1
	sp_mk.max_value = 30
	sp_mk.value = 5
	sp_mk.custom_minimum_size = Vector2(300, 30)
	sp_mk.value_changed.connect(func(v): state["match_kills"] = int(v))
	rowmk.add_child(sp_mk)
	vb.add_child(rowmk)

	var rowrl := _cs_row("Время раунда, с")
	sp_rl = SpinBox.new()
	sp_rl.min_value = 20
	sp_rl.max_value = 300
	sp_rl.value = 115
	sp_rl.custom_minimum_size = Vector2(300, 30)
	sp_rl.value_changed.connect(func(v): state["round_limit"] = int(v))
	rowrl.add_child(sp_rl)
	vb.add_child(rowrl)

	vb.add_child(_cs_section("ГРАФИКА И УПРАВЛЕНИЕ"))
	var rowq := _cs_row("Графика")
	menu_quality = OptionButton.new()
	menu_quality.add_item("картошка", 0)
	menu_quality.add_item("норм", 1)
	menu_quality.add_item("высокая", 2)
	menu_quality.select({"potato": 0, "normal": 1, "high": 2}.get(str(state.get("quality", "normal")), 1))
	menu_quality.custom_minimum_size = Vector2(300, 30)
	rowq.add_child(menu_quality)
	vb.add_child(rowq)

	var rows := _cs_row("Чувствительность")
	menu_sens = HSlider.new()
	menu_sens.min_value = 0.2
	menu_sens.max_value = 3.0
	menu_sens.step = 0.05
	menu_sens.value = 1.0
	menu_sens.custom_minimum_size = Vector2(300, 20)
	rows.add_child(menu_sens)
	vb.add_child(rows)

	var rowfps := _cs_row("Лимит FPS")
	var fps_sel := OptionButton.new()
	fps_sel.add_item("V-Sync / без лимита", 0)
	fps_sel.add_item("60", 1)
	fps_sel.add_item("120", 2)
	fps_sel.add_item("144", 3)
	fps_sel.select({"60": 1, "120": 2, "144": 3}.get(str(int(state.get("fps_cap", 120))), 0))
	fps_sel.custom_minimum_size = Vector2(300, 30)
	fps_sel.item_selected.connect(_on_fps_selected)
	rowfps.add_child(fps_sel)
	vb.add_child(rowfps)

	var rowmus := _cs_row("Громкость музыки")
	var mus := HSlider.new()
	mus.min_value = 0.0
	mus.max_value = 1.0
	mus.step = 0.05
	mus.value = music_vol
	mus.custom_minimum_size = Vector2(300, 20)
	mus.value_changed.connect(_on_music_vol_changed)
	rowmus.add_child(mus)
	vb.add_child(rowmus)

	var rowsnd := _cs_row("Громкость звуков")
	var snd := HSlider.new()
	snd.min_value = 0.0
	snd.max_value = 1.0
	snd.step = 0.05
	snd.value = sfx_vol
	snd.custom_minimum_size = Vector2(300, 20)
	snd.value_changed.connect(_on_sfx_vol_changed)
	rowsnd.add_child(snd)
	vb.add_child(rowsnd)

	var rowhud := _cs_row("HUD")
	var cf_fps := CheckBox.new()
	cf_fps.text = "FPS"
	cf_fps.button_pressed = bool(state.get("show_fps", false))
	cf_fps.toggled.connect(_on_hud_fps)
	rowhud.add_child(cf_fps)
	var cf_spd := CheckBox.new()
	cf_spd.text = "скорость"
	cf_spd.button_pressed = bool(state.get("show_speedo", false))
	cf_spd.toggled.connect(_on_hud_speed)
	rowhud.add_child(cf_spd)
	vb.add_child(rowhud)
	var rowcross := _cs_row("Размер прицела")
	var crs := HSlider.new()
	crs.min_value = 0.6
	crs.max_value = 1.6
	crs.step = 0.05
	crs.value = cross_scale
	crs.custom_minimum_size = Vector2(300, 20)
	crs.value_changed.connect(func(v): cross_scale = v; _save_profile())
	rowcross.add_child(crs)
	vb.add_child(rowcross)
	var rowui := _cs_row("Масштаб интерфейса")
	var uis := HSlider.new()
	uis.min_value = 0.8
	uis.max_value = 1.3
	uis.step = 0.05
	uis.value = ui_scale
	uis.custom_minimum_size = Vector2(300, 20)
	uis.value_changed.connect(func(v): ui_scale = v; _save_profile())
	rowui.add_child(uis)
	vb.add_child(rowui)

	var rowfov := _cs_row("FOV")
	var fov_slider := HSlider.new()
	fov_slider.min_value = 60
	fov_slider.max_value = 110
	fov_slider.step = 1
	fov_slider.value = 75
	fov_slider.custom_minimum_size = Vector2(300, 20)
	fov_slider.value_changed.connect(_on_fov_changed)
	rowfov.add_child(fov_slider)
	vb.add_child(rowfov)

	var hint := _hud_label("P2: IJKL движение · стрелки прицел · Numpad 0 огонь · Numpad 1 прыжок · Numpad 2 присед · Numpad 3 оружие", 11, Color("6f7b81"))
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.custom_minimum_size = Vector2(780, 34)
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_child(hint)
func _build_pause() -> void:
	pause_menu = Control.new()
	pause_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_menu.visible = false
	pause_menu.theme = _cs_theme()
	ui_layer.add_child(pause_menu)
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.04, 0.045, 0.93)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_menu.add_child(bg)

	var left := Panel.new()
	left.position = Vector2(300, 96)
	left.size = Vector2(270, 520)
	left.add_theme_stylebox_override("panel", _cs_flat(Color("151a1e"), Color("3a4348")))
	pause_menu.add_child(left)
	var lv := VBoxContainer.new()
	lv.position = Vector2(10, 12)
	lv.custom_minimum_size = Vector2(250, 0)
	lv.add_theme_constant_override("separation", 6)
	left.add_child(lv)
	var ttl := _hud_label(_t("ПАУЗА", "PAUSED"), 26, Color("eef3f6"))
	ttl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ttl.custom_minimum_size = Vector2(0, 40)
	lv.add_child(ttl)
	lv.add_child(_cs_section("МЕНЮ") )

	var content := Panel.new()
	content.position = Vector2(584, 96)
	content.size = Vector2(400, 520)
	content.add_theme_stylebox_override("panel", _cs_flat(Color("14181c"), Color("3a4348")))
	pause_menu.add_child(content)
	var cv := VBoxContainer.new()
	cv.position = Vector2(16, 14)
	cv.custom_minimum_size = Vector2(368, 0)
	cv.add_theme_constant_override("separation", 8)
	content.add_child(cv)

	var page_settings := VBoxContainer.new()
	page_settings.add_theme_constant_override("separation", 8)
	cv.add_child(page_settings)
	var page_team := VBoxContainer.new()
	page_team.add_theme_constant_override("separation", 8)
	cv.add_child(page_team)
	var page_map := VBoxContainer.new()
	page_map.add_theme_constant_override("separation", 8)
	cv.add_child(page_map)

	page_settings.add_child(_cs_section("НАСТРОЙКИ"))
	var rowq := _cs_row("Графика")
	pause_quality = OptionButton.new()
	pause_quality.add_item("картошка", 0)
	pause_quality.add_item("норм", 1)
	pause_quality.add_item("высокая", 2)
	pause_quality.select({"potato": 0, "normal": 1, "high": 2}.get(str(state.get("quality", "normal")), 1))
	pause_quality.custom_minimum_size = Vector2(190, 30)
	pause_quality.item_selected.connect(_on_pause_quality)
	rowq.add_child(pause_quality)
	page_settings.add_child(rowq)
	var rows := _cs_row("Чувствительность")
	pause_sens = HSlider.new()
	pause_sens.min_value = 0.2
	pause_sens.max_value = 3.0
	pause_sens.step = 0.05
	pause_sens.value = 1.0
	pause_sens.custom_minimum_size = Vector2(190, 20)
	pause_sens.value_changed.connect(func(v): state["sens"] = v)
	rows.add_child(pause_sens)
	page_settings.add_child(rows)
	var rowmus2 := _cs_row("Громкость музыки")
	var mus2 := HSlider.new()
	mus2.min_value = 0.0
	mus2.max_value = 1.0
	mus2.step = 0.05
	mus2.value = music_vol
	mus2.custom_minimum_size = Vector2(190, 20)
	mus2.value_changed.connect(_on_music_vol_changed)
	rowmus2.add_child(mus2)
	page_settings.add_child(rowmus2)
	var rowsnd2 := _cs_row("Громкость звуков")
	var snd2 := HSlider.new()
	snd2.min_value = 0.0
	snd2.max_value = 1.0
	snd2.step = 0.05
	snd2.value = sfx_vol
	snd2.custom_minimum_size = Vector2(190, 20)
	snd2.value_changed.connect(_on_sfx_vol_changed)
	rowsnd2.add_child(snd2)
	page_settings.add_child(rowsnd2)

	page_team.add_child(_cs_section("КОМАНДА"))
	var team_hint := _hud_label("T ставит бомбу, CT её обезвреживает", 12, Color("7f8b91"))
	page_team.add_child(team_hint)
	var pteam := HBoxContainer.new()
	pteam.add_theme_constant_override("separation", 8)
	btn_pause_team_t = Button.new()
	btn_pause_team_t.text = "T · АТАКА"
	btn_pause_team_t.custom_minimum_size = Vector2(170, 42)
	btn_pause_team_t.pressed.connect(func(): _select_team("t"))
	pteam.add_child(btn_pause_team_t)
	btn_pause_team_ct = Button.new()
	btn_pause_team_ct.text = "CT · ОБОРОНА"
	btn_pause_team_ct.custom_minimum_size = Vector2(170, 42)
	btn_pause_team_ct.pressed.connect(func(): _select_team("ct"))
	pteam.add_child(btn_pause_team_ct)
	page_team.add_child(pteam)

	page_map.add_child(_cs_section("КАРТА И РЕЖИМ"))
	var rowmap := _cs_row("Карта")
	pause_map = OptionButton.new()
	pause_map.add_item("Пыльная картофелина", 0)
	pause_map.add_item("Арена Aperture", 1)
	pause_map.add_item("Лабиринт Чёрной Мезы", 2)
	pause_map.add_item("Nuke", 3)
	pause_map.add_item("Mirage", 4)
	pause_map.add_item("Стрельбище", 5)
	pause_map.add_item("Арена 1 на 1", 6)
	pause_map.add_item("Dust ночью", 7)
	pause_map.add_item("Inferno", 8)
	pause_map.add_item("Overpass", 9)
	pause_map.add_item("Vertigo", 10)
	pause_map.custom_minimum_size = Vector2(190, 30)
	pause_map.item_selected.connect(_on_pause_map)
	rowmap.add_child(pause_map)
	page_map.add_child(rowmap)
	var rowmode := _cs_row("Режим")
	pause_mode = OptionButton.new()
	pause_mode.add_item("дезматч", 0)
	pause_mode.add_item("свободный", 1)
	pause_mode.add_item("обычный", 2)
	pause_mode.custom_minimum_size = Vector2(190, 30)
	pause_mode.item_selected.connect(_on_pause_mode)
	rowmode.add_child(pause_mode)
	page_map.add_child(rowmode)

	var show_page := func(idx: int) -> void:
		page_settings.visible = idx == 0
		page_team.visible = idx == 1
		page_map.visible = idx == 2
	show_page.call(0)

	var nav: Array = []
	for item in [[ "ПРОДОЛЖИТЬ", null ], [ "НАСТРОЙКИ", 0 ], [ "КОМАНДА", 1 ], [ "КАРТА И РЕЖИМ", 2 ], [ "НАЧАТЬ ЗАНОВО", null ], [ "ВЫЙТИ В МЕНЮ", null ]]:
		var b := Button.new()
		b.text = str(item[0])
		b.custom_minimum_size = Vector2(0, 44)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var page = item[1]
		if page == null:
			var label: String = str(item[0])
			if label.begins_with("ПРОДОЛЖИТЬ"):
				b.pressed.connect(func(): resume_game())
			elif label.begins_with("НАЧАТЬ"):
				b.pressed.connect(func(): start_game())
			else:
				b.pressed.connect(func(): _show_menu())
		else:
			var pidx: int = int(page)
			b.pressed.connect(func(): show_page.call(pidx))
		lv.add_child(b)
		nav.append(b)

	var footer := _hud_label("ESC — продолжить · Tab — счёт", 11, Color("6f7b81"))
	footer.position = Vector2(300, 626)
	pause_menu.add_child(footer)


func _build_console() -> void:
	console_box = Control.new()
	console_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	console_box.visible = false
	console_box.theme = _cs_theme()
	ui_layer.add_child(console_box)
	var bg := ColorRect.new()
	bg.color = Color(0.04, 0.05, 0.055, 0.93)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	console_box.add_child(bg)
	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.offset_left = 22
	vb.offset_top = 16
	vb.offset_right = -22
	vb.offset_bottom = -16
	console_box.add_child(vb)
	var head := _hud_label("КОНСОЛЬ  ·  ` (Ё) или Esc — закрыть  ·  Tab — автодополнение", 12, Color("e08c2e"))
	vb.add_child(head)
	console_log = RichTextLabel.new()
	console_log.bbcode_enabled = true
	console_log.scroll_following = true
	console_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(console_log)
	console_input = LineEdit.new()
	console_input.placeholder_text = "введи команду — help"
	console_input.add_theme_font_size_override("font_size", 15)
	console_input.custom_minimum_size = Vector2(0, 34)
	console_input.text_submitted.connect(_on_console_submit)
	vb.add_child(console_input)
	var hint := _hud_label("↑↓ — история · Esc — закрыть", 11, Color("6f7b81"))
	vb.add_child(hint)
	console_log.add_theme_color_override("default_color", Color("cfd8dd"))
	console_log.add_theme_font_size_override("normal_font_size", 14)
func _log(text: String, color: String = "bfe8c4") -> void:
	if console_log != null and is_instance_valid(console_log):
		console_log.append_text("[color=#%s]%s[/color]\n" % [color, text])
	log_history.append(text)
	if log_history.size() > 250:
		log_history.pop_front()


func log_line(text: String, color: String = "bfe8c4") -> void:
	_log(text, color)
	# не пишем на диск в кадре: копим в буфер, сбрасываем пачкой
	log_buf.append("[%s] %s" % [Time.get_datetime_string_from_system(), text])
	if log_buf.size() >= 40:
		_flush_log()


func _ac_report(kind: String, detail: String) -> void:
	ac_violations.append("%s: %s" % [kind, detail])
	if ac_violations.size() > 30:
		ac_violations.pop_front()
	log_line("ANTICHEAT %s — %s" % [kind, detail], "ff7a6e")
	if net_mode == "host" and ac_violations.size() >= 3:
		ac_kicks += 1
		_log("ANTICHEAT: нарушений %d, клиент отключён" % ac_violations.size(), "ff7a6e")
		for id in multiplayer.get_peers():
			if id != 1:
				multiplayer.multiplayer_peer.disconnect_peer(id)
		ac_violations.clear()


func _ac_check(delta: float) -> void:
	if not anticheat:
		return
	if net_mode == "off":
		return
	if state["mode"] != "playing":
		return
	ac_last_t += delta
	if ac_last_t < 0.5:
		return
	var step: float = ac_last_t
	ac_last_t = 0.0
	var p: Vector3 = player.global_position
	if ac_last_pos != Vector3.ZERO:
		var moved: float = p.distance_to(ac_last_pos)
		var speed_limit: float = AC_MAX_SPEED * step
		if moved > AC_TELEPORT_DIST:
			_ac_report("телепорт", "%.1f м за %.2f с" % [moved, step])
		elif moved > speed_limit:
			_ac_report("скорость", "%.1f м/с" % (moved / step))
	ac_last_pos = p


func _ac_status_text() -> String:
	if not anticheat:
		return "античит выключен"
	if ac_violations.is_empty():
		return "античит: нарушений нет"
	return "античит: нарушений %d — %s" % [ac_violations.size(), str(ac_violations[-1])]

func _flush_log() -> void:
	if log_buf.is_empty():
		return
	if log_flush_cd > 0.0:
		return
	log_flush_cd = 0.55
	var path := "user://kartofel.log"
	var f := FileAccess.open(path, FileAccess.READ_WRITE)
	if f == null:
		f = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return
	f.seek_end()
	for line in log_buf:
		f.store_line(line)
	f.close()
	log_buf.clear()


func _parse_key(s: String) -> int:
	var kc := OS.find_keycode_from_string(s)
	if kc == KEY_NONE:
		kc = OS.find_keycode_from_string(s.to_upper())
	return kc


func _load_binds() -> void:
	binds.clear()
	binds[KEY_F2] = "spawn cube"
	binds[KEY_F3] = "spawn health"
	var cf := ConfigFile.new()
	if cf.load("user://binds.cfg") == OK:
		for k in cf.get_section_keys("binds"):
			binds[int(k)] = str(cf.get_value("binds", k, ""))


func _save_binds() -> void:
	var cf := ConfigFile.new()
	for k in binds.keys():
		cf.set_value("binds", str(k), binds[k])
	cf.save("user://binds.cfg")


func _build_accounts() -> void:
	var th := _cs_theme()
	acc_panel = Control.new()
	acc_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	acc_panel.theme = th
	acc_panel.visible = false
	ui_layer.add_child(acc_panel)
	var bg := ColorRect.new()
	bg.color = Color(0.043, 0.052, 0.058, 0.98)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	acc_panel.add_child(bg)
	var box := Panel.new()
	box.position = Vector2(340, 120)
	box.size = Vector2(600, 440)
	box.add_theme_stylebox_override("panel", _cs_flat(Color("121619"), Color("2c3438")))
	acc_panel.add_child(box)
	var vb := VBoxContainer.new()
	vb.position = Vector2(28, 20)
	vb.custom_minimum_size = Vector2(544, 0)
	vb.add_theme_constant_override("separation", 8)
	box.add_child(vb)
	vb.add_child(_cs_section("АККАУНТ"))
	acc_hint = _hud_label("", 12, Color("7f8b91"))
	vb.add_child(acc_hint)
	var rown := _cs_row("Имя")
	acc_name_input = LineEdit.new()
	acc_name_input.placeholder_text = "новый или существующий"
	acc_name_input.max_length = 16
	acc_name_input.custom_minimum_size = Vector2(300, 30)
	rown.add_child(acc_name_input)
	vb.add_child(rown)
	var rowp := _cs_row("Пароль")
	acc_pass_input = LineEdit.new()
	acc_pass_input.secret = true
	acc_pass_input.placeholder_text = "минимум 3 символа"
	acc_pass_input.custom_minimum_size = Vector2(300, 30)
	rowp.add_child(acc_pass_input)
	vb.add_child(rowp)
	var rowb := HBoxContainer.new()
	rowb.add_theme_constant_override("separation", 8)
	var bin := Button.new()
	bin.text = "ВОЙТИ"
	bin.custom_minimum_size = Vector2(150, 34)
	bin.pressed.connect(func(): _account_do_login())
	rowb.add_child(bin)
	var breg := Button.new()
	breg.text = "СОЗДАТЬ"
	breg.custom_minimum_size = Vector2(150, 34)
	breg.pressed.connect(func(): _account_do_register())
	rowb.add_child(breg)
	var bout := Button.new()
	bout.text = "ВЫЙТИ ИЗ АККАУНТА"
	bout.custom_minimum_size = Vector2(200, 34)
	bout.pressed.connect(func(): _logout_account(); _acc_refresh())
	rowb.add_child(bout)
	vb.add_child(rowb)
	vb.add_child(_cs_section("СОХРАНЁННЫЕ"))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(540, 150)
	vb.add_child(scroll)
	acc_list = VBoxContainer.new()
	acc_list.custom_minimum_size = Vector2(520, 0)
	acc_list.add_theme_constant_override("separation", 4)
	scroll.add_child(acc_list)
	var bback := Button.new()
	bback.text = _t("НАЗАД", "BACK")
	bback.custom_minimum_size = Vector2(140, 32)
	bback.pressed.connect(func(): _accounts_close())
	vb.add_child(bback)


func _account_do_login() -> void:
	var nm := acc_name_input.text.strip_edges()
	var pw := acc_pass_input.text
	if nm == "" or pw == "":
		acc_hint.text = "введи имя и пароль"
		return
	acc_hint.text = "вход через сервер…"
	var res := await _sb_fetch(nm)
	if not res["ok"]:
		sb_online = false
		if _login_account(nm, pw):
			_feed("вход локально: %s" % nm)
			acc_hint.text = "сервер недоступен — вход по локальной копии"
		else:
			acc_hint.text = "сервер недоступен, локальной копии нет"
		_acc_refresh()
		return
	sb_online = true
	var arr = JSON.parse_string(str(res["body"]))
	if arr == null or not (arr is Array) or arr.is_empty():
		acc_hint.text = "аккаунт не найден на сервере"
		_acc_refresh()
		return
	var row: Dictionary = arr[0]
	if str(row.get("pass", "")) != pw.sha256_text():
		acc_hint.text = "неверный пароль"
		_acc_refresh()
		return
	acc_name = str(row.get("name", nm))
	acc_pass = pw
	acc_logged = true
	my_nick = acc_name.substr(0, 16)
	xp = int(row.get("xp", 0))
	xp_frac = float(row.get("xp_frac", 0.0))
	weapon_skin = str(row.get("skin", "default"))
	total_kills = int(row.get("kills", 0))
	total_deaths = int(row.get("deaths", 0))
	total_matches = int(row.get("matches", 0))
	total_wins = int(row.get("wins", 0))
	rank_name = _rank_for(xp)
	_save_last_account(acc_name)
	_save_account()
	_save_profile()
	_feed("вход: %s (облако)" % acc_name)
	_acc_refresh()
	_friends_sync()


func _account_do_register() -> void:
	var nm := acc_name_input.text.strip_edges()
	var pw := acc_pass_input.text
	if not _account_valid(nm):
		acc_hint.text = "имя: 3-16 символов, буквы, цифры, _"
		return
	if pw.length() < 3:
		acc_hint.text = "пароль минимум 3 символа"
		return
	acc_hint.text = "создаю аккаунт на сервере…"
	var res := await _sb_register(nm, pw)
	if res["ok"]:
		sb_online = true
		acc_name = nm.strip_edges().to_lower()
		acc_pass = pw
		acc_logged = true
		my_nick = acc_name.substr(0, 16)
		xp = 0
		weapon_skin = "default"
		total_kills = 0
		total_deaths = 0
		total_matches = 0
		total_wins = 0
		rank_name = _rank_for(xp)
		_save_last_account(acc_name)
		_save_account()
		_save_profile()
		_feed("аккаунт создан: %s" % acc_name)
	else:
		if int(res["code"]) == 409:
			acc_hint.text = "такой аккаунт уже есть"
		else:
			acc_hint.text = "сервер: %s" % str(res["body"]).substr(0, 80)
		_log(acc_hint.text, "ff7a6e")
	_acc_refresh()


func _acc_refresh() -> void:
	_update_acc_hint()
	if acc_list == null or not is_instance_valid(acc_list):
		return
	for c in acc_list.get_children():
		c.queue_free()
	_sb_lock = false
	var names := _accounts_names()
	if names.is_empty():
		acc_list.add_child(_hud_label("пока нет аккаунтов", 13, Color("7f8b91")))
		return
	for nm in names:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var cf := ConfigFile.new()
		var info := str(nm)
		if cf.load(_account_file(str(nm))) == OK:
			var xxp := int(cf.get_value("acc", "xp", 0))
			info = "%s  ·  %s  ·  %d опыта" % [str(nm), _rank_for(xxp), xxp]
		var lbl := _hud_label(info, 13, Color("cfe0d4"))
		lbl.custom_minimum_size = Vector2(330, 0)
		row.add_child(lbl)
		var b := Button.new()
		b.text = "ВЫБРАТЬ"
		b.custom_minimum_size = Vector2(130, 26)
		var nmc := str(nm)
		b.pressed.connect(func():
			acc_name_input.text = nmc
			acc_pass_input.text = ""
		)
		row.add_child(b)
		acc_list.add_child(row)


func _accounts_open() -> void:
	state["mode"] = "menu"
	state["paused"] = false
	state["console"] = false
	if menu: menu.visible = false
	if pause_menu: pause_menu.visible = false
	if hud: hud.visible = false
	if console_box: console_box.visible = false
	acc_panel.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_acc_refresh()


func _sb_load_accounts() -> void:
	var res := await _sb_call(SB_URL + "/rest/v1/accounts?select=name,xp&order=xp.desc&limit=20", HTTPClient.METHOD_GET)
	if not res["ok"]:
		sb_online = false
		if acc_hint != null and is_instance_valid(acc_hint):
			acc_hint.text = "сервер недоступен — работаешь с локальными копиями"
		return
	sb_online = true
	var arr = JSON.parse_string(str(res["body"]))
	if arr == null or not (arr is Array):
		return
	if acc_list == null or not is_instance_valid(acc_list):
		return
	for c in acc_list.get_children():
		c.queue_free()
	if arr.is_empty():
		acc_list.add_child(_hud_label("пока нет аккаунтов", 13, Color("7f8b91")))
		return
	for row in arr:
		var nm := str(row.get("name", ""))
		var xxp := int(row.get("xp", 0))
		var r := HBoxContainer.new()
		r.add_theme_constant_override("separation", 8)
		var lbl := _hud_label("%s  ·  %s  ·  %d опыта" % [nm, _rank_for(xxp), xxp], 13, Color("cfe0d4"))
		lbl.custom_minimum_size = Vector2(330, 0)
		r.add_child(lbl)
		var b := Button.new()
		b.text = "ВЫБРАТЬ"
		b.custom_minimum_size = Vector2(130, 26)
		var nmc := nm
		b.pressed.connect(func():
			acc_name_input.text = nmc
			acc_pass_input.text = ""
		)
		r.add_child(b)
		acc_list.add_child(r)


func _accounts_close() -> void:
	if acc_panel != null and is_instance_valid(acc_panel):
		acc_panel.visible = false
	if menu != null:
		menu.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_save_account()

func _sb_headers(req: HTTPRequest) -> void:
	req.set_meta("sb", true)


func _sb_request(url: String, method: int, body: String = "") -> Dictionary:
	var http := HTTPRequest.new()
	http.timeout = 12.0
	add_child(http)
	var headers := PackedStringArray([
		"apikey: " + SB_KEY,
		"Authorization: Bearer " + SB_KEY,
		"Content-Type: application/json",
		"Prefer: return=representation"
	])
	var err := http.request(url, headers, method, body)
	if err != OK:
		http.queue_free()
		sb_last_error = "не отправить запрос: %s" % err
		return {"ok": false, "code": -1, "body": ""}
	await http.request_completed
	var code: int = http.get_meta("code", 0)
	var text: String = http.get_meta("text", "")
	http.queue_free()
	return {"ok": code >= 200 and code < 300, "code": code, "body": text}


func _sb_call(url: String, method: int, body: String = "") -> Dictionary:
	var http := HTTPRequest.new()
	http.timeout = 12.0
	add_child(http)
	var headers := PackedStringArray([
		"apikey: " + SB_KEY,
		"Authorization: Bearer " + SB_KEY,
		"Content-Type: application/json",
		"Prefer: return=representation"
	])
	if http.request(url, headers, method, body) != OK:
		http.queue_free()
		return {"ok": false, "code": -1, "body": ""}
	var res = await http.request_completed
	http.queue_free()
	var result: int = res[0]
	var code: int = res[1]
	var raw: PackedByteArray = res[3]
	var text := raw.get_string_from_utf8()
	return {"ok": code >= 200 and code < 300, "code": code, "body": text}


func _sb_register(nm: String, pw: String) -> Dictionary:
	var row := {
		"name": nm.strip_edges().to_lower(),
		"pass": pw.sha256_text(),
		"xp": 0, "skin": "default", "kills": 0, "deaths": 0, "matches": 0, "wins": 0
	}
	var body := JSON.stringify(row)
	return await _sb_call(SB_URL + "/rest/v1/accounts", HTTPClient.METHOD_POST, body)


func _sb_fetch(nm: String) -> Dictionary:
	var q := SB_URL + "/rest/v1/accounts?name=eq." + nm.strip_edges().to_lower() + "&select=name,pass"
	return await _sb_call(q, HTTPClient.METHOD_GET)


func _sb_upsert(nm: String, data: Dictionary) -> Dictionary:
	var row := {
		"name": nm.strip_edges().to_lower(),
		"pass": acc_pass.sha256_text(),
		"xp": int(data.get("xp", 0)),
		"skin": str(data.get("skin", "default")),
		"kills": int(data.get("kills", 0)),
		"deaths": int(data.get("deaths", 0)),
		"matches": int(data.get("matches", 0)),
		"wins": int(data.get("wins", 0))
	}
	var q := SB_URL + "/rest/v1/accounts?on_conflict=name"
	var headers_extra := {"Prefer": "resolution=merge-duplicates,return=minimal"}
	return await _sb_call(q, HTTPClient.METHOD_POST, JSON.stringify([row]))

func _accounts_dir() -> String:
	var d := "user://accounts"
	if not DirAccess.dir_exists_absolute(d):
		DirAccess.make_dir_recursive_absolute(d)
	return d


func _account_file(nm: String) -> String:
	return _accounts_dir().path_join(nm.strip_edges().to_lower() + ".cfg")


func _account_valid(nm: String) -> bool:
	var s := nm.strip_edges()
	if s.length() < 3 or s.length() > 16:
		return false
	for ch in s:
		if not (ch.is_valid_identifier() or ch.is_valid_int() or ch == "_"):
			return false
	return true


func _account_exists(nm: String) -> bool:
	return FileAccess.file_exists(_account_file(nm))


func _accounts_names() -> Array:
	var out: Array = []
	var d := _accounts_dir()
	for fn in DirAccess.get_files_at(d):
		if fn.ends_with(".cfg"):
			out.append(fn.get_basename())
	return out


func _register_account(nm: String, pw: String) -> bool:
	if not _account_valid(nm):
		acc_hint.text = "имя: 3-16 символов, буквы, цифры, _"
		return false
	if pw.length() < 3:
		acc_hint.text = "пароль минимум 3 символа"
		return false
	if _account_exists(nm):
		acc_hint.text = "такой аккаунт уже есть"
		return false
	var cf := ConfigFile.new()
	cf.set_value("acc", "name", nm.strip_edges())
	cf.set_value("acc", "pass", pw.sha256_text())
	cf.set_value("acc", "xp", 0)
	cf.set_value("acc", "skin", "default")
	cf.set_value("acc", "kills", 0)
	cf.set_value("acc", "deaths", 0)
	cf.set_value("acc", "matches", 0)
	cf.set_value("acc", "wins", 0)
	cf.set_value("acc", "anticheat", true)
	cf.save(_account_file(nm))
	acc_name = nm.strip_edges()
	acc_pass = pw
	acc_logged = true
	my_nick = acc_name.substr(0, 16)
	xp = 0
	weapon_skin = "default"
	total_kills = 0
	total_deaths = 0
	total_matches = 0
	total_wins = 0
	rank_name = _rank_for(xp)
	_save_last_account(acc_name)
	_save_account()
	_save_profile()
	return true


func _login_account(nm: String, pw: String) -> bool:
	if not _account_exists(nm):
		acc_hint.text = "аккаунт не найден"
		return false
	var cf := ConfigFile.new()
	if cf.load(_account_file(nm)) != OK:
		acc_hint.text = "не удалось прочитать аккаунт"
		return false
	if str(cf.get_value("acc", "pass", "")) != pw.sha256_text():
		acc_hint.text = "неверный пароль"
		return false
	acc_name = str(cf.get_value("acc", "name", nm))
	acc_pass = pw
	acc_logged = true
	my_nick = acc_name.substr(0, 16)
	xp = int(cf.get_value("acc", "xp", 0))
	xp_frac = float(cf.get_value("acc", "xp_frac", 0.0))
	weapon_skin = str(cf.get_value("acc", "skin", "default"))
	total_kills = int(cf.get_value("acc", "kills", 0))
	total_deaths = int(cf.get_value("acc", "deaths", 0))
	total_matches = int(cf.get_value("acc", "matches", 0))
	total_wins = int(cf.get_value("acc", "wins", 0))
	anticheat = bool(cf.get_value("acc", "anticheat", true))
	rank_name = _rank_for(xp)
	_save_last_account(acc_name)
	_save_profile()
	return true


func _save_account() -> void:
	if not acc_logged or acc_name == "":
		return
	var cf := ConfigFile.new()
	cf.set_value("acc", "name", acc_name)
	cf.set_value("acc", "pass", "")
	cf.set_value("acc", "xp", xp)
	cf.set_value("acc", "xp_frac", xp_frac)
	cf.set_value("acc", "skin", weapon_skin)
	cf.set_value("acc", "kills", total_kills)
	cf.set_value("acc", "deaths", total_deaths)
	cf.set_value("acc", "matches", total_matches)
	cf.set_value("acc", "wins", total_wins)
	cf.set_value("acc", "anticheat", anticheat)
	cf.save(_account_file(acc_name))
	_sb_save_now()


func _sb_save_now() -> void:
	if not acc_logged or acc_name == "":
		return
	var data := {
		"xp": xp,
		"skin": weapon_skin,
		"kills": total_kills,
		"deaths": total_deaths,
		"matches": total_matches,
		"wins": total_wins
	}
	var res = await _sb_upsert(acc_name, data)
	sb_online = bool(res["ok"])
	if not res["ok"]:
		sb_last_error = str(res["body"]).substr(0, 120)


func _save_last_account(nm: String) -> void:
	if FileAccess.file_exists("user://accounts/last.txt"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://accounts/last.txt"))


func _last_account() -> String:
	if not FileAccess.file_exists("user://accounts/last.txt"):
		return ""
	var f := FileAccess.open("user://accounts/last.txt", FileAccess.READ)
	if f == null:
		return ""
	var s := f.get_as_text().strip_edges()
	f.close()
	return s


func _logout_account() -> void:
	_save_account()
	acc_logged = false
	acc_name = ""
	acc_pass = ""
	_save_last_account("")
	_update_acc_hint()


func _autosave(delta: float) -> void:
	autosave_t += delta
	if autosave_t >= 120.0:
		autosave_t = 0.0
		if acc_logged:
			_save_account()
			log_line("автосохранение аккаунта %s" % acc_name, "7d9a82")


func _update_acc_hint() -> void:
	if acc_hint == null or not is_instance_valid(acc_hint):
		return
	if acc_logged:
		acc_hint.text = "вы вошли как %s  ·  ранг %s  ·  опыт %d  ·  фраги %d" % [acc_name, rank_name, xp, total_kills]
	else:
		acc_hint.text = "вход не выполнен — пароль не сохраняется, войдите заново"


func _load_profile() -> void:
	var cf := ConfigFile.new()
	if cf.load("user://profile.cfg") == OK:
		my_nick = str(cf.get_value("profile", "nick", my_nick))
		anticheat = bool(cf.get_value("profile", "anticheat", anticheat))
		music_vol = float(cf.get_value("profile", "music_vol", 0.8))
		sfx_vol = float(cf.get_value("profile", "sfx_vol", 0.9))
		state["quality"] = str(cf.get_value("profile", "quality", "normal"))
		state["fps_cap"] = int(cf.get_value("profile", "fps_cap", 120))
		Engine.max_fps = int(state["fps_cap"]) if int(state["fps_cap"]) > 0 else 120
		state["show_fps"] = bool(cf.get_value("profile", "show_fps", false))
		state["show_speedo"] = bool(cf.get_value("profile", "show_speedo", false))
		state["coins"] = int(cf.get_value("profile", "coins", 0))
		state["lang"] = str(cf.get_value("profile", "lang", "ru"))
		cross_scale = float(cf.get_value("profile", "cross_scale", 1.0))
		ui_scale = float(cf.get_value("profile", "ui_scale", 1.0))
		state["bot_count"] = int(cf.get_value("match", "bot_count", 5))
		if int(state["bot_count"]) < 2:
			state["bot_count"] = 5
		state["difficulty"] = str(cf.get_value("match", "difficulty", "normal"))
		state["match_kills"] = int(cf.get_value("match", "match_kills", 5))
		state["round_limit"] = int(cf.get_value("match", "round_limit", 115))
		state["start_money"] = int(cf.get_value("match", "start_money", 800))
		if sp_bots != null:
			sp_bots.set_value_no_signal(float(state["bot_count"]))
		if opt_diff != null:
			opt_diff.select({"easy": 0, "normal": 1, "hard": 2}.get(str(state["difficulty"]), 1))
		if sp_mk != null:
			sp_mk.set_value_no_signal(float(state["match_kills"]))
		if sp_rl != null:
			sp_rl.set_value_no_signal(float(state["round_limit"]))
	_purge_saved_passwords()
	acc_logged = false
	acc_name = ""
	acc_pass = ""


func _purge_saved_passwords() -> void:
	var d := _accounts_dir()
	for fn in DirAccess.get_files_at(d):
		if not fn.ends_with(".cfg"):
			continue
		var path := d + "/" + fn
		var cf := ConfigFile.new()
		if cf.load(path) != OK:
			continue
		if cf.has_section_key("acc", "pass"):
			cf.set_value("acc", "pass", "")
			cf.save(path)
	if FileAccess.file_exists("user://accounts/last.txt"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://accounts/last.txt"))


func _save_profile() -> void:
	var cf := ConfigFile.new()
	cf.set_value("profile", "nick", my_nick)
	cf.set_value("profile", "anticheat", anticheat)
	cf.set_value("profile", "music_vol", music_vol)
	cf.set_value("profile", "sfx_vol", sfx_vol)
	cf.set_value("profile", "quality", str(state.get("quality", "normal")))
	cf.set_value("profile", "fps_cap", int(state.get("fps_cap", 120)))
	cf.set_value("profile", "show_fps", bool(state.get("show_fps", false)))
	cf.set_value("profile", "show_speedo", bool(state.get("show_speedo", false)))
	cf.set_value("profile", "coins", int(state.get("coins", 0)))
	cf.set_value("profile", "lang", str(state.get("lang", "ru")))
	cf.set_value("profile", "cross_scale", cross_scale)
	cf.set_value("profile", "ui_scale", ui_scale)
	cf.set_value("match", "bot_count", int(sp_bots.value) if sp_bots != null and is_instance_valid(sp_bots) else int(state.get("bot_count", 5)))
	cf.set_value("match", "difficulty", str(state.get("difficulty", "normal")))
	cf.set_value("match", "match_kills", int(sp_mk.value) if sp_mk != null and is_instance_valid(sp_mk) else int(state.get("match_kills", 20)))
	cf.set_value("match", "round_limit", int(state.get("round_limit", 115)))
	cf.set_value("match", "start_money", int(state.get("start_money", 800)))
	cf.save("user://profile.cfg")
	if acc_logged:
		_save_account()


func _nick(id: int) -> String:
	if players.has(id):
		var n := str(players[id].get("nick", ""))
		if n != "":
			return n
	return "P%d" % id


func _toggle_console(open: bool) -> void:
	state["console"] = open
	console_box.visible = open
	if open:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		console_input.text = ""
		console_history_index = -1
		call_deferred("_focus_console_input")
		get_viewport().set_input_as_handled()
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		console_input.release_focus()
		console_input.text = ""


func _focus_console_input() -> void:
	console_input.grab_focus()
	console_input.caret_column = console_input.text.length()


func _console_history(dir: int) -> void:
	if console_history.is_empty():
		return
	if console_history_index < 0:
		console_history_index = console_history.size()
	console_history_index = clampi(console_history_index + dir, 0, console_history.size())
	if console_history_index >= console_history.size():
		console_input.text = ""
	else:
		console_input.text = console_history[console_history_index]
	console_input.caret_column = console_input.text.length()


func _console_autocomplete() -> void:
	var prefix := console_input.text.strip_edges().to_lower()
	if prefix == "":
		return
	var names := ["help", "clear", "status", "god", "noclip", "fly", "bhop", "ultrabhop", "sv_infinite_ammo", "infammo", "mod_dmg", "mod_nodelay", "mod_inf", "fps_max", "cl_showfps", "showfps", "cl_speedo", "speedo", "fov", "sensitivity", "map", "gamemode", "restart", "bot_add", "bot_kick", "spawn", "portals", "ent_remove_all", "thirdperson", "tp", "bind", "unbind", "binds", "bindlist", "logs", "logpath", "sv_cheats", "cheats"]
	var hits := []
	for n in names:
		if n.begins_with(prefix):
			hits.append(n)
	if hits.size() == 1:
		console_input.text = hits[0] + " "
		console_input.caret_column = console_input.text.length()
	elif hits.size() > 1:
		_log("Варианты: " + ", ".join(hits), "7d9a82")


func _on_console_submit(text: String) -> void:
	var line := text.strip_edges()
	console_input.text = ""
	if line == "":
		return
	if not console_history.is_empty() and console_history[console_history.size() - 1] == line:
		pass
	else:
		console_history.append(line)
	if console_history.size() > 60:
		console_history.pop_front()
	console_history_index = -1
	log_line("] " + line, "ffffff")
	_execute(line)


func _cheat_cmd_allowed(cmd: String) -> bool:
	if net_mode == "off":
		return true
	if cl_cheats and LOCAL_CHEAT_CMDS.has(cmd):
		return true
	if net_mode != "client" and cheats:
		return true
	return false


func _execute(line: String) -> void:
	var parts := line.split(" ", false)
	if parts.is_empty():
		return
	var cmd := parts[0].to_lower()
	var args := parts.slice(1)
	if CHEAT_CMDS.has(cmd) and not _cheat_cmd_allowed(cmd):
		if net_mode == "client":
			_log("'%s' недоступна на клиенте — включи cl_sv_cheats" % cmd, "ff7a6e")
		else:
			_log("sv_cheats выключен — '%s' недоступна на сервере" % cmd, "ff7a6e")
		return
	if not _user_cmd_run(cmd, args):
		return
	match cmd:
		"sv_cheats", "cheats":
			if net_mode == "client":
				_log("sv_cheats может включать только создатель сервера", "ff7a6e")
				_log("локально для себя: cl_sv_cheats 1", "7d9a82")
				return
			if args.size() > 0:
				cheats = args[0] != "0"
			else:
				cheats = not cheats
			_log("sv_cheats = %s" % ("1" if cheats else "0"), "8ff2a4")
		"cl_sv_cheats":
			if args.size() > 0:
				cl_cheats = args[0] != "0"
			else:
				cl_cheats = not cl_cheats
			_log("cl_sv_cheats = %s · только для тебя, сервер не затрагивается" % ("1" if cl_cheats else "0"), "8ff2a4")
		"help":
			_log("Команды:", "7d9a82")
			_log("  help · clear · status · god · noclip/fly · bhop 0|1", "")
			_log("  sv_infinite_ammo 0|1 · fps_max N · cl_showfps 0|1 · cl_speedo 0|1 · bhop 0|1 · ultrabhop 0|1", "")
			_log("  spawn <тип> · portals · map dust|arena|maze|nuke", "")
			_log("  bind <клавиша> <команда> · unbind <клавиша> · binds", "")
			_log("  thirdperson / tp — вид от третьего лица (V)", "")
			_log("  gamemode dm|free · fov N · sensitivity N · restart", "")
			_log("  sv_anticheat 0|1 · nick <имя> · split 0|1", "")
			_log("  sv_cheats 0|1 — читерские команды на сервере", "")
			_log("  МОД: mod_dmg N · mod_nodelay 0|1 · mod_inf 0|1", "")
			_log("Типы спавна: cube, companion, barrel, explosive, headcrab, zombie, combine, turret, radio, health, ammo", "")
		"clear":
			console_log.clear()
		"status":
			_log("mode=%s map=%s hp=%d bots=%d props=%d fps=%d" % [state["mode"], state["map"], int(hp), bots.size(), props.size(), Engine.get_frames_per_second()], "7d9a82")
		"god":
			state["god"] = not state["god"]
			_log("god = %s" % ("1" if state["god"] else "0"), "8ff2a4")
		"noclip":
			state["noclip"] = not state["noclip"]
			_log("noclip = %s" % ("1" if state["noclip"] else "0"), "8ff2a4")
		"fly":
			state["noclip"] = not state["noclip"]
			_log("fly = %s" % ("1" if state["noclip"] else "0"), "8ff2a4")
		"bhop":
			if args.size() > 0:
				state["bhop"] = args[0] == "1"
			else:
				state["bhop"] = not state["bhop"]
				_log("bhop = %s" % ("1" if state["bhop"] else "0"), "8ff2a4")
		"sv_infinite_ammo", "infammo":
			if args.size() > 0:
				state["inf_ammo"] = args[0] == "1"
			else:
				state["inf_ammo"] = not state["inf_ammo"]
			if state["inf_ammo"]:
				ammo["rifle"] = weapons["rifle"]["mag"]
				ammo["pistol"] = weapons["pistol"]["mag"]
			_log("sv_infinite_ammo = %s" % ("1" if state["inf_ammo"] else "0"), "8ff2a4")
		"mod_dmg":
			var md := float(args[0]) if args.size() > 0 else 80.0
			state["mod_dmg"] = 0.0 if md <= 0.0 else md
			_log("mod_dmg = %s" % str(state["mod_dmg"]), "8ff2a4")
		"mod_nodelay":
			if args.size() > 0:
				state["mod_nodelay"] = args[0] != "0"
			else:
				state["mod_nodelay"] = not state["mod_nodelay"]
			_log("mod_nodelay = %s" % ("1" if state["mod_nodelay"] else "0"), "8ff2a4")
		"mod_inf":
			if args.size() > 0:
				state["mod_inf"] = args[0] != "0"
			else:
				state["mod_inf"] = not state["mod_inf"]
			if state["mod_inf"]:
				ammo["rifle"] = weapons["rifle"]["mag"]
				ammo["pistol"] = weapons["pistol"]["mag"]
			_log("mod_inf = %s" % ("1" if state["mod_inf"] else "0"), "8ff2a4")
		"fps_max":
			var v := int(args[0]) if args.size() > 0 else 0
			state["fps_cap"] = v if v > 0 else 0
			Engine.max_fps = state["fps_cap"]
			_log("fps_max = %s" % str(state["fps_cap"]), "8ff2a4")
		"ultrabhop":
			if args.size() > 0:
				state["ultrabhop"] = args[0] == "1"
			else:
				state["ultrabhop"] = not state["ultrabhop"]
			if state["ultrabhop"]:
				state["bhop"] = false
			_log("ultrabhop = %s" % ("1" if state["ultrabhop"] else "0"), "8ff2a4")
		"cl_speedo", "speedo":
			if args.size() > 0:
				state["show_speedo"] = args[0] == "1"
			else:
				state["show_speedo"] = not state["show_speedo"]
			_log("cl_speedo = %s" % ("1" if state["show_speedo"] else "0"), "8ff2a4")
		"cl_showfps", "showfps":
			if args.size() > 0:
				state["show_fps"] = args[0] == "1"
			else:
				state["show_fps"] = not state["show_fps"]
			_log("cl_showfps = %s" % ("1" if state["show_fps"] else "0"), "8ff2a4")
		"fov":
			if args.size() > 0:
				state["fov"] = clamp(float(args[0]), 40.0, 110.0)
				cam.fov = state["fov"]
			_log("fov = %d" % int(state["fov"]), "8ff2a4")
		"sensitivity":
			if args.size() > 0:
				state["sens"] = clamp(float(args[0]), 0.1, 5.0)
			_log("sensitivity = %.2f" % state["sens"], "8ff2a4")
		"map":
			if args.size() > 0 and MAPS.has(args[0]):
				load_map(args[0])
				_log("Карта: %s" % args[0], "8ff2a4")
			else:
				_log("Карты: dust, arena, maze, nuke", "ff7a6e")
		"gamemode":
			if args.size() > 0:
				state["game_mode"] = "free" if args[0] == "free" else "dm"
				if state["game_mode"] == "free":
					for b in bots:
						if is_instance_valid(b.node):
							b.node.queue_free()
					bots.clear()
			_log("gamemode = %s" % state["game_mode"], "8ff2a4")
		"restart", "map_restart":
			start_game()
		"bot_add":
			spawn_bot(_player_spawn(state["map"]) + Vector3(randf_range(-6, 6), 0, randf_range(-8, -3)), "БОТ-%d" % (bots.size() + 1))
			_log("Бот добавлен.", "8ff2a4")
		"bot_kick":
			for b in bots:
				if is_instance_valid(b.node):
					b.node.queue_free()
			bots.clear()
			_log("Боты убраны.", "8ff2a4")
		"spawn":
			if args.size() > 0:
				spawn_entity(args[0].to_lower())
			else:
				_log("spawn <cube|companion|barrel|explosive|headcrab|zombie|combine|turret|radio|health|ammo>", "7d9a82")
		"portals":
			spawn_portals()
		"logs":
			_log("LOG FILE: " + ProjectSettings.globalize_path("user://kartofel.log"), "7d9a82")
			var st: int = max(0, log_history.size() - 25)
			for i in range(st, log_history.size()):
				_log(log_history[i], "7d9a82")
		"logpath":
			_log(ProjectSettings.globalize_path("user://kartofel.log"), "8ff2a4")
		"bind":
			if args.size() < 1:
				_log("bind <клавиша> <команда>  ·  unbind <клавиша>  ·  binds", "7d9a82")
			elif args.size() == 1:
				var kc := _parse_key(args[0])
				if binds.has(kc) and str(binds[kc]) != "":
					_log("%s -> %s" % [OS.get_keycode_string(kc), binds[kc]], "8ff2a4")
				else:
					_log("Не забинжено.", "ffd479")
			else:
				var kc2 := _parse_key(args[0])
				if kc2 == KEY_NONE:
					_log("Не знаю клавишу '%s'" % args[0], "ff7a6e")
				else:
					var bind_cmd := " ".join(args.slice(1))
					binds[kc2] = bind_cmd
					_save_binds()
					log_line("BIND %s -> %s" % [OS.get_keycode_string(kc2), bind_cmd])
		"unbind":
			if args.size() > 0:
				var kc3 := _parse_key(args[0])
				if kc3 != KEY_NONE:
					binds[kc3] = ""
					_save_binds()
					_log("unbind " + OS.get_keycode_string(kc3), "8ff2a4")
		"binds", "bindlist":
			_log("Бинды (bind <клавиша> <команда>):", "7d9a82")
			for k in binds.keys():
				if str(binds[k]) != "":
					_log("  %s -> %s" % [OS.get_keycode_string(k), binds[k]], "8ff2a4")
		"thirdperson", "tp":
			if args.size() > 0:
				set_third_person(args[0] == "1")
			else:
				set_third_person(not third_person)
		"ent_remove_all":
			clear_entities()
		"split":
			start_game(args.size() > 0 and args[0] == "1")
		"sv_anticheat", "anticheat":
			if args.size() > 0:
				anticheat = args[0] != "0"
			else:
				anticheat = not anticheat
			_save_profile()
			_log("sv_anticheat = %s" % ("1" if anticheat else "0"), "8ff2a4")
		"cl_crosshair_color":
			if args.size() >= 3:
				cross_color = Color(float(args[0]) / 255.0, float(args[1]) / 255.0, float(args[2]) / 255.0)
				_apply_crosshair()
				_log("цвет прицела: %s" % cross_color.to_html(false), "8ff2a4")
		"cl_crosshair_gap":
			if args.size() > 0:
				cross_gap = clampf(float(args[0]), 0.0, 24.0)
				_apply_crosshair()
				_log("разрыв прицела: %.1f" % cross_gap, "8ff2a4")
		"cl_crosshair_size":
			if args.size() > 0:
				cross_size = clampf(float(args[0]), 2.0, 24.0)
				_apply_crosshair()
				_log("размер прицела: %.1f" % cross_size, "8ff2a4")
		"cl_crosshair_dot":
			if args.size() > 0:
				cross_dot = args[0] != "0"
				_apply_crosshair()
				_log("точка прицела: %s" % ("вкл" if cross_dot else "выкл"), "8ff2a4")
		"ping":
			var ping_ms: int = 0 if net_mode == "off" else int(clampf(net_acc * 1000.0, 0.0, 999.0))
			_log("ping: %d мс · сеть: %s · игроков: %d" % [ping_ms, net_mode, players.size() + 1], "8ff2a4")
		"map_export":
			var mname: String = str(state.get("map", "dust"))
			var wf := FileAccess.open(_asset_path("maps", mname + ".txt"), FileAccess.WRITE)
			if wf != null:
				for b in _map_boxes(mname):
					wf.store_line("%s %s %s %s %s %s %s" % [b[0], b[1], b[2], b[3], b[4], b[5], b[6]])
				wf.close()
				_log("карта сохранена: " + mname + ".txt", "8ff2a4")
		"comp", "companion":
			toggle_companion()
		"nick":
			if args.size() > 0:
				my_nick = " ".join(args).strip_edges().substr(0, 16)
				_save_profile()
			_log("nick = %s" % my_nick, "8ff2a4")
		_:
			if weapons.has(cmd):
				pass
			_log("Unknown command: %s — help" % cmd, "ff7a6e")


func _user_cmd_run(cmd: String, args: Array) -> bool:
	for uc in user_cmds:
		if str(uc.get("name", "")).to_lower() != cmd:
			continue
		var params: Array = uc.get("params", [])
		var vals := {}
		for i in range(min(params.size(), args.size())):
			vals[str(params[i])] = str(args[i])
		var body: String = str(uc.get("body", ""))
		var out := []
		for raw in body.split("\n"):
			var ln := _user_cmd_expand(raw.strip_edges(), vals)
			if ln != "" and not ln.begins_with("#"):
				out.append(ln)
		_run_cmd_lines(out, 0)
		_log("команда '%s' выполнена (%d строк)" % [cmd, out.size()], "8ff2a4")
		return false
	return true


func _run_cmd_lines(lines: Array, depth: int) -> void:
	if depth > 6:
		_log("слишком глубокая вложенность команд", "ff7a6e")
		return
	for ln in lines:
		var parts := str(ln).split(" ", false)
		if parts.is_empty():
			continue
		var c: String = parts[0].to_lower()
		var a := parts.slice(1)
		if not _user_cmd_run(c, a):
			continue
		_execute_line_plain(c, a)


func _execute_line_plain(cmd: String, args: Array) -> void:
	var parts := []
	parts.append(cmd)
	for a in args:
		parts.append(str(a))
	_execute(" ".join(parts))


func _user_cmd_expand(raw: String, vals: Dictionary) -> String:
	var out := raw
	for k in vals.keys():
		out = out.replace("$" + str(k), str(vals[k]))
	return out.strip_edges()


func _save_user_cmds() -> void:
	var cf := ConfigFile.new()
	cf.set_value("meta", "count", user_cmds.size())
	for i in range(user_cmds.size()):
		var uc: Dictionary = user_cmds[i]
		var sec := "cmd_" + str(i)
		cf.set_value(sec, "name", str(uc.get("name", "")))
		cf.set_value(sec, "params", str(uc.get("params_text", "")))
		cf.set_value(sec, "body", str(uc.get("body", "")))
		cf.set_value(sec, "desc", str(uc.get("desc", "")))
	cf.save("user://cmds.cfg")


func _load_user_cmds() -> void:
	user_cmds.clear()
	var cf := ConfigFile.new()
	if cf.load("user://cmds.cfg") != OK:
		return
	var n: int = int(cf.get_value("meta", "count", 0))
	for i in range(n):
		var sec := "cmd_" + str(i)
		var name: String = str(cf.get_value(sec, "name", "")).strip_edges()
		if name == "":
			continue
		var ptext: String = str(cf.get_value(sec, "params", ""))
		var plist := []
		for p in ptext.split(",", false):
			var q: String = str(p).strip_edges()
			if q != "":
				plist.append(q)
		user_cmds.append({
			"name": name.to_lower(),
			"params": plist,
			"params_text": ptext,
			"body": str(cf.get_value(sec, "body", "")),
			"desc": str(cf.get_value(sec, "desc", ""))
		})


func _find_user_cmd(name: String) -> int:
	for i in range(user_cmds.size()):
		if str(user_cmds[i].get("name", "")) == name.to_lower():
			return i
	return -1



func set_quality(q: String) -> void:
	state["quality"] = q
	var vp := get_viewport()
	match q:
		"potato":
			vp.scaling_3d_scale = 0.6
			vp.msaa_3d = Viewport.MSAA_DISABLED
			sun.shadow_enabled = false
		"normal":
			vp.scaling_3d_scale = 0.85
			vp.msaa_3d = Viewport.MSAA_DISABLED
			sun.shadow_enabled = false
		"high":
			vp.scaling_3d_scale = 1.0
			vp.msaa_3d = Viewport.MSAA_4X
			sun.shadow_enabled = true


func _build_weapons() -> void:
	rebuild_viewmodel()


func _clear_vm() -> void:
	vm_parts.clear()
	vm_mag = null
	for c in vm.get_children():
		c.queue_free()


func _add_vm_part(pos: Vector3, size: Vector3, hex: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _box_mesh(size)
	mi.material_override = _flat_material(Color(hex))
	mi.position = pos
	vm.add_child(mi)
	return mi


func rebuild_viewmodel() -> void:
	_clear_vm()
	match weapon:
		"rifle":
			_add_vm_part(Vector3(0, 0, -0.02), Vector3(0.075, 0.10, 0.34), "2e3238")
			_add_vm_part(Vector3(0, 0.012, -0.24), Vector3(0.034, 0.04, 0.20), "3b4046")
			_add_vm_part(Vector3(0, -0.012, -0.20), Vector3(0.055, 0.065, 0.16), "5a452e")
			vm_mag = _add_vm_part(Vector3(0, -0.10, -0.02), Vector3(0.05, 0.16, 0.08), "7a5a33")
			_add_vm_part(Vector3(0, -0.015, 0.19), Vector3(0.05, 0.085, 0.16), "5a452e")
			_add_vm_part(Vector3(0, -0.085, 0.08), Vector3(0.04, 0.10, 0.05), "2a2d31")
			_add_vm_part(Vector3(0, -0.055, 0.07), Vector3(0.085, 0.08, 0.10), "c79a6b")
			_add_vm_part(Vector3(-0.012, -0.045, -0.20), Vector3(0.09, 0.07, 0.10), "c79a6b")
		"pistol":
			_add_vm_part(Vector3(0, 0.01, -0.1), Vector3(0.05, 0.06, 0.24), "2f3338")
			_add_vm_part(Vector3(0, -0.075, 0.0), Vector3(0.045, 0.13, 0.07), "8a6a3f")
			_add_vm_part(Vector3(0, -0.055, 0.01), Vector3(0.085, 0.09, 0.1), "c79a6b")
		"knife":
			# клинок: начинается ровно у рукояти (z=0), без зазора
			_add_vm_part(Vector3(0, 0.03, -0.19), Vector3(0.022, 0.048, 0.38), "c9d2d8")
			_add_vm_part(Vector3(0.013, 0.03, -0.26), Vector3(0.008, 0.036, 0.24), "eef4f8")
			# пята клинка, соединяет лезвие с рукоятью
			_add_vm_part(Vector3(0, 0.03, 0.0), Vector3(0.03, 0.05, 0.05), "b8c2c9")
			# рукоять
			_add_vm_part(Vector3(0, 0.03, 0.17), Vector3(0.038, 0.055, 0.30), "3a3f45")
			_add_vm_part(Vector3(0, 0.03, 0.33), Vector3(0.034, 0.05, 0.05), "2f3439")
			# пальцы на рукояти
			_add_vm_part(Vector3(0.0, -0.02, 0.17), Vector3(0.075, 0.075, 0.09), "c79a6b")
		"portal":
			_add_vm_part(Vector3(0, 0.01, -0.1), Vector3(0.06, 0.075, 0.26), "e8ecf0")
			_add_vm_part(Vector3(0, -0.075, 0.0), Vector3(0.045, 0.13, 0.07), "2a2d31")
			_add_vm_part(Vector3(0, 0.03, -0.235), Vector3(0.06, 0.06, 0.06), "8ff2ff")
			_add_vm_part(Vector3(0, -0.055, 0.01), Vector3(0.085, 0.09, 0.1), "c79a6b")
		"shotgun":
			_add_vm_part(Vector3(0, 0, -0.04), Vector3(0.085, 0.11, 0.40), "4a3a26")
			_add_vm_part(Vector3(0, 0.015, -0.40), Vector3(0.06, 0.07, 0.26), "2b2721")
			_add_vm_part(Vector3(0, -0.03, 0.12), Vector3(0.09, 0.10, 0.22), "6b5231")
			_add_vm_part(Vector3(0, -0.075, 0.14), Vector3(0.085, 0.085, 0.10), "c79a6b")
		"sniper":
			_add_vm_part(Vector3(0, 0, -0.10), Vector3(0.06, 0.075, 0.52), "24302b")
			_add_vm_part(Vector3(0, 0.075, -0.02), Vector3(0.055, 0.055, 0.22), "1a211e")
			_add_vm_part(Vector3(0, 0.075, -0.14), Vector3(0.075, 0.075, 0.07), "8ff2ff")
			_add_vm_part(Vector3(0, -0.02, 0.16), Vector3(0.07, 0.10, 0.18), "2f4038")
			_add_vm_part(Vector3(0, -0.085, 0.18), Vector3(0.085, 0.09, 0.10), "c79a6b")
		"bomb":
			_add_vm_part(Vector3(0, 0, -0.05), Vector3(0.22, 0.14, 0.3), "30352f")
			_add_vm_part(Vector3(0, 0.06, -0.1), Vector3(0.1, 0.035, 0.07), "6adf7a")
			_add_vm_part(Vector3(0.04, 0.09, 0.02), Vector3(0.02, 0.02, 0.14), "d23a2a")
			_add_vm_part(Vector3(-0.04, 0.09, 0.02), Vector3(0.02, 0.02, 0.14), "d9c14a")
			_add_vm_part(Vector3(0, -0.095, 0.06), Vector3(0.09, 0.09, 0.1), "c79a6b")


func switch_weapon(w: String) -> void:
	if not weapons.has(w):
		return

	if w == weapon:
		if w == "knife" and equip_t <= 0.05:
			equip_t = 0.7
			slash_t = 0.0
		return
	weapon = w
	reload_t = 0.0
	reload_total = 0.0
	fire_mode = "auto" if bool(weapons[w]["auto"]) else "single"
	burst_left = 0
	fire_cd = 0.25
	heat = 0.0
	equip_t = 0.7
	slash_t = 0.0
	rebuild_viewmodel()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_M:
		_music_play((music_track + 1) % 3)
		_feed("музыка: трек %d" % (music_track + 1))
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_F11:
		var mode: int = DisplayServer.window_get_mode()
		var is_full: bool = mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if is_full else DisplayServer.WINDOW_MODE_FULLSCREEN)
		get_viewport().set_input_as_handled()
		return
	if state["console"]:
		if event is InputEventKey and event.pressed:
			var ck: int = event.physical_keycode
			if ck == KEY_ESCAPE or ck == KEY_QUOTELEFT:
				_toggle_console(false)
				get_viewport().set_input_as_handled()
				return
			if ck == KEY_UP:
				_console_history(-1)
				get_viewport().set_input_as_handled()
				return
			if ck == KEY_DOWN:
				_console_history(1)
				get_viewport().set_input_as_handled()
				return
			if ck == KEY_TAB:
				_console_autocomplete()
				get_viewport().set_input_as_handled()
				return
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and state["mode"] == "playing" and not state["paused"] and not state["console"] and alive:
		yaw -= event.relative.x * 0.0022 * state["sens"]
		pitch = clamp(pitch - event.relative.y * 0.0022 * state["sens"], -1.48, 1.48)
		player.rotation.y = yaw
		cam.rotation.x = pitch
		if crouch:
			lean_amount = clampf(event.relative.x * 0.0016 * state["sens"] + lean_amount * 0.0, -0.5, 0.5)
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			mouse_down = event.pressed
			if event.pressed and state["mode"] == "playing" and not state["paused"] and not state["console"] and alive:
				if carried != null:
					throw_carried()
				else:
					if weapons[weapon]["auto"] and fire_mode == "burst":
						burst_left = 3
					try_fire(false)
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed and state["mode"] == "playing" and not state["paused"] and not state["console"]:
			_cycle_grenade(-1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed and state["mode"] == "playing" and not state["paused"] and not state["console"]:
			_cycle_grenade(1)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			if state["mode"] == "playing" and weapon == "portal" and alive and not state["console"]:
				if event.pressed:
					try_fire(true)
			else:
				aiming = event.pressed and alive and not state["paused"] and not state["console"]
	if event is InputEventKey and event.pressed:
		var key: int = event.physical_keycode
		if key == KEY_ESCAPE:
			if state["console"]:
				_toggle_console(false)
				get_viewport().set_input_as_handled()
			elif mod_menu.visible:
				_toggle_mod_menu(false)
				get_viewport().set_input_as_handled()
			elif state["mode"] == "playing":
				if state["paused"]:
					resume_game()
				else:
					pause_game()
			return
		if key == KEY_QUOTELEFT or event.unicode == 96 or event.unicode == 1105:
			if state["mode"] == "playing":
				_toggle_console(not state["console"])
			return
		if key == KEY_8 and state["mode"] == "playing":
			_toggle_mod_menu(not mod_menu.visible)
			get_viewport().set_input_as_handled()
			return
		if key == KEY_ENTER and state["mode"] == "playing" and not state["paused"]:
			_open_chat()
			get_viewport().set_input_as_handled()
			return
		if state["console"] or state["paused"] or state["mode"] != "playing":
			return
		if binds.has(key) and str(binds[key]) != "":
			_execute(str(binds[key]))
			get_viewport().set_input_as_handled()
			return
		if split and key == KEY_KP_3:
			_p2_cycle_weapon()
			return
		if not alive:
			return
		match key:
			KEY_1: switch_weapon("rifle")
			KEY_2: switch_weapon("pistol")
			KEY_3: switch_weapon("knife")
			KEY_5: switch_weapon("bomb")
			KEY_6: switch_weapon("shotgun")
			KEY_7: switch_weapon("sniper")
			KEY_9: switch_weapon("pp")
			KEY_0: switch_weapon("revolver")
			KEY_L: toggle_laser()
			KEY_K: toggle_suppressor()
			KEY_N: place_mine()
			KEY_F: toggle_shield()
			KEY_H: use_medkit()
			KEY_G: throw_grenade()
			KEY_C:
				if player.is_on_floor() and slide_t <= 0.0:
					slide_t = 0.55
					_play_sfx("reload")
			KEY_Q: throw_weapon()
			KEY_TAB: _toggle_scoreboard(not (scoreboard != null and scoreboard.visible))
			KEY_R: start_reload()
			KEY_X: toggle_fire_mode()
			KEY_Z: _radio_next()
			KEY_V: set_third_person(not third_person)
			KEY_E: use_key()
			KEY_B:
				if _is_buy_mode():
					if state["buy_open"]:
						_buy_close()
					else:
						_buy_open()
			KEY_SPACE:
				if player.is_on_floor():
					vel.y = 7.3


func _physics_process(delta: float) -> void:
	if state["mode"] != "playing" or state["paused"] or state["console"]:
		return
	if split and p2 != null and is_instance_valid(p2):
		_update_p2(delta)
	if not alive:
		return
	if state["noclip"]:
		var ix := (1 if Input.is_key_pressed(KEY_D) else 0) - (1 if Input.is_key_pressed(KEY_A) else 0)
		var iz := (1 if Input.is_key_pressed(KEY_W) else 0) - (1 if Input.is_key_pressed(KEY_S) else 0)
		var dir := (-cam.global_transform.basis.z * iz + cam.global_transform.basis.x * ix)
		if Input.is_key_pressed(KEY_SPACE):
			dir += Vector3.UP
		if Input.is_key_pressed(KEY_CTRL):
			dir += Vector3.DOWN
		player.global_position += dir.normalized() * 9.5 * delta
		player.velocity = Vector3.ZERO
		return
	var ix := (1 if Input.is_key_pressed(KEY_D) else 0) - (1 if Input.is_key_pressed(KEY_A) else 0)
	var iz := (1 if Input.is_key_pressed(KEY_W) else 0) - (1 if Input.is_key_pressed(KEY_S) else 0)
	var fwd := -player.transform.basis.z
	var right := player.transform.basis.x
	var wish := (fwd * iz + right * ix)
	if wish.length() > 0.01:
		wish = wish.normalized()
	var speed := 5.6
	if Input.is_key_pressed(KEY_CTRL):
		speed = 2.3
		crouch = true
	else:
		crouch = false
	if Input.is_key_pressed(KEY_SHIFT):
		speed *= 0.55
	if slide_t > 0.0:
		slide_t = maxf(0.0, slide_t - delta)
		speed = 9.2
		crouch = true
	var k := 16.0 if player.is_on_floor() else 2.0
	var ultra: bool = state["ultrabhop"]
	var abh_active: bool = (state["bhop"] or ultra) and Input.is_key_pressed(KEY_SPACE)

	# пошаговый разгон: старт со скорости бега, прибавка ступенями каждые 1.2 с
	if abh_active:
		state["bhop_time"] = float(state.get("bhop_time", 0.0)) + delta
		var step_len: float = 0.9 if ultra else 1.2
		var step_max: int = 8 if ultra else 5
		var step: int = int(state["bhop_time"] / step_len)
		if step > step_max:
			step = step_max
		state["bhop_step"] = step
		state["bhop_ramp"] = float(step) * (0.11 if ultra else 0.09)
	elif float(state.get("bhop_time", 0.0)) > 0.0:
		state["bhop_time"] = maxf(0.0, float(state["bhop_time"]) - delta * 2.0)
		var step: int = int(state["bhop_time"] / (0.9 if ultra else 1.2))
		state["bhop_step"] = step
		state["bhop_ramp"] = float(step) * (0.11 if ultra else 0.09)
	var bhop_ramp: float = float(state["bhop_ramp"])
	var bhop_step: int = int(state.get("bhop_step", 0))

	if abh_active:
		#if ABH: в воздухе не гасим скорость, а разгоняем её вдоль wish_dir
		var hv := Vector3(player.velocity.x, 0.0, player.velocity.z)
		var wish_dir := Vector3(wish.x, 0.0, wish.z)
		var wish_len := wish_dir.length()
		if not player.is_on_floor() and wish_len > 0.01:
			wish_dir = wish_dir / wish_len
			var cur_speed: float = hv.length()
			var back_boost: float = 1.0
			if cur_speed > 0.1:
				# насколько направление движения противоположно желаемому
				var dot: float = hv.normalized().dot(wish_dir)
				# идём назад (S) и ускоряемся — классический ABH
				if dot < -0.35:
					back_boost = 1.0 + absf(dot) * 0.7
			# добавляем скорость вдоль желаемого направления, ограничивая максимум
			var accel_bhop: float = 0.0
			if bhop_step > 0:
				accel_bhop = (6.0 if ultra else 2.4) * (1.0 + bhop_ramp)
			var add := wish_dir * (accel_bhop * delta * back_boost)
			hv += add
			var max_air := maxf(speed * (1.0 + bhop_ramp), cur_speed)
			if hv.length() > max_air:
				hv = hv.normalized() * max_air
			player.velocity.x = hv.x
			player.velocity.z = hv.z
		else:
			# на земле — обычный быстрый набор к wish*speed, но резче
			var ground_k := 26.0
			player.velocity.x = lerp(player.velocity.x, wish.x * speed, clamp(ground_k * delta, 0.0, 1.0))
			player.velocity.z = lerp(player.velocity.z, wish.z * speed, clamp(ground_k * delta, 0.0, 1.0))
	else:
		player.velocity.x = lerp(player.velocity.x, wish.x * speed, clamp(k * delta, 0.0, 1.0))
		player.velocity.z = lerp(player.velocity.z, wish.z * speed, clamp(k * delta, 0.0, 1.0))

	if not player.is_on_floor():
		player.velocity.y -= state["gravity"] * delta
	elif Input.is_key_pressed(KEY_SPACE):
		player.velocity.y = 7.3
		if abh_active:
			# не терять горизонтальную скорость при отталкивании
			var keep := Vector3(player.velocity.x, 0.0, player.velocity.z)
			if keep.length() > 0.1:
				player.velocity.x = keep.x
				player.velocity.z = keep.z
	player.move_and_slide()
	for i in range(player.get_slide_collision_count()):
		var sc := player.get_slide_collision(i)
		var other = sc.get_collider()
		if other is RigidBody3D and other.has_meta("ent"):
			var pd: Vector3 = -sc.get_normal()
			pd.y = 0.25
			var ent = other.get_meta("ent")
			if ent is Dictionary and not ent.get("held", false):
				var v: Vector3 = other.linear_velocity
				v += pd * 5.0 * delta
				v = v.limit_length(6.0)
				other.linear_velocity = v
	if player.global_position.y < -8:
		player.global_position = _player_spawn(state["map"]) + Vector3(0, 0.05, 0)
	_update_bots(delta)
	_update_ally_bots(delta)


func _process(delta: float) -> void:
	_autosave(delta)
	if cross != null and is_instance_valid(cross):
		cross.scale = Vector2(cross_scale, cross_scale)
	var vp2 := get_viewport()
	if vp2 != null:
		vp2.content_scale_factor = ui_scale
	_tick_mines(delta)
	_tick_zones(delta)
	_update_bot_grenades(delta)
	_update_live_grenades(delta)
	_update_decals(delta)
	_update_hostage(delta)
	if state["mode"] == "playing" and not state["paused"]:
		if state["game_mode"] == "survival":
			state["wave_t"] = float(state["wave_t"]) + delta
			if float(state["wave_t"]) >= 15.0:
				state["wave_t"] = 0.0
				state["wave"] = int(state["wave"]) + 1
				spawn_bot(_duel_bot_spawn(state["map"]), "ЧИПС-%d" % (bots.size() + 1))
				_feed("волна %d" % int(state["wave"]))
		elif state["game_mode"] == "capture":
			var cp := player.global_position
			if Vector2(cp.x, cp.z).length() < 7.0:
				state["cap_t"] = float(state["cap_t"]) + delta
				if float(state["cap_t"]) >= 30.0:
					_match_end(true)
			else:
				state["cap_t"] = maxf(0.0, float(state["cap_t"]) - delta * 0.5)
	if net_mode != "off" and (state["mod_inf"] or state["mod_nodelay"] or state["mod_dmg"] > 0.0):
		state["mod_inf"] = false
		state["mod_nodelay"] = false
		state["mod_dmg"] = 0.0
		if is_instance_valid(mod_toggle):
			_update_mod_button()
	log_flush_cd = maxf(0.0, log_flush_cd - delta)
	if log_buf.size() > 0 and log_flush_cd <= 0.0:
		_flush_log()
	var rt_was := reload_t
	fire_cd = max(0.0, fire_cd - delta)
	reload_t = max(0.0, reload_t - delta)
	if rt_was > 0.0 and reload_t > 0.0 and reload_total > 0.0 and reload_need > 0:
		var done_n: int = int(floor(float(reload_need) * (1.0 - reload_t / reload_total)))
		if done_n > reload_done_count:
			reload_done_count = done_n
			ammo[weapon] = reload_start_ammo + done_n
	if rt_was > 0.0 and reload_t <= 0.0:
		_on_reload_done()
	if noise_t > 0.0:
		noise_t = maxf(0.0, noise_t - delta)
	invuln = max(0.0, invuln - delta)
	var want_aim: float = 1.0 if (aiming and weapon != "portal" and weapon != "bomb" and weapon != "knife" and not third_person) else 0.0
	aim_t = move_toward(aim_t, want_aim, delta * 6.0)
	var base_fov: float = float(state.get("fov", 75.0))
	if aim_t > 0.0:
		var zoomed: float = 26.0 if weapon == "sniper" else base_fov * 0.72
		cam.fov = lerp(base_fov, zoomed, aim_t)
	else:
		cam.fov = base_fov
	var sniper_aim: bool = weapon == "sniper" and aim_t > 0.45 and not third_person
	if scope != null:
		scope.visible = sniper_aim
	if cross != null and cross.visible != (not sniper_aim) and state["mode"] == "playing":
		cross.visible = not sniper_aim
	if sniper_aim and scope_bars.size() == 4 and scope_cross.size() == 2:
		var sz: Vector2 = get_viewport().get_visible_rect().size
		var band: float = sz.y * 0.38
		var side: float = sz.x * 0.30
		scope_bars[0].position = Vector2(0, 0)
		scope_bars[0].size = Vector2(sz.x, band)
		scope_bars[1].position = Vector2(0, sz.y - band)
		scope_bars[1].size = Vector2(sz.x, band)
		scope_bars[2].position = Vector2(0, band)
		scope_bars[2].size = Vector2(side, sz.y - band * 2.0)
		scope_bars[3].position = Vector2(sz.x - side, band)
		scope_bars[3].size = Vector2(side, sz.y - band * 2.0)
		var c: Vector2 = sz * 0.5
		scope_cross[0].position = Vector2(c.x - 16.0, c.y)
		scope_cross[0].size = Vector2(32, 1)
		scope_cross[1].position = Vector2(c.x, c.y - 16.0)
		scope_cross[1].size = Vector2(1, 32)
	if is_instance_valid(vm):
		vm.visible = not third_person and aim_t < 0.6
	equip_t = max(0.0, equip_t - delta)
	slash_t = max(0.0, slash_t - delta)
	if weapon == "knife":
		knife_target = 1.0 if equip_t <= 0.15 else 0.0
	else:
		knife_target = 0.0
	knife_open = lerp(knife_open, knife_target, clampf(delta * 9.0, 0.0, 1.0))
	knife_twirl = lerp(knife_twirl, 0.0, clampf(delta * 3.0, 0.0, 1.0))
	flash_t = max(0.0, flash_t - delta)
	shake = max(0.0, shake - delta * 3.0)
	recoil_p *= exp(-7.5 * delta)
	recoil_y *= exp(-7.5 * delta)
	heat *= exp(-2.2 * delta)
	_music_duck_tick(delta)
	if state["console"] and not console_input.has_focus():
		console_input.grab_focus()
		console_input.caret_column = console_input.text.length()
	if state["console"]:
		if console_input.text.begins_with("`"):
			console_input.text = console_input.text.substr(1)
			console_input.caret_column = console_input.text.length()
		elif console_input.text.begins_with("ё"):
			console_input.text = console_input.text.substr(1)
			console_input.caret_column = console_input.text.length()
	if split and cam_v1 != null and cam_v2 != null:
		cam_v1.global_transform = cam.global_transform
		if p2 != null and is_instance_valid(p2):
			var eye := 1.0 if p2_crouch else 1.55
			cam_v2.global_position = p2.global_position + Vector3(0.0, eye, 0.0)
			cam_v2.rotation = Vector3(p2_pitch, p2_yaw, 0.0)
	if state["mode"] != "playing" or state["paused"] or state["console"]:
		return
	killcam_t = maxf(0.0, killcam_t - delta / maxf(0.01, Engine.time_scale))
	if killcam_t <= 0.0 and Engine.time_scale != 1.0:
		Engine.time_scale = 1.0
	if not alive:
		respawn_t -= delta / maxf(0.01, Engine.time_scale)
		_update_death_screen()
		if respawn_t <= 0:
			respawn_player()
		_update_enemies(delta)
		return
	var reload_tilt := 0.0
	if reload_t > 0:
		reload_tilt = sin((1.0 - reload_t / weapons[weapon]["reload"]) * PI) * 0.12
	cam.rotation.x = clamp(pitch + recoil_p + reload_tilt, -1.5, 1.5)
	cam.rotation.y = recoil_y
	lean_amount = lerpf(lean_amount, 0.0, clampf(delta * 6.0, 0.0, 1.0))
	cam.rotation.z = -lean_amount * 0.35
	if mouse_down and weapons[weapon]["auto"]:
		if fire_mode == "auto":
			try_fire(false)
		elif fire_mode == "burst" and burst_left > 0 and fire_cd <= 0.0 and reload_t <= 0.0:
			try_fire(false)
			burst_left -= 1
	hp = min(100.0, hp + 0.5 * delta)
	_update_enemies(delta)
	for pk in pickups.duplicate():
		if is_instance_valid(pk["node"]) and player.global_position.distance_to(pk["node"].global_position) < 1.2:
			collect_pickup(pk["node"])
	_update_props(delta)
	_update_portals(delta)
	_update_bomb(delta)
	_try_defuse(delta)
	_ac_check(delta)
	_update_rounds(delta)
	_update_thrown_weapons(delta)
	_update_effects(delta)
	_update_tracers(delta)
	if hm_t > 0.0:
		hm_t -= delta
		if hm_t <= 0.0:
			for hp in hm_parts:
				if is_instance_valid(hp):
					hp.visible = false
	if killfeed_t > 0.0:
		killfeed_t -= delta
		if lbl_killfeed != null and is_instance_valid(lbl_killfeed):
			lbl_killfeed.text = _killfeed_text()
			lbl_killfeed.visible = true
		if killfeed_t <= 0.0 and lbl_killfeed != null and is_instance_valid(lbl_killfeed):
			lbl_killfeed.visible = false
			killfeed.clear()
	if feed_t > 0.0:
		feed_t -= delta
		if feed_t <= 0.0 and lbl_feed != null and is_instance_valid(lbl_feed):
			lbl_feed.visible = false
	if flash_blind > 0.0:
		flash_blind = maxf(0.0, flash_blind - delta)
		if blind_overlay != null and is_instance_valid(blind_overlay):
			blind_overlay.color = Color(1, 1, 1, clampf(flash_blind / 2.2, 0.0, 0.95))
	elif blind_overlay != null and is_instance_valid(blind_overlay) and blind_overlay.color.a > 0.0:
		blind_overlay.color = Color(1, 1, 1, 0)
	hud_timer -= delta
	if hud_timer <= 0.0:
		hud_timer = 0.1
		_update_hud(delta)
	_update_viewmodel(delta)
	if net_mode != "off":
		for id in players.keys():
			var pd = players[id]
			if pd.get("dead_t", 0.0) > 0.0:
				pd["dead_t"] -= delta
				if pd["dead_t"] <= 0.0 and pd.get("node") != null and is_instance_valid(pd["node"]):
					pd["node"].visible = true
		net_acc += delta
		if net_acc >= 0.05:
			net_acc = 0.0
			rpc("net_move", player.global_position, yaw)


func _update_viewmodel(delta: float) -> void:
	var sway := Vector3(sin(Time.get_ticks_msec() * 0.004) * 0.006, cos(Time.get_ticks_msec() * 0.005) * 0.004, 0)
	var kick := sin(flash_t / 0.05 * PI) * 0.04 if flash_t > 0 else 0.0
	vm.position = Vector3(0.26, -0.26, -0.55) + sway - Vector3(0, kick, kick * 1.5)
	vm.rotation = Vector3(0.02, 0.12, 0)
	if weapon == "knife":
		var raw: float = 1.0 - min(1.0, equip_t / 0.7)
		var ep: float = raw * raw * (3.0 - 2.0 * raw)
		vm.rotation.z = -ep * PI * 2.0
		vm.rotation.y = 0.12 + sin(ep * PI) * 0.4
		vm.position.y += sin(ep * PI) * 0.14
		vm.position.z += sin(ep * PI) * 0.06

		if slash_t > 0:
			var q := 1.0 - slash_t / 0.35
			var sw := sin(q * PI)
			vm.rotation.z += sw * 1.1
			vm.rotation.y -= sw * 0.45
			vm.position.x -= sw * 0.12
	if reload_t > 0.0 and reload_total > 0.0:
		var rp2: float = clampf(1.0 - reload_t / reload_total, 0.0, 1.0)
		vm.position += Vector3(0.0, -0.14 * sin(rp2 * PI), 0.03 * sin(rp2 * PI))
		vm.rotation.x += -0.35 * sin(rp2 * PI)
	if equip_t > 0.0 and weapon != "knife":
		var eq2: float = clampf(equip_t / 0.7, 0.0, 1.0)
		vm.position += Vector3(0.08 * eq2, -0.16 * eq2, 0.0)
		vm.rotation.x += -0.3 * eq2
	if reload_t > 0 and vm_mag != null:
		var w = weapons[weapon]
		var rp: float = 1.0 - reload_t / float(w["reload"])
		var mag_dy := 0.0
		if rp > 0.15 and rp < 0.6:
			mag_dy = -smooth(rp, 0.15, 0.6) * 0.32
		elif rp >= 0.6 and rp < 0.8:
			mag_dy = -(1.0 - smooth(rp, 0.6, 0.8)) * 0.32
		vm_mag.position.y = -0.10 + mag_dy


func smooth(t: float, a: float, b: float) -> float:
	var x: float = clamp((t - a) / (b - a), 0.0, 1.0)
	return x * x * (3.0 - 2.0 * x)


func try_fire(alt: bool) -> void:
	if not alive or state["mode"] != "playing" or state["paused"] or state["console"]:
		return
	if reload_t > 0 or fire_cd > 0:
		return
	var w = weapons[weapon]
	if w["melee"]:
		knife_attack()
		return
	if w["bomb"]:
		plant_bomb()
		return
	if w["portal"]:
		fire_cd = 0.3
		fire_portal(alt)
		flash_t = 0.05
		return
	shots_fired += 1
	if state["mod_inf"]:
		ammo[weapon] = int(weapons[weapon]["mag"])
	if ammo[weapon] <= 0:
		start_reload()
		return
	ammo[weapon] -= 1
	fire_cd = 0.0 if state["mod_nodelay"] else (60.0 / maxf(60.0, float(w["rpm"])))
	var dmg: float = w["dmg"] if not state["mod_dmg"] > 0.0 else state["mod_dmg"]
	var spread: float = w["spread"] + heat * w["spread"] * 1.9
	if not player.is_on_floor():
		spread += 0.03
	if crouch:
		spread *= 0.6
	var from := cam.global_position
	var base_dir := -cam.global_transform.basis.z
	var muzzle: Vector3 = from + cam.global_transform.basis.x * 0.18 - cam.global_transform.basis.y * 0.14 + base_dir * 0.55
	var pellets: int = int(w.get("pellets", 1))
	for _pi in range(pellets):
		var pdmg: float = dmg
		var dir := base_dir
		dir = (dir + cam.global_transform.basis.x * randf_range(-spread, spread) + cam.global_transform.basis.y * randf_range(-spread, spread)).normalized()
		var q := PhysicsRayQueryParameters3D.create(from, from + dir * 220.0)
		q.exclude = [player.get_rid()]
		var hit := get_world_3d().direct_space_state.intersect_ray(q)
		var _hd: float = 220.0
		if hit:
			_hd = from.distance_to(hit["position"])
		_ally_fire_check(from, dir, _hd, pdmg)
		if hit:
			var col = hit["collider"]
			var hit_local: bool = false
			var zone_mult := 1.0
			if col != null and col.has_meta("bot"):
				var bp: Vector3 = col.global_position
				var hy: float = hit["position"].y - bp.y
				if hy > 1.34:
					hit_local = true
					zone_mult = 3.0
				elif hy < 0.62:
					zone_mult = 0.75
			elif col != null and col.has_meta("ent"):
				var ed = col.get_meta("ent")
				if ed != null and ed.get("node") != null:
					var sz: float = 1.0
					if ed["node"] is CharacterBody3D:
						for c in ed["node"].get_children():
							if c is CollisionShape3D and c.shape is CapsuleShape3D:
								sz = float(c.shape.height)
								break
					hit_local = hit["position"].y - ed["node"].global_position.y > sz * 0.78
					if hit_local:
						zone_mult = 2.2
			pdmg *= zone_mult
			if hit_local:
				_hitmarker("kill")
			else:
				_hitmarker("hit")
			if col != null and col.has_meta("pid"):
				rpc("net_hit", int(col.get_meta("pid")), pdmg, my_id)
			elif col != null and col.has_meta("p2"):
				hurt_p2(pdmg)
			elif col != null and col.has_meta("bot"):
				damage_bot(col.get_meta("bot"), pdmg)
			elif col != null and col.has_meta("ent"):
				damage_entity(col.get_meta("ent"), pdmg)
				if col is RigidBody3D:
					col.apply_impulse(dir * 2.5, hit["position"] - col.global_position)
			else:
				_spawn_decal(hit["position"], hit.get("normal", Vector3.UP))
				if col != null:
					var pstart: Vector3 = hit["position"] + dir * 0.35
					var pq := PhysicsRayQueryParameters3D.create(pstart, pstart + dir * 2.8)
					pq.exclude = [player.get_rid()]
					var phit := get_world_3d().direct_space_state.intersect_ray(pq)
					if phit:
						var pcol = phit["collider"]
						if pcol != null and pcol.has_meta("bot"):
							damage_bot(pcol.get_meta("bot"), pdmg * 0.55)
							_spawn_spark(phit["position"], Color("e8d9a8"))
							_feed("пробитие стены")
							_hitmarker("hit")
						elif pcol != null and pcol.has_meta("ent"):
							damage_entity(pcol.get_meta("ent"), pdmg * 0.5)
							_spawn_spark(phit["position"], Color("e8d9a8"))
			_spawn_spark(hit["position"], Color("e8d9a8"))
			if col != null and col.has_meta("p2"):
				_spawn_tracer(muzzle, from + dir * 45.0, Color("ffd0a0"))
			else:
				_spawn_tracer(muzzle, hit["position"], Color("ffe38a"))
		else:
			_spawn_tracer(muzzle, from + dir * 80.0, Color("ffe38a"))
			_hitmarker("miss")
	_play_sfx("shot")
	noise_pos = player.global_position
	noise_t = 0.6
	flash_t = 0.05
	recoil_p += float(w["kick"]) * randf_range(0.6, 1.3) * (0.85 if xp >= 3000 else 1.0)
	recoil_y += randf_range(-0.5, 0.5) * w["kick"] * 0.9
	heat = min(1.2, heat + 0.22)
	cam.rotation.x = clamp(pitch + recoil_p, -1.5, 1.5)
	cam.rotation.y = recoil_y
	_update_hud(0)


func knife_attack() -> void:
	fire_cd = 0.42
	slash_t = 0.35
	var from := cam.global_position
	var dir := -cam.global_transform.basis.z
	var q := PhysicsRayQueryParameters3D.create(from, from + dir * 2.6)
	q.exclude = [player.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if hit:
		var col = hit["collider"]
		if col != null and col.has_meta("bot"):
			damage_bot(col.get_meta("bot"), 70.0)
			_spawn_spark(hit["position"], Color("a82424"))
			_play_sfx("hit")
		elif col != null and col.has_meta("ent"):
			damage_entity(col.get_meta("ent"), 70.0)
			_spawn_spark(hit["position"], Color("c9bfa2"))


func start_reload() -> void:
	var w = weapons[weapon]
	if w["portal"] or w["melee"] or w["bomb"]:
		return
	if reload_t > 0:
		return
	if ammo[weapon] >= w["mag"]:
		return
	reload_t = float(w["reload"]) * (0.75 if xp >= 1200 else 1.0)
	reload_total = reload_t
	reload_start_ammo = int(ammo[weapon])
	reload_need = int(w["mag"]) - int(ammo[weapon])
	reload_done_count = 0
	_play_sfx("reload")


func _on_reload_done() -> void:
	var w = weapons[weapon]
	if w["portal"] or w["melee"] or w["bomb"]:
		return
	ammo[weapon] = int(w["mag"])
	reload_total = 0.0
	reload_need = 0
	reload_done_count = 0
	_feed("-перезарядка-%s" % str(w["name"]))


func _refill_mag() -> void:
	ammo["rifle"] = int(weapons["rifle"]["mag"])
	ammo["pistol"] = int(weapons["pistol"]["mag"])


func use_key() -> void:
	if not alive or state["mode"] != "playing" or state["console"]:
		return
	if carried != null:
		drop_carried()
		return
	var from := cam.global_position
	var dir := -cam.global_transform.basis.z
	var q := PhysicsRayQueryParameters3D.create(from, from + dir * 3.4, 0xFFFFFFFF, [player.get_rid()])
	q.collide_with_areas = true
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if not hit:
		return
	var col = hit["collider"]
	if col == null:
		return
	if col.has_meta("pickup"):
		collect_pickup(col.get_meta("pickup"))
	elif col.has_meta("ent") and col.get_meta("ent")["kind"] == "prop":
		pick_up(col.get_meta("ent"))
	elif col.has_meta("stash"):
		_use_stash()



func _mm_rot(v: Vector2, ang: float) -> Vector2:
	var c := cos(ang)
	var sn := sin(ang)
	return Vector2(v.x * c - v.y * sn, v.x * sn + v.y * c)


func _draw_minimap() -> void:
	if minimap == null:
		return
	var sz := minimap.size
	minimap.draw_rect(Rect2(Vector2.ZERO, sz), Color(0.03, 0.04, 0.04, 0.85))
	if minimap_blocks.is_empty():
		return
	var mn := Vector2(INF, INF)
	var mx := Vector2(-INF, -INF)
	for b in minimap_blocks:
		var hw: float = float(b[2]) * 0.5
		var hd: float = float(b[3]) * 0.5
		mn.x = min(mn.x, float(b[0]) - hw)
		mn.y = min(mn.y, float(b[1]) - hd)
		mx.x = max(mx.x, float(b[0]) + hw)
		mx.y = max(mx.y, float(b[1]) + hd)
	var span := mx - mn
	var span_max: float = max(span.x, span.y)
	if span_max <= 0.01:
		return
	var ppos: Vector2 = Vector2(player.global_position.x, player.global_position.z)
	var k: float = (sz.x - 6.0) / span_max * 1.35
	var center: Vector2 = sz * 0.5
	var min_w: float = 1.0 / k
	minimap.draw_set_transform(center, yaw, Vector2(k, k))
	for b in minimap_blocks:
		var hw: float = float(b[2]) * 0.5
		var hd: float = float(b[3]) * 0.5
		var bx: float = float(b[0]) - ppos.x
		var bz: float = float(b[1]) - ppos.y
		var col := Color(str(b[4]))
		col.a = 0.55
		minimap.draw_rect(Rect2(Vector2(bx - hw, bz - hd), Vector2(max(min_w, hw * 2.0), max(min_w, hd * 2.0))), col)
	minimap.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var view := Rect2(Vector2.ZERO, sz)
	minimap.draw_circle(center, 3.2, Color(0.45, 1.0, 0.55))
	minimap.draw_line(center, center + Vector2(0.0, -7.0), Color(0.45, 1.0, 0.55), 1.6)
	for a in ally_bots:
		if not is_instance_valid(a.get("node")):
			continue
		var apw: Vector2 = Vector2(a["node"].global_position.x, a["node"].global_position.z) - ppos
		var ap: Vector2 = center + _mm_rot(apw, yaw) * k
		if view.has_point(ap):
			minimap.draw_circle(ap, 2.4, Color(0.45, 0.72, 1.0))
	if state["game_mode"] == "buy":
		for e in enemies:
			if not is_instance_valid(e.get("node")):
				continue
			var epw: Vector2 = Vector2(e["node"].global_position.x, e["node"].global_position.z) - ppos
			var ep: Vector2 = center + _mm_rot(epw, yaw) * k
			if view.has_point(ep):
				minimap.draw_circle(ep, 2.6, Color(0.95, 0.28, 0.22))
	var font := ThemeDB.fallback_font
	for z in minimap_zones:
		var zpw: Vector2 = z[0] - ppos
		var zp: Vector2 = center + _mm_rot(zpw, yaw) * k
		if view.has_point(zp):
			minimap.draw_string(font, zp + Vector2(-4.0, 3.0), str(z[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.72, 0.9, 1.0))
	for b in bots:
		if not is_instance_valid(b.get("node")) or bool(b.get("dead", false)):
			continue
		if float(b.get("spotted", 0.0)) <= 0.0 and float(b.get("new_t", 0.0)) <= 0.0:
			continue
		var bpw: Vector2 = Vector2(b["node"].global_position.x, b["node"].global_position.z) - ppos
		var bp: Vector2 = center + _mm_rot(bpw, yaw) * k
		if not view.has_point(bp):
			continue
		minimap.draw_circle(bp, 2.4, Color(0.98, 0.45, 0.2))
		if float(b.get("new_t", 0.0)) > 0.0:
			minimap.draw_arc(bp, 5.5, 0.0, TAU, 16, Color(1.0, 0.85, 0.3), 1.4)
			minimap.draw_string(font, bp + Vector2(6.0, -4.0), str(b.get("name", "бот")), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(1.0, 0.85, 0.3))
	if bomb != null:
		var bpw2: Vector2 = Vector2(bomb["pos"].x, bomb["pos"].z) - ppos
		var bsp: Vector2 = center + _mm_rot(bpw2, yaw) * k
		if view.has_point(bsp):
			minimap.draw_circle(bsp, 3.0, Color(1.0, 0.7, 0.2))

func _update_hud(delta: float) -> void:
	lbl_hp.text = ("P1 %d" % int(max(0, hp))) if split else str(int(max(0, hp)))
	if lbl_p2hp != null:
		lbl_p2hp.visible = split
		if split:
			lbl_p2hp.text = "P2 %d" % int(max(0, p2_hp))
	var w = weapons[weapon]
	lbl_wname.text = w["name"]
	if w["melee"] or w["bomb"]:
		lbl_ammo.text = "—"
	elif w["portal"]:
		lbl_ammo.text = "∞"
	else:
		if state["inf_ammo"]:
			lbl_ammo.text = "%d ∞" % ammo[weapon]
		else:
			lbl_ammo.text = str(ammo[weapon])
	if lbl_money != null:
		lbl_money.visible = state["game_mode"] == "buy"
		lbl_money.text = "$%d" % int(state["money"])
	if lbl_map != null:
		var _mode_name := "СВОБОДНЫЙ" if state["game_mode"] == "free" else ("ЗАКУПКА" if state["game_mode"] == "buy" else "ДЕЗМАТЧ")
		var _team_tag := "T" if str(state["team"]) == "t" else "CT"
		lbl_map.text = str(state["map"]).to_upper() + "  ·  " + _team_tag + "  ·  " + _mode_name + (("  ·  РАУНД %d/24 %d:%d" % [int(state.get("round", 1)), int(state.get("round_wins", 0)), int(state.get("round_losses", 0))]) if state["game_mode"] == "buy" or bool(state.get("duel", false)) else "")
		lbl_map.text += "  ·  БРОНЯ %d" % int(armor)
		if state["game_mode"] == "buy":
			var _lim2: float = 20.0 if int(state.get("round", 1)) == 1 else float(state.get("round_limit", 115))
			lbl_map.text += "  ·  %dс" % int(max(0.0, _lim2 - float(state.get("round_t", 0.0))))
	if net_mode != "off":
		lbl_kills.text = _t("ФРАГИ %d", "FRAGS %d") % scores.get(my_id, 0)
	elif state["game_mode"] == "dm" or state["game_mode"] == "buy":
		lbl_kills.text = _t("ФРАГИ %d / %d", "FRAGS %d / %d") % [state["kills"], int(state.get("match_kills", 5))]
	else:
		lbl_kills.text = _t("ФРАГИ %d", "FRAGS %d") % state["kills"]
	lbl_fps.text = "%d FPS" % Engine.get_frames_per_second() if state["show_fps"] else ""
	if state["show_speedo"]:
		var hs := Vector2(player.velocity.x, player.velocity.z).length()
		lbl_speedo.text = "%.1f м/с" % hs
		lbl_speedo.add_theme_color_override("font_color", Color("ff7a6e") if hs > 22.0 else Color("8ff2a4"))
	else:
		lbl_speedo.text = ""
	var hint := ""
	if bomb != null and str(state["team"]) == "ct":
		hint = "C4: %.1f c — E рядом, чтобы обезвредить" % float(bomb["t"])
	elif bomb != null:
		hint = "C4: %.1f c" % float(bomb["t"])
	if state["game_mode"] == "buy" and not state["buy_open"] and bomb == null:
		hint = _t("B — закупка · $%d · раунд %d/24  %d:%d", "B — buy · $%d · round %d/8  %d:%d") % [state["money"], int(state.get("round",1)), int(state.get("round_wins",0)), int(state.get("round_losses",0))]
	if carried != null:
		hint = "ЛКМ — бросить · E — отпустить"
	elif weapon == "knife":
		hint = "ЛКМ — удар"
	elif weapon == "bomb":
		if bomb != null:
			hint = "C4: %.1f c" % bomb["t"]
		else:
			hint = "ЛКМ — установить C4"
	elif weapon == "portal":
		hint = "ЛКМ — оранжевый · ПКМ — синий"
	elif reload_t > 0:
		hint = "ПЕРЕЗАРЯДКА"
	elif ammo[weapon] <= 6 and not state["inf_ammo"]:
		hint = "МАЛО ПАТРОНОВ — R"
	lbl_hint.text = hint
	hit_label.visible = flash_t > 0
	if minimap != null and is_instance_valid(minimap):
		minimap.visible = alive and state["mode"] == "playing"
		if minimap.visible:
			minimap.queue_redraw()


func _rank_for(xp_val: int) -> String:
	if xp_val >= 15000:
		return "ЛЕГЕНДА"
	elif xp_val >= 7000:
		return "МАСТЕР"
	elif xp_val >= 3000:
		return "ВЕТЕРАН"
	elif xp_val >= 1200:
		return "СЕРЖАНТ"
	elif xp_val >= 400:
		return "РЯДОВОЙ"
	return "НОВИЧОК"


func _update_rank() -> void:
	var old_rank := rank_name
	rank_name = _rank_for(xp)
	if old_rank != "" and old_rank != rank_name:
		_feed("новый ранг: %s" % rank_name)
		_play_sfx("win")
	_season_grant()


func _season_grant() -> void:
	var lvl := _season_level()
	for r in [[2, "skin_blue", "синий"], [3, "skin_green", "зелёный"], [5, "skin_gold", "золото"], [7, "skin_void", "пустота"]]:
		if lvl >= int(r[0]) and not ach_unlocked.has(str(r[1])):
			ach_unlocked.append(str(r[1]))
			_feed("сезонная награда: скин %s" % str(r[2]))
			_save_achievements()


func _skin_color() -> Color:
	match weapon_skin:
		"red":
			return Color("c8322a")
		"blue":
			return Color("2a6ec8")
		"gold":
			return Color("c8a02a")
		"green":
			return Color("2ac868")
		"void":
			return Color("6a2ac8")
		"neon":
			return Color("00e5ff")
		"camo":
			return Color("6b7a4a")
	return Color("2e3238")


func cycle_skin() -> void:
	var order := ["default", "red", "blue", "gold", "green"]
	var i := order.find(weapon_skin)
	weapon_skin = order[(i + 1) % order.size()]
	rebuild_viewmodel()
	_save_profile()
	_feed("скин: %s" % weapon_skin)

func _spawn_allies(name: String) -> void:
	if bool(state.get("duel", false)) or bool(state.get("training", false)) or str(state["game_mode"]) == "free":
		return
	var base := _player_spawn(name)
	var acount: int = 4 if bool(state.get("comp5", false)) else 2
	for i in range(acount):
		spawn_ally_bot(base + Vector3(1.1 * (i + 1), 0.05, 1.1 * ((i % 2) * 2 - 1)), "СОЮЗНИК-%d" % (i + 1))


func spawn_ally_bot(pos: Vector3, bname: String) -> void:
	var b := CharacterBody3D.new()
	b.collision_layer = 0
	b.collision_mask = 1
	b.position = pos
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.32
	cap.height = 1.75
	cs.shape = cap
	cs.position.y = 0.9
	b.add_child(cs)
	var torso := MeshInstance3D.new()
	var tb := BoxMesh.new()
	tb.size = Vector3(0.52, 0.64, 0.34)
	torso.mesh = tb
	torso.position.y = 1.03
	var tm := StandardMaterial3D.new()
	tm.albedo_color = Color("3f6f9a")
	torso.material_override = tm
	b.add_child(torso)
	var head := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.18
	sm.height = 0.36
	head.mesh = sm
	head.position.y = 1.52
	var hm := StandardMaterial3D.new()
	hm.albedo_color = Color("d2a06a")
	head.material_override = hm
	b.add_child(head)
	var gun := MeshInstance3D.new()
	var gb := BoxMesh.new()
	gb.size = Vector3(0.08, 0.1, 0.52)
	gun.mesh = gb
	gun.position = Vector3(0.16, 1.12, -0.36)
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color("2c3138")
	gun.material_override = gm
	b.add_child(gun)
	add_child(b)
	ally_bots.append({"node": b, "name": bname, "cd": randf_range(0.4, 0.9), "spawn": pos, "hp": 100.0})


func _update_ally_bots(delta: float) -> void:
	for a in ally_bots:
		if not is_instance_valid(a.get("node")):
			continue
		var node: CharacterBody3D = a["node"]
		var ppos := player.global_position
		var to_p := ppos - node.global_position
		to_p.y = 0.0
		var dp := to_p.length()
		var target = null
		var best := 26.0
		for eb in bots:
			if eb["dead"] or not is_instance_valid(eb["node"]):
				continue
			var d: float = eb["node"].global_position.distance_to(node.global_position)
			if d < best:
				var lq := PhysicsRayQueryParameters3D.create(node.global_position + Vector3(0, 1.4, 0), eb["node"].global_position + Vector3(0, 1.1, 0), 1, [node.get_rid(), eb["node"].get_rid()])
				var lhit := get_world_3d().direct_space_state.intersect_ray(lq)
				if lhit.is_empty():
					best = d
					target = eb
		var move_dir := Vector3.ZERO
		if target != null:
			var tp: Vector3 = target["node"].global_position
			var to_t := tp - node.global_position
			to_t.y = 0.0
			if to_t.length() > 9.0:
				move_dir = to_t.normalized()
			elif dp > 9.0:
				move_dir = to_p.normalized()
			elif to_t.length() < 4.0:
				move_dir = -to_t.normalized()
			if to_t.length() > 0.1:
				node.look_at(node.global_position + to_t, Vector3.UP)
		elif dp > 6.0:
			move_dir = to_p.normalized()
		elif dp < 2.2:
			move_dir = -to_p.normalized()
		if move_dir.length() > 0.1:
			var avoid_q := PhysicsRayQueryParameters3D.create(node.global_position + Vector3(0, 0.7, 0), node.global_position + Vector3(0, 0.7, 0) + move_dir * 1.4, 1, [node.get_rid()])
			if not get_world_3d().direct_space_state.intersect_ray(avoid_q).is_empty():
				move_dir = move_dir.cross(Vector3.UP).normalized() * (1.0 if int(node.get_instance_id()) % 2 == 0 else -1.0)
			if target == null:
				node.look_at(node.global_position + move_dir, Vector3.UP)
		node.velocity = Vector3(move_dir.x * 3.6, node.velocity.y, move_dir.z * 3.6)
		if node.is_on_floor() and move_dir.length() > 0.1:
			var jq := PhysicsRayQueryParameters3D.create(node.global_position + Vector3(0, 0.6, 0), node.global_position + Vector3(0, 0.6, 0) + move_dir * 1.3, 1, [node.get_rid()])
			if not get_world_3d().direct_space_state.intersect_ray(jq).is_empty():
				node.velocity.y = 7.0
		if not node.is_on_floor():
			node.velocity.y -= 20.0 * delta
		node.move_and_slide()
		a["cd"] = float(a.get("cd", 0.8)) - delta
		if target != null and float(a["cd"]) <= 0.0:
			a["cd"] = randf_range(0.55, 0.95)
			var from := node.global_position + Vector3(0, 1.35, 0)
			var tpos: Vector3 = target["node"].global_position + Vector3(0, 1.1, 0)
			var q := PhysicsRayQueryParameters3D.create(from, tpos, 1, [node.get_rid(), target["node"].get_rid()])
			var hit := get_world_3d().direct_space_state.intersect_ray(q)
			if hit.is_empty():
				_spawn_tracer(from, tpos, Color("9fd4ff"))
				_play_sfx("enemy")
				target["hp"] = maxf(12.0, float(target["hp"]) - 14.0)
				_spawn_blood(tpos, 10.0)


func damage_bot(b, dmg: float) -> void:
	if b["dead"]:
		return
	b["hp"] -= dmg
	flash_t = 0.05
	b["last_dmg"] = dmg
	hits_landed += 1
	damage_dealt += maxf(0.0, dmg)
	_spawn_blood(b["node"].global_position + Vector3(0, 1.1, 0), dmg)
	if b["hp"] <= 0:
		kill_bot(b)


func _use_stash() -> void:
	if state["game_mode"] != "buy":
		_show_hint("склад только в режиме с закупкой")
		return
	var cost := 250
	if int(state["money"]) < cost:
		_show_hint("для склада нужно $%d" % cost)
		return
	state["money"] = int(state["money"]) - cost
	ammo["rifle"] = int(weapons["rifle"]["mag"]) * 2
	ammo["pistol"] = int(weapons["pistol"]["mag"]) * 2
	ammo["shotgun"] = int(weapons["shotgun"]["mag"]) * 2
	ammo["sniper"] = int(weapons["sniper"]["mag"]) * 2
	hp = 100.0
	_feed("склад: патроны и здоровье")
	_play_sfx("reload")


func _spawn_stash() -> void:
	for c in level_root.get_children():
		if c.has_meta("stash"):
			c.queue_free()
	stash_ready = false
	if state["game_mode"] != "buy":
		return
	var pos := Vector3(0, 0, 0)
	match str(state["map"]):
		"train":
			pos = Vector3(-21, 1.1, -24)
		"arena":
			pos = Vector3(-22, 0.6, 22)
		"arena1v1":
			pos = Vector3(-8, 0.6, -6)
		"mirage":
			pos = Vector3(43.78, 3.6, 15.19)
		_:
			pos = Vector3(-2.3, 1.9, -2)
	var area := Area3D.new()
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(1.6, 1.4, 1.6)
	cs.shape = bx
	area.add_child(cs)
	level_root.add_child(area)
	area.global_position = pos + Vector3(0, 0.7, 0)
	area.set_meta("stash", true)
	var mi := MeshInstance3D.new()
	var msz := BoxMesh.new()
	msz.size = Vector3(1.0, 0.7, 0.8)
	mi.mesh = msz
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("3f6b3f")
	mi.material_override = m
	area.add_child(mi)
	stash_spot = pos
	stash_ready = true

func _spawn_blood(pos: Vector3, dmg: float) -> void:
	if blood_decals.size() > 40:
		var old = blood_decals.pop_front()
		if is_instance_valid(old):
			old.queue_free()
	var q := PhysicsRayQueryParameters3D.create(pos, pos + Vector3(0, -2.5, 0), 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return
	var dec := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(clampf(0.25 + dmg * 0.01, 0.25, 0.7), clampf(0.25 + dmg * 0.01, 0.25, 0.7))
	dec.mesh = qm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.55, 0.05, 0.05, 0.85)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dec.material_override = m
	level_root.add_child(dec)
	dec.global_position = hit["position"] + Vector3(0, 0.02, 0)
	dec.rotation_degrees.x = -90.0
	dec.rotation_degrees.y = randf_range(0, 360)
	blood_decals.append(dec)


func _spawn_bullet_hole(pos: Vector3, normal: Vector3) -> void:
	if blood_decals.size() > 40:
		var old = blood_decals.pop_front()
		if is_instance_valid(old):
			old.queue_free()
	var hole := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(0.11, 0.11)
	hole.mesh = qm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.15, 0.15, 0.15, 0.9)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	hole.material_override = m
	level_root.add_child(hole)
	hole.global_position = pos + normal * 0.01
	if absf(normal.y) > 0.9:
		hole.rotation_degrees.x = -90.0 if normal.y > 0 else 90.0
	else:
		hole.look_at(pos + normal, Vector3.UP)
	blood_decals.append(hole)


func _killfeed_add(killer: String, victim: String, gun: String) -> void:
	killfeed.append("%s  ~[%s]~  %s" % [killer, gun, victim])
	if killfeed.size() > 5:
		killfeed.pop_front()
	killfeed_t = 5.0


func _killfeed_text() -> String:
	return "`n".join(killfeed)

func kill_bot(b) -> void:
	b["dead"] = true
	b["respawn"] = 2.5
	if is_instance_valid(b["node"]):
		b["node"].visible = false
	state["kills"] += 1
	kill_streak += 1
	if kill_streak > best_streak:
		best_streak = kill_streak
	if kill_streak == 3 or kill_streak == 5 or kill_streak == 10:
		_feed("серия убийств: %d" % kill_streak)
		_play_sfx("win")
		if state["game_mode"] == "buy":
			state["money"] = mini(16000, int(state["money"]) + 100 * kill_streak)
	var head_kill: bool = float(b.get("last_dmg", 0.0)) >= 90.0
	xp_frac += 0.5
	if xp_frac >= 1.0:
		xp += int(floor(xp_frac))
		xp_frac -= floor(xp_frac)
	headshots_total += 1 if head_kill else 0
	daily_kills += 1
	daily_headshots += 1 if head_kill else 0
	_daily_check()
	_save_achievements()
	_check_achievements()
	_update_rank()
	if state["game_mode"] == "buy":
		state["money"] = min(16000, int(state["money"]) + 300)
	_hitmarker("kill")
	var head_hit: bool = float(b.get("last_dmg", 0.0)) >= 90.0
	if head_hit:
		for i in range(10):
			_spawn_spark(b["node"].global_position + Vector3(randf_range(-0.3, 0.3), 1.5, randf_range(-0.3, 0.3)), Color("e02a2a"))
	else:
		for i in range(4):
			_spawn_spark(b["node"].global_position + Vector3(0, 0.9, 0), Color("c23a2a"))
	_killfeed_add(my_nick, str(b.get("name", "ЧИПС")), str(weapons[weapon]["name"]))
	if is_instance_valid(b.get("node")) and randf() < 0.65:
		_spawn_pickup("weapon" if randf() < 0.35 else "ammo", b["node"].global_position + Vector3(0, 0.1, 0))
	if bool(state.get("tournament", false)):
		var tlog: Array = state.get("tourney_log", [])
		tlog.append(str(b.get("name", "ЧИПС")))
		state["tourney_log"] = tlog
		var trnd: int = int(state.get("tourney_round", 1))
		if trnd >= 3:
			state["match_kills"] = state["kills"]
			_win()
			return
		state["tourney_round"] = trnd + 1
		state["kills"] = 0
		state["match_kills"] = 1
		_feed("ТУРНИР: раунд %d/3 пройден · сетка: %s" % [trnd, str(tlog)])
		return
	if bool(state.get("arms_race", false)):
		var chain := ["pistol", "pp", "rifle", "shotgun", "sniper", "revolver", "knife"]
		var ridx: int = int(state.get("race_idx", 0)) + 1
		if ridx >= chain.size():
			_unlock_achievement("arms_race")
			state["match_kills"] = state["kills"]
			_win()
			return
		state["race_idx"] = ridx
		weapon = chain[ridx]
		ammo[weapon] = int(weapons[weapon]["mag"])
		fire_mode = "auto" if bool(weapons[weapon]["auto"]) else "single"
		rebuild_viewmodel()
		_feed("гонка: " + str(weapons[weapon]["name"]))
	if (state["game_mode"] == "dm" or state["game_mode"] == "buy") and state["kills"] >= int(state.get("match_kills", 5)):
		_win()


func _win() -> void:
	if bool(state.get("duel", false)):
		_round_end(true)
		return
	_match_end(true)


func hurt_player(dmg: float) -> void:
	if not alive or state["god"] or invuln > 0:
		return
	if bool(state.get("shield", false)):
		dmg *= 0.25
	if armor > 0.0:
		var absorb_factor: float = 0.35 if bool(state.get("helmet", false)) else 0.5
		var absorbed: float = min(armor, dmg * absorb_factor)
		armor -= absorbed
		dmg -= absorbed
	hp -= dmg
	shake = min(1.0, shake + 0.3)
	if hp <= 0:
		die()


func die() -> void:
	alive = false
	hp = 0
	state["deaths"] += 1
	respawn_t = 3.0
	killcam_t = 1.5
	killcam_look = last_hit_from
	Engine.time_scale = 0.4
	_show_death_screen(true)
	drop_carried()
	if bool(state.get("duel", false)):
		Engine.time_scale = 1.0
		_round_end(false)
		return
	if state["game_mode"] == "survival" or state["game_mode"] == "capture":
		_match_end(false)
		return
	if state["game_mode"] == "buy":
		_feed("вы погибли — раунд проигран")
		_round_end(false)
		return
	if net_mode == "off" and state["game_mode"] != "free" and int(state["deaths"]) >= 15:
		_match_end(false)


func _build_result_screen() -> void:
	result_screen = Control.new()
	result_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	result_screen.visible = false
	result_screen.theme = _cs_theme()
	ui_layer.add_child(result_screen)
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.04, 0.045, 0.96)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	result_screen.add_child(bg)
	var panel := Panel.new()
	panel.position = Vector2(360, 60)
	panel.size = Vector2(560, 590)
	panel.add_theme_stylebox_override("panel", _cs_flat(Color("12161a"), Color("3a4348")))
	result_screen.add_child(panel)
	result_title = _hud_label("", 40, Color("eef3f6"))
	result_title.position = Vector2(0, 30)
	result_title.size = Vector2(500, 60)
	result_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(result_title)
	result_stats = _hud_label("", 15, Color("cfd8dd"))
	result_stats.position = Vector2(10, 100)
	result_stats.size = Vector2(540, 360)
	result_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(result_stats)
	var again := Button.new()
	again.text = _t("ИГРАТЬ СНОВА", "PLAY AGAIN")
	again.position = Vector2(60, 480)
	again.size = Vector2(440, 44)
	again.pressed.connect(func(): _result_again())
	panel.add_child(again)
	var tomenu := Button.new()
	tomenu.text = _t("В ГЛАВНОЕ МЕНЮ", "MAIN MENU")
	tomenu.position = Vector2(60, 532)
	tomenu.size = Vector2(440, 36)
	tomenu.pressed.connect(func(): _result_close(); _show_menu())
	panel.add_child(tomenu)


func _build_scoreboard() -> void:
	scoreboard = Control.new()
	scoreboard.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scoreboard.theme = _cs_theme()
	scoreboard.visible = false
	scoreboard.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(scoreboard)
	var bgc := ColorRect.new()
	bgc.color = Color(0.02, 0.03, 0.03, 0.75)
	bgc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bgc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scoreboard.add_child(bgc)
	var panel := Panel.new()
	panel.position = Vector2(340, 160)
	panel.size = Vector2(600, 300)
	panel.add_theme_stylebox_override("panel", _cs_flat(Color("12161a"), Color("3a4348")))
	scoreboard.add_child(panel)
	sc_text = _hud_label("", 16, Color("eef3f6"))
	sc_text.position = Vector2(24, 20)
	sc_text.size = Vector2(552, 260)
	panel.add_child(sc_text)


func _scoreboard_text() -> String:
	var lines: Array = [_t("ИМЯ          ФРАГИ   СМЕРТИ", "NAME         FRAGS   DEATHS"), ""]
	lines.append("%-12s %5d %8d" % [my_nick.substr(0, 12), int(state["kills"]), int(state["deaths"])])
	for b in bots:
		if b.get("dead", false):
			continue
		lines.append("%-12s %5s %8s" % [str(b.get("name", "бот")).substr(0, 12), "—", "—"])
	lines.append("")
	lines.append("ранг: %s   опыт: %d" % [rank_name, xp])
	return "\n".join(lines)


func _toggle_scoreboard(on: bool) -> void:
	if scoreboard == null or not is_instance_valid(scoreboard):
		return
	scoreboard.visible = on
	if on and sc_text != null:
		sc_text.text = _scoreboard_text()

func _save_match_result(won: bool, kills: int, deaths: int, wins: int, losses: int) -> void:
	var line := "%s|%s|%d|%d|%d|%d|%s" % [
		Time.get_date_string_from_system(),
		"W" if won else "L",
		kills, deaths, wins, losses,
		str(state["map"]).to_upper()
	]
	var lines: Array = []
	if FileAccess.file_exists("user://matches.txt"):
		var rf := FileAccess.open("user://matches.txt", FileAccess.READ)
		if rf != null:
			while not rf.eof_reached():
				var l := rf.get_line().strip_edges()
				if l != "":
					lines.append(l)
			rf.close()
	lines.append(line)
	while lines.size() > 10:
		lines.pop_front()
	var wf := FileAccess.open("user://matches.txt", FileAccess.WRITE)
	if wf != null:
		for l in lines:
			wf.store_line(l)
		wf.close()


func _match_history_text() -> String:
	if not FileAccess.file_exists("user://matches.txt"):
		return "пока пусто"
	var rf := FileAccess.open("user://matches.txt", FileAccess.READ)
	if rf == null:
		return "не читается"
	var out: Array = []
	while not rf.eof_reached():
		var l := rf.get_line().strip_edges()
		if l == "":
			continue
		var p := l.split("|")
		if p.size() >= 7:
			out.append("%s  %s  %s:%s  K/D %s/%s  %s" % [p[0], p[2 - 1], p[2], p[3], p[4], p[5], p[6]])
	rf.close()
	if out.is_empty():
		return "пока пусто"
	var tail: Array = []
	var start_idx: int = maxi(0, out.size() - 5)
	for i in range(start_idx, out.size()):
		tail.append(out[i])
	return "\n".join(tail)

func _match_end(won: bool, draw := false) -> void:
	if result_screen == null:
		return
	state["mode"] = "result"
	state["paused"] = true
	state["console"] = false
	result_screen.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_show_death_screen(false)
	var kills := int(state["kills"])
	var deaths := int(state["deaths"])
	var kd: float = float(kills) / float(max(1, deaths))
	if draw:
		result_title.text = _t("НИЧЬЯ", "DRAW")
		result_title.add_theme_color_override("font_color", Color("e0c46a"))
	elif won:
		result_title.text = _t("ПОБЕДА", "VICTORY")
		result_title.add_theme_color_override("font_color", Color("8ff2a4"))
	else:
		result_title.text = _t("ПОРАЖЕНИЕ", "DEFEAT")
		result_title.add_theme_color_override("font_color", Color("ff6a56"))
	var round_info := ""
	if state["game_mode"] == "buy" or bool(state.get("duel", false)):
		round_info = "\nраунды: %d : %d  (%d/24)" % [int(state["round_wins"]), int(state["round_losses"]), int(state.get("round", 1))]
		if state.has("round_log") and state["round_log"] is Array and not state["round_log"].is_empty():
			round_info += "  ·  история: " + str(state["round_log"])
	var hist := _match_history_text()
	var coins_gain := 5 + kills
	state["coins"] = int(state.get("coins", 0)) + coins_gain
	result_stats.text = _t("фраги: %d\nсмерти: %d\nK/D: %.2f\nточность: %.0f%%   урон: %.0f\nкарта: %s%s\nмонеты: +%d (всего %d)\n\nпрошлые матчи:\n%s", "frags: %d\ndeaths: %d\nK/D: %.2f\naccuracy: %.0f%%   damage: %.0f\nmap: %s%s\ncoins: +%d (total %d)\n\nrecent matches:\n%s") % [kills, deaths, kd, (100.0 * float(hits_landed) / float(shots_fired)) if shots_fired > 0 else 0.0, damage_dealt, str(state["map"]).to_upper(), round_info, coins_gain, int(state["coins"]), hist]
	_save_match_result(won and not draw, kills, deaths, int(state["round_wins"]), int(state["round_losses"]))
	total_matches += 1
	if won and not draw:
		total_wins += 1
		daily_wins += 1
		if int(state.get("deaths", 0)) == 0:
			_unlock_achievement("no_death_win")
		if str(state.get("map", "")) == "mirage":
			_unlock_achievement("mirage_master")
	_daily_check()
	total_kills += kills
	weekly_kills += kills
	weekly_matches += 1
	if won and not draw:
		weekly_wins += 1
	_weekly_check()
	total_deaths += deaths
	if won:
		xp += randi_range(25, 50)
	else:
		xp = maxi(0, xp - randi_range(10, 20))
	if kills >= 15:
		_unlock_achievement("match_15k")
	_check_achievements()
	_update_rank()
	_save_account()
	if won and state["mode"] == "result":
		_play_sfx("win")
	if not won:
		_play_sfx("lose")


func _result_again() -> void:
	var m: String = str(state["map"])
	_result_close()
	if MAPS.has(m):
		start_game(split)
	else:
		_start_custom_map(m)


func _result_close() -> void:
	if result_screen:
		result_screen.visible = false
	state["paused"] = false


func _show_death_screen(on: bool) -> void:
	if death_bg: death_bg.visible = on
	if death_panel: death_panel.visible = on
	if death_label: death_label.visible = on
	if on:
		_update_death_screen()


func _update_death_screen() -> void:
	if death_bg:
		death_bg.color.a = 0.28
	if respawn_big != null:
		var left: int = int(max(0, ceil(respawn_t)))
		respawn_big.visible = not alive and left > 0 and left <= 3
		respawn_big.text = str(left)
	if death_label:
		death_label.text = _t("ВЫ УБИТЫ\nубийца: %s\nвозрождение: %d", "YOU DIED\nkiller: %s\nrespawn: %d") % [last_killer.to_upper(), int(max(0, ceil(respawn_t)))]


func respawn_player() -> void:
	if respawn_big != null:
		respawn_big.visible = false
	alive = true
	hp = 100
	respawn_t = 0
	invuln = 1.8
	_show_death_screen(false)
	if state["game_mode"] == "buy":
		has_bomb = str(state["team"]) == "t"
		if bomb != null and is_instance_valid(bomb.get("node")):
			bomb["node"].queue_free()
		bomb = null
	player.global_position = _spawn_for_team(state["map"], str(state["team"])) + Vector3(0, 0.05, 0)
	player.velocity = Vector3.ZERO
	ammo["rifle"] = weapons["rifle"]["mag"]
	ammo["pistol"] = weapons["pistol"]["mag"]
	weapon = "rifle"
	rebuild_viewmodel()


func _update_bots(delta: float) -> void:
	for b in bots:
		if not is_instance_valid(b["node"]):
			continue
		if b["dead"]:
			b["respawn"] -= delta
			if b["respawn"] <= 0:
				b["dead"] = false
				b["hp"] = 100
				b["node"].visible = true
				var sp = b["spawn"]
				b["node"].global_position = sp
				b.erase("last_seen")
				b["seen"] = false
				b["react"] = 0.0
				b["burst"] = 0
			continue
		var node: CharacterBody3D = b["node"]
		var to := player.global_position - node.global_position
		to.y = 0
		var dist := to.length()
		var fwd := -node.global_transform.basis.z
		fwd.y = 0.0
		if fwd.length() > 0.01:
			fwd = fwd.normalized()
		var to_dir := to.normalized() if dist > 0.01 else fwd
		var in_view: bool = dist > 0.01 and fwd.dot(to_dir) > 0.34
		var role := str(node.get_meta("role", "assault"))
		var keep_far := 26.0 if role == "sniper" else (8.0 if role == "runner" else 18.0)
		var keep_near := 18.0 if role == "sniper" else (2.0 if role == "runner" else 8.0)
		var spd := 4.3 if role == "runner" else (2.7 if role == "sniper" else 3.5)
		var see_q := PhysicsRayQueryParameters3D.create(node.global_position + Vector3(0, 1.4, 0), player.global_position + Vector3(0, 1.2, 0), 0xFFFFFFFF, [node.get_rid()])
		var see_hit := get_world_3d().direct_space_state.intersect_ray(see_q)
		var can_see: bool = (not see_hit.is_empty()) and see_hit["collider"] == player
		if can_see and (_in_smoke(player.global_position) or _in_smoke((node.global_position + player.global_position) * 0.5)):
			can_see = false
		if not can_see and noise_t > 0.0 and node.global_position.distance_to(noise_pos) < 22.0:
			b["last_seen"] = noise_pos
		var heard: bool = dist < 3.0 and can_see
		var sees_player: bool = can_see and (in_view or heard)
		var was_seen := bool(b.get("seen", false))
		b["seen"] = sees_player
		if sees_player and not was_seen:
			b["react"] = randf_range(0.5, 1.1) * _difficulty_react()
		if sees_player:
			b["last_seen"] = player.global_position
		elif not b.has("last_seen"):
			b["last_seen"] = node.global_position
		var move_dir := Vector3.ZERO
		if state["game_mode"] == "buy" and bomb != null:
			var bpos: Vector3 = bomb["pos"]
			if node.global_position.distance_to(bpos) < 1.9:
				b["defuse_t"] = float(b.get("defuse_t", 0.0)) + delta
				if float(b["defuse_t"]) >= 5.0:
					if bomb != null and is_instance_valid(bomb.get("node")):
						bomb["node"].queue_free()
					bomb = null
					state["defuse_t"] = 0.0
					_play_sfx("defuse")
					_feed("бот обезвредил C4")
					_round_end(str(state["team"]) == "ct", "bot_defuse")
				move_dir = Vector3.ZERO
			else:
				move_dir = bpos - node.global_position
				move_dir.y = 0.0
				if move_dir.length() > 0.2:
					move_dir = move_dir.normalized()
		elif state["game_mode"] == "buy" and not sees_player and not bomb_zones.is_empty():
			var bzi: int = max(0, bots.find(b))
			var bz: Vector3 = bomb_zones[bzi % bomb_zones.size()]
			var site_goal := Vector3(bz.x, node.global_position.y, bz.y)
			move_dir = site_goal - node.global_position
			move_dir.y = 0.0
			if move_dir.length() < 2.0:
				move_dir = Vector3.ZERO
			else:
				move_dir = move_dir.normalized()
		elif not sees_player and dist > 6.0:
			var ls: Vector3 = b["last_seen"]
			move_dir = ls - node.global_position
			move_dir.y = 0.0
			if move_dir.length() > 0.2:
				move_dir = move_dir.normalized()
			else:
				move_dir = Vector3.ZERO
		elif dist > keep_far:
			move_dir = to.normalized()
		elif dist < keep_near:
			move_dir = -to.normalized()
		else:
			if not b.has("strafe_dir"):
				b["strafe_dir"] = 1.0 if int(node.get_instance_id()) % 2 == 0 else -1.0
			b["strafe_t"] = float(b.get("strafe_t", 0.0)) - delta
			if float(b["strafe_t"]) <= 0.0:
				b["strafe_t"] = randf_range(1.2, 2.4)
				b["strafe_dir"] = -float(b.get("strafe_dir", 1.0))
			move_dir = to.normalized().cross(Vector3.UP).normalized() * float(b.get("strafe_dir", 1.0))
		for o in bots:
			if o == b or o["dead"] or not is_instance_valid(o["node"]):
				continue
			var sep: Vector3 = node.global_position - o["node"].global_position
			sep.y = 0.0
			var sd: float = sep.length()
			if sd > 0.01 and sd < 1.2:
				move_dir += sep.normalized() * (1.2 - sd)
		if move_dir.length() > 1.0:
			move_dir = move_dir.normalized()
		if move_dir != Vector3.ZERO:
			move_dir = _bot_avoid(node, move_dir, to.normalized())
		if sees_player and dist > 0.1:
			node.look_at(node.global_position + to, Vector3.UP)
		elif move_dir.length() > 0.1:
			node.look_at(node.global_position + move_dir, Vector3.UP)
		elif dist > 0.1 and b.has("last_seen"):
			var look_dir: Vector3 = Vector3(b["last_seen"]) - node.global_position
			look_dir.y = 0.0
			if look_dir.length() > 0.1:
				node.look_at(node.global_position + look_dir, Vector3.UP)
		node.velocity = Vector3(move_dir.x * spd, node.velocity.y, move_dir.z * spd)
		if node.is_on_floor() and move_dir.length() > 0.1:
			var jq := PhysicsRayQueryParameters3D.create(node.global_position + Vector3(0, 0.6, 0), node.global_position + Vector3(0, 0.6, 0) + move_dir * 1.3, 1, [node.get_rid()])
			if not get_world_3d().direct_space_state.intersect_ray(jq).is_empty():
				node.velocity.y = 7.0
		if not node.is_on_floor():
			node.velocity.y -= 20.0 * delta
		node.move_and_slide()
		if move_dir.length() > 0.1 and node.is_on_floor():
			b["step_t"] = float(b.get("step_t", 0.0)) + delta
			var gap: float = 0.42 if dist > 12.0 else 0.55
			if float(b["step_t"]) >= gap:
				b["step_t"] = 0.0
				var d_to: float = node.global_position.distance_to(player.global_position)
				if d_to < 24.0:
					_play_sfx("step")
		b["cd"] -= delta
		if float(b.get("react", 0.0)) > 0.0:
			b["react"] = float(b["react"]) - delta
		if float(b.get("spotted", 0.0)) > 0.0:
			b["spotted"] = maxf(0.0, float(b["spotted"]) - delta)
		if float(b.get("new_t", 0.0)) > 0.0:
			b["new_t"] = maxf(0.0, float(b["new_t"]) - delta)
		if float(b.get("blind", 0.0)) > 0.0:
			b["blind"] = maxf(0.0, float(b["blind"]) - delta)
		b["nade_cd"] = float(b.get("nade_cd", randf_range(4.0, 8.0))) - delta
		if float(b["nade_cd"]) <= 0.0 and state["game_mode"] == "buy" and dist < 24.0 and dist > 6.0 and not bool(state.get("training", false)):
			var nq := PhysicsRayQueryParameters3D.create(node.global_position + Vector3(0, 1.35, 0), player.global_position + Vector3(0, 1.2, 0), 0xFFFFFFFF, [node.get_rid()])
			var nhit := get_world_3d().direct_space_state.intersect_ray(nq)
			if nhit and nhit["collider"] == player:
				b["nade_cd"] = randf_range(7.0, 12.0)
				b["spotted"] = 1.2
				var nk := "frag"
				if dist > 14.0:
					nk = "smoke" if randf() < 0.5 else "flash"
				elif randf() < 0.35:
					nk = "flash"
				_bot_throw_nade(node.global_position + Vector3(0, 1.35, 0), player.global_position, nk)
				var nnames := {"frag": "осколочная", "flash": "флешка", "smoke": "дымовая"}
				_feed("бот бросил: " + str(nnames.get(nk, nk)))
			else:
				b["nade_cd"] = 1.0
		if str(b.get("role", "")) == "medic":
			for o in bots:
				if o == b or o["dead"] or not is_instance_valid(o["node"]):
					continue
				if float(o["hp"]) < 100.0 and o["node"].global_position.distance_to(node.global_position) < 7.0:
					o["hp"] = min(100.0, float(o["hp"]) + 12.0 * delta)
		if b["cd"] <= 0 and float(b.get("react", 0.0)) <= 0.0 and dist < 30 and alive and not _in_smoke(node.global_position) and float(b.get("blind", 0.0)) <= 0.0 and not bool(state.get("training", false)):
			var from := node.global_position + Vector3(0, 1.4, 0)
			var off := float(b.get("aim_off", 0.0))
			var target := player.global_position + Vector3(off * dist * 0.05, 1.2 + off * 0.35, off * dist * 0.05)
			var q := PhysicsRayQueryParameters3D.create(from, target, 0xFFFFFFFF, [node.get_rid()])
			var hit := get_world_3d().direct_space_state.intersect_ray(q)
			if hit and hit["collider"] == player:
				var r2 := str(node.get_meta("role", "assault"))
				var burst: int = int(b.get("burst", 0))
				if burst <= 0:
					b["burst"] = 3
					b["cd"] = randf_range(1.2, 1.8) if r2 == "sniper" else (randf_range(0.9, 1.4) if r2 == "runner" else randf_range(0.8, 1.3))
				else:
					b["burst"] = burst - 1
					b["cd"] = randf_range(0.15, 0.22)
				var acc: float = clamp(0.70 - dist * 0.012, 0.30, 0.70) * _difficulty_mult()
				if r2 == "sniper":
					acc = clamp(acc + 0.08, 0.28, 0.78)
				if move_dir.length() > 0.1:
					acc *= 0.6
				acc = clamp(acc, 0.2, 0.78)
				b["aim_off"] = lerp(float(b.get("aim_off", 0.0)), randf_range(-1.4, 1.4), 0.4)
				_spawn_tracer(from, hit["position"], Color("ffcf7a"))
				_play_sfx("enemy")
				if float(b.get("spotted", 0.0)) <= 0.0:
					b["new_t"] = 3.0
					_feed("замечен враг: %s" % str(b.get("name", "бот")))
				b["spotted"] = 1.2
				if randf() < acc:
					last_hit_from = node.global_position
					hurt_player(BOT_DMG * (1.6 if r2 == "sniper" else (0.7 if r2 == "runner" else 1.0)))


func _bot_avoid(node: CharacterBody3D, want: Vector3, to_target: Vector3) -> Vector3:
	var from: Vector3 = node.global_position + Vector3(0, 0.9, 0)
	var probe: Vector3 = from + want * 1.6
	var q := PhysicsRayQueryParameters3D.create(from, probe, 1, [node.get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return want
	var n: Vector3 = hit.get("normal", Vector3.UP)
	n.y = 0.0
	if n.length() < 0.01:
		n = want.cross(Vector3.UP).normalized()
	n = n.normalized()
	var side: Vector3 = n.cross(Vector3.UP).normalized()
	if side.dot(want) < 0.0:
		side = -side
	var slide: Vector3 = (want + side * 1.2).normalized()
	if slide.dot(to_target) < -0.2:
		slide = side
	return slide

func _update_enemies(delta: float) -> void:
	for e in enemies:
		if not is_instance_valid(e["node"]) or e["dead"]:
			continue
		var node: Node3D = e["node"]
		var to := player.global_position - node.global_position
		var dist := to.length()
		var kind: String = e["kind"]
		e["cd"] -= delta
		if kind == "turret":
			if dist < 30 and e["cd"] <= 0:
				e["cd"] = randf_range(0.3, 0.5)
				var target := player.global_position + Vector3(0, 1.1, 0)
				var q := PhysicsRayQueryParameters3D.create(node.global_position + Vector3(0, 1.0, 0), target)
				var hit := get_world_3d().direct_space_state.intersect_ray(q)
				if hit and hit["collider"] == player:
					hurt_player(randf_range(4.0, 7.0))
			continue
		var move := Vector3.ZERO
		if kind == "headcrab":
			if dist > 0.9:
				move = to.normalized()
			node.global_position += move * 4.2 * delta + Vector3(0, sin(Time.get_ticks_msec() * 0.01 + e["phase"]) * 0.002, 0)
			if dist < 1.2 and e["cd"] <= 0:
				e["cd"] = 0.8
				hurt_player(7.0)
		elif kind == "zombie":
			if dist > 1.0:
				move = to.normalized()
			node.global_position += move * 1.9 * delta
			if dist < 1.4 and e["cd"] <= 0:
				e["cd"] = 1.0
				hurt_player(14.0)
		else:
			if dist > 14:
				node.global_position += to.normalized() * 1.7 * delta
			if dist < 30 and e["cd"] <= 0:
				e["cd"] = randf_range(0.8, 1.4)
				var target := player.global_position + Vector3(0, 1.1, 0)
				var q := PhysicsRayQueryParameters3D.create(node.global_position + Vector3(0, 1.4, 0), target)
				var hit := get_world_3d().direct_space_state.intersect_ray(q)
				if hit and hit["collider"] == player:
					hurt_player(randf_range(5.0, 11.0))


func _on_prop_body_entered(other: Node, rb: RigidBody3D) -> void:
	if not is_instance_valid(rb):
		return
	var v := rb.linear_velocity
	var fall := -v.y
	if fall < 2.2:
		return
	var power := clampf((fall - 2.2) / 10.0, 0.0, 1.0)
	var up := clampf(fall * (0.55 + power * 0.45), 1.2, 16.0)
	v.y = max(v.y, 0.0) + up
	var lateral := Vector3(v.x, 0.0, v.z) * 0.35
	v.x += lateral.x
	v.z += lateral.z
	rb.linear_velocity = v
	if power > 0.35:
		rb.angular_velocity += Vector3(randf_range(-2, 2), randf_range(-2, 2), randf_range(-2, 2)) * power


func toggle_companion() -> void:
	for i in range(props.size() - 1, -1, -1):
		var p = props[i]
		if p.get("companion", false) and is_instance_valid(p["node"]):
			p["node"].queue_free()
			props.remove_at(i)
			_log("кубик с сердечком убран", "8ff2a4")
			_feed("кубик с сердечком убран")
			return
	var spot: Vector3 = player.global_position + Vector3(0.0, 0.1, -1.5)
	_spawn_prop("companion", spot)
	_log("кубик с сердечком поставлен", "8ff2a4")
	_feed("кубик с сердечком рядом")


func _update_props(delta: float) -> void:
	for p in props:
		if not is_instance_valid(p["node"]):
			continue
		if p["node"] is RigidBody3D:
			var rb: RigidBody3D = p["node"]
			if not p.get("held", false) and rb.freeze == false:
				_keep_prop_out_of_walls(p, rb, delta)
			if p["dead"]:
				p["remove"] -= delta
				if p["remove"] <= 0:
					rb.queue_free()
			if p.get("hopper", false) and rb.freeze == false:
				if rb.global_position.distance_to(player.global_position) < 1.5:
					explode(rb.global_position, 4.5, 60.0)
					rb.queue_free()
		if carried != null and carried == p:
			var dir := -cam.global_transform.basis.z
			p["node"].global_position = cam.global_position + dir * 1.55
			p["node"].rotation.y = yaw + 0.2



func _keep_prop_out_of_walls(p: Dictionary, rb: RigidBody3D, delta: float) -> void:
	var pos: Vector3 = rb.global_position
	var space := get_world_3d().direct_space_state
	var shape: CollisionShape3D = null
	for ch in rb.get_children():
		if ch is CollisionShape3D:
			shape = ch
			break
	if shape == null:
		return
	var half: Vector3 = Vector3(0.45, 0.45, 0.45)
	if shape.shape is BoxShape3D:
		half = (shape.shape as BoxShape3D).size * 0.5
	var probe := PhysicsShapeQueryParameters3D.new()
	var bs := BoxShape3D.new()
	bs.size = half * 2.0 * 0.98
	probe.shape = bs
	probe.transform = Transform3D(Basis.IDENTITY, pos)
	probe.collision_mask = 1
	probe.exclude = [rb.get_rid()]
	var cols := space.intersect_shape(probe, 8)
	if cols.size() == 0:
		p["last_safe"] = pos
		return
	var safe = p.get("last_safe", null)
	var v := rb.linear_velocity
	if safe != null and (safe as Vector3).distance_to(pos) < 4.0:
		rb.global_position = safe
		rb.linear_velocity = v.limit_length(1.5) * 0.2
	else:
		rb.global_position = pos + Vector3(0, 0.4, 0)
		rb.linear_velocity = v.limit_length(1.5) * 0.3

func _update_portals(delta: float) -> void:
	var a = portals.get("a")
	var b = portals.get("b")
	if a != null and b != null:
		for p in props:
			var cd: float = max(0.0, float(p.get("tp_cd", 0.0)) - delta)
			p["tp_cd"] = cd
			if cd > 0.0:
				continue
			if carried != null and carried == p:
				continue
			var node = p.get("node")
			if node == null or not is_instance_valid(node) or not (node is RigidBody3D):
				continue
			var rb: RigidBody3D = node
			for pair in [[a, b], [b, a]]:
				var pa = pair[0]
				var pb = pair[1]
				var off: Vector3 = rb.global_position - Vector3(pa["pos"])
				if off.length() < 1.35 and off.dot(Vector3(pa["normal"])) < 0.6:
					var spd: float = rb.linear_velocity.length()
					var nrm: Vector3 = pb["normal"]
					rb.global_position = Vector3(pb["pos"]) + nrm * 1.35
					rb.linear_velocity = nrm * max(spd, 4.0) + Vector3(0.0, 0.6, 0.0)
					rb.angular_velocity = Vector3(randf_range(-4, 4), randf_range(-4, 4), randf_range(-4, 4))
					p["tp_cd"] = 0.8
					break
	if a == null or b == null:
		return
	if portals.get("cd", 0.0) > 0:
		portals["cd"] -= delta
		return
	for pair in [[a, b], [b, a]]:
		var p = pair[0]
		var q = pair[1]
		if player.global_position.distance_to(p["pos"]) < 1.6:
			player.global_position = q["pos"] + q["normal"] * 1.5 - Vector3(0, 1.25, 0) + Vector3(0, 0.05, 0)
			player.velocity = Vector3.ZERO
			yaw = atan2(-q["normal"].x, -q["normal"].z)
			player.rotation.y = yaw
			portals["cd"] = 1.2
			return


func _update_bomb(delta: float) -> void:
	if bomb == null:
		return
	bomb["t"] -= delta
	var left: float = float(bomb["t"])
	var interval: float = clampf(left * 0.09, 0.13, 1.0)
	bomb["beep"] = float(bomb.get("beep", 0.0)) - delta
	if bomb["beep"] <= 0.0:
		bomb["beep"] = interval
		_play_sfx("beep")
		if is_instance_valid(bomb.get("node")):
			var mi: MeshInstance3D = bomb["node"]
			var m := mi.material_override as StandardMaterial3D
			if m != null:
				m.emission_enabled = true
				m.emission = Color(1.0, 0.1, 0.1)
	bomb["flash"] = maxf(0.0, float(bomb.get("flash", 0.0)) - delta)
	if bomb["t"] <= 0:
		var pos: Vector3 = bomb["pos"]
		bomb = null
		explode(pos, 9.0, 160.0)
		_feed("C4 взорвалась")
		if state["game_mode"] == "buy":
			_round_end(str(state["team"]) == "t", "bomb")


func _try_defuse(delta: float) -> void:
	if bomb == null or str(state["team"]) != "ct" or not alive:
		state["defuse_t"] = 0.0
		return
	if player.global_position.distance_to(Vector3(bomb["pos"])) > 1.8:
		state["defuse_t"] = 0.0
		return
	if not Input.is_key_pressed(KEY_E):
		state["defuse_t"] = 0.0
		return
	state["defuse_t"] = float(state.get("defuse_t", 0.0)) + delta
	var need: float = 5.0 if bomb["t"] > 12.0 else 10.0
	if state["defuse_t"] >= need:
		var pos: Vector3 = bomb["pos"]
		if is_instance_valid(bomb.get("node")):
			bomb["node"].queue_free()
		bomb = null
		state["defuse_t"] = 0.0
		_play_sfx("defuse")
		_feed("C4 ОБЕЗВРЕЖЕНА")
		if state["game_mode"] == "buy":
			_round_end(true, "defuse")



func _update_rounds(delta: float) -> void:
	if state["game_mode"] != "buy":
		return
	if bomb != null:
		state["round_t"] = 0.0
		return
	if not alive:
		state["dead_t"] = float(state.get("dead_t", 0.0)) + delta
		if float(state["dead_t"]) > 5.0:
			state["dead_t"] = 0.0
			_feed("вы слишком долго мертвы — раунд закрыт")
			_round_end(false)
		return
	state["dead_t"] = 0.0
	if state["buy_open"]:
		return
	var rt: float = float(state.get("round_t", 0.0)) + delta
	state["round_t"] = rt
	var limit := 20.0 if int(state["round"]) == 1 else float(state.get("round_limit", 115))
	if limit - rt <= 10.0 and rt < limit:
		alarm_t += delta
		if alarm_t >= 1.0:
			alarm_t = 0.0
			_play_sfx("beep")
	if rt >= limit:
		state["round_t"] = 0.0
		_feed("ВРЕМЯ ВЫШЛО")
		_round_end(str(state["team"]) == "ct", "time")

func _round_end(win: bool, reason := "") -> void:
	var is_duel := bool(state.get("duel", false))
	if state["game_mode"] != "buy" and not is_duel:
		return
	if win:
		state["round_wins"] = int(state["round_wins"]) + 1
		var reward := 3250
		if reason == "bomb": reward = 3500
		elif reason == "time": reward = 3000
		if alive: reward += 100
		state["money"] = mini(16000, int(state["money"]) + reward)
		_feed("победа (%s): +$%d" % [reason if reason != "" else "убийство", reward])
	else:
		state["round_losses"] = int(state["round_losses"]) + 1
		var loss_bonus: int = 1400 + mini(int(state["round_losses"]), 4) * 500
		state["money"] = mini(16000, int(state["money"]) + loss_bonus)
		_feed("+$%d к закупу (поражение)" % loss_bonus)
	var _rlog: Array = state.get("round_log", [])
	_rlog.append(1 if win else 0)
	state["round_log"] = _rlog
	if bomb != null and is_instance_valid(bomb.get("node")):
		bomb["node"].queue_free()
	bomb = null
	state["defuse_t"] = 0.0
	var total: int = int(state["round"]) + 1
	if int(state["round_wins"]) >= 13 or int(state["round_losses"]) >= 13 or total > 24:
		state["round"] = mini(total, 24)
		var fw := int(state["round_wins"])
		var fl := int(state["round_losses"])
		_match_end(fw > fl, fw == fl)
		return
	state["round"] = total
	if total == 13:
		state["team"] = "t" if str(state["team"]) == "ct" else "ct"
		_feed("СМЕНА СТОРОН · теперь ты " + ("T" if str(state["team"]) == "t" else "CT"))
	_feed("РАУНД %d / 24 · счёт %d:%d" % [total, state["round_wins"], state["round_losses"]])
	if net_mode != "off" and multiplayer.is_server():
		rpc("net_round", total, int(state["round_wins"]), int(state["round_losses"]), "reset")
	_round_reset()


func _round_reset() -> void:
	if bool(state.get("duel", false)):
		_state_duel_reset()
		return
	_buy_close()
	state["round_t"] = 0.0
	state["defuse_t"] = 0.0
	state["buy_open"] = false
	has_bomb = str(state["team"]) == "t"
	weapon = "bomb" if has_bomb else "pistol"
	hp = 100.0
	alive = true
	if split:
		p2_hp = 100.0
		p2_alive = true
	ammo["rifle"] = weapons["rifle"]["mag"]
	ammo["pistol"] = weapons["pistol"]["mag"]
	_respawn_bots_for_round()
	respawn_player()
	rebuild_viewmodel()
	if bomb != null and is_instance_valid(bomb.get("node")):
		bomb["node"].queue_free()
	bomb = null
	_feed("РАУНД %d — закупка (B)" % int(state["round"]))


func _state_duel_reset() -> void:
	state["round_t"] = 0.0
	state["buy_open"] = false
	has_bomb = false
	weapon = "rifle"
	hp = 100.0
	alive = true
	respawn_t = 0.0
	invuln = 1.2
	ammo["rifle"] = weapons["rifle"]["mag"]
	ammo["pistol"] = weapons["pistol"]["mag"]
	respawn_player()
	player.global_position = _player_spawn(state["map"]) + Vector3(0, 0.05, 0)
	_respawn_bots_for_round()
	rebuild_viewmodel()
	if bomb != null and is_instance_valid(bomb.get("node")):
		bomb["node"].queue_free()
	bomb = null
	_feed("РАУНД %d / 24 · счёт %d:%d" % [int(state["round"]), int(state["round_wins"]), int(state["round_losses"])])


func _duel_bot_spawn(name: String) -> Vector3:
	var pts: Array = _spawn_points(name)
	if pts.is_empty():
		return _ct_spawn(name)
	var base: Vector3 = player.global_position
	if base == Vector3.ZERO:
		base = _player_spawn(name)
	var best: Vector3 = pts[0]
	var best_d: float = -1.0
	for p in pts:
		var d: float = Vector2(p.x - base.x, p.z - base.z).length()
		if d > best_d:
			best_d = d
			best = p
	return best


func _respawn_bots_for_round() -> void:
	for b in bots:
		if is_instance_valid(b["node"]):
			b["node"].queue_free()
	bots.clear()
	var name: String = str(state["map"])
	var cap2: int = int(state.get("bot_count", 5))
	if bool(state.get("duel", false)) and cap2 > 0:
		spawn_bot(_duel_bot_spawn(name), "ЧИПС-1")
		return
	for sp in _spawn_points(name):
		if bots.size() >= cap2:
			break
		spawn_bot(sp, "ЧИПС-%d" % (bots.size() + 1))


func _bot_throw_nade(from: Vector3, target: Vector3, kind := "frag") -> void:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.09
	sm.height = 0.18
	mi.mesh = sm
	var gm := StandardMaterial3D.new()
	if kind == "flash":
		gm.albedo_color = Color("e8f2ff")
	elif kind == "smoke":
		gm.albedo_color = Color("7d8a92")
	else:
		gm.albedo_color = Color("6f7c4a")
	mi.material_override = gm
	add_child(mi)
	mi.global_position = from
	bot_grenades.append({"node": mi, "from": from, "to": target, "t": 1.5, "total": 1.5, "beep_t": 0.0, "kind": kind})
	_play_sfx("reload")


func _update_bot_grenades(delta: float) -> void:
	var keep: Array = []
	for n in bot_grenades:
		if not is_instance_valid(n["node"]):
			continue
		var t: float = float(n["t"]) - delta
		n["t"] = t
		var from: Vector3 = n["from"]
		var to: Vector3 = n["to"]
		var total: float = float(n["total"])
		var k: float = clampf(1.0 - t / total, 0.0, 1.0)
		var p: Vector3 = from.lerp(to, k)
		p.y += sin(k * PI) * 2.2
		n["node"].global_position = p
		if t > 0.0:
			if t < 0.8:
				n["beep_t"] = float(n["beep_t"]) - delta
				if float(n["beep_t"]) <= 0.0:
					n["beep_t"] = 0.25
					_play_sfx("beep")
			keep.append(n)
			continue
		var kind: String = str(n.get("kind", "frag"))
		var np: Vector3 = to
		if kind == "smoke":
			_spawn_smoke_zone(np, 9.0)
			_feed("дымовая: завеса")
		elif kind == "flash":
			var to_flash: Vector3 = np - cam.global_position
			var facing: float = (-cam.global_transform.basis.z).dot(to_flash.normalized())
			var fd: float = cam.global_position.distance_to(np)
			if fd < 14.0 and facing > 0.2 and alive:
				flash_blind = clampf(2.4 * (1.0 - fd / 16.0) * facing, 0.3, 2.4)
			for i in range(5):
				_spawn_spark(np, Color("ffffff"))
			_feed("флешка: взрыв")
		else:
			for b in bots:
				if not b["dead"] and is_instance_valid(b["node"]):
					var bd: float = b["node"].global_position.distance_to(np)
					if bd < 5.0:
						damage_bot(b, 110.0 * (1.0 - bd / 5.0))
			var pd: float = player.global_position.distance_to(np)
			if pd < 6.0 and alive:
				hurt_player(55.0 * (1.0 - pd / 7.0))
			for i in range(8):
				_spawn_spark(np + Vector3(randf_range(-0.8, 0.8), 0.3, randf_range(-0.8, 0.8)), Color("ffb347"))
			_feed("осколочная: взрыв")
		_play_sfx("win")
		n["node"].queue_free()
	bot_grenades = keep


func _update_effects(delta: float) -> void:
	for e in effects:
		if not is_instance_valid(e["node"]):
			continue
		e["life"] -= delta
		if e["life"] <= 0:
			e["node"].queue_free()
		else:
			e["node"].position += e["vel"] * delta
			e["vel"].y -= 12.0 * delta
	effects = effects.filter(func(x): return is_instance_valid(x["node"]) and x["life"] > 0)


func _hitmarker(kind: String) -> void:
	if hm_parts.is_empty():
		return
	var col := Color("ffd84a")
	match kind:
		"miss":
			col = Color("5b9dff")
		"kill":
			col = Color("ff4a3a")
	for hp in hm_parts:
		if is_instance_valid(hp):
			hp.color = col
			hp.visible = true
	hm_t = 0.12 if kind == "kill" else 0.09


func _spawn_spark(pos: Vector3, col: Color) -> void:
	if _spark_mesh == null:
		_spark_mesh = BoxMesh.new()
		_spark_mesh.size = Vector3(0.05, 0.05, 0.05)
	if not _tracer_cache.has("mat"):
		var sm := StandardMaterial3D.new()
		sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		sm.albedo_color = col
		_tracer_cache["mat"] = sm
	for i in range(3):
		var mi := MeshInstance3D.new()
		mi.mesh = _spark_mesh
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.material_override = _tracer_cache["mat"]
		add_child(mi)
		mi.global_position = pos
		effects.append({"node": mi, "vel": Vector3(randf_range(-3, 3), randf_range(1, 4), randf_range(-3, 3)), "life": 0.3})



func _is_buy_mode() -> bool:
	return state["game_mode"] == "buy"


func _buy_open() -> void:
	if not _is_buy_mode() or not alive:
		return
	state["buy_open"] = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_build_buy_menu()


func _buy_close() -> void:
	state["buy_open"] = false
	if buy_menu != null and is_instance_valid(buy_menu):
		buy_menu.queue_free()
	buy_menu = null
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _build_buy_menu() -> void:
	if buy_menu != null and is_instance_valid(buy_menu):
		buy_menu.queue_free()
	var root := Panel.new()
	root.position = Vector2(380, 16)
	root.size = Vector2(520, 670)
	root.add_theme_stylebox_override("panel", _cs_flat(Color("121619"), Color("2c3438")))
	hud.add_child(root)
	buy_menu = root
	var v := VBoxContainer.new()
	v.position = Vector2(20, 8)
	v.custom_minimum_size = Vector2(480, 0)
	v.add_theme_constant_override("separation", 1)
	root.add_child(v)
	v.add_child(_cs_section("ЗАКУПКА CS:GO  ·  $%d" % state["money"]))
	var items := [
		["ВИНТОВКИ", ""],
		["AK-47  — $2700", "rifle"],
		["AWP  — $4750", "sniper"],
		["ПИСТОЛЕТЫ", ""],
		["USP-S  — $200", "pistol"],
		["Desert Eagle  — $700", "revolver"],
		["ДРОБОВИКИ", ""],
		["XM1014  — $2000", "shotgun"],
		["СУБ-ПУЛЕМЁТЫ", ""],
		["MP9  — $1250", "pp"],
		["ГРАНАТЫ", ""],
		["Флешка  — $200", "flash"],
		["Дымовая  — $300", "smoke"],
		["Осколочная  — $300", "frag"],
		["Зажигательная — $400", "molotov"],
		["СНАРЯЖЕНИЕ", ""],
		["Броня  — $650", "armor"],
		["Броня + шлем  — $1000", "armor2"],
		["Дефузер  — $400", "defuse"],
	]
	for it in items:
		if str(it[1]) == "":
			v.add_child(_hud_label("· " + str(it[0]), 12, Color("e08c2e")))
			continue
		var b := Button.new()
		b.text = it[0]
		b.custom_minimum_size = Vector2(0, 26)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var key: String = it[1]
		b.pressed.connect(func(): _buy_item(key))
		v.add_child(b)
	var close_b := Button.new()
	close_b.text = "ЗАКРЫТЬ (B)"
	close_b.custom_minimum_size = Vector2(0, 30)
	close_b.pressed.connect(func(): _buy_close())
	v.add_child(close_b)


func _buy_item(kind: String) -> void:
	var price := {"rifle": 2700, "sniper": 4750, "pistol": 200, "revolver": 700, "shotgun": 2000, "pp": 1250, "armor": 650, "armor2": 1000, "defuse": 400, "flash": 200, "smoke": 300, "frag": 300, "molotov": 400}
	if not price.has(kind):
		return
	var cost: int = price[kind]
	if state["money"] < cost:
		_show_hint("не хватает денег")
		return
	state["money"] -= cost
	match kind:
		"rifle":
			ammo["rifle"] = weapons["rifle"]["mag"]
			switch_weapon("rifle")
		"pistol":
			ammo["pistol"] = weapons["pistol"]["mag"]
			switch_weapon("pistol")
		"revolver":
			ammo["revolver"] = weapons["revolver"]["mag"]
			switch_weapon("revolver")
		"pp":
			ammo["pp"] = weapons["pp"]["mag"]
			switch_weapon("pp")
		"shotgun":
			ammo["shotgun"] = weapons["shotgun"]["mag"]
			switch_weapon("shotgun")
		"sniper":
			ammo["sniper"] = weapons["sniper"]["mag"]
			switch_weapon("sniper")
		"armor":
			hp = 100.0
			armor = 100.0
			state["helmet"] = false
		"armor2":
			hp = 100.0
			armor = 100.0
			state["helmet"] = true
			hp = min(120.0, hp + 20.0)
		"defuse":
			state["defuse_kit"] = true
			_feed("дефузер куплен")
		"flash":
			grenade_flash += 1
			_show_hint("флешка: %d" % grenade_flash)
		"smoke":
			grenade_smoke += 1
			_show_hint("дымовая: %d" % grenade_smoke)
		"frag":
			grenade_frag += 1
			_show_hint("осколочная: %d" % grenade_frag)
		"molotov":
			grenade_molotov += 1
			_show_hint("зажигательная: %d" % grenade_molotov)
	_build_buy_menu()


func _update_thrown_weapons(delta: float) -> void:
	if weapon_thrown.is_empty():
		return
	var alive_list: Array = []
	for w in weapon_thrown:
		if not is_instance_valid(w["node"]):
			continue
		var node: MeshInstance3D = w["node"]
		w["vel"] = Vector3(w["vel"].x, w["vel"].y - 22.0 * delta, w["vel"].z)
		node.global_position += w["vel"] * delta
		node.rotation.x += delta * 9.0
		if not w["dmg_hit"]:
			for b in bots:
				if b["dead"] or not is_instance_valid(b["node"]):
					continue
				if b["node"].global_position.distance_to(node.global_position) < 0.9:
					damage_bot(b, 35.0)
					w["dmg_hit"] = true
					_feed("оружие попало в голову")
					break
		if node.global_position.y < -4.0:
			node.queue_free()
			continue
		alive_list.append(w)
	weapon_thrown = alive_list

func throw_weapon() -> void:
	var w = weapons[weapon]
	if w["bomb"] or w["portal"] or w["melee"]:
		_show_hint("это не метается")
		return
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.18, 0.12, 0.7)
	mi.mesh = bm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("2e3238")
	mi.material_override = m
	level_root.add_child(mi)
	var dir: Vector3 = -cam.global_transform.basis.z
	mi.global_position = cam.global_position + dir * 0.8
	var body := {"node": mi, "vel": dir * 16.0 + Vector3(0, 2.0, 0), "dmg_hit": false}
	weapon_thrown.append(body)
	_feed("оружие брошено")
	switch_weapon("knife")

func _cycle_grenade(step: int) -> void:
	var kinds: Array = []
	if grenade_flash > 0: kinds.append("flash")
	if grenade_smoke > 0: kinds.append("smoke")
	if grenade_frag > 0: kinds.append("frag")
	if grenade_molotov > 0: kinds.append("molotov")
	if kinds.is_empty():
		_show_hint("нет гранат")
		grenade_select = 0
		return
	grenade_select = (grenade_select + step + kinds.size()) % kinds.size()
	var names := {"flash": "флешка", "smoke": "дымовая", "frag": "осколочная", "molotov": "зажигательная"}
	_show_hint("граната: " + str(names.get(kinds[grenade_select], kinds[grenade_select])))


func throw_grenade() -> void:
	var kinds: Array = []
	if grenade_flash > 0: kinds.append("flash")
	if grenade_smoke > 0: kinds.append("smoke")
	if grenade_frag > 0: kinds.append("frag")
	if grenade_molotov > 0: kinds.append("molotov")
	if kinds.is_empty():
		_show_hint("нет гранат")
		return
	var kind: String = kinds[clampi(grenade_select, 0, kinds.size() - 1)]
	if kind == "frag": grenade_frag -= 1
	elif kind == "flash": grenade_flash -= 1
	elif kind == "smoke": grenade_smoke -= 1
	else: grenade_molotov -= 1
	_throw_player_grenade(kind)


func _throw_player_grenade(kind: String) -> void:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.09
	sm.height = 0.18
	mi.mesh = sm
	var m := StandardMaterial3D.new()
	if kind == "molotov":
		m.albedo_color = Color("ff7a2e")
	elif kind == "flash":
		m.albedo_color = Color("e8f2ff")
	elif kind == "frag":
		m.albedo_color = Color("9aa6ad")
	else:
		m.albedo_color = Color("7d8a92")
	mi.material_override = m
	add_child(mi)
	var dir: Vector3 = -cam.global_transform.basis.z
	mi.global_position = cam.global_position + dir * 0.5
	live_grenades.append({"node": mi, "vel": dir * 13.0 + Vector3(0, 2.2, 0), "t": 1.5, "kind": kind})
	_play_sfx("reload")


func _update_live_grenades(delta: float) -> void:
	var keep: Array = []
	for g in live_grenades:
		if not is_instance_valid(g["node"]):
			continue
		var node: MeshInstance3D = g["node"]
		var vel: Vector3 = g["vel"]
		vel.y -= 14.0 * delta
		node.global_position += vel * delta
		if node.global_position.y < 0.15:
			node.global_position.y = 0.15
			if vel.y < -0.5:
				vel.y = absf(vel.y) * 0.42
				vel.x *= 0.7
				vel.z *= 0.7
				_play_sfx("step")
			else:
				vel.y = 0.0
		g["vel"] = vel
		g["t"] = float(g["t"]) - delta
		node.rotation.x += delta * 6.0
		if float(g["t"]) > 0.0:
			keep.append(g)
			continue
		var kp: Vector3 = node.global_position
		node.queue_free()
		_explode_player_grenade(str(g["kind"]), kp)
	live_grenades = keep


func _explode_player_grenade(kind: String, pos: Vector3) -> void:
	if kind == "flash":
		for b in bots:
			if not b["dead"] and is_instance_valid(b["node"]):
				if b["node"].global_position.distance_to(pos) < 9.0:
					b["cd"] = maxf(float(b["cd"]), 2.4)
					b["blind"] = 2.2
		var to_flash: Vector3 = pos - cam.global_position
		var facing: float = (-cam.global_transform.basis.z).dot(to_flash.normalized())
		var fd: float = cam.global_position.distance_to(pos)
		if fd < 14.0 and facing > 0.25:
			flash_blind = clampf(2.6 * (1.0 - fd / 16.0) * facing, 0.3, 2.6)
		for i in range(6):
			_spawn_spark(pos, Color("ffffff"))
		_play_sfx("beep")
		_feed("флешка: вспышка")
	elif kind == "smoke":
		_spawn_smoke_zone(pos, 10.0)
		_play_sfx("reload")
		_feed("дымовая: завеса 10 с")
	elif kind == "molotov":
		_spawn_fire_zone(pos, 7.0)
		_play_sfx("win")
		_feed("зажигательная: огонь")
	else:
		for b in bots:
			if not b["dead"] and is_instance_valid(b["node"]):
				var fd: float = b["node"].global_position.distance_to(pos)
				if fd < 7.0:
					damage_bot(b, 120.0 * (1.0 - fd / 7.0))
		var pd: float = player.global_position.distance_to(pos)
		if pd < 7.0 and not state["god"]:
			hurt_player(45.0 * (1.0 - pd / 7.0))
		for i in range(14):
			var sp := pos + Vector3(randf_range(-1.0, 1.0), randf_range(0.0, 1.5), randf_range(-1.0, 1.0))
			_spawn_spark(sp, Color("ffb347"))
		_play_sfx("win")
		_feed("осколочная: взрыв")


func _spawn_smoke_zone(pos: Vector3, life: float) -> void:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 5.2
	sm.height = 4.5
	mi.mesh = sm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.72, 0.75, 0.78, 0.55)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mi.material_override = mat
	add_child(mi)
	mi.global_position = pos + Vector3(0, 1.6, 0)
	smoke_zones.append({"pos": pos, "life": life, "node": mi})


func _spawn_fire_zone(pos: Vector3, life: float) -> void:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 2.8
	sm.height = 1.2
	mi.mesh = sm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.35, 0.05, 0.55)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mi.material_override = mat
	add_child(mi)
	mi.global_position = pos + Vector3(0, 0.5, 0)
	fire_zones.append({"pos": pos, "life": life, "node": mi})


func _spawn_decal(pos: Vector3, normal: Vector3) -> void:
	if decals.size() >= 40:
		var old = decals.pop_front()
		if is_instance_valid(old.get("node")):
			old["node"].queue_free()
	var mi := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(0.14, 0.14)
	mi.mesh = qm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.05, 0.05, 0.05)
	mi.material_override = m
	add_child(mi)
	mi.global_position = pos + normal * 0.02
	if normal.length() > 0.01:
		mi.look_at(pos + normal, Vector3.UP)
	decals.append({"node": mi, "life": 12.0})


func _update_decals(delta: float) -> void:
	var keep: Array = []
	for d in decals:
		if not is_instance_valid(d.get("node")):
			continue
		d["life"] = float(d["life"]) - delta
		if float(d["life"]) > 0.0:
			keep.append(d)
		else:
			d["node"].queue_free()
	decals = keep


func toggle_fire_mode() -> void:
	var w = weapons[weapon]
	if w["melee"] or w["bomb"] or w["portal"]:
		return
	if not bool(w["auto"]):
		_show_hint("только одиночный")
		return
	var order := ["auto", "burst", "single"]
	fire_mode = order[(order.find(fire_mode) + 1) % order.size()]
	burst_left = 0
	_show_hint("режим огня: " + fire_mode)


func _radio_next() -> void:
	var msgs := ["нужен дым!", "враг замечен!", "прикрой меня!", "го на точку!"]
	radio_idx = (radio_idx + 1) % msgs.size()
	_feed("РАДИО: " + msgs[radio_idx])
	_play_sfx("beep")


func _map_zone_labels(name: String) -> Array:
	match name:
		"mirage":
			return [[Vector2(12.5, -22.7), "A"], [Vector2(-16.4, 20.9), "B"], [Vector2(45.2, 10.9), "T"], [Vector2(-11.5, -19.2), "CT"], [Vector2(0.0, 0.0), "МИД"]]
		"dust":
			return [[Vector2(14.98, 24.19), "T"], [Vector2(-8.06, -34.5), "CT"]]
	return []



func _apply_crosshair() -> void:
	if cross_lines.size() == 4:
		cross_lines[0].position = Vector2(-1, -cross_gap - cross_size)
		cross_lines[0].size = Vector2(2, cross_size)
		cross_lines[1].position = Vector2(-1, cross_gap)
		cross_lines[1].size = Vector2(2, cross_size)
		cross_lines[2].position = Vector2(-cross_gap - cross_size, -1)
		cross_lines[2].size = Vector2(cross_size, 2)
		cross_lines[3].position = Vector2(cross_gap, -1)
		cross_lines[3].size = Vector2(cross_size, 2)
		for ln in cross_lines:
			ln.color = cross_color
	if cross_dot_rect != null and is_instance_valid(cross_dot_rect):
		cross_dot_rect.visible = cross_dot
		cross_dot_rect.color = cross_color


func _ally_fire_check(from: Vector3, dir: Vector3, max_dist: float, dmg: float) -> void:
	var keep: Array = []
	for a in ally_bots:
		var nd = a.get("node")
		if not is_instance_valid(nd):
			continue
		var chest: Vector3 = nd.global_position + Vector3(0, 1.1, 0)
		var to_a: Vector3 = chest - from
		var t: float = to_a.dot(dir)
		if t > 0.5 and t < max_dist and (chest - (from + dir * t)).length() < 0.55:
			a["hp"] = float(a.get("hp", 100.0)) - dmg * 0.8
			if state["game_mode"] == "buy":
				state["money"] = max(0, int(state["money"]) - 300)
			_feed("штраф за союзника: -$300")
			if float(a["hp"]) <= 0.0:
				nd.queue_free()
				_feed("союзник убит — штраф")
				a["dead"] = true
				continue
		keep.append(a)
	if keep.size() != ally_bots.size():
		ally_bots = keep


func _spawn_hostage(name: String) -> void:
	hostage_pos = _ct_spawn(name) + Vector3(0.0, 0.05, 0.0)
	hostage_progress = 0.0
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.6, 1.2, 0.5)
	mi.mesh = bm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("e8d27a")
	mi.material_override = m
	level_root.add_child(mi)
	mi.global_position = hostage_pos + Vector3(0, 0.6, 0)
	hostage_node = mi


func _update_hostage(delta: float) -> void:
	if not bool(state.get("hostage_mode", false)) or not alive or hostage_node == null or not is_instance_valid(hostage_node):
		return
	if player.global_position.distance_to(hostage_pos) < 2.4:
		hostage_progress = minf(3.0, hostage_progress + delta)
		_show_hint("спасаю заложника: %.1f / 3.0 (стой рядом)" % hostage_progress)
		if hostage_progress >= 3.0:
			_feed("заложник спасён!")
			_play_sfx("win")
			_unlock_achievement("hostage_savior")
			_win()
	else:
		hostage_progress = maxf(0.0, hostage_progress - delta * 0.5)


func _show_hint(text: String) -> void:
	state["hint"] = text


func _feed(text: String) -> void:
	feed_lines.append(text)
	if feed_lines.size() > 6:
		feed_lines.pop_front()
	if lbl_feed != null and is_instance_valid(lbl_feed):
		lbl_feed.text = "
".join(feed_lines)
		lbl_feed.visible = true
		feed_t = 6.0


func _show_menu() -> void:
	state["mode"] = "menu"
	state["paused"] = false
	state["console"] = false
	if menu: menu.visible = true
	if pause_menu: pause_menu.visible = false
	if console_box: console_box.visible = false
	if hud: hud.visible = false
	if result_screen: result_screen.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_music_play(0)
	_show_death_screen(false)
	_sync_split(false)


func pause_game() -> void:
	if state["mode"] != "playing":
		return
	state["paused"] = true
	pause_menu.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if pause_map: pause_map.select(menu_map.get_selected_id())
	if pause_mode: pause_mode.select(menu_mode.get_selected_id())
	if pause_quality: pause_quality.select(menu_quality.get_selected_id())
	if pause_sens: pause_sens.value = state["sens"]


func resume_game() -> void:
	state["paused"] = false
	pause_menu.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func start_game(split_mode := false) -> void:
	state["mode"] = "playing"
	state["paused"] = false
	state["console"] = false
	if not acc_logged:
		_show_hint("войди в аккаунт — прогресс не сохранится")
	state["kills"] = 0
	state["deaths"] = 0
	shots_fired = 0
	hits_landed = 0
	damage_dealt = 0.0
	var _mi := menu_mode.get_selected_id()
	state["game_mode"] = "free" if _mi == 1 else ("buy" if _mi == 2 else "dm")
	state["duel"] = _mi == 3
	state["training"] = false
	state["boss"] = false
	state["arms_race"] = false
	state["comp5"] = false
	state["hostage_mode"] = false
	state["tournament"] = false
	if _mi == 0:
		state["game_mode"] = "dm"
		state["match_kills"] = 20
		state["bot_count"] = maxi(2, int(sp_bots.value)) if sp_bots != null and is_instance_valid(sp_bots) else int(state.get("bot_count", 5))
		if sp_mk != null and is_instance_valid(sp_mk):
			sp_mk.set_value_no_signal(20.0)
	elif _mi == 2:
		state["game_mode"] = "buy"
		state["bot_count"] = maxi(2, int(sp_bots.value)) if sp_bots != null and is_instance_valid(sp_bots) else int(state.get("bot_count", 5))
	elif _mi == 3:
		state["bot_count"] = 1
		state["match_kills"] = 1
	elif _mi == 4:
		state["game_mode"] = "survival"
		state["bot_count"] = 1
		state["match_kills"] = 999
		state["wave"] = 1
		state["wave_t"] = 0.0
	elif _mi == 5:
		state["game_mode"] = "capture"
		state["bot_count"] = 3
		state["cap_t"] = 0.0
	elif _mi == 6:
		state["game_mode"] = "dm"
		state["bot_count"] = 1
		state["match_kills"] = 1
		hp = 1.0
	elif _mi == 7:
		state["game_mode"] = "dm"
		state["bot_count"] = 1
		state["match_kills"] = 3
		weapon = "sniper"
	elif _mi == 8:
		state["game_mode"] = "dm"
		state["bot_count"] = 4
		state["match_kills"] = 10
		weapon = "pistol"
	elif _mi == 9:
		state["training"] = true
		state["bot_count"] = 3
		state["match_kills"] = 20
	elif _mi == 10:
		state["game_mode"] = "survival"
		state["boss"] = true
		state["bot_count"] = 1
		state["match_kills"] = 999
		state["wave"] = 1
		state["wave_t"] = 0.0
	elif _mi == 11:
		state["game_mode"] = "dm"
		state["bot_count"] = 10
		state["match_kills"] = 10
	elif _mi == 12:
		state["game_mode"] = "dm"
		state["bot_count"] = 4
		state["match_kills"] = 999
		state["arms_race"] = true
		state["race_idx"] = 0
	elif _mi == 13:
		state["game_mode"] = "buy"
		state["comp5"] = true
		state["bot_count"] = 5
	elif _mi == 14:
		state["game_mode"] = "dm"
		state["bot_count"] = 4
		state["match_kills"] = 999
		state["hostage_mode"] = true
	elif _mi == 15:
		state["game_mode"] = "dm"
		state["bot_count"] = 1
		state["match_kills"] = 1
		state["tournament"] = true
		state["tourney_round"] = 1
		state["tourney_log"] = []
	has_bomb = state["game_mode"] == "buy" and str(state["team"]) == "t"
	state["round"] = 1
	state["round_wins"] = 0
	state["round_losses"] = 0
	state["round_log"] = []
	state["round_t"] = 0.0
	state["defuse_t"] = 0.0
	if state["game_mode"] == "buy":
		state["money"] = int(state.get("start_money", 800))
	_update_team_buttons()
	state["sens"] = menu_sens.value
	Engine.max_fps = state["fps_cap"]
	set_quality(["potato", "normal", "high"][menu_quality.get_selected_id()])
	hp = 100.0
	alive = true
	respawn_t = 0.0
	invuln = 1.5
	ammo["rifle"] = weapons["rifle"]["mag"]
	ammo["pistol"] = weapons["pistol"]["mag"]
	if bool(state.get("arms_race", false)):
		weapon = "pistol"
		ammo["pistol"] = int(weapons["pistol"]["mag"])
	else:
		weapon = "rifle"
	rebuild_viewmodel()
	clear_entities()
	load_map(MAPS[menu_map.get_selected_id()])
	_music_play(1)
	menu.visible = false
	pause_menu.visible = false
	console_box.visible = false
	hud.visible = true
	_show_death_screen(false)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_update_hud(0.0)
	_sync_split(split_mode)


func clear_entities() -> void:
	for b in bots:
		if is_instance_valid(b["node"]):
			b["node"].queue_free()
	bots.clear()
	for a in ally_bots:
		if is_instance_valid(a.get("node")):
			a["node"].queue_free()
	ally_bots.clear()
	for e in enemies:
		if is_instance_valid(e["node"]):
			e["node"].queue_free()
	enemies.clear()
	for n in bot_grenades:
		if is_instance_valid(n["node"]):
			n["node"].queue_free()
	bot_grenades.clear()
	for p in props:
		if is_instance_valid(p["node"]):
			p["node"].queue_free()
	props.clear()
	for p in pickups:
		if is_instance_valid(p["node"]):
			p["node"].queue_free()
	pickups.clear()
	carried = null
	if portals.has("a") and portals["a"] != null and is_instance_valid(portals["a"]["node"]):
		portals["a"]["node"].queue_free()
	if portals.has("b") and portals["b"] != null and is_instance_valid(portals["b"]["node"]):
		portals["b"]["node"].queue_free()
	portals.clear()
	if bomb != null and is_instance_valid(bomb["node"]):
		bomb["node"].queue_free()
	bomb = null


func spawn_bot(pos: Vector3, bname: String) -> void:
	var b := CharacterBody3D.new()
	b.collision_layer = 4
	b.collision_mask = 1
	b.position = pos
	b.set_meta("role", ["assault", "runner", "sniper", "medic", "planter"][bots.size() % 5])
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.32
	cap.height = 1.75
	cs.shape = cap
	cs.position.y = 0.9
	b.add_child(cs)
	var torso := MeshInstance3D.new()
	var tb := BoxMesh.new()
	tb.size = Vector3(0.52, 0.64, 0.34)
	torso.mesh = tb
	torso.position.y = 1.03
	var tm := StandardMaterial3D.new()
	tm.albedo_color = Color("b04a36")
	torso.material_override = tm
	b.add_child(torso)
	var head := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.18
	sm.height = 0.36
	head.mesh = sm
	head.position.y = 1.52
	var hm := StandardMaterial3D.new()
	hm.albedo_color = Color("d2a06a")
	head.material_override = hm
	b.add_child(head)
	var leg1 := MeshInstance3D.new()
	var lb := BoxMesh.new()
	lb.size = Vector3(0.18, 0.72, 0.22)
	leg1.mesh = lb
	leg1.position = Vector3(-0.13, 0.36, 0)
	var lm := StandardMaterial3D.new()
	lm.albedo_color = Color("6b3f2a")
	leg1.material_override = lm
	b.add_child(leg1)
	var leg2 := MeshInstance3D.new()
	var lb2 := BoxMesh.new()
	lb2.size = Vector3(0.18, 0.72, 0.22)
	leg2.mesh = lb2
	leg2.position = Vector3(0.13, 0.36, 0)
	leg2.material_override = lm
	b.add_child(leg2)
	var arm1 := MeshInstance3D.new()
	var ab := BoxMesh.new()
	ab.size = Vector3(0.14, 0.5, 0.16)
	arm1.mesh = ab
	arm1.position = Vector3(-0.34, 1.02, 0)
	var am := StandardMaterial3D.new()
	am.albedo_color = Color("a8462f")
	arm1.material_override = am
	b.add_child(arm1)
	var arm2 := MeshInstance3D.new()
	var ab2 := BoxMesh.new()
	ab2.size = Vector3(0.14, 0.5, 0.16)
	arm2.mesh = ab2
	arm2.position = Vector3(0.34, 1.02, 0)
	arm2.material_override = am
	b.add_child(arm2)
	var gun := MeshInstance3D.new()
	var gb := BoxMesh.new()
	gb.size = Vector3(0.08, 0.1, 0.52)
	gun.mesh = gb
	gun.position = Vector3(0.16, 1.12, -0.36)
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color("33373d")
	gun.material_override = gm
	b.add_child(gun)
	add_child(b)
	var data := {"node": b, "hp": 100.0, "name": bname, "dead": false, "respawn": 0.0, "spawn": pos, "cd": randf_range(1.0, 2.0)}
	b.set_meta("bot", data)
	bots.append(data)


func _normalize_spawn_type(t: String) -> String:
	t = t.to_lower().strip_edges()
	if t.begins_with("prop_"):
		t = t.substr(5)
	elif t.begins_with("npc_"):
		t = t.substr(4)
	elif t.begins_with("item_"):
		t = t.substr(5)
	match t:
		"companion_cube":
			return "companion"
		"explosive_barrel":
			return "explosive"
		"turret_portal", "turret_hl2", "sentry":
			return "turret"
		"medkit", "healthkit":
			return "health"
		"ammobox", "battery":
			return "ammo"
	return t


func spawn_entity(type: String) -> void:
	var raw := type
	type = _normalize_spawn_type(type)
	log_line("SPAWN request raw=%s type=%s props=%d enemies=%d pickups=%d" % [raw, type, props.size(), enemies.size(), pickups.size()])
	if player == null:
		log_line("SPAWN FAIL: player is null", "ff7a6e")
		return
	var fwd := -player.transform.basis.z
	var from := player.global_position + Vector3(0, 1.0, 0)
	var dist := 3.2
	var rq := PhysicsRayQueryParameters3D.create(from, from + fwd * dist, 1, [player.get_rid()])
	var rh := get_world_3d().direct_space_state.intersect_ray(rq)
	if rh:
		dist = clamp(from.distance_to(rh["position"]) - 0.8, 0.9, 3.2)
	var pos := player.global_position + fwd * dist
	pos.y = player.global_position.y
	log_line("SPAWN pos=(%.1f,%.1f,%.1f) dist=%.2f" % [pos.x, pos.y, pos.z, dist])
	match type:
		"cube", "companion", "barrel", "explosive", "radio":
			_spawn_prop(type, pos)
		"headcrab", "zombie", "combine", "turret":
			_spawn_enemy(type, pos)
		"health", "ammo":
			_spawn_pickup(type, pos)
		_:
			log_line("SPAWN FAIL unknown type '%s'" % type, "ff7a6e")


func _spawn_prop(type: String, pos: Vector3) -> void:
	var body := RigidBody3D.new()
	body.mass = 2.0
	body.collision_layer = 8
	body.collision_mask = 1 | 2 | 4 | 8
	body.continuous_cd = true
	body.linear_damp = 0.15
	body.angular_damp = 0.4
	var pm := PhysicsMaterial.new()
	pm.friction = 0.6
	pm.bounce = 0.25
	body.physics_material_override = pm
	var size := Vector3(0.9, 0.9, 0.9)
	var colr := "8d9aa1"
	var hpv := 100.0
	var explodes := false
	match type:
		"companion":
			colr = "c9b8bd"
		"barrel":
			size = Vector3(0.72, 1.0, 0.72)
			colr = "7a4a2a"
			hpv = 30.0
		"explosive":
			size = Vector3(0.72, 1.0, 0.72)
			colr = "a8382a"
			hpv = 20.0
			explodes = true
		"radio":
			size = Vector3(0.45, 0.32, 0.3)
			colr = "8a6a3f"
			hpv = 40.0
	body.position = pos + Vector3(0, size.y * 0.5 + 0.02, 0)
	var mi := MeshInstance3D.new()
	mi.mesh = _box_mesh(size)
	var mat: StandardMaterial3D = _ent_material(type)
	if not ent_tex.has(type):
		mat.albedo_color = Color(colr)
	else:
		mat.albedo_color = Color.WHITE
	mi.material_override = mat
	body.add_child(mi)
	if type == "companion":
		var q := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(size.x, size.z)
		q.mesh = qm
		var mq := StandardMaterial3D.new()
		mq.albedo_color = Color("d8c9cf")
		q.material_override = mq
		q.rotation.x = PI * 0.5
		q.position = Vector3(0, -size.y * 0.5 - 0.003, 0)
		body.add_child(q)
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	body.add_child(cs)
	add_child(body)
	var data := {"kind": "prop", "type": type, "node": body, "hp": hpv, "dead": false, "remove": 0.6, "explodes": explodes, "name": type, "squash": 0.0, "companion": type == "companion"}
	body.set_meta("ent", data)
	body.contact_monitor = true
	body.max_contacts_reported = 4
	body.body_entered.connect(_on_prop_body_entered.bind(body))
	props.append(data)
	if type == "companion":
		data["remove"] = 999.0

	log_line("SPAWN OK prop %s node=%s pos=(%.1f,%.1f,%.1f)" % [type, str(body), pos.x, pos.y, pos.z])


func _spawn_enemy(type: String, pos: Vector3) -> void:
	var b := CharacterBody3D.new()
	b.collision_layer = 4
	b.collision_mask = 1
	b.position = pos
	var size := Vector3(0.55, 0.5, 0.55)
	var colr := "7a2b22"
	var kind := "headcrab"
	var hpv := 28.0
	match type:
		"zombie":
			size = Vector3(0.7, 1.7, 0.6)
			colr = "6e7a52"
			kind = "zombie"
			hpv = 130.0
		"combine":
			size = Vector3(0.7, 1.75, 0.6)
			colr = "9fb4c9"
			kind = "combine"
			hpv = 100.0
		"turret":
			size = Vector3(0.85, 1.1, 0.85)
			colr = "f0f0ee"
			kind = "turret"
			hpv = 90.0
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = max(0.28, size.x * 0.45)
	cap.height = max(0.6, size.y)
	cs.shape = cap
	cs.position.y = size.y * 0.5
	b.add_child(cs)
	var mi := MeshInstance3D.new()
	mi.mesh = _box_mesh(size)
	mi.position.y = size.y * 0.5
	var mat: StandardMaterial3D = _ent_material(type)
	if ent_tex.has(type):
		mat.albedo_color = Color.WHITE
	else:
		mat.albedo_color = Color(colr)
	mi.material_override = mat
	b.add_child(mi)
	add_child(b)
	var data := {"kind": kind, "node": b, "hp": hpv, "dead": false, "cd": randf_range(0.5, 1.5), "phase": randf() * 6.0, "name": type, "type": type}
	b.set_meta("ent", data)
	enemies.append(data)

	log_line("SPAWN OK enemy %s nodepos=(%.1f,%.1f,%.1f)" % [type, pos.x, pos.y, pos.z])


func _spawn_pickup(type: String, pos: Vector3) -> void:
	var area := Area3D.new()
	area.collision_layer = 16
	area.collision_mask = 0
	area.position = pos + Vector3(0, 0.3, 0)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.5, 0.35, 0.45)
	mi.mesh = bm
	var mat: StandardMaterial3D = _ent_material(type)
	if ent_tex.has(type):
		mat.albedo_color = Color.WHITE
	else:
		mat.albedo_color = Color("f0f2ec") if type == "health" else Color("4a5a35")
	mi.material_override = mat
	area.add_child(mi)
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(0.5, 0.35, 0.45)
	cs.shape = sh
	area.add_child(cs)
	add_child(area)
	area.set_meta("pickup", type)
	pickups.append({"node": area, "type": type})

	log_line("SPAWN OK pickup %s pos=(%.1f,%.1f,%.1f)" % [type, pos.x, pos.y, pos.z])


func pick_up(data) -> void:
	if carried != null:
		return
	carried = data
	if data["node"] is RigidBody3D:
		data["node"].freeze = true


func drop_carried() -> void:
	if carried == null:
		return
	if is_instance_valid(carried["node"]) and carried["node"] is RigidBody3D:
		carried["node"].freeze = false
	carried = null


func throw_carried() -> void:
	if carried == null:
		return
	var data = carried
	carried = null
	if is_instance_valid(data["node"]) and data["node"] is RigidBody3D:
		var rb: RigidBody3D = data["node"]
		rb.freeze = false
		var dir := -cam.global_transform.basis.z
		rb.linear_velocity = dir * 18.0 + Vector3(0, 1.5, 0)
		rb.angular_velocity = Vector3(randf_range(-6, 6), randf_range(-6, 6), randf_range(-6, 6))


func collect_pickup(area: Area3D) -> void:
	var type: String = area.get_meta("pickup")
	if type == "health":
		hp = min(100.0, hp + 35.0)
		_feed("+35 HP")
	elif type == "weapon":
		ammo["rifle"] = int(weapons["rifle"]["mag"]) * 2
		ammo["pistol"] = int(weapons["pistol"]["mag"]) * 2
		weapon = "rifle"
		fire_mode = "auto"
		rebuild_viewmodel()
		_feed("+оружие подобрано")
	else:
		ammo["rifle"] = min(90, ammo["rifle"] + 30)
		ammo["pistol"] = min(36, ammo["pistol"] + 12)
		_feed("+30 патронов")
	area.queue_free()
	for i in range(pickups.size() - 1, -1, -1):
		if pickups[i]["node"] == area:
			pickups.remove_at(i)


func damage_entity(data, dmg: float) -> void:
	if data == null or data["dead"]:
		return
	data["hp"] -= dmg
	if data["hp"] <= 0:
		kill_entity(data)


func kill_entity(data) -> void:
	if data["dead"]:
		return
	data["dead"] = true
	var node = data["node"]
	if data.get("explodes", false):
		if is_instance_valid(node):
			explode(node.global_position, 4.5, 60.0)
	if is_instance_valid(node):
		node.queue_free()
	_hitmarker("kill")


func explode(pos: Vector3, radius: float, dmg: float) -> void:
	if explode_depth > 6:
		return
	explode_depth += 1
	for b in bots:
		if b["dead"] or not is_instance_valid(b["node"]):
			continue
		var d: float = b["node"].global_position.distance_to(pos)
		if d < radius:
			damage_bot(b, dmg * (1.0 - d / radius) * 1.5)
	for e in enemies:
		if e["dead"] or not is_instance_valid(e["node"]):
			continue
		var d2: float = e["node"].global_position.distance_to(pos)
		if d2 < radius:
			damage_entity(e, dmg * (1.0 - d2 / radius) * 1.5)
	for p in props:
		if p["dead"] or not is_instance_valid(p["node"]):
			continue
		var d3: float = p["node"].global_position.distance_to(pos)
		if d3 < radius:
			if p["node"] is RigidBody3D:
				var imp: Vector3 = (p["node"].global_position - pos).normalized() * (1.0 - d3 / radius) * 9.0
				imp.y += 2.5
				p["node"].apply_central_impulse(imp)
			damage_entity(p, dmg * (1.0 - d3 / radius) * 1.5)
	var pd: float = player.global_position.distance_to(pos)
	if pd < radius:
		hurt_player(dmg * (1.0 - pd / radius))
	for i in range(12):
		_spawn_spark(pos, Color("ffb347"))
	explode_depth -= 1


func plant_bomb() -> void:
	if bomb != null:
		_log("C4 уже установлена.", "ffd479")
		return
	var pos := player.global_position + (-player.transform.basis.z) * 1.1
	if state["game_mode"] == "buy" and not _in_plant_zone(pos):
		_show_hint("C4 ставится только в зоне установки")
		_feed("здесь ставить нельзя")
		return
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.32, 0.14, 0.42)
	mi.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("30352f")
	mi.material_override = mat
	level_root.add_child(mi)
	mi.global_position = pos + Vector3(0, 0.07, 0)
	bomb = {"node": mi, "pos": pos + Vector3(0, 0.1, 0), "t": 20.0}
	if state["game_mode"] == "buy":
		state["money"] = min(16000, int(state["money"]) + 300)
		_show_hint("C4 установлена — ждём взрыв")
	_feed("C4 установлена — 20 секунд")


func fire_portal(alt: bool) -> void:
	var from := cam.global_position
	var dir := -cam.global_transform.basis.z
	var q := PhysicsRayQueryParameters3D.create(from, from + dir * 120.0, 0xFFFFFFFF, [player.get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if not hit:
		return
	var pos: Vector3 = hit["position"]
	var n: Vector3 = hit["normal"]
	if abs(n.y) > 0.6:
		n = player.global_position - pos
		n.y = 0
		if n.length() < 0.01:
			n = Vector3.FORWARD
		n = n.normalized()
		pos.y = max(pos.y + 1.25, player.global_position.y + 1.15)
	if not portals.has("a"):
		portals = {"a": null, "b": null, "cd": 0.0}
	var key := "b" if alt else "a"
	if portals[key] != null and is_instance_valid(portals[key]["node"]):
		portals[key]["node"].queue_free()
	var ring := _make_portal_ring(pos, n, alt)
	portals[key] = {"pos": pos, "normal": n, "node": ring}
	portals["cd"] = 0.5
	_spawn_spark(pos, Color("ff8a2a") if not alt else Color("3aa8ff"))


func _make_portal_ring(pos: Vector3, n: Vector3, alt: bool) -> Node3D:
	var root := Node3D.new()
	level_root.add_child(root)
	root.global_position = pos
	root.look_at(pos + n, Vector3.UP)
	var col := Color("3aa8ff") if alt else Color("ff8a2a")
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 1.6
	for i in range(14):
		var a := TAU * float(i) / 14.0
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.17, 0.24, 0.12)
		mi.mesh = bm
		mi.material_override = mat
		mi.position = Vector3(cos(a) * 1.0, sin(a) * 1.0, 0)
		root.add_child(mi)
	var disc := MeshInstance3D.new()
	var dm := BoxMesh.new()
	dm.size = Vector3(1.72, 1.72, 0.02)
	disc.mesh = dm
	var dmat := StandardMaterial3D.new()
	dmat.albedo_color = Color(0.02, 0.04, 0.03)
	dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	disc.material_override = dmat
	root.add_child(disc)
	return root


func spawn_portals() -> void:
	var fwd := -player.transform.basis.z
	var right := player.transform.basis.x
	var base := player.global_position + fwd * 4.2
	var a := base - right * 2.1
	var b := base + right * 2.1
	for pair in [[a, false], [b, true]]:
		var pos: Vector3 = pair[0]
		var n: Vector3 = player.global_position - pos
		n.y = 0
		n = n.normalized()
		pos.y = player.global_position.y + 1.25
		if portals.has("a") == false:
			portals = {"a": null, "b": null, "cd": 0.0}
		var key := "b" if pair[1] else "a"
		if portals[key] != null and is_instance_valid(portals[key]["node"]):
			portals[key]["node"].queue_free()
		portals[key] = {"pos": pos, "normal": n, "node": _make_portal_ring(pos, n, pair[1])}
	portals["cd"] = 0.8

func _on_pause_quality(i: int) -> void:
	set_quality(["potato", "normal", "high"][i])
	menu_quality.select(i)


func _on_pause_map(i: int) -> void:
	menu_map.select(i)


func _on_pause_mode(i: int) -> void:
	menu_mode.select(i)

















func _on_fps_selected(i: int) -> void:
	state["fps_cap"] = [0, 60, 120, 144][i]
	Engine.max_fps = state["fps_cap"]


func _on_fov_changed(v: float) -> void:
	state["fov"] = v
	cam.fov = v


func _servers_file_text() -> String:
	var candidates := [
		_asset_path("servers", "servers.txt"),
		"res://servers/servers.txt",
		"res://../servers/servers.txt",
		OS.get_executable_path().get_base_dir().path_join("servers/servers.txt")
	]
	var path := ""
	for c in candidates:
		if FileAccess.file_exists(str(c)):
			path = str(c)
			break
	if path == "":
		return ""
	var fh := FileAccess.open(path, FileAccess.READ)
	if fh == null:
		return ""
	var txt := fh.get_as_text()
	fh.close()
	return txt


func _servers_parse(txt: String) -> Array:
	var out: Array = []
	if txt.strip_edges() == "":
		return out
	for raw in txt.split("`n"):
		var ln := raw.strip_edges()
		if ln == "" or ln.begins_with("//") or ln.begins_with("#"):
			continue
		var parts: Array = []
		if ln.contains("|"):
			parts = ln.split("|")
		else:
			parts = ln.split(" ", false)
		var addr := str(parts[0]).strip_edges()
		if addr == "":
			continue
		var sname := str(parts[1]).strip_edges() if parts.size() > 1 else addr
		var smap := str(parts[2]).strip_edges() if parts.size() > 2 else "?"
		out.append({"addr": addr, "name": sname, "map": smap})
	return out


func _servers_reload(show_msg: bool = false) -> void:
	var txt := _servers_file_text()
	server_entries = _servers_parse(txt)
	if servers_list != null and is_instance_valid(servers_list):
		for c in servers_list.get_children():
			c.queue_free()
		server_buttons.clear()
		if server_entries.is_empty():
			var empty := _hud_label("список пуст", 14, Color("7f8b91"))
			servers_list.add_child(empty)
		for i in range(server_entries.size()):
			var e = server_entries[i]
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 10)
			var lbl := _hud_label("%s  ·  %s" % [str(e["name"]), str(e["map"])], 14, Color("cfe0d4"))
			lbl.custom_minimum_size = Vector2(430, 0)
			row.add_child(lbl)
			var addr_lbl := _hud_label(str(e["addr"]), 13, Color("7f8b91"))
			addr_lbl.custom_minimum_size = Vector2(200, 0)
			row.add_child(addr_lbl)
			var b := Button.new()
			b.text = "ЗАЙТИ"
			b.custom_minimum_size = Vector2(100, 30)
			var aaddr := str(e["addr"])
			b.pressed.connect(func(): _servers_join(aaddr))
			row.add_child(b)
			servers_list.add_child(row)
			server_buttons.append(b)
	if servers_hint != null and is_instance_valid(servers_hint):
		servers_hint.text = "серверов в списке: %d  ·  файл: servers/servers.txt\nформат строки: ip:порт | название | карта" % server_entries.size()
	if show_msg:
		_log("список серверов обновлён: %d" % server_entries.size(), "8ff2a4")


func _servers_split(addr: String) -> Array:
	var a := addr.strip_edges()
	var port := 4242
	var idx := a.rfind(":")
	if idx > 0 and idx < a.length() - 1:
		var pt := a.substr(idx + 1)
		if pt.is_valid_int():
			port = int(pt)
			a = a.substr(0, idx)
	return [a, port]


func _servers_join(addr: String) -> void:
	var ap := _servers_split(addr)
	var ip := str(ap[0])
	var port: int = ap[1]
	if net_ip_input != null:
		net_ip_input.text = ip
	_servers_close()
	_join_at(ip, port)


func _join_at(ip: String, port: int) -> void:
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_client(ip, port)
	if err != OK:
		_log("не удалось подключиться к %s:%d — %s" % [ip, port, err], "ff7a6e")
		return
	multiplayer.multiplayer_peer = peer
	net_mode = "client"
	log_line("CLIENT CONNECTING to %s:%d" % [ip, port], "8ff2a4")
	_log("подключаюсь к %s:%d" % [ip, port], "8ff2a4")


func _servers_open() -> void:
	state["mode"] = "menu"
	state["paused"] = false
	state["console"] = false
	if menu: menu.visible = false
	if pause_menu: pause_menu.visible = false
	if hud: hud.visible = false
	if console_box: console_box.visible = false
	if death_bg: death_bg.visible = false
	if death_panel: death_panel.visible = false
	servers_panel.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_servers_reload(false)


func _servers_close() -> void:
	if servers_panel != null and is_instance_valid(servers_panel):
		servers_panel.visible = false
	if menu != null:
		menu.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _build_servers() -> void:
	var th := _cs_theme()
	servers_panel = Control.new()
	servers_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	servers_panel.theme = th
	servers_panel.visible = false
	ui_layer.add_child(servers_panel)
	var bg := ColorRect.new()
	bg.color = Color(0.043, 0.052, 0.058, 0.98)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	servers_panel.add_child(bg)
	var top := Panel.new()
	top.position = Vector2(0, 0)
	top.size = Vector2(1280, 56)
	top.add_theme_stylebox_override("panel", _cs_flat(Color("121619"), Color("2c3438")))
	servers_panel.add_child(top)
	var ttl := _hud_label("ОНЛАЙН СЕРВЕРЫ", 20, Color("eef3f6"))
	ttl.position = Vector2(24, 14)
	top.add_child(ttl)
	var box := Panel.new()
	box.position = Vector2(40, 88)
	box.size = Vector2(1200, 480)
	box.add_theme_stylebox_override("panel", _cs_flat(Color("121619"), Color("2c3438")))
	servers_panel.add_child(box)
	var vb := VBoxContainer.new()
	vb.position = Vector2(24, 18)
	vb.custom_minimum_size = Vector2(1150, 0)
	vb.add_theme_constant_override("separation", 10)
	box.add_child(vb)
	vb.add_child(_cs_section("СПИСОК"))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(1140, 300)
	vb.add_child(scroll)
	servers_list = VBoxContainer.new()
	servers_list.custom_minimum_size = Vector2(1120, 0)
	servers_list.add_theme_constant_override("separation", 6)
	scroll.add_child(servers_list)
	servers_hint = _hud_label("", 12, Color("7f8b91"))
	vb.add_child(servers_hint)
	vb.add_child(_cs_section("ПОДКЛЮЧЕНИЕ ПО IP"))
	var rowaddr := _cs_row("Адрес")
	servers_addr = LineEdit.new()
	servers_addr.placeholder_text = "123.45.67.89:4242"
	servers_addr.custom_minimum_size = Vector2(300, 30)
	rowaddr.add_child(servers_addr)
	vb.add_child(rowaddr)
	var rowbtn := HBoxContainer.new()
	rowbtn.add_theme_constant_override("separation", 10)
	var bgo := Button.new()
	bgo.text = "ПОДКЛЮЧИТЬСЯ"
	bgo.custom_minimum_size = Vector2(220, 36)
	bgo.pressed.connect(func():
		var a := servers_addr.text.strip_edges()
		if a == "":
			_log("введи адрес вида ip:порт", "ff7a6e")
			return
		_servers_join(a)
	)
	rowbtn.add_child(bgo)
	var brel := Button.new()
	brel.text = "ОБНОВИТЬ СПИСОК"
	brel.custom_minimum_size = Vector2(220, 36)
	brel.pressed.connect(func(): _servers_reload(true))
	rowbtn.add_child(brel)
	var bback := Button.new()
	bback.text = _t("НАЗАД", "BACK")
	bback.custom_minimum_size = Vector2(160, 36)
	bback.pressed.connect(func(): _servers_close())
	rowbtn.add_child(bback)
	vb.add_child(rowbtn)

func host_game() -> void:
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_server(4242, 8)
	if err != OK:
		_log("Не удалось создать сервер: %s" % err, "ff7a6e")
		return
	multiplayer.multiplayer_peer = peer
	net_mode = "host"
	my_id = multiplayer.get_unique_id()
	players[my_id] = {"hp": 100.0, "node": null}
	state["game_mode"] = "dm"
	start_game()
	log_line("SERVER STARTED port 4242", "8ff2a4")
	_log("Сервер запущен, порт 4242", "8ff2a4")


func start_dedicated_server(port: int = 4242) -> void:
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_server(port, 16)
	if err != OK:
		_log("не удалось создать сервер на порту %d: %s" % [port, err], "ff7a6e")
		return
	multiplayer.multiplayer_peer = peer
	net_mode = "host"
	my_id = 1
	players[1] = {"hp": 100.0, "node": null, "nick": "SERVER"}
	state["game_mode"] = "dm"
	state["mode"] = "playing"
	if menu:
		menu.visible = false
	if pause_menu:
		pause_menu.visible = false
	if hud:
		hud.visible = false
	if console_box:
		console_box.visible = false
	var srv_map := "dust"
	if OS.get_environment("KARTOFEL_MAP") != "":
		srv_map = OS.get_environment("KARTOFEL_MAP").strip_edges().to_lower()
	if not MAPS.has(srv_map):
		srv_map = "dust"
	load_map(srv_map)
	state["map"] = srv_map
	log_line("DEDICATED SERVER 0.0.0.0:%d map=%s" % [port, srv_map], "8ff2a4")
	print("DEDICATED SERVER listening on 0.0.0.0:", port)
	_log("выделенный сервер слушает порт %d · игрок-хост не создаётся" % port, "8ff2a4")


func join_game() -> void:
	var ip := "127.0.0.1"
	if OS.get_environment("KARTOFEL_SERVER") != "":
		ip = OS.get_environment("KARTOFEL_SERVER").strip_edges()
	elif net_ip_input != null and net_ip_input.text.strip_edges() != "":
		ip = net_ip_input.text.strip_edges()
	var port := 4242
	if OS.get_environment("KARTOFEL_PORT") != "":
		port = int(OS.get_environment("KARTOFEL_PORT"))
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_client(ip, port)
	if err != OK:
		_log("Не удалось подключиться: %s" % err, "ff7a6e")
		return
	multiplayer.multiplayer_peer = peer
	net_mode = "client"
	log_line("CLIENT CONNECTING to %s:%d" % [ip, port], "8ff2a4")


func _on_connected() -> void:
	net_mode = "client"
	my_id = multiplayer.get_unique_id()
	players[my_id] = {"hp": 100.0, "node": null}
	start_game()
	for id in multiplayer.get_peers():
		_make_remote(id)
	rpc_id(1, "net_hello", my_nick)
	log_line("CLIENT CONNECTED id=%d peers=%s" % [my_id, str(multiplayer.get_peers())], "8ff2a4")


func _on_peer_connected(id: int) -> void:
	if net_mode == "off":
		return
	log_line("PEER CONNECTED id=%d" % id, "8ff2a4")
	_make_remote(id)
	if multiplayer.is_server():
		rpc_id(id, "net_nick", my_id, my_nick)
		rpc_id(id, "net_set_map", state["map"])


func _on_peer_disconnected(id: int) -> void:
	if players.has(id) and is_instance_valid(players[id]["node"]):
		players[id]["node"].queue_free()
	players.erase(id)


func _on_connection_failed() -> void:
	net_mode = "off"
	_log("Не удалось подключиться к серверу.", "ff7a6e")


func _on_server_disconnected() -> void:
	net_mode = "off"
	_log("Сервер отключился.", "ff7a6e")


func _make_remote(id: int) -> void:
	if players.has(id) and players[id].get("node") != null:
		return
	var n := CharacterBody3D.new()
	n.collision_layer = 4
	n.collision_mask = 0
	n.set_meta("pid", id)
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.32
	cap.height = 1.75
	cs.shape = cap
	cs.position.y = 0.9
	n.add_child(cs)
	var body := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.52, 0.66, 0.34)
	body.mesh = bm
	body.position.y = 1.02
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("4a7ad0")
	body.material_override = m
	n.add_child(body)
	var head := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.18
	sm.height = 0.36
	head.mesh = sm
	head.position.y = 1.55
	var hm := StandardMaterial3D.new()
	hm.albedo_color = Color("d2a06a")
	head.material_override = hm
	n.add_child(head)
	var nl := Label3D.new()
	nl.name = "Nick"
	nl.text = _nick(id)
	nl.position = Vector3(0, 2.0, 0)
	nl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	nl.font_size = 48
	nl.pixel_size = 0.004
	nl.modulate = Color("dff7dc")
	nl.no_depth_test = true
	n.add_child(nl)
	add_child(n)
	n.global_position = _player_spawn(state["map"])
	players[id] = {"node": n, "hp": 100.0, "dead_t": 0.0}


@rpc("any_peer", "reliable")
func net_hello(nick: String) -> void:
	if not multiplayer.is_server():
		return
	var id := multiplayer.get_remote_sender_id()
	if id == 0:
		return
	net_nick(id, nick)
	rpc("net_nick", id, nick)


@rpc("any_peer", "call_local", "reliable")
func net_nick(id: int, nick: String) -> void:
	if not players.has(id):
		players[id] = {"hp": 100.0, "node": null}
	players[id]["nick"] = nick.strip_edges().substr(0, 16)
	if players[id].get("node") != null and is_instance_valid(players[id]["node"]):
		var nl: Label3D = players[id]["node"].get_node_or_null("Nick") as Label3D
		if nl != null:
			nl.text = _nick(id)


@rpc("any_peer", "unreliable_ordered")
func net_move(pos: Vector3, y: float) -> void:
	var id := multiplayer.get_remote_sender_id()
	if id == 0 or not players.has(id):
		return
	if not _ac_allow_move(id, pos):
		return
	if is_instance_valid(players[id]["node"]):
		players[id]["node"].global_position = pos
		players[id]["node"].rotation.y = y


@rpc("authority", "call_local", "reliable")
func net_round(rnd: int, wins: int, losses: int, phase: String) -> void:
	if state["game_mode"] != "buy":
		return
	state["round"] = rnd
	state["round_wins"] = wins
	state["round_losses"] = losses
	if phase == "reset":
		_round_reset()
	elif phase == "end":
		state["phase"] = "end"


@rpc("any_peer", "reliable")
func net_set_map(m: String) -> void:
	if not multiplayer.is_server():
		_ac_note("map change from client")
		return
	load_map(m)


@rpc("any_peer", "call_local", "reliable")
func net_hit(target: int, dmg: float, shooter: int) -> void:
	var sender := multiplayer.get_remote_sender_id()
	if sender != 0:
		if shooter != sender:
			_ac_note("spoofed shooter")
			return
		if not _ac_allow_hit(sender, target, dmg):
			return
	if not players.has(target):
		return
	players[target]["hp"] -= dmg
	if target == my_id:
		hurt_player(dmg)
	if players[target]["hp"] <= 0:
		players[target]["hp"] = 100.0
		players[target]["dead_t"] = 2.5
		scores[shooter] = scores.get(shooter, 0) + 1
		_feed("%s → %s" % [_nick(shooter), _nick(target)])
		if players[target].get("node") != null and is_instance_valid(players[target]["node"]):
			players[target]["node"].visible = false
		if target == my_id:
			die()


func _ac_note(reason: String) -> void:
	ac_flags += 1
	if ac_flags <= 5 or ac_flags % 25 == 0:
		log_line("AC: %s flags=%d" % [reason, ac_flags], "ffb86b")


func _ac_allow_move(id: int, pos: Vector3) -> bool:
	if not anticheat:
		return true
	if cl_cheats and id == multiplayer.get_unique_id():
		return true
	var now := Time.get_ticks_msec()
	if not move_track.has(id):
		move_track[id] = {"pos": pos, "t": now}
		return true
	var tr: Dictionary = move_track[id]
	var dt: float = max(0.001, float(now - int(tr["t"])) / 1000.0)
	var step: float = (pos - Vector3(tr["pos"])).length()
	move_track[id] = {"pos": pos, "t": now}
	if step / dt > 22.0 or step > 8.0 or absf(pos.y - Vector3(tr["pos"]).y) > 6.0 or pos.y < -80.0:
		_ac_note("move speed %.0f m/s / teleport" % (step / dt))
		return false
	return true


func _ac_allow_hit(sender: int, target: int, dmg: float) -> bool:
	if cl_cheats and sender == multiplayer.get_unique_id():
		return true
	if dmg <= 0.0 or dmg > 100.0:
		_ac_note("bad damage")
		return false
	var now := Time.get_ticks_msec()
	if not hit_track.has(sender):
		hit_track[sender] = {"n": 0, "t": now}
	var ht: Dictionary = hit_track[sender]
	if now - int(ht["t"]) > 1000:
		ht["t"] = now
		ht["n"] = 0
	ht["n"] = int(ht["n"]) + 1
	if int(ht["n"]) > 40:
		_ac_note("hit rate")
		return false
	var snode = players.get(sender, {}).get("node")
	var tnode = players.get(target, {}).get("node")
	if snode == null or not is_instance_valid(snode):
		return true
	if tnode == null or not is_instance_valid(tnode):
		return false
	var from: Vector3 = snode.global_position + Vector3(0, 1.55, 0)
	var to: Vector3 = tnode.global_position + Vector3(0, 1.1, 0)
	var q := PhysicsRayQueryParameters3D.create(from, to, 1 | 4)
	q.exclude = [snode.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return true
	if hit["collider"] != tnode:
		_ac_note("wall shoot")
		return false
	return true


func _sync_split(on: bool) -> void:
	split = on
	if split_layer != null and is_instance_valid(split_layer):
		split_layer.queue_free()
	split_layer = null
	if vp1 != null and is_instance_valid(vp1):
		vp1.queue_free()
	vp1 = null
	if vp2 != null and is_instance_valid(vp2):
		vp2.queue_free()
	vp2 = null
	cam_v1 = null
	cam_v2 = null
	if p2 != null and is_instance_valid(p2):
		p2.queue_free()
	p2 = null
	if cross2 != null:
		cross2.visible = on
	if cam != null:
		cam.current = true
	if not on:
		return
	p2 = CharacterBody3D.new()
	p2.collision_layer = 2
	p2.collision_mask = 1
	p2.set_meta("p2", true)
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.34
	cap.height = 1.8
	cs.shape = cap
	cs.position.y = 0.9
	p2.add_child(cs)
	var body := MeshInstance3D.new()
	var bm := CapsuleMesh.new()
	bm.radius = 0.34
	bm.height = 1.8
	body.mesh = bm
	body.position.y = 0.9
	var pm := StandardMaterial3D.new()
	pm.albedo_color = Color("d08a4a")
	body.material_override = pm
	p2.add_child(body)
	var nl := Label3D.new()
	nl.name = "Nick"
	nl.text = "P2"
	nl.position = Vector3(0, 2.1, 0)
	nl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	nl.font_size = 48
	nl.pixel_size = 0.004
	nl.modulate = Color("ffd479")
	nl.no_depth_test = true
	p2.add_child(nl)
	add_child(p2)
	p2.global_position = _player_spawn(state["map"]) + Vector3(1.6, 0.1, 0.0)
	p2_vel = Vector3.ZERO
	p2_yaw = 0.0
	p2_pitch = 0.0
	p2_hp = 100.0
	p2_alive = true
	p2_weapon = "rifle"
	p2_ammo["rifle"] = int(weapons["rifle"]["mag"])
	p2_ammo["pistol"] = int(weapons["pistol"]["mag"])
	p2_fire_cd = 0.0
	p2_reload_t = 0.0
	split_layer = CanvasLayer.new()
	split_layer.layer = 0
	add_child(split_layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	split_layer.add_child(root)
	var box := HBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.add_theme_constant_override("separation", 2)
	root.add_child(box)
	vp1 = SubViewport.new()
	vp1.size = Vector2i(960, 540)
	vp1.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp1)
	vp2 = SubViewport.new()
	vp2.size = Vector2i(960, 540)
	vp2.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp2)
	cam_v1 = Camera3D.new()
	cam_v1.fov = cam.fov
	cam_v1.current = true
	vp1.add_child(cam_v1)
	cam_v2 = Camera3D.new()
	cam_v2.fov = cam.fov
	cam_v2.current = true
	vp2.add_child(cam_v2)
	var t1 := TextureRect.new()
	t1.texture = vp1.get_texture()
	t1.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t1.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t1.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(t1)
	var t2 := TextureRect.new()
	t2.texture = vp2.get_texture()
	t2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t2.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(t2)


func _update_p2(delta: float) -> void:
	if p2_fire_cd > 0.0:
		p2_fire_cd -= delta
	if p2_reload_t > 0.0:
		p2_reload_t -= delta
		if p2_reload_t <= 0.0:
			p2_ammo[p2_weapon] = int(weapons[p2_weapon]["mag"])
	if not p2_alive:
		p2_respawn -= delta
		if p2_respawn <= 0.0:
			p2_alive = true
			p2_hp = 100.0
			p2.visible = true
			p2.global_position = _player_spawn(state["map"]) + Vector3(-1.6, 0.1, 0.0)
			p2_vel = Vector3.ZERO
		return
	var vs := get_viewport().get_visible_rect().size
	var want := Vector2i(int(vs.x * 0.5), int(vs.y))
	if vp1 != null and vp1.size != want:
		vp1.size = want
		vp2.size = want
	if p2.is_on_floor():
		if p2_vel.y < 0.0:
			p2_vel.y = 0.0
	else:
		p2_vel.y -= GRAV * delta
	var ix := (1 if Input.is_key_pressed(KEY_RIGHT) else 0) - (1 if Input.is_key_pressed(KEY_LEFT) else 0)
	var iz := (1 if Input.is_key_pressed(KEY_DOWN) else 0) - (1 if Input.is_key_pressed(KEY_UP) else 0)
	var dir := Vector3(float(ix), 0.0, float(iz))
	if dir.length() > 0.1:
		dir = dir.normalized()
		var target_yaw := atan2(-dir.x, -dir.z)
		p2_yaw = lerp_angle(p2_yaw, target_yaw, 12.0 * delta)
		var spd := 3.0 if p2_crouch else 6.2
		p2_vel.x = dir.x * spd
		p2_vel.z = dir.z * spd
	else:
		p2_vel.x = move_toward(p2_vel.x, 0.0, 30.0 * delta)
		p2_vel.z = move_toward(p2_vel.z, 0.0, 30.0 * delta)
	p2_crouch = Input.is_key_pressed(KEY_KP_2)
	if p2.is_on_floor() and Input.is_key_pressed(KEY_KP_0):
		p2_vel.y = 7.3
	p2.velocity = p2_vel
	p2.move_and_slide()
	p2_vel = p2.velocity
	if Input.is_key_pressed(KEY_KP_1):
		_p2_fire()
	if Input.is_key_pressed(KEY_KP_5):
		_p2_reload()


func _p2_cycle_weapon() -> void:
	if not split:
		return
	p2_weapon = "pistol" if p2_weapon == "rifle" else "rifle"
	p2_fire_cd = 0.0
	p2_reload_t = 0.0
	p2_ammo["rifle"] = int(weapons["rifle"]["mag"])
	p2_ammo["pistol"] = int(weapons["pistol"]["mag"])
	_feed("P2: %s" % weapons[p2_weapon]["name"])


func _p2_reload() -> void:
	if not split or p2_reload_t > 0.0:
		return
	var w = weapons[p2_weapon]
	if w["melee"] or w["portal"] or w["bomb"]:
		return
	if int(p2_ammo[p2_weapon]) >= int(w["mag"]):
		return
	p2_reload_t = float(w["reload"])


func _p2_fire() -> void:
	if not split or not p2_alive or p2_fire_cd > 0.0 or p2_reload_t > 0.0:
		return
	if p2_weapon != "rifle" and p2_weapon != "pistol":
		return
	if int(p2_ammo[p2_weapon]) <= 0:
		_p2_reload()
		return
	var w = weapons[p2_weapon]
	p2_ammo[p2_weapon] = int(p2_ammo[p2_weapon]) - 1
	p2_fire_cd = 60.0 / float(w["rpm"])
	var eye := p2.global_position + Vector3(0.0, 1.0 if p2_crouch else 1.55, 0.0)
	var cp := cos(p2_pitch)
	var dir := Vector3(-sin(p2_yaw) * cp, sin(p2_pitch), -cos(p2_yaw) * cp).normalized()
	var q := PhysicsRayQueryParameters3D.create(eye, eye + dir * 220.0)
	q.exclude = [p2.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if hit:
		var col = hit["collider"]
		if col == player:
			hurt_player(w["dmg"])
		elif col != null and col.has_meta("bot"):
			damage_bot(col.get_meta("bot"), w["dmg"])
		elif col != null and col.has_meta("ent"):
			damage_entity(col.get_meta("ent"), w["dmg"])
		_spawn_spark(hit["position"], Color("e8d9a8"))


func hurt_p2(dmg: float) -> void:
	if not split or not p2_alive:
		return
	if state["god"]:
		return
	p2_hp -= dmg
	if p2_hp <= 0.0:
		p2_hp = 0.0
		p2_alive = false
		p2_respawn = 3.0
		p2.visible = false
		state["kills"] += 1
		_feed("P1 → P2")






var mod_menu: Control
var mod_toggle: Button
var mod_label: Label

var user_cmds: Array = []
var cmd_menu: Control
var cmd_list: ItemList
var cmd_name: LineEdit
var cmd_params: LineEdit
var cmd_body: TextEdit
var cmd_desc: TextEdit
var cmd_status: Label
var cmd_index := -1


func _user_dir(sub: String) -> String:
	var d := "user://" + sub
	if not DirAccess.dir_exists_absolute(d):
		DirAccess.make_dir_recursive_absolute(d)
	return d


func _asset_path(kind: String, name: String) -> String:
	return _user_dir(kind).path_join(name)


func _list_assets(kind: String) -> Array:
	var out := []
	var d := _user_dir(kind)
	for fn in DirAccess.get_files_at(d):
		out.append(fn)
	return out


func _ensure_asset_dirs() -> void:
	for kind in ASSET_DIRS:
		var d := _user_dir(kind)
		var src: String = "res://" + kind
		if DirAccess.dir_exists_absolute(src):
			for fn in DirAccess.get_files_at(src):
				var dst: String = d.path_join(fn)
				if not FileAccess.file_exists(dst):
					DirAccess.copy_absolute(src.path_join(fn), dst)


func _scan_assets() -> void:
	custom_tex.clear()
	var d := _user_dir("textures")
	for fn in DirAccess.get_files_at(d):
		var low := fn.to_lower()
		if not (low.ends_with(".png") or low.ends_with(".jpg") or low.ends_with(".jpeg") or low.ends_with(".webp")):
			continue
		var img := Image.load_from_file(d.path_join(fn))
		if img == null:
			continue
		img.generate_mipmaps()
		var key := fn.get_basename()
		custom_tex[key] = ImageTexture.create_from_image(img)
		if ent_tex.has(key):
			ent_tex[key] = custom_tex[key]
			if ent_mats.has(key):
				ent_mats.erase(key)
	log_line("ASSETS textures=%d models=%d mods=%d maps=%d" % [
		_list_assets("textures").size(), _list_assets("models").size(),
		_list_assets("mods").size(), _list_assets("maps").size()])


func _apply_texture(key: String, tex_name: String) -> bool:
	if not custom_tex.has(tex_name):
		_log("нет текстуры '%s'" % tex_name, "ff7a6e")
		return false
	ent_tex[key] = custom_tex[tex_name]
	if ent_mats.has(key):
		ent_mats.erase(key)
	_log("текстура %s -> %s" % [key, tex_name], "8ff2a4")
	return true


func _load_mods() -> void:
	for fn in _list_assets("mods"):
		if fn.get_extension().to_lower() != "txt":
			continue
		var fh := FileAccess.open(_asset_path("mods", fn), FileAccess.READ)
		if fh == null:
			continue
		while not fh.eof_reached():
			var ln := fh.get_line().strip_edges()
			if ln != "" and not ln.begins_with("#"):
				_execute(ln)
		fh.close()
		log_line("MOD loaded: " + fn)


func load_custom_map(map_name: String) -> void:
	var path := _asset_path("maps", map_name + ".txt")
	if not FileAccess.file_exists(path):
		_log("нет карты: " + path, "ff7a6e")
		return
	var fh := FileAccess.open(path, FileAccess.READ)
	if fh == null:
		return
	for c in level_root.get_children():
		if c != level_body:
			c.queue_free()
	for c in level_body.get_children():
		c.queue_free()
	var cnt := 0
	var spawn_pos := Vector3(0, 2, 30)
	var has_spawn := false
	var boxes: Array = []
	while not fh.eof_reached():
		var ln := fh.get_line().strip_edges()
		if ln == "":
			continue
		if ln.to_lower().begins_with("# spawn") or ln.to_lower().begins_with("#spawn"):
			var sp := ln.replace("#", "").strip_edges().split(" ", false)
			if sp.size() >= 4:
				spawn_pos = Vector3(float(sp[1]), float(sp[2]) + 0.3, float(sp[3]))
				has_spawn = true
			continue
		if ln.begins_with("#"):
			continue
		var p := ln.split(" ", false)
		if p.size() < 7:
			continue
		var ry: float = float(p[7]) if p.size() >= 8 else 0.0
		add_box(float(p[0]), float(p[1]), float(p[2]), float(p[3]), float(p[4]), float(p[5]), str(p[6]), ry)
		boxes.append([float(p[0]), float(p[1]), float(p[2]), float(p[3]), float(p[4]), float(p[5])])
		cnt += 1
	fh.close()
	player.global_position = spawn_pos
	player.velocity = Vector3.ZERO
	_spawn_custom_enemies(spawn_pos, boxes)
	_log("карта загружена: %s (%d блоков), спавн %s" % [map_name, cnt, "из файла" if has_spawn else "по умолчанию"], "8ff2a4")


func _spawn_custom_enemies(spawn_pos: Vector3, boxes: Array) -> void:
	if state["game_mode"] == "free" or net_mode != "off":
		return
	for b in bots:
		if is_instance_valid(b.node):
			b.node.queue_free()
	bots.clear()

	var cand: Array = []
	for b in boxes:
		var w: float = float(b[3])
		var h: float = float(b[4])
		var d: float = float(b[5])
		if w < 1.0 or d < 1.0:
			continue
		var top: float = float(b[1]) + h * 0.5
		if top < 0.2 or top > 8.0:
			continue
		var pt := Vector3(float(b[0]), top + 0.15, float(b[2]))
		if pt.distance_to(spawn_pos) < 6.0:
			continue
		cand.append(pt)

	if cand.is_empty():
		for i in 6:
			var a := TAU * float(i) / 6.0
			cand.append(spawn_pos + Vector3(cos(a) * 10.0, 0.2, sin(a) * 10.0))

	var picked: Array = []
	for pt in cand:
		if picked.size() >= 6:
			break
		var far_enough := true
		for q in picked:
			if pt.distance_to(q) < 5.0:
				far_enough = false
				break
		if far_enough:
			picked.append(pt)
	if picked.is_empty() and not cand.is_empty():
		picked.append(cand[0])

	for pt in picked:
		spawn_bot(pt, "ЧИПС-%d" % (bots.size() + 1))
	_log("дезматч на кастомной карте: врагов %d" % bots.size(), "8ff2a4")


func _build_mod_menu() -> void:
	mod_menu = Control.new()
	mod_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mod_menu.visible = false
	mod_menu.theme = _cs_theme()
	ui_layer.add_child(mod_menu)
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.04, 0.045, 0.93)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mod_menu.add_child(bg)
	var panel := Panel.new()
	panel.position = Vector2(360, 90)
	panel.size = Vector2(560, 520)
	mod_menu.add_child(panel)
	var vb := VBoxContainer.new()
	vb.position = Vector2(24, 18)
	vb.custom_minimum_size = Vector2(512, 0)
	vb.add_theme_constant_override("separation", 8)
	panel.add_child(vb)
	vb.add_child(_cs_section("МОД-ПАНЕЛЬ · клавиша 8"))
	var info := _hud_label("моды из папки mods грузятся при старте", 12, Color("7f8b91"))
	vb.add_child(info)

	var rowd := _cs_row("Урон из мода")
	var dmg := HSlider.new()
	dmg.min_value = 0
	dmg.max_value = 300
	dmg.step = 5
	dmg.value = state["mod_dmg"]
	dmg.custom_minimum_size = Vector2(240, 20)
	dmg.value_changed.connect(func(v): state["mod_dmg"] = v)
	rowd.add_child(dmg)
	vb.add_child(rowd)

	mod_label = _hud_label("", 13, Color("e08c2e"))
	vb.add_child(mod_label)

	var mods := _list_assets("mods")
	var box := Panel.new()
	box.custom_minimum_size = Vector2(0, 200)
	vb.add_child(box)
	var list := ItemList.new()
	list.position = Vector2(8, 8)
	list.size = Vector2(496, 184)
	list.add_theme_color_override("font_color", Color("cfd8dd"))
	list.add_theme_stylebox_override("panel", _cs_flat(Color("12161a"), Color("3a4348")))
	box.add_child(list)
	for fn in mods:
		list.add_item(fn)

	var rowb := HBoxContainer.new()
	rowb.add_theme_constant_override("separation", 8)
	var reload := Button.new()
	reload.text = "ПЕРЕЗАГРУЗИТЬ МОДЫ"
	reload.custom_minimum_size = Vector2(240, 36)
	reload.pressed.connect(func():
		_load_mods()
		_load_user_cmds()
		_log("моды перезагружены", "8ff2a4"))
	rowb.add_child(reload)
	var openp := Button.new()
	openp.text = "ОТКРЫТЬ ПАПКУ"
	openp.custom_minimum_size = Vector2(240, 36)
	openp.pressed.connect(func(): OS.shell_open(ProjectSettings.globalize_path(_user_dir("mods"))))
	rowb.add_child(openp)
	vb.add_child(rowb)

	var back := Button.new()
	back.text = "ЗАКРЫТЬ"
	back.custom_minimum_size = Vector2(0, 40)
	back.pressed.connect(func(): _toggle_mod_menu(false))
	vb.add_child(back)



func _build_cmd_editor() -> void:
	cmd_menu = Control.new()
	cmd_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cmd_menu.visible = false
	cmd_menu.theme = _cs_theme()
	ui_layer.add_child(cmd_menu)
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.04, 0.045, 0.95)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cmd_menu.add_child(bg)

	var panel := Panel.new()
	panel.position = Vector2(120, 40)
	panel.size = Vector2(1040, 640)
	panel.add_theme_stylebox_override("panel", _cs_flat(Color("12161a"), Color("3a4348")))
	cmd_menu.add_child(panel)
	var vb := VBoxContainer.new()
	vb.position = Vector2(20, 14)
	vb.custom_minimum_size = Vector2(1000, 0)
	vb.add_theme_constant_override("separation", 8)
	panel.add_child(vb)

	vb.add_child(_cs_section("РЕДАКТОР КОМАНД · КОНСОЛЬ И НАСТРОЙКИ"))
	vb.add_child(_hud_label("своя команда = имя + параметры + тело (строки консоли, $имя подставляется)", 12, Color("7f8b91")))

	var body_row := HBoxContainer.new()
	body_row.add_theme_constant_override("separation", 12)
	vb.add_child(body_row)

	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(300, 0)
	left.add_theme_constant_override("separation", 6)
	body_row.add_child(left)
	left.add_child(_hud_label("МОИ КОМАНДЫ", 12, Color("96a2a8")))
	cmd_list = ItemList.new()
	cmd_list.custom_minimum_size = Vector2(300, 300)
	cmd_list.add_theme_color_override("font_color", Color("cfd8dd"))
	cmd_list.add_theme_stylebox_override("panel", _cs_flat(Color("0f1316"), Color("3a4348")))
	cmd_list.item_selected.connect(func(i): _cmd_select(i))
	left.add_child(cmd_list)

	var left_btns := HBoxContainer.new()
	left_btns.add_theme_constant_override("separation", 6)
	var bnew := Button.new()
	bnew.text = "НОВАЯ"
	bnew.custom_minimum_size = Vector2(96, 32)
	bnew.pressed.connect(func(): _cmd_new())
	left_btns.add_child(bnew)
	var bsave := Button.new()
	bsave.text = "СОХРАНИТЬ"
	bsave.custom_minimum_size = Vector2(110, 32)
	bsave.pressed.connect(func(): _cmd_save())
	left_btns.add_child(bsave)
	var bdel := Button.new()
	bdel.text = "УДАЛИТЬ"
	bdel.custom_minimum_size = Vector2(90, 32)
	bdel.pressed.connect(func(): _cmd_delete())
	left_btns.add_child(bdel)
	left.add_child(left_btns)

	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(660, 0)
	right.add_theme_constant_override("separation", 6)
	body_row.add_child(right)

	right.add_child(_hud_label("ИМЯ КОМАНДЫ (без пробелов)", 12, Color("96a2a8")))
	cmd_name = LineEdit.new()
	cmd_name.placeholder_text = "например superjump"
	cmd_name.custom_minimum_size = Vector2(0, 32)
	right.add_child(cmd_name)

	right.add_child(_hud_label("ПАРАМЕТРЫ через запятую (пусто — без параметров)", 12, Color("96a2a8")))
	cmd_params = LineEdit.new()
	cmd_params.placeholder_text = "сила, высота"
	cmd_params.custom_minimum_size = Vector2(0, 32)
	right.add_child(cmd_params)

	right.add_child(_hud_label("ТЕЛО КОМАНДЫ — строки консоли игры", 12, Color("96a2a8")))
	cmd_body = TextEdit.new()
	cmd_body.custom_minimum_size = Vector2(0, 110)
	cmd_body.add_theme_color_override("font_color", Color("cfd8dd"))
	cmd_body.add_theme_stylebox_override("normal", _cs_flat(Color("0f1316"), Color("3a4348")))
	right.add_child(cmd_body)

	right.add_child(_hud_label("ЧТО БУДЕТ ДЕЛАТЬ КОМАНДА — простыми словами (уйдёт нейросети)", 12, Color("96a2a8")))
	cmd_desc = TextEdit.new()
	cmd_desc.custom_minimum_size = Vector2(0, 80)
	cmd_desc.placeholder_text = "например: подбрасывает игрока вверх на 3 метра и даёт 50 hp"
	cmd_desc.add_theme_color_override("font_color", Color("cfd8dd"))
	cmd_desc.add_theme_stylebox_override("normal", _cs_flat(Color("0f1316"), Color("3a4348")))
	right.add_child(cmd_desc)

	var act := HBoxContainer.new()
	act.add_theme_constant_override("separation", 8)
	var bgen := Button.new()
	bgen.text = "ОТПРАВИТЬ НЕЙРОСЕТИ"
	bgen.custom_minimum_size = Vector2(230, 36)
	bgen.pressed.connect(func(): _cmd_ai_generate())
	act.add_child(bgen)
	var bhelp := Button.new()
	bhelp.text = "СПИСОК КОМАНД"
	bhelp.custom_minimum_size = Vector2(180, 36)
	bhelp.pressed.connect(func(): _cmd_show_help())
	act.add_child(bhelp)
	var bclose := Button.new()
	bclose.text = "ЗАКРЫТЬ"
	bclose.custom_minimum_size = Vector2(160, 36)
	bclose.pressed.connect(func(): _toggle_cmd_editor(false))
	act.add_child(bclose)
	right.add_child(act)

	cmd_status = _hud_label("", 12, Color("7f8b91"))
	vb.add_child(cmd_status)


func _toggle_cmd_editor(open: bool) -> void:
	if cmd_menu == null:
		return
	cmd_menu.visible = open
	if open:
		state["paused"] = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_cmd_refresh_list()
		_cmd_status("команд сохранено: %d" % user_cmds.size())
	else:
		state["paused"] = false
		if state["mode"] == "playing":
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _cmd_status(text: String) -> void:
	if cmd_status != null:
		cmd_status.text = text


func _cmd_refresh_list() -> void:
	if cmd_list == null:
		return
	cmd_list.clear()
	for uc in user_cmds:
		var p: String = str(uc.get("params_text", ""))
		cmd_list.add_item(str(uc.get("name", "")) + ("" if p == "" else " [" + p + "]"))


func _cmd_new() -> void:
	cmd_index = -1
	cmd_name.text = ""
	cmd_params.text = ""
	cmd_body.text = ""
	cmd_desc.text = ""
	_cmd_status("новая команда — заполни поля и нажми СОХРАНИТЬ")


func _cmd_select(i: int) -> void:
	if i < 0 or i >= user_cmds.size():
		return
	cmd_index = i
	var uc: Dictionary = user_cmds[i]
	cmd_name.text = str(uc.get("name", ""))
	cmd_params.text = str(uc.get("params_text", ""))
	cmd_body.text = str(uc.get("body", ""))
	cmd_desc.text = str(uc.get("desc", ""))
	_cmd_status("открыта: " + str(uc.get("name", "")))


func _cmd_save() -> void:
	var name: String = cmd_name.text.strip_edges().to_lower()
	name = name.replace(" ", "_")
	if name == "":
		_cmd_status("впиши имя команды")
		return
	var body: String = cmd_body.text.strip_edges()
	if body == "":
		_cmd_status("тело команды пустое — напиши хотя бы одну строку")
		return
	var ptext: String = cmd_params.text.strip_edges()
	var plist := []
	for p in ptext.split(",", false):
		var q: String = str(p).strip_edges()
		if q != "":
			plist.append(q)
	var desc: String = cmd_desc.text.strip_edges()
	var entry := {"name": name, "params": plist, "params_text": ptext, "body": body, "desc": desc}
	var existing := _find_user_cmd(name)
	if existing >= 0:
		user_cmds[existing] = entry
	else:
		user_cmds.append(entry)
	_save_user_cmds()
	_cmd_refresh_list()
	_cmd_status("сохранено: " + name + " → user://cmds.cfg")


func _cmd_delete() -> void:
	if cmd_index < 0 or cmd_index >= user_cmds.size():
		_cmd_status("выбери команду в списке слева")
		return
	var nm: String = str(user_cmds[cmd_index].get("name", ""))
	user_cmds.remove_at(cmd_index)
	cmd_index = -1
	_save_user_cmds()
	_cmd_refresh_list()
	cmd_name.text = ""
	cmd_params.text = ""
	cmd_body.text = ""
	cmd_desc.text = ""
	_cmd_status("удалена: " + nm)


func _cmd_show_help() -> void:
	_cmd_status("список встроенных команд — в консоли командой help")


func _cmd_ai_generate() -> void:
	var desc: String = cmd_desc.text.strip_edges()
	if desc == "":
		_cmd_status("опиши словами, что должна делать команда")
		return
	_cmd_status("описание сохранено — генерацию по описанию выполняет редактор (кнопка «ОТПРАВИТЬ НЕЙРОСЕТИ» в редакторе консоли)")
	_save_cmd_request(desc)


func _save_cmd_request(desc: String) -> void:
	var path := "user://cmd_request.txt"
	var fh := FileAccess.open(path, FileAccess.WRITE)
	if fh == null:
		return
	fh.store_string(desc)
	fh.close()
	_log("запрос для нейросети сохранён: " + ProjectSettings.globalize_path(path), "7d9a82")


func _build_workshop() -> void:
	workshop = Control.new()
	workshop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	workshop.visible = false
	workshop.theme = _cs_theme()
	ui_layer.add_child(workshop)
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.04, 0.045, 0.95)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	workshop.add_child(bg)
	var head := _hud_label("МАСТЕРСКАЯ · свои карты, моды, текстуры", 16, Color("e08c2e"))
	head.position = Vector2(40, 24)
	workshop.add_child(head)

	var cy := 64
	var box := Panel.new()
	box.position = Vector2(40, cy)
	box.size = Vector2(560, 300)
	box.add_theme_stylebox_override("panel", _cs_flat(Color("12161a"), Color("3a4348")))
	workshop.add_child(box)
	var mt := _hud_label("КАРТЫ", 13, Color("eef3f6"))
	mt.position = Vector2(12, 8)
	box.add_child(mt)
	ws_maps = ItemList.new()
	ws_maps.position = Vector2(12, 32)
	ws_maps.size = Vector2(536, 250)
	ws_maps.add_theme_color_override("font_color", Color("cfd8dd"))
	ws_maps.add_theme_stylebox_override("panel", _cs_flat(Color("0d1114"), Color("3a4348")))
	ws_maps.item_activated.connect(func(i): _ws_play_map(i))
	box.add_child(ws_maps)

	var b1 := Button.new()
	b1.text = "ИГРАТЬ ВЫБРАННУЮ КАРТУ"
	b1.position = Vector2(40, 376)
	b1.size = Vector2(270, 40)
	b1.pressed.connect(func(): _ws_play_map(-1))
	workshop.add_child(b1)
	var b2 := Button.new()
	b2.text = "ОБНОВИТЬ СПИСКИ"
	b2.position = Vector2(320, 376)
	b2.size = Vector2(280, 40)
	b2.pressed.connect(func(): _ws_refresh())
	workshop.add_child(b2)

	var box2 := Panel.new()
	box2.position = Vector2(628, cy)
	box2.size = Vector2(600, 300)
	box2.add_theme_stylebox_override("panel", _cs_flat(Color("12161a"), Color("3a4348")))
	workshop.add_child(box2)
	var mdt := _hud_label("МОДЫ · двойной клик подключает", 13, Color("eef3f6"))
	mdt.position = Vector2(12, 8)
	box2.add_child(mdt)
	ws_mods = ItemList.new()
	ws_mods.position = Vector2(12, 28)
	ws_mods.size = Vector2(576, 118)
	ws_mods.add_theme_stylebox_override("panel", _cs_flat(Color("0d1114"), Color("3a4348")))
	ws_mods.item_activated.connect(func(i): _ws_load_mod(i))
	box2.add_child(ws_mods)
	var tt := _hud_label("ТЕКСТУРЫ", 13, Color("eef3f6"))
	tt.position = Vector2(12, 156)
	box2.add_child(tt)
	ws_tex = ItemList.new()
	ws_tex.position = Vector2(12, 176)
	ws_tex.size = Vector2(576, 112)
	ws_tex.add_theme_stylebox_override("panel", _cs_flat(Color("0d1114"), Color("3a4348")))
	box2.add_child(ws_tex)

	ws_status = _hud_label("", 12, Color("7f8b91"))
	ws_status.position = Vector2(40, 432)
	workshop.add_child(ws_status)

	_ws_build_settings()

	var openMaps := Button.new()
	openMaps.text = "ПАПКА КАРТ"
	openMaps.position = Vector2(628, 376)
	openMaps.size = Vector2(140, 40)
	openMaps.pressed.connect(func(): OS.shell_open(ProjectSettings.globalize_path(_user_dir("maps"))))
	workshop.add_child(openMaps)
	var openMods := Button.new()
	openMods.text = "ПАПКА МОДОВ"
	openMods.position = Vector2(776, 376)
	openMods.size = Vector2(140, 40)
	openMods.pressed.connect(func(): OS.shell_open(ProjectSettings.globalize_path(_user_dir("mods"))))
	workshop.add_child(openMods)
	var bpub := Button.new()
	bpub.text = _t("В КАТАЛОГ", "TO CATALOG")
	bpub.position = Vector2(924, 376)
	bpub.size = Vector2(140, 40)
	bpub.pressed.connect(_ws_publish_selected)
	workshop.add_child(bpub)
	var close := Button.new()
	close.text = _t("НАЗАД", "BACK")
	close.position = Vector2(1088, 376)
	close.size = Vector2(140, 40)
	close.pressed.connect(func(): _ws_close())
	workshop.add_child(close)


func _ws_build_settings() -> void:
	ws_settings_box = Panel.new()
	ws_settings_box.position = Vector2(40, 458)
	ws_settings_box.size = Vector2(1188, 170)
	ws_settings_box.add_theme_stylebox_override("panel", _cs_flat(Color("12161a"), Color("3a4348")))
	workshop.add_child(ws_settings_box)

	var t := _hud_label("НАСТРОЙКИ ИГРЫ · меняются сразу", 13, Color("eef3f6"))
	t.position = Vector2(14, 8)
	ws_settings_box.add_child(t)

	var lm := _hud_label("РЕЖИМ", 11, Color("8f9aa0"))
	lm.position = Vector2(16, 40)
	ws_settings_box.add_child(lm)
	ws_set_mode = OptionButton.new()
	ws_set_mode.add_item("дезматч", 0)
	ws_set_mode.add_item("свободный", 1)
	ws_set_mode.position = Vector2(16, 60)
	ws_set_mode.size = Vector2(220, 32)
	ws_set_mode.item_selected.connect(_ws_on_mode)
	ws_settings_box.add_child(ws_set_mode)

	var lc := _hud_label("КАРТА ПО УМОЛЧАНИЮ", 11, Color("8f9aa0"))
	lc.position = Vector2(264, 40)
	ws_settings_box.add_child(lc)
	ws_set_map = OptionButton.new()
	ws_set_map.add_item("Пыльная картофелина", 0)
	ws_set_map.add_item("Арена Aperture", 1)
	ws_set_map.add_item("Лабиринт Чёрной Мезы", 2)
	ws_set_map.add_item("Nuke", 3)
	ws_set_map.position = Vector2(264, 60)
	ws_set_map.size = Vector2(260, 32)
	ws_set_map.item_selected.connect(_ws_on_map)
	ws_settings_box.add_child(ws_set_map)

	var lq := _hud_label("КАЧЕСТВО", 11, Color("8f9aa0"))
	lq.position = Vector2(552, 40)
	ws_settings_box.add_child(lq)
	ws_set_quality = OptionButton.new()
	ws_set_quality.add_item("картошка", 0)
	ws_set_quality.add_item("норм", 1)
	ws_set_quality.add_item("высокая", 2)
	ws_set_quality.position = Vector2(552, 60)
	ws_set_quality.size = Vector2(200, 32)
	ws_set_quality.item_selected.connect(_ws_on_quality)
	ws_settings_box.add_child(ws_set_quality)

	var lf := _hud_label("ЛИМИТ FPS", 11, Color("8f9aa0"))
	lf.position = Vector2(780, 40)
	ws_settings_box.add_child(lf)
	ws_set_fps = OptionButton.new()
	ws_set_fps.add_item("V-Sync / без лимита", 0)
	ws_set_fps.add_item("60", 1)
	ws_set_fps.add_item("120", 2)
	ws_set_fps.add_item("144", 3)
	ws_set_fps.position = Vector2(780, 60)
	ws_set_fps.size = Vector2(220, 32)
	ws_set_fps.item_selected.connect(_ws_on_fps)
	ws_settings_box.add_child(ws_set_fps)

	var lv := _hud_label("FOV", 11, Color("8f9aa0"))
	lv.position = Vector2(16, 112)
	ws_settings_box.add_child(lv)
	ws_set_fov = HSlider.new()
	ws_set_fov.min_value = 60
	ws_set_fov.max_value = 110
	ws_set_fov.step = 1
	ws_set_fov.value = 75
	ws_set_fov.position = Vector2(70, 116)
	ws_set_fov.size = Vector2(300, 20)
	ws_set_fov.value_changed.connect(_ws_on_fov)
	ws_settings_box.add_child(ws_set_fov)

	var ls := _hud_label("ЧУВСТВИТЕЛЬНОСТЬ", 11, Color("8f9aa0"))
	ls.position = Vector2(410, 112)
	ws_settings_box.add_child(ls)
	ws_set_sens = HSlider.new()
	ws_set_sens.min_value = 0.2
	ws_set_sens.max_value = 3.0
	ws_set_sens.step = 0.05
	ws_set_sens.value = 1.0
	ws_set_sens.position = Vector2(560, 116)
	ws_set_sens.size = Vector2(300, 20)
	ws_set_sens.value_changed.connect(_ws_on_sens)
	ws_settings_box.add_child(ws_set_sens)

	var lh := _hud_label("античит и читы: консоль (sv_anticheat 0|1)", 11, Color("6f7b81"))
	lh.position = Vector2(880, 112)
	ws_settings_box.add_child(lh)


func _ws_sync_settings() -> void:
	if ws_set_mode != null and menu_mode != null:
		ws_set_mode.select(menu_mode.get_selected_id())
	if ws_set_map != null and menu_map != null:
		ws_set_map.select(menu_map.get_selected_id())
	if ws_set_quality != null and menu_quality != null:
		ws_set_quality.select(menu_quality.get_selected_id())
	if ws_set_fps != null:
		var caps := [0, 60, 120, 144]
		var idx := caps.find(int(state.get("fps_cap", 0)))
		ws_set_fps.select(idx if idx >= 0 else 0)
	if ws_set_fov != null and cam != null:
		ws_set_fov.set_value_no_signal(cam.fov)
	if ws_set_sens != null:
		ws_set_sens.set_value_no_signal(float(state.get("sens", 1.0)))


func _ws_on_mode(i: int) -> void:
	state["game_mode"] = "free" if i == 1 else "dm"
	if menu_mode != null:
		menu_mode.select(i)
	if i == 1:
		for b in bots:
			if is_instance_valid(b.node):
				b.node.queue_free()
		bots.clear()
	elif state["mode"] == "playing" and net_mode == "off" and bots.is_empty():
		if _is_custom_map():
			load_custom_map(str(state["map"]))
		else:
			for sp in _spawn_points(str(state["map"])):
				spawn_bot(sp, "ЧИПС-%d" % (bots.size() + 1))
	ws_status.text = "режим: " + ("свободный" if i == 1 else "дезматч")


func _ws_on_map(i: int) -> void:
	if menu_map != null:
		menu_map.select(i)
	ws_status.text = "карта по умолчанию: " + str(menu_map.get_item_text(i) if menu_map != null else i)


func _ws_on_quality(i: int) -> void:
	set_quality(["potato", "normal", "high"][clampi(i, 0, 2)])
	if menu_quality != null:
		menu_quality.select(i)
	if pause_quality != null:
		pause_quality.select(i)
	ws_status.text = "качество: " + ["картошка", "норм", "высокая"][clampi(i, 0, 2)]


func _ws_on_fps(i: int) -> void:
	state["fps_cap"] = [0, 60, 120, 144][clampi(i, 0, 3)]
	Engine.max_fps = int(state["fps_cap"])
	ws_status.text = "лимит fps: " + ("без лимита" if i == 0 else str(state["fps_cap"]))


func _ws_on_fov(v: float) -> void:
	if cam != null:
		cam.fov = v


func _ws_on_sens(v: float) -> void:
	state["sens"] = v
	if menu_sens != null:
		menu_sens.set_value_no_signal(v)


func _is_custom_map() -> bool:
	var k := str(state.get("map", ""))
	return FileAccess.file_exists(_asset_path("maps", k + ".txt"))


func _ws_open() -> void:
	state["mode"] = "menu"
	state["paused"] = false
	state["console"] = false
	if menu: menu.visible = false
	if pause_menu: pause_menu.visible = false
	if hud: hud.visible = false
	if console_box: console_box.visible = false
	if death_bg: death_bg.visible = false
	if death_panel: death_panel.visible = false
	workshop.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_ws_refresh()
	_ws_sync_settings()


func _ws_close() -> void:
	if workshop: workshop.visible = false
	_boot_log("готово")
	_show_menu()


func _ws_refresh() -> void:
	if ws_maps == null:
		return
	ws_maps.clear()
	custom_maps.clear()
	for fn in _list_assets("maps"):
		if fn.get_extension().to_lower() != "txt":
			continue
		var key: String = fn.get_basename()
		custom_maps.append(key)
		ws_maps.add_item(key)
	ws_mods.clear()
	for fn in _list_assets("mods"):
		ws_mods.add_item(fn)
	ws_tex.clear()
	for k in custom_tex.keys():
		ws_tex.add_item(str(k))
	ws_status.text = "карт: %d · модов: %d · текстур: %d" % [custom_maps.size(), _list_assets("mods").size(), custom_tex.size()]


func _ws_play_map(idx: int) -> void:
	var i := idx
	if i < 0:
		var sel := ws_maps.get_selected_items()
		if sel.is_empty():
			ws_status.text = "выбери карту в списке"
			return
		i = sel[0]
	if i < 0 or i >= custom_maps.size():
		return
	var key: String = str(custom_maps[i])
	_ws_close()
	_start_custom_map(key)


func _start_custom_map(key: String) -> void:
	state["mode"] = "playing"
	state["paused"] = false
	state["console"] = false
	state["kills"] = 0
	state["deaths"] = 0
	shots_fired = 0
	hits_landed = 0
	damage_dealt = 0.0
	var _mi := menu_mode.get_selected_id()
	state["game_mode"] = "free" if _mi == 1 else ("buy" if _mi == 2 else "dm")
	state["duel"] = _mi == 3
	state["training"] = false
	state["boss"] = false
	state["arms_race"] = false
	state["comp5"] = false
	state["hostage_mode"] = false
	state["tournament"] = false
	if _mi == 0:
		state["game_mode"] = "dm"
		state["match_kills"] = 20
		state["bot_count"] = maxi(2, int(sp_bots.value)) if sp_bots != null and is_instance_valid(sp_bots) else int(state.get("bot_count", 5))
		if sp_mk != null and is_instance_valid(sp_mk):
			sp_mk.set_value_no_signal(20.0)
	elif _mi == 2:
		state["game_mode"] = "buy"
		state["bot_count"] = maxi(2, int(sp_bots.value)) if sp_bots != null and is_instance_valid(sp_bots) else int(state.get("bot_count", 5))
	elif _mi == 3:
		state["bot_count"] = 1
		state["match_kills"] = 1
	elif _mi == 4:
		state["game_mode"] = "survival"
		state["bot_count"] = 1
		state["match_kills"] = 999
		state["wave"] = 1
		state["wave_t"] = 0.0
	elif _mi == 5:
		state["game_mode"] = "capture"
		state["bot_count"] = 3
		state["cap_t"] = 0.0
	elif _mi == 6:
		state["game_mode"] = "dm"
		state["bot_count"] = 1
		state["match_kills"] = 1
		hp = 1.0
	elif _mi == 7:
		state["game_mode"] = "dm"
		state["bot_count"] = 1
		state["match_kills"] = 3
		weapon = "sniper"
	elif _mi == 8:
		state["game_mode"] = "dm"
		state["bot_count"] = 4
		state["match_kills"] = 10
		weapon = "pistol"
	elif _mi == 9:
		state["training"] = true
		state["bot_count"] = 3
		state["match_kills"] = 20
	elif _mi == 10:
		state["game_mode"] = "survival"
		state["boss"] = true
		state["bot_count"] = 1
		state["match_kills"] = 999
		state["wave"] = 1
		state["wave_t"] = 0.0
	elif _mi == 11:
		state["game_mode"] = "dm"
		state["bot_count"] = 10
		state["match_kills"] = 10
	elif _mi == 12:
		state["game_mode"] = "dm"
		state["bot_count"] = 4
		state["match_kills"] = 999
		state["arms_race"] = true
		state["race_idx"] = 0
	elif _mi == 13:
		state["game_mode"] = "buy"
		state["comp5"] = true
		state["bot_count"] = 5
	elif _mi == 14:
		state["game_mode"] = "dm"
		state["bot_count"] = 4
		state["match_kills"] = 999
		state["hostage_mode"] = true
	elif _mi == 15:
		state["game_mode"] = "dm"
		state["bot_count"] = 1
		state["match_kills"] = 1
		state["tournament"] = true
		state["tourney_round"] = 1
		state["tourney_log"] = []
	has_bomb = state["game_mode"] == "buy" and str(state["team"]) == "t"
	state["round"] = 1
	state["round_wins"] = 0
	state["round_losses"] = 0
	state["round_log"] = []
	state["round_t"] = 0.0
	state["defuse_t"] = 0.0
	if state["game_mode"] == "buy":
		state["money"] = int(state.get("start_money", 800))
	_update_team_buttons()
	hp = 100.0
	alive = true
	respawn_t = 0.0
	invuln = 1.5
	ammo["rifle"] = weapons["rifle"]["mag"]
	ammo["pistol"] = weapons["pistol"]["mag"]
	if bool(state.get("arms_race", false)):
		weapon = "pistol"
		ammo["pistol"] = int(weapons["pistol"]["mag"])
	else:
		weapon = "rifle"
	rebuild_viewmodel()
	clear_entities()
	load_custom_map(key)
	state["map"] = key
	menu.visible = false
	pause_menu.visible = false
	console_box.visible = false
	hud.visible = true
	_show_death_screen(false)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_update_hud(0.0)
	_sync_split(false)


func _ws_load_mod(idx: int) -> void:
	if idx < 0:
		var sel := ws_mods.get_selected_items()
		if sel.is_empty():
			return
		idx = sel[0]
	var name := str(ws_mods.get_item_text(idx))
	var fh := FileAccess.open(_asset_path("mods", name), FileAccess.READ)
	if fh == null:
		ws_status.text = "не открыть " + name
		return
	var n := 0
	while not fh.eof_reached():
		var ln := fh.get_line().strip_edges()
		if ln != "" and not ln.begins_with("#"):
			_execute(ln)
			n += 1
	fh.close()
	ws_status.text = "мод %s: %d команд" % [name, n]


func _update_mod_button() -> void:
	if mod_label == null:
		return
	mod_label.text = "урон %.0f · модов %d" % [state["mod_dmg"], _list_assets("mods").size()]


func _toggle_mod_menu(open: bool) -> void:
	if mod_menu == null:
		return
	mod_menu.visible = open
	if open:
		state["paused"] = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_update_mod_button()
	else:
		state["paused"] = false
		if state["mode"] == "playing":
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

# --- 4.4.0 / 4.5.0: прогресс, достижения, магазин, рекорды ---
var new_record := false
var ach_unlocked: Array = []
var progress_seen := 0
var store_panel: Control
var store_xp_lbl: Label
var store_hint: Label
var rec_panel: Control

const BOT_DMG := 22.0
const SKINS := {
	"default": {"name": "Стандарт", "price": 0, "color": "c8322a"},
	"red": {"name": "Красный", "price": 0, "color": "c8322a"},
	"blue": {"name": "Синий", "price": 150, "color": "2a6ec8"},
	"green": {"name": "Зелёный", "price": 150, "color": "2a9e58"},
	"gold": {"name": "Золото", "price": 500, "color": "c8a02a"},
	"void": {"name": "Пустота", "price": 900, "color": "6a2ac8"},
	"neon": {"name": "Неон", "price": 400, "color": "00e5ff"},
	"camo": {"name": "Камуфляж", "price": 300, "color": "6b7a4a"},
}

const ACHIEVEMENTS := [
	{"id": "first_blood", "name": "Первая кровь", "desc": "первый фраг", "xp": 20},
	{"id": "kills_50", "name": "Стрелок", "desc": "50 фрагов всего", "xp": 100},
	{"id": "kills_250", "name": "Ветеран боя", "desc": "250 фрагов всего", "xp": 300},
	{"id": "kills_1000", "name": "Машина", "desc": "1000 фрагов всего", "xp": 800},
	{"id": "win_first", "name": "Победитель", "desc": "первая победа", "xp": 60},
	{"id": "wins_10", "name": "Серия", "desc": "10 побед", "xp": 250},
	{"id": "match_15k", "name": "Мясорубка", "desc": "15 фрагов за матч", "xp": 150},
	{"id": "headshot_20", "name": "Снайпер голов", "desc": "20 хедшотов", "xp": 200},
	{"id": "headshot_5", "name": "Меткий глаз", "desc": "5 хедшотов", "xp": 80},
	{"id": "no_death_win", "name": "Без потерь", "desc": "победа без смертей", "xp": 180},
	{"id": "hostage_savior", "name": "Спасатель", "desc": "спасти заложника", "xp": 220},
	{"id": "arms_race", "name": "Гонка вооружений", "desc": "победить в оружейной гонке", "xp": 220},
	{"id": "mirage_master", "name": "Хозяин Mirage", "desc": "победа на Mirage", "xp": 150},
]

var headshots_total := 0


func _achievement_state_file() -> String:
	return "user://achievements.cfg"


func _load_achievements() -> void:
	var cf := ConfigFile.new()
	if cf.load(_achievement_state_file()) == OK:
		ach_unlocked = cf.get_value("ach", "unlocked", [])
		headshots_total = int(cf.get_value("ach", "headshots", 0))


func _save_achievements() -> void:
	var cf := ConfigFile.new()
	cf.set_value("ach", "unlocked", ach_unlocked)
	cf.set_value("ach", "headshots", headshots_total)
	cf.save(_achievement_state_file())


func _unlock_achievement(id: String) -> void:
	if ach_unlocked.has(id):
		return
	for a in ACHIEVEMENTS:
		if str(a["id"]) == id:
			ach_unlocked.append(id)
			xp += int(a["xp"])
			_save_achievements()
			_update_rank()
			_feed("достижение: %s (+%d опыта)" % [str(a["name"]), int(a["xp"])])
			_play_sfx("win")
			return


func _check_achievements() -> void:
	if total_kills >= 1:
		_unlock_achievement("first_blood")
	if total_kills >= 50:
		_unlock_achievement("kills_50")
	if total_kills >= 250:
		_unlock_achievement("kills_250")
	if total_kills >= 1000:
		_unlock_achievement("kills_1000")
	if total_wins >= 1:
		_unlock_achievement("win_first")
	if total_wins >= 10:
		_unlock_achievement("wins_10")
	if headshots_total >= 5:
		_unlock_achievement("headshot_5")
	if headshots_total >= 20:
		_unlock_achievement("headshot_20")


func _xp_to_next_rank() -> int:
	var val := xp
	for t in [400, 1200, 3000, 7000, 15000]:
		if val < int(t):
			return int(t)
	return 0


func _rank_progress_text() -> String:
	var nxt := _xp_to_next_rank()
	if nxt == 0:
		return "максимальный ранг"
	return "до следующего ранга: %d опыта" % (nxt - xp)


func _store_open() -> void:
	if store_panel == null:
		return
	store_panel.visible = true
	_refresh_store()


func _store_close() -> void:
	if store_panel != null:
		store_panel.visible = false


func _has_skin(id: String) -> bool:
	if id in ["default", "red"]:
		return true
	return ach_unlocked.has("skin_" + id)


func _buy_skin(id: String) -> void:
	if not SKINS.has(id):
		return
	var price := int(SKINS[id]["price"])
	if _has_skin(id):
		weapon_skin = id
		if store_hint != null:
			store_hint.text = "скин выбран: " + str(SKINS[id]["name"])
		_save_account()
		_refresh_store()
		return
	if xp < price:
		if store_hint != null:
			store_hint.text = "не хватает опыта: нужно %d, есть %d" % [price, xp]
		return
	xp -= price
	ach_unlocked.append("skin_" + id)
	weapon_skin = id
	_save_achievements()
	_save_account()
	_update_rank()
	if store_hint != null:
		store_hint.text = "куплен скин: " + str(SKINS[id]["name"])
	_refresh_store()


func _refresh_store() -> void:
	if store_panel == null:
		return
	if store_xp_lbl != null:
		store_xp_lbl.text = "опыт: %d" % xp
	var vb: VBoxContainer = store_panel.get_node_or_null("rows")
	if vb == null:
		return
	for c in vb.get_children():
		c.queue_free()
	for id in SKINS.keys():
		var row := HBoxContainer.new()
		row.set_meta("store_row", true)
		row.add_theme_constant_override("separation", 10)
		var sw := ColorRect.new()
		sw.color = Color(str(SKINS[id]["color"]))
		sw.custom_minimum_size = Vector2(36, 26)
		row.add_child(sw)
		var lbl := _hud_label(str(SKINS[id]["name"]), 14, Color("cfd8dd"))
		lbl.custom_minimum_size = Vector2(200, 0)
		row.add_child(lbl)
		var price := int(SKINS[id]["price"])
		var st := "куплен" if _has_skin(id) else ("%d опыта" % price)
		if str(weapon_skin) == str(id):
			st = "надет"
		var plbl := _hud_label(st, 13, Color("96a2a8"))
		plbl.custom_minimum_size = Vector2(140, 0)
		row.add_child(plbl)
		var b := Button.new()
		var owned := _has_skin(str(id))
		var worn := str(weapon_skin) == str(id)
		b.text = "НАДЕТО" if worn else ("НАДЕТЬ" if owned else "КУПИТЬ")
		b.disabled = worn
		b.custom_minimum_size = Vector2(130, 28)
		var sid: String = str(id)
		b.pressed.connect(func(): _buy_skin(sid))
		row.add_child(b)
		vb.add_child(row)
	var bbox := Button.new()
	bbox.text = "ОТКРЫТЬ ЯЩИК (100 МОНЕТ)"
	bbox.custom_minimum_size = Vector2(300, 32)
	bbox.pressed.connect(_open_lootbox)
	vb.add_child(bbox)


func _build_store_panel() -> void:
	store_panel = Control.new()
	store_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	store_panel.visible = false
	store_panel.theme = _cs_theme()
	ui_layer.add_child(store_panel)
	var bg := ColorRect.new()
	bg.color = Color(0.035, 0.043, 0.048, 0.97)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	store_panel.add_child(bg)
	var title := _hud_label("МАГАЗИН СКИНОВ", 24, Color("eef3f6"))
	title.position = Vector2(60, 60)
	store_panel.add_child(title)
	store_xp_lbl = _hud_label("опыт: %d" % xp, 14, Color("96a2a8"))
	store_xp_lbl.position = Vector2(60, 96)
	store_panel.add_child(store_xp_lbl)
	store_hint = _hud_label("", 13, Color("e08c2e"))
	store_hint.position = Vector2(60, 120)
	store_panel.add_child(store_hint)
	var vb := VBoxContainer.new()
	vb.name = "rows"
	vb.position = Vector2(60, 160)
	vb.custom_minimum_size = Vector2(760, 0)
	vb.add_theme_constant_override("separation", 8)
	store_panel.add_child(vb)
	var back := Button.new()
	back.text = _t("НАЗАД", "BACK")
	back.position = Vector2(60, 620)
	back.custom_minimum_size = Vector2(200, 40)
	back.pressed.connect(_store_close)
	store_panel.add_child(back)


func _records_open() -> void:
	if rec_panel == null:
		return
	rec_panel.visible = true
	var vb: VBoxContainer = rec_panel.find_child("rows", true, false)
	if vb == null:
		return
	for c in vb.get_children():
		c.queue_free()
	vb.add_child(_hud_label("матчей: %d   побед: %d   фрагов: %d   хедшотов: %d" % [total_matches, total_wins, total_kills, headshots_total], 14, Color("cfd8dd")))
	vb.add_child(_hud_label("K/D: %.2f" % (float(total_kills) / float(max(1, total_deaths))), 14, Color("cfd8dd")))
	vb.add_child(_hud_label("прогресс: фраги %d/50 · %d/250 · %d/1000, хедшоты %d/20, победы %d/10" % [mini(total_kills, 50), mini(total_kills, 250), mini(total_kills, 1000), mini(headshots_total, 20), mini(total_wins, 10)], 12, Color("96a2a8")))
	vb.add_child(_hud_label("опыт: %d   ранг: %s" % [xp, rank_name], 14, Color("e08c2e")))
	vb.add_child(_hud_label("сезон: уровень %d, до следующего %d опыта" % [_season_level(), 500 - (xp % 500)], 13, Color("96a2a8")))
	vb.add_child(_hud_label(_rank_progress_text(), 13, Color("96a2a8")))
	vb.add_child(HSeparator.new())
	vb.add_child(_hud_label("достижения (%d/%d)" % [ach_unlocked.size(), ACHIEVEMENTS.size()], 14, Color("e08c2e")))
	for a in ACHIEVEMENTS:
		var done := ach_unlocked.has(str(a["id"]))
		var t := ("[x] " if done else "[ ] ") + str(a["name"]) + " — " + str(a["desc"]) + " (+%d)" % int(a["xp"])
		vb.add_child(_hud_label(t, 13, Color("8ff2a4") if done else Color("7f8b91")))
	vb.add_child(HSeparator.new())
	var bp := Button.new()
	bp.text = "ПРЕСТИЖ (с 20 уровня сезона)"
	bp.custom_minimum_size = Vector2(320, 32)
	bp.pressed.connect(_do_prestige)
	vb.add_child(bp)
	var bt := Button.new()
	bt.text = "ОБМЕН СКИНОВ С ДРУГОМ"
	bt.custom_minimum_size = Vector2(320, 32)
	bt.pressed.connect(_trade_offer)
	vb.add_child(bt)


func _open_lootbox() -> void:
	var cost := 100
	if int(state.get("coins", 0)) < cost:
		_show_hint("нужно %d монет (есть %d)" % [cost, int(state.get("coins", 0))])
		return
	var pool: Array = []
	for id in SKINS.keys():
		if int(SKINS[id]["price"]) > 0 and not _has_skin(str(id)):
			pool.append(str(id))
	state["coins"] = int(state.get("coins", 0)) - cost
	if pool.is_empty():
		state["coins"] = int(state.get("coins", 0)) + 50
		_show_hint("все скины уже есть — вернул 50 монет")
		_save_profile()
		return
	var pick: String = str(pool[randi() % pool.size()])
	ach_unlocked.append("skin_" + pick)
	_save_achievements()
	_save_profile()
	_show_hint("из ящика выпал скин: %s" % str(SKINS[pick]["name"]))
	_refresh_store()


func _do_prestige() -> void:
	var lvl := _season_level()
	if lvl < 20:
		_show_hint("престиж доступен с 20 уровня сезона (сейчас %d)" % lvl)
		return
	xp = 0
	xp_frac = 0.0
	state["prestige"] = int(state.get("prestige", 0)) + 1
	_update_rank()
	_save_account()
	_save_profile()
	_feed("престиж %d" % int(state["prestige"]))


func _trade_offer() -> void:
	if not acc_logged:
		_show_hint("обмен доступен после входа в аккаунт")
		return
	var list: Array = _friends_load()
	if list.is_empty():
		_show_hint("сначала добавь друга")
		return
	var parts := str(list[0]).split("|")
	var to := str(parts[0]) if parts.size() > 0 else ""
	var cf := ConfigFile.new()
	cf.load(_friends_path())
	var offers: Array = cf.get_value("trades", "offers", [])
	offers.append("%s|%s|%s" % [to, weapon_skin, Time.get_date_string_from_system()])
	cf.set_value("trades", "offers", offers)
	cf.save(_friends_path())
	_show_hint("предложение обмена сохранено (другу: %s)" % to)


func _build_records_panel() -> void:
	rec_panel = Control.new()
	rec_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rec_panel.visible = false
	rec_panel.theme = _cs_theme()
	ui_layer.add_child(rec_panel)
	var bg := ColorRect.new()
	bg.color = Color(0.035, 0.043, 0.048, 0.97)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rec_panel.add_child(bg)
	var title := _hud_label("ПРОФИЛЬ И ДОСТИЖЕНИЯ", 24, Color("eef3f6"))
	title.position = Vector2(60, 60)
	rec_panel.add_child(title)
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(40, 112)
	scroll.size = Vector2(900, 480)
	rec_panel.add_child(scroll)
	var vb := VBoxContainer.new()
	vb.name = "rows"
	vb.custom_minimum_size = Vector2(860, 0)
	vb.add_theme_constant_override("separation", 6)
	scroll.add_child(vb)
	var back := Button.new()
	back.text = _t("НАЗАД", "BACK")
	back.position = Vector2(60, 620)
	back.custom_minimum_size = Vector2(200, 40)
	back.pressed.connect(func(): rec_panel.visible = false)
	rec_panel.add_child(back)


func _difficulty_react() -> float:
	match str(state.get("difficulty", "normal")):
		"easy": return 1.35
		"hard": return 0.7
	return 1.0


func _difficulty_mult() -> float:
	match str(state.get("difficulty", "normal")):
		"easy": return 0.65
		"hard": return 1.4
	return 1.0


func _gen_music(idx: int) -> AudioStreamWAV:
	var rate := 22050
	var dur := 6.0
	var n := int(rate * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	var roots := [110.0, 98.0, 130.81]
	var scale := [0.0, 3.0, 5.0, 7.0, 10.0, 12.0]
	var root: float = roots[idx % roots.size()]
	for i in range(n):
		var t := float(i) / float(rate)
		var beat := int(t * 4.0)
		var semi: float = scale[beat % scale.size()]
		var arp := root * pow(2.0, semi / 12.0) * (2.0 if beat % 4 == 3 else 1.0)
		var env := exp(-fmod(t * 4.0, 1.0) * 6.0)
		var bass := sin(TAU * root * t) * 0.16
		var lead := sin(TAU * arp * t) * 0.11 * env
		var perc := 0.0
		if fmod(t, 0.5) < 0.06:
			perc = sin(TAU * 90.0 * t) * exp(-fmod(t, 0.5) * 40.0) * 0.16
		var v := clampf(bass + lead + perc, -1.0, 1.0)
		data.encode_s16(i * 2, int(v * 26000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.stereo = false
	w.data = data
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_begin = 0
	w.loop_end = n
	return w


func _on_music_vol_changed(v: float) -> void:
	music_vol = v
	if music_player != null:
		music_player.volume_db = music_base_db + _music_gain_db()
	_save_profile()


func _on_sfx_vol_changed(v: float) -> void:
	sfx_vol = v
	_save_profile()


func _on_hud_fps(on: bool) -> void:
	state["show_fps"] = on
	_save_profile()


func _on_hud_speed(on: bool) -> void:
	state["show_speedo"] = on
	_save_profile()


func _music_gain_db() -> float:
	return linear_to_db(clampf(music_vol, 0.01, 1.0))


func _setup_music() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Master"
	music_player.volume_db = music_base_db + _music_gain_db()
	add_child(music_player)
	for i in range(3):
		music_cache[i] = _gen_music(i)


func _music_play(idx: int) -> void:
	if music_player == null:
		return
	if music_track == idx and music_player.playing:
		return
	music_track = idx
	if not music_cache.has(idx):
		music_cache[idx] = _gen_music(idx)
	music_player.stream = music_cache[idx]
	music_player.volume_db = music_base_db + _music_gain_db()
	music_player.play()
	log_line("музыка: трек %d" % idx)


func _music_duck_tick(delta: float) -> void:
	if music_player == null:
		return
	music_duck = maxf(0.0, music_duck - delta)
	var target_db: float = music_base_db + _music_gain_db() - (7.0 if music_duck > 0.0 else 0.0)
	music_player.volume_db = lerpf(music_player.volume_db, target_db, clampf(delta * 18.0, 0.0, 1.0))


var daily_kills := 0
var daily_headshots := 0
var daily_wins := 0
var daily_date := ""
var daily_done: Array = []


func _daily_load() -> void:
	var cf := ConfigFile.new()
	var today := Time.get_date_string_from_system()
	if cf.load("user://daily.cfg") == OK:
		daily_date = str(cf.get_value("daily", "date", ""))
		if daily_date == today:
			daily_kills = int(cf.get_value("daily", "kills", 0))
			daily_headshots = int(cf.get_value("daily", "hs", 0))
			daily_wins = int(cf.get_value("daily", "wins", 0))
			daily_done = cf.get_value("daily", "done", [])
	if daily_date != today:
		daily_date = today
		daily_kills = 0
		daily_headshots = 0
		daily_wins = 0
		daily_done = []
		_daily_save()


func _daily_save() -> void:
	var cf := ConfigFile.new()
	cf.set_value("daily", "date", daily_date)
	cf.set_value("daily", "kills", daily_kills)
	cf.set_value("daily", "hs", daily_headshots)
	cf.set_value("daily", "wins", daily_wins)
	cf.set_value("daily", "done", daily_done)
	cf.save("user://daily.cfg")


func _daily_tasks() -> Array:
	return [
		{"id": "k5", "name": "5 фрагов за день", "need": 5, "cur": daily_kills, "xp": 60},
		{"id": "hs3", "name": "3 хедшота", "need": 3, "cur": daily_headshots, "xp": 80},
		{"id": "w1", "name": "1 победа", "need": 1, "cur": daily_wins, "xp": 120},
	]


func _daily_check() -> void:
	var changed := false
	for t in _daily_tasks():
		if int(t["cur"]) >= int(t["need"]) and not daily_done.has(str(t["id"])):
			daily_done.append(str(t["id"]))
			xp += int(t["xp"])
			_feed("испытание: %s (+%d опыта)" % [str(t["name"]), int(t["xp"])])
			changed = true
	if changed:
		_save_account()
		_update_rank()
	_daily_save()


func _season_level() -> int:
	return int(xp / 500) + 1


func _season_names() -> Array:
	return ["звание: новичок", "скин: синий", "скин: зелёный", "титул: ветеран", "скин: золото", "титул: легенда", "скин: пустота"]


func _daily_open() -> void:
	var dlg := AcceptDialog.new()
	dlg.title = "Испытания дня и сезон"
	dlg.size = Vector2i(560, 480)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	dlg.add_child(v)
	v.add_child(_hud_label("дата: " + daily_date, 13, Color("96a2a8")))
	v.add_child(_hud_label("сезонный уровень: %d  ·  опыт %d" % [_season_level(), xp], 15, Color("e08c2e")))
	v.add_child(_hud_label("следующая награда: " + str(_season_names()[mini(_season_level(), 6)]), 13, Color("cfe0d4")))
	v.add_child(HSeparator.new())
	v.add_child(_hud_label("испытания дня:", 14, Color("eef3f6")))
	for t in _daily_tasks():
		var done := daily_done.has(str(t["id"]))
		var line := ("[x] " if done else "[ ] ") + str(t["name"]) + "  %d/%d" % [mini(int(t["cur"]), int(t["need"])), int(t["need"])] + "  (+%d)" % int(t["xp"])
		v.add_child(_hud_label(line, 13, Color("8ff2a4") if done else Color("7f8b91")))
	v.add_child(HSeparator.new())
	v.add_child(_hud_label("уровни сезона:", 14, Color("eef3f6")))
	var lvl := _season_level()
	for i in range(7):
		var mark := "[x]" if lvl > i else "[ ]"
		v.add_child(_hud_label("%s уровень %d — %s" % [mark, i + 1, str(_season_names()[i])], 13, Color("cfe0d4") if lvl > i else Color("7f8b91")))
	v.add_child(HSeparator.new())
	v.add_child(_hud_label("испытания недели:", 14, Color("eef3f6")))
	for w in _weekly_tasks():
		var wd := weekly_done.has(str(w["id"]))
		var wl := ("[x] " if wd else "[ ] ") + str(w["name"]) + "  %d/%d" % [mini(int(w["cur"]), int(w["need"])), int(w["need"])] + "  (+%d монет)" % int(w["coins"])
		v.add_child(_hud_label(wl, 13, Color("8ff2a4") if wd else Color("7f8b91")))
	add_child(dlg)
	dlg.popup_centered()


func _tutorial_open() -> void:
	var dlg := AcceptDialog.new()
	dlg.title = "Обучение"
	dlg.size = Vector2i(560, 420)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	dlg.add_child(v)
	for line in [
		"1. Движение — WASD, прыжок — пробел, присед — Ctrl.",
		"2. Стрельба — ЛКМ, прицел — ПКМ, перезарядка — R.",
		"3. Оружие — 1-3, граната — 4, C4 — 5.",
		"4. Закупка — B (только в обычном режиме).",
		"5. Подобрать предмет — E. Меню модов — 8.",
		"6. Консоль — ` (тильда). F11 — полный экран.",
		"7. Цель: сделать нужное число фрагов до победы.",
		"8. Прогресс: достижения, испытания дня, сезон, магазин скинов.",
	]:
		var l := _hud_label(str(line), 13, Color("cfe0d4"))
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(520, 0)
		v.add_child(l)
	add_child(dlg)
	dlg.popup_centered()


func _friends_path() -> String:
	return "user://friends.cfg"


func _friends_load() -> Array:
	var cf := ConfigFile.new()
	if cf.load(_friends_path()) != OK:
		return []
	return cf.get_value("friends", "list", [])


func _friends_save(list: Array) -> void:
	var cf := ConfigFile.new()
	cf.set_value("friends", "list", list)
	cf.save(_friends_path())


func _sb_friends_load(owner: String) -> Dictionary:
	var q := SB_URL + "/rest/v1/friends?owner=eq." + owner + "&select=friend,ip&order=friend"
	return await _sb_call(q, HTTPClient.METHOD_GET)


func _sb_friend_add(owner: String, friend: String, ip: String) -> Dictionary:
	var row := {"owner": owner, "friend": friend, "ip": ip}
	return await _sb_call(SB_URL + "/rest/v1/friends", HTTPClient.METHOD_POST, JSON.stringify(row))


func _sb_friend_remove(owner: String, friend: String) -> Dictionary:
	var q := SB_URL + "/rest/v1/friends?owner=eq." + owner + "&friend=eq." + friend
	return await _sb_call(q, HTTPClient.METHOD_DELETE)


func _friends_sync() -> void:
	await _sb_touch()
	if not acc_logged:
		friends_list = _friends_load()
		_refresh_friends()
		return
	var res := await _sb_friends_load(acc_name)
	if res["ok"]:
		var arr = JSON.parse_string(str(res["body"]))
		if arr is Array:
			friends_list = []
			for row in arr:
				friends_list.append(str(row.get("friend", "")) + "|" + str(row.get("ip", "127.0.0.1")))
			await _friends_status_sync()
			await _invites_check()
			_refresh_friends()
			return
	friends_list = _friends_load()
	_refresh_friends()


func _sb_touch() -> void:
	if not acc_logged or acc_name == "":
		return
	var body := JSON.stringify({"updated": Time.get_datetime_string_from_system(true)})
	await _sb_call(SB_URL + "/rest/v1/accounts?name=eq." + acc_name, HTTPClient.METHOD_PATCH, body)


func _friends_status_sync() -> void:
	if friends_list.is_empty():
		return
	var names := ""
	for item in friends_list:
		var parts := str(item).split("|")
		if parts.size() >= 1:
			names += str(parts[0]) + ","
	if names == "":
		return
	names = names.substr(0, names.length() - 1)
	var q := SB_URL + "/rest/v1/accounts?select=name,updated&name=in.(" + names + ")"
	var res := await _sb_call(q, HTTPClient.METHOD_GET)
	if not res["ok"]:
		return
	var arr = JSON.parse_string(str(res["body"]))
	if arr is Array:
		friends_status = {}
		for row in arr:
			friends_status[str(row.get("name", ""))] = str(row.get("updated", ""))


func _invites_check() -> void:
	if not acc_logged:
		return
	var q := SB_URL + "/rest/v1/invites?select=owner,ip&target=eq." + acc_name + "&order=created_at.desc&limit=1"
	var res := await _sb_call(q, HTTPClient.METHOD_GET)
	if not res["ok"]:
		return
	var arr = JSON.parse_string(str(res["body"]))
	if arr is Array and not arr.is_empty():
		var row: Dictionary = arr[0]
		_show_hint("приглашение от %s  ·  ip %s" % [str(row.get("owner", "")), str(row.get("ip", ""))])


func _invite(friend: String) -> void:
	if not acc_logged:
		_show_hint("войди в аккаунт")
		return
	var ip := "127.0.0.1"
	for item in _friends_load():
		var parts := str(item).split("|")
		if parts.size() >= 2 and str(parts[0]) == friend:
			ip = str(parts[1])
	var body := JSON.stringify({"owner": acc_name, "target": friend, "ip": ip})
	var res := await _sb_call(SB_URL + "/rest/v1/invites", HTTPClient.METHOD_POST, body)
	if res["ok"]:
		_show_hint("приглашение отправлено: %s" % friend)
	else:
		_show_hint("сервер: %s" % str(res["body"]).substr(0, 60))

func _friends_add() -> void:
	if fr_name_input == null or fr_ip_input == null:
		return
	var nm := fr_name_input.text.strip_edges().substr(0, 16)
	var ip := fr_ip_input.text.strip_edges()
	if nm == "" or ip == "":
		_show_hint("другу нужны ник и ip")
		return
	if acc_logged:
		var res := await _sb_friend_add(acc_name, nm, ip)
		if res["ok"]:
			_show_hint("друг добавлен на сервер: %s" % nm)
			await _friends_sync()
			return
		if int(res["code"]) == 409:
			_show_hint("такой друг уже есть")
			return
		if int(res["code"]) == 404:
			_show_hint("таблица friends не создана — добавлю локально")
		else:
			_show_hint("сервер: %s" % str(res["body"]).substr(0, 60))
	var list: Array = _friends_load()
	for item in list:
		var parts := str(item).split("|")
		if parts.size() >= 2 and str(parts[0]).to_lower() == nm.to_lower():
			_show_hint("такой друг уже есть")
			return
	list.append(nm + "|" + ip)
	_friends_save(list)
	friends_list = list
	_show_hint("друг добавлен локально: %s" % nm)
	_refresh_friends()


func _friends_remove(nm: String) -> void:
	if acc_logged:
		var res := await _sb_friend_remove(acc_name, nm)
		if res["ok"]:
			_show_hint("друг удалён с сервера: %s" % nm)
	var list: Array = _friends_load()
	var out: Array = []
	for item in list:
		var parts := str(item).split("|")
		if parts.size() >= 1 and str(parts[0]) == nm:
			continue
		out.append(item)
	_friends_save(out)
	if acc_logged:
		await _friends_sync()
	else:
		friends_list = out
		_refresh_friends()


func _friends_join(ip: String) -> void:
	if net_ip_input != null:
		net_ip_input.text = ip
	join_game()


func _refresh_friends() -> void:
	if friends_box == null:
		return
	for c in friends_box.get_children():
		c.queue_free()
	var list: Array = friends_list
	if list.is_empty():
		list = _friends_load()
	if list.is_empty():
		friends_box.add_child(_hud_label("пока пусто — добавь друга по нику и ip", 12, Color("7f8b91")))
		return
	for item in list:
		var parts := str(item).split("|")
		if parts.size() < 2:
			continue
		var nm := str(parts[0])
		var ip := str(parts[1])
		var st := ""
		if friends_status.has(nm):
			var upd := str(friends_status[nm])
			if upd != "" and upd.substr(0, 10) >= Time.get_date_string_from_system():
				st = " · в игре"
			elif upd.length() >= 10:
				st = " · был " + upd.substr(5, 5)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.add_child(_hud_label(nm + "  ·  " + ip + st, 13, Color("cfe0d4")))
		var bj := Button.new()
		bj.text = "ИГРАТЬ"
		bj.custom_minimum_size = Vector2(100, 28)
		bj.pressed.connect(func(): _friends_join(ip))
		row.add_child(bj)
		var bi := Button.new()
		bi.text = "ПОЗВАТЬ"
		bi.custom_minimum_size = Vector2(100, 28)
		bi.pressed.connect(func(): _invite(nm))
		row.add_child(bi)
		var bd := Button.new()
		bd.text = "УДАЛИТЬ"
		bd.custom_minimum_size = Vector2(100, 28)
		bd.pressed.connect(func(): _friends_remove(nm))
		row.add_child(bd)
		friends_box.add_child(row)

func toggle_shield() -> void:
	state["shield"] = not bool(state.get("shield", false))
	_show_hint("щит: %s" % ("включён" if state["shield"] else "выключен"))


func toggle_laser() -> void:
	state["laser"] = not bool(state.get("laser", false))
	_show_hint("лазерный прицел: %s" % ("вкл" if state["laser"] else "выкл"))


func toggle_suppressor() -> void:
	state["suppressor"] = not bool(state.get("suppressor", false))
	_show_hint("глушитель: %s" % ("вкл" if state["suppressor"] else "выкл"))


func use_medkit() -> void:
	var n: int = int(state.get("medkits", 0))
	if n <= 0:
		_show_hint("нет аптечек")
		return
	if hp >= 100.0:
		_show_hint("здоровье полное")
		return
	state["medkits"] = n - 1
	hp = minf(100.0, hp + 50.0)
	_show_hint("аптечка: +50 hp (осталось %d)" % (n - 1))
	_play_sfx("beep")


func place_mine() -> void:
	if not alive:
		return
	var pos: Vector3 = player.global_position + Vector3(0, 0.1, 0)
	var mi := MeshInstance3D.new()
	var sm := CylinderMesh.new()
	sm.top_radius = 0.18
	sm.bottom_radius = 0.18
	sm.height = 0.06
	mi.mesh = sm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("ffb347")
	mi.material_override = m
	level_root.add_child(mi)
	mi.global_position = pos
	mines.append({"node": mi, "pos": pos, "arm": 1.0})
	_show_hint("мина установлена")
	_play_sfx("reload")


func _tick_mines(delta: float) -> void:
	var keep: Array = []
	for m in mines:
		if not is_instance_valid(m["node"]):
			continue
		m["arm"] = float(m["arm"]) - delta
		if float(m["arm"]) <= 0.0:
			var p: Vector3 = m["pos"]
			var blow := false
			for b in bots:
				if b["dead"] or not is_instance_valid(b["node"]):
					continue
				if b["node"].global_position.distance_to(p) < 1.6:
					blow = true
					break
			if player.global_position.distance_to(p) < 1.6 and alive:
				blow = true
			if blow:
				for b in bots:
					if not b["dead"] and is_instance_valid(b["node"]):
						var d: float = b["node"].global_position.distance_to(p)
						if d < 5.0:
							damage_bot(b, 150.0 * (1.0 - d / 5.0))
				var pd := player.global_position.distance_to(p)
				if pd < 5.0:
					hurt_player(60.0 * (1.0 - pd / 5.0))
				for i in range(10):
					_spawn_spark(p + Vector3(randf_range(-0.8, 0.8), 0.6, randf_range(-0.8, 0.8)), Color("ffcc66"))
				_play_sfx("win")
				m["node"].queue_free()
				continue
		keep.append(m)
	mines = keep


func _tick_zones(delta: float) -> void:
	var keep_s: Array = []
	for z in smoke_zones:
		z["life"] = float(z["life"]) - delta
		if float(z["life"]) > 0.0:
			keep_s.append(z)
		elif z.has("node") and is_instance_valid(z["node"]):
			z["node"].queue_free()
	smoke_zones = keep_s
	var keep_f: Array = []
	for z in fire_zones:
		z["life"] = float(z["life"]) - delta
		var p: Vector3 = z["pos"]
		if player.global_position.distance_to(p) < 3.0 and alive:
			hurt_player(9.0 * delta)
		for b in bots:
			if not b["dead"] and is_instance_valid(b["node"]):
				if b["node"].global_position.distance_to(p) < 3.0:
					damage_bot(b, 22.0 * delta)
		if float(z["life"]) > 0.0:
			keep_f.append(z)
		elif z.has("node") and is_instance_valid(z["node"]):
			z["node"].queue_free()
	fire_zones = keep_f


func _in_smoke(pos: Vector3) -> bool:
	for z in smoke_zones:
		if pos.distance_to(z["pos"]) < 6.0:
			return true
	return false


var weekly_kills := 0
var weekly_wins := 0
var weekly_matches := 0
var weekly_done: Array = []
var weekly_week := ""
var friends_status: Dictionary = {}
var chat_box: LineEdit


func _weekly_path() -> String:
	return "user://weekly.cfg"


func _week_tag() -> String:
	var d := Time.get_datetime_dict_from_system()
	var day := int(d["day"])
	var month := int(d["month"])
	var year := int(d["year"])
	var jan1 := Time.get_datetime_dict_from_datetime_string("%04d-01-01T00:00:00" % year, true)
	return "%04d-W%02d" % [year, int((day + (month - 1) * 30) / 7.0) + 1]


func _weekly_load() -> void:
	var cf := ConfigFile.new()
	if cf.load(_weekly_path()) != OK:
		return
	weekly_week = str(cf.get_value("weekly", "week", ""))
	weekly_kills = int(cf.get_value("weekly", "kills", 0))
	weekly_wins = int(cf.get_value("weekly", "wins", 0))
	weekly_matches = int(cf.get_value("weekly", "matches", 0))
	weekly_done = cf.get_value("weekly", "done", [])
	if weekly_week != _week_tag():
		weekly_week = _week_tag()
		weekly_kills = 0
		weekly_wins = 0
		weekly_matches = 0
		weekly_done = []
		_weekly_save()


func _weekly_save() -> void:
	var cf := ConfigFile.new()
	cf.set_value("weekly", "week", weekly_week)
	cf.set_value("weekly", "kills", weekly_kills)
	cf.set_value("weekly", "wins", weekly_wins)
	cf.set_value("weekly", "matches", weekly_matches)
	cf.set_value("weekly", "done", weekly_done)
	cf.save(_weekly_path())


func _weekly_tasks() -> Array:
	return [
		{"id": "w_kills", "name": "неделя: фраги", "need": 150, "cur": weekly_kills, "coins": 150},
		{"id": "w_wins", "name": "неделя: победы", "need": 10, "cur": weekly_wins, "coins": 200},
		{"id": "w_matches", "name": "неделя: матчи", "need": 20, "cur": weekly_matches, "coins": 100},
	]


func _weekly_check() -> void:
	var gained: int = 0
	for t in _weekly_tasks():
		var id := str(t["id"])
		if weekly_done.has(id):
			continue
		if int(t["cur"]) >= int(t["need"]):
			weekly_done.append(id)
			gained += int(t["coins"])
			_feed("недельный квест: %s (+%d монет)" % [str(t["name"]), int(t["coins"])])
	if gained > 0:
		state["coins"] = int(state.get("coins", 0)) + gained
		_play_sfx("win")
	_weekly_save()


func _open_chat() -> void:
	if chat_box == null:
		chat_box = LineEdit.new()
		chat_box.placeholder_text = "чат: сообщение + Enter"
		chat_box.custom_minimum_size = Vector2(420, 30)
		chat_box.position = Vector2(430, 660)
		chat_box.visible = false
		hud.add_child(chat_box)
		chat_box.text_submitted.connect(_chat_send)
	chat_box.visible = true
	chat_box.text = ""
	chat_box.grab_focus()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _chat_send(text: String) -> void:
	var txt := text.strip_edges().substr(0, 120)
	if chat_box != null:
		chat_box.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if txt == "":
		return
	if net_mode != "off" and multiplayer.multiplayer_peer != null:
		net_chat.rpc(my_nick, txt)
	_feed("[чат] %s: %s" % [my_nick, txt])


@rpc("any_peer", "reliable")
func net_chat(nick: String, txt: String) -> void:
	_feed("[чат] %s: %s" % [str(nick), str(txt)])

func _sb_maps_list() -> Dictionary:
	return await _sb_call(SB_URL + "/rest/v1/maps?select=name,author&order=created_at.desc&limit=50", HTTPClient.METHOD_GET)


func _ws_publish_selected() -> void:
	var sel := ws_maps.get_selected_items()
	if sel.is_empty():
		ws_status.text = _t("сначала выбери карту", "select a map first")
		return
	var nm := str(ws_maps.get_item_text(sel[0]))
	if nm == "":
		ws_status.text = _t("сначала выбери карту", "select a map first")
		return
	ws_status.text = _t("отправляю в каталог: ", "uploading to catalog: ") + nm
	var res: Dictionary = await _sb_map_publish(nm)
	if res is Dictionary and res.get("ok", false):
		ws_status.text = _t("карта в каталоге: ", "map is in catalog: ") + nm
	else:
		ws_status.text = _t("не удалось отправить", "upload failed")


func _sb_map_publish(map_name: String) -> Dictionary:
	var path := "user://maps/" + map_name + ".txt"
	if not FileAccess.file_exists(path):
		_show_hint("нет карты: " + path)
		return {"ok": false}
	var f := FileAccess.open(path, FileAccess.READ)
	var data := f.get_as_text()
	f.close()
	var body := JSON.stringify({"name": map_name, "author": my_nick, "data": data})
	var res := await _sb_call(SB_URL + "/rest/v1/maps", HTTPClient.METHOD_POST, body)
	if res["ok"]:
		_show_hint("карта опубликована: " + map_name)
	else:
		_show_hint("сервер: %s" % str(res["body"]).substr(0, 60))
	return res


func _t(ru: String, en: String) -> String:
	return en if str(state.get("lang", "ru")) == "en" else ru


func _on_lang(on: bool) -> void:
	state["lang"] = "en" if on else "ru"
	_save_profile()
	_show_hint(_t("язык: русский (перезапуск применит меню)", "language: english (restart applies menu)"))


func _maps_catalog_open() -> void:
	var dlg := AcceptDialog.new()
	dlg.title = _t("каталог карт", "map catalog")
	dlg.size = Vector2i(560, 460)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	dlg.add_child(v)
	v.add_child(_hud_label(_t("своя карта: мастерская → выбери карту → В КАТАЛОГ", "your map: workshop → pick a map → TO CATALOG"), 11, Color("7f8b91")))
	var res := await _sb_maps_list()
	if not res["ok"]:
		v.add_child(_hud_label(_t("сервер недоступен", "server unavailable"), 13, Color("ff7a6e")))
	else:
		var arr = JSON.parse_string(str(res["body"]))
		var shown := 0
		if arr is Array:
			for row in arr:
				var nm := str(row.get("name", ""))
				var au := str(row.get("author", ""))
				if nm == "":
					continue
				var hr := HBoxContainer.new()
				hr.add_theme_constant_override("separation", 8)
				hr.add_child(_hud_label(nm + "  ·  " + au, 13, Color("cfe0d4")))
				var bd := Button.new()
				bd.text = _t("СКАЧАТЬ", "DOWNLOAD")
				bd.custom_minimum_size = Vector2(140, 28)
				var nm2 := nm
				bd.pressed.connect(func(): _sb_map_download(nm2))
				hr.add_child(bd)
				v.add_child(hr)
				shown += 1
		if shown == 0:
			v.add_child(_hud_label(_t("каталог пуст", "catalog is empty"), 13, Color("7f8b91")))
	add_child(dlg)
	dlg.popup_centered()


func _sb_map_download(map_name: String) -> void:
	var q := SB_URL + "/rest/v1/maps?name=eq." + map_name + "&select=data&limit=1"
	var res := await _sb_call(q, HTTPClient.METHOD_GET)
	if not res["ok"]:
		_show_hint(_t("не скачать карту", "cannot download map"))
		return
	var arr = JSON.parse_string(str(res["body"]))
	if not (arr is Array) or arr.is_empty():
		_show_hint(_t("карта не найдена", "map not found"))
		return
	var data := str(arr[0].get("data", ""))
	if data == "":
		_show_hint(_t("пустая карта", "empty map"))
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://maps"))
	var f := FileAccess.open("user://maps/" + map_name + ".txt", FileAccess.WRITE)
	if f == null:
		_show_hint(_t("не записать файл", "cannot write file"))
		return
	f.store_string(data)
	f.close()
	_show_hint(_t("карта скачана: ", "map downloaded: ") + map_name)
