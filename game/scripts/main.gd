extends Node2D

const VIEW_SIZE := Vector2(640, 360)
const WORLD_SIZE := Vector2(1920, 1280)
const PLAYER_SPEED := 118.0
const TREE_SPOTS := [
    Vector2(90, 130), Vector2(190, 210), Vector2(470, 160), Vector2(620, 250),
    Vector2(850, 150), Vector2(1110, 180), Vector2(1330, 130), Vector2(1690, 180),
    Vector2(1810, 360), Vector2(160, 940), Vector2(350, 1080), Vector2(580, 1000),
    Vector2(850, 1100), Vector2(1210, 1060), Vector2(1450, 970), Vector2(1770, 1080),
    Vector2(1180, 420), Vector2(1350, 700), Vector2(1800, 780), Vector2(250, 760),
    Vector2(520, 390), Vector2(920, 360), Vector2(1540, 350), Vector2(1650, 850)
]

var player_pos := Vector2(420, 650)
var player_hp := 42
var player_max_hp := 42
var player_xp := 0
var player_level := 3
var captured_count := 1
var encounter_meter := 0.0
var anim_time := 0.0
var game_state := "world"
var dialogue := ""
var battle_message := ""
var enemy_name := "Mosskip"
var enemy_kind := 0
var enemy_hp := 28
var enemy_max_hp := 28
var enemy_level := 2
var quest_complete := false
var rng := RandomNumberGenerator.new()
var show_codex := false
var collection := ["Lumipup"]
var save_notice := ""
var save_notice_timer := 0.0

const COL_INK := Color(0.055, 0.075, 0.105)
const COL_CREAM := Color(0.96, 0.91, 0.77)
const COL_GOLD := Color(0.98, 0.75, 0.35)
const COL_MINT := Color(0.48, 0.86, 0.68)

func _ready() -> void:
    rng.randomize()
    get_window().title = "Creature World RPG | Valle de Lumen"
    queue_redraw()

func _process(delta: float) -> void:
    anim_time += delta
    if save_notice_timer > 0.0:
        save_notice_timer -= delta
        if save_notice_timer <= 0.0:
            save_notice = ""
    if game_state == "world":
        _update_player(delta)
    queue_redraw()

func _update_player(delta: float) -> void:
    if show_codex:
        return
    var direction := Vector2.ZERO
    if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
        direction.y -= 1.0
    if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
        direction.y += 1.0
    if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
        direction.x -= 1.0
    if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
        direction.x += 1.0
    if direction.length() > 0.0:
        direction = direction.normalized()
        var motion := direction * PLAYER_SPEED * delta
        var next_x := player_pos + Vector2(motion.x, 0)
        var next_y := player_pos + Vector2(0, motion.y)
        if not _is_blocked(next_x):
            player_pos.x = next_x.x
        if not _is_blocked(next_y):
            player_pos.y = next_y.y
        player_pos.x = clampf(player_pos.x, 28.0, WORLD_SIZE.x - 28.0)
        player_pos.y = clampf(player_pos.y, 36.0, WORLD_SIZE.y - 28.0)
        if _inside_grass(player_pos):
            encounter_meter += PLAYER_SPEED * delta
            if encounter_meter >= 190.0:
                encounter_meter = 0.0
                if rng.randf() < 0.42:
                    _start_battle()
        else:
            encounter_meter = maxf(0.0, encounter_meter - delta * 40.0)

func _input(event: InputEvent) -> void:
    if not event is InputEventKey:
        return
    var key_event := event as InputEventKey
    if not key_event.pressed or key_event.echo:
        return
    if game_state == "world":
        if show_codex:
            if key_event.keycode == KEY_C or key_event.keycode == KEY_ESCAPE:
                show_codex = false
            return
        if key_event.keycode == KEY_C:
            show_codex = true
        elif key_event.keycode == KEY_F5:
            _save_game()
        elif key_event.keycode == KEY_F9:
            _load_game()
        elif key_event.keycode == KEY_E:
            _interact()
        elif key_event.keycode == KEY_ESCAPE:
            dialogue = ""
    elif game_state == "battle":
        if key_event.keycode == KEY_1:
            _use_move(0)
        elif key_event.keycode == KEY_2:
            _use_move(1)
        elif key_event.keycode == KEY_3:
            _use_move(2)
        elif key_event.keycode == KEY_4:
            _try_befriend()
    elif game_state == "victory" or game_state == "defeat":
        if key_event.keycode == KEY_ENTER or key_event.keycode == KEY_SPACE:
            if game_state == "defeat":
                player_hp = maxi(18, int(player_max_hp / 2))
            game_state = "world"
            battle_message = ""

func _is_blocked(point: Vector2) -> bool:
    if Rect2(Vector2(970, 770), Vector2(300, 210)).has_point(point):
        return true
    if Rect2(Vector2(270, 320), Vector2(190, 150)).has_point(point):
        return true
    if Rect2(Vector2(1450, 440), Vector2(120, 110)).has_point(point):
        return true
    for tree_pos in TREE_SPOTS:
        if Rect2(tree_pos + Vector2(-13, -15), Vector2(42, 34)).has_point(point):
            return true
    return false

func _inside_grass(point: Vector2) -> bool:
    return Rect2(Vector2(690, 500), Vector2(310, 245)).has_point(point) or Rect2(Vector2(1390, 820), Vector2(260, 180)).has_point(point)

func _interact() -> void:
    if player_pos.distance_to(Vector2(590, 625)) < 76.0:
        dialogue = "ELDER ARVEN: El Valle de Lumen despierta cuando alguien escucha a sus criaturas. Busca el santuario al este. Allí descubrirás qué está alterando la luz."
    elif player_pos.distance_to(Vector2(1510, 505)) < 100.0:
        if not quest_complete:
            quest_complete = true
            player_xp += 20
        dialogue = "EL SANTUARIO ANTIGUO: Una luz cálida recorre las runas. Has encontrado el primer eco del valle. El camino acaba de comenzar."
    elif player_pos.distance_to(Vector2(450, 540)) < 80.0:
        dialogue = "TABLÓN DEL VALLE: Explora la hierba alta para encontrar criaturas. Acércate con cuidado y prueba a crear un vínculo cuando estén cansadas."
    else:
        dialogue = "El viento mueve las hojas. Algo pequeño corre entre la hierba."

func _start_battle() -> void:
    enemy_kind = rng.randi_range(0, 2)
    var names := ["Mosskip", "Cindlet", "Bubbloon"]
    enemy_name = names[enemy_kind]
    enemy_level = rng.randi_range(2, 4)
    enemy_max_hp = 24 + enemy_level * 3
    enemy_hp = enemy_max_hp
    battle_message = "¡Un %s salvaje aparece!" % enemy_name
    game_state = "battle"
    dialogue = ""

func _use_move(move_index: int) -> void:
    if game_state != "battle":
        return
    var move_names := ["Pulso solar", "Zarpazo veloz", "Destello astral"]
    var damages := [9, 13, 17]
    var damage: int = damages[move_index] + rng.randi_range(-2, 3) + player_level
    enemy_hp = maxi(0, enemy_hp - damage)
    battle_message = "¡Lumipup usa %s! %s recibe %d de daño." % [move_names[move_index], enemy_name, damage]
    if enemy_hp <= 0:
        _win_battle()
        return
    _enemy_turn()

func _try_befriend() -> void:
    if game_state != "battle":
        return
    if enemy_hp > enemy_max_hp * 0.48:
        battle_message = "%s aún se resiste. Debilítalo un poco más." % enemy_name
        _enemy_turn()
        return
    if rng.randf() < 0.68:
        captured_count += 1
        collection.append(enemy_name)
        player_xp += 18
        battle_message = "¡Has creado un vínculo con %s! Ahora forma parte de tu colección." % enemy_name
        game_state = "victory"
    else:
        battle_message = "%s duda, pero todavía no confía en ti." % enemy_name
        _enemy_turn()

func _enemy_turn() -> void:
    if game_state != "battle":
        return
    var damage := rng.randi_range(3, 7) + enemy_level
    player_hp = maxi(0, player_hp - damage)
    battle_message += " %s responde y causa %d de daño." % [enemy_name, damage]
    if player_hp <= 0:
        game_state = "defeat"
        battle_message = "Lumipup necesita descansar. El valle te espera cuando estés listo."

func _win_battle() -> void:
    player_xp += 12 + enemy_level * 3
    if player_xp >= player_level * 35:
        player_xp -= player_level * 35
        player_level += 1
        player_max_hp += 5
        player_hp = player_max_hp
        battle_message += " ¡Lumipup ha subido al nivel %d!" % player_level
    game_state = "victory"

func _draw() -> void:
    var camera := Vector2(
        clampf(player_pos.x - VIEW_SIZE.x * 0.5, 0.0, WORLD_SIZE.x - VIEW_SIZE.x),
        clampf(player_pos.y - VIEW_SIZE.y * 0.5, 0.0, WORLD_SIZE.y - VIEW_SIZE.y)
    )
    _draw_world(camera)
    if game_state == "world":
        _draw_hud()
        if dialogue != "":
            _draw_dialogue()
        if show_codex:
            _draw_codex()
        if save_notice != "":
            draw_rect(Rect2(235, 62, 170, 25), Color(0.035, 0.07, 0.09, 0.92))
            draw_string(ThemeDB.fallback_font, Vector2(247, 79), save_notice, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, COL_GOLD)
    else:
        _draw_battle_screen()

func _draw_world(camera: Vector2) -> void:
    draw_rect(Rect2(Vector2.ZERO, VIEW_SIZE), Color(0.20, 0.39, 0.27))
    var start_x := int(floor(camera.x / 32.0)) - 1
    var start_y := int(floor(camera.y / 32.0)) - 1
    for ty in range(start_y, start_y + 14):
        for tx in range(start_x, start_x + 23):
            var h := _hash01(tx, ty)
            var tile_color := Color(0.17 + h * 0.025, 0.34 + h * 0.055, 0.22 + h * 0.025)
            var rect := Rect2(Vector2(tx * 32.0, ty * 32.0) - camera, Vector2(32, 32))
            draw_rect(rect, tile_color)
            if h > 0.48:
                draw_rect(Rect2(rect.position + Vector2(7, 9), Vector2(2, 2)), Color(0.39, 0.49, 0.29, 0.55))
                draw_rect(Rect2(rect.position + Vector2(23, 23), Vector2(2, 2)), Color(0.12, 0.29, 0.19, 0.45))
    _draw_path(camera)
    _draw_pond(camera)
    _draw_grass_patch(camera, Vector2(690, 500), Vector2(310, 245))
    _draw_grass_patch(camera, Vector2(1390, 820), Vector2(260, 180))
    _draw_cabin(camera, Vector2(270, 320))
    _draw_sign(camera, Vector2(450, 540))
    _draw_elder(camera, Vector2(590, 625))
    _draw_shrine(camera, Vector2(1450, 440))
    for i in range(TREE_SPOTS.size()):
        _draw_tree(TREE_SPOTS[i] - camera, i)
    _draw_rocks(camera)
    _draw_player(player_pos - camera)
    _draw_companion(player_pos - camera + Vector2(25, 16))

func _hash01(x: int, y: int) -> float:
    var value := sin(float(x * 127 + y * 311 + 17)) * 43758.5453
    return value - floor(value)

func _draw_path(camera: Vector2) -> void:
    var points := [
        Vector2(-20, 650), Vector2(260, 650), Vector2(430, 620),
        Vector2(600, 650), Vector2(760, 700), Vector2(940, 700),
        Vector2(1110, 650), Vector2(1280, 590), Vector2(1510, 560),
        Vector2(1690, 590), Vector2(1940, 610)
    ]
    for i in range(points.size() - 1):
        draw_line(points[i] - camera, points[i + 1] - camera, Color(0.48, 0.36, 0.23), 52.0, false)
        draw_line(points[i] - camera + Vector2(0, -4), points[i + 1] - camera + Vector2(0, -4), Color(0.62, 0.49, 0.31), 37.0, false)
    for i in range(10):
        var p := Vector2(170 + i * 165, 650 + sin(i * 0.7) * 40) - camera
        draw_rect(Rect2(p, Vector2(7, 3)), Color(0.73, 0.59, 0.39, 0.7))

func _draw_pond(camera: Vector2) -> void:
    var p := Vector2(970, 770) - camera
    draw_rect(Rect2(p + Vector2(-10, -8), Vector2(320, 226)), Color(0.20, 0.30, 0.20))
    draw_rect(Rect2(p, Vector2(300, 210)), Color(0.15, 0.38, 0.43))
    draw_rect(Rect2(p + Vector2(12, 12), Vector2(276, 186)), Color(0.18, 0.49, 0.53))
    for i in range(7):
        var y := 28 + i * 24
        draw_line(p + Vector2(35 + (i % 3) * 30, y), p + Vector2(105 + (i % 3) * 30, y), Color(0.53, 0.78, 0.72, 0.42), 2.0)
    draw_rect(Rect2(p + Vector2(210, 35), Vector2(5, 5)), Color(0.85, 0.94, 0.75))

func _draw_grass_patch(camera: Vector2, origin: Vector2, size: Vector2) -> void:
    var p := origin - camera
    draw_rect(Rect2(p, size), Color(0.14, 0.32, 0.20, 0.38))
    for x in range(0, int(size.x), 13):
        for y in range(0, int(size.y), 17):
            var h := _hash01(int(origin.x / 13) + x, int(origin.y / 17) + y)
            var blade := p + Vector2(x + int(h * 7), y + int(h * 5))
            draw_line(blade, blade + Vector2(-2, -7 - h * 5), Color(0.35 + h * 0.12, 0.53 + h * 0.12, 0.28), 2.0)
            if h > 0.84:
                draw_rect(Rect2(blade + Vector2(1, -8), Vector2(3, 3)), Color(0.88, 0.74, 0.43))

func _draw_tree(p: Vector2, index: int) -> void:
    if p.x < -70 or p.x > 710 or p.y < -80 or p.y > 420:
        return
    var sway := sin(anim_time * 1.4 + index) * 1.5
    draw_rect(Rect2(p + Vector2(-7, 8), Vector2(24, 23)), Color(0.25, 0.18, 0.13))
    draw_rect(Rect2(p + Vector2(-22 + sway, -15), Vector2(54, 29)), Color(0.10, 0.27, 0.19))
    draw_rect(Rect2(p + Vector2(-17 + sway, -29), Vector2(43, 26)), Color(0.15, 0.39, 0.24))
    draw_rect(Rect2(p + Vector2(-9 + sway, -38), Vector2(27, 17)), Color(0.23, 0.48, 0.28))
    draw_rect(Rect2(p + Vector2(-13 + sway, -25), Vector2(8, 7)), Color(0.37, 0.58, 0.32))
    draw_rect(Rect2(p + Vector2(12 + sway, -8), Vector2(8, 6)), Color(0.29, 0.53, 0.30))

func _draw_cabin(camera: Vector2, origin: Vector2) -> void:
    var p := origin - camera
    draw_rect(Rect2(p + Vector2(-7, 100), Vector2(206, 12)), Color(0.13, 0.22, 0.17))
    draw_rect(Rect2(p, Vector2(190, 104)), Color(0.72, 0.55, 0.36))
    draw_rect(Rect2(p + Vector2(10, 12), Vector2(170, 88)), Color(0.83, 0.68, 0.47))
    draw_polygon(PackedVector2Array([p + Vector2(-14, 16), p + Vector2(92, -54), p + Vector2(204, 16)]), Color(0.31, 0.20, 0.19))
    draw_polygon(PackedVector2Array([p + Vector2(6, 12), p + Vector2(92, -42), p + Vector2(184, 12)]), Color(0.48, 0.25, 0.20))
    draw_rect(Rect2(p + Vector2(76, 57), Vector2(38, 47)), Color(0.28, 0.19, 0.16))
    draw_rect(Rect2(p + Vector2(83, 64), Vector2(24, 40)), Color(0.48, 0.31, 0.20))
    draw_rect(Rect2(p + Vector2(25, 39), Vector2(31, 27)), Color(0.28, 0.40, 0.39))
    draw_rect(Rect2(p + Vector2(28, 42), Vector2(25, 21)), Color(0.72, 0.83, 0.68))
    draw_rect(Rect2(p + Vector2(137, 39), Vector2(27, 27)), Color(0.28, 0.40, 0.39))
    draw_rect(Rect2(p + Vector2(140, 42), Vector2(21, 21)), Color(0.72, 0.83, 0.68))
    draw_rect(Rect2(p + Vector2(0, 12), Vector2(190, 5)), Color(0.93, 0.74, 0.48))

func _draw_sign(camera: Vector2, origin: Vector2) -> void:
    var p := origin - camera
    draw_rect(Rect2(p + Vector2(12, 18), Vector2(5, 24)), Color(0.31, 0.20, 0.13))
    draw_rect(Rect2(p, Vector2(30, 20)), Color(0.59, 0.39, 0.22))
    draw_rect(Rect2(p + Vector2(3, 3), Vector2(24, 14)), Color(0.79, 0.62, 0.36))
    draw_rect(Rect2(p + Vector2(8, 8), Vector2(14, 2)), Color(0.36, 0.27, 0.18))

func _draw_elder(camera: Vector2, origin: Vector2) -> void:
    var p := origin - camera
    draw_circle(p + Vector2(0, 18), 13, Color(0.13, 0.20, 0.17))
    draw_rect(Rect2(p + Vector2(-8, -4), Vector2(16, 25)), Color(0.47, 0.56, 0.49))
    draw_rect(Rect2(p + Vector2(-7, -16), Vector2(14, 13)), Color(0.76, 0.59, 0.43))
    draw_rect(Rect2(p + Vector2(-9, -19), Vector2(18, 7)), Color(0.83, 0.83, 0.70))
    draw_rect(Rect2(p + Vector2(-6, -8), Vector2(3, 2)), COL_INK)
    draw_rect(Rect2(p + Vector2(3, -8), Vector2(3, 2)), COL_INK)
    draw_rect(Rect2(p + Vector2(-12, 7), Vector2(24, 4)), Color(0.24, 0.34, 0.31))

func _draw_shrine(camera: Vector2, origin: Vector2) -> void:
    var p := origin - camera
    draw_rect(Rect2(p + Vector2(-12, 65), Vector2(148, 12)), Color(0.14, 0.22, 0.20))
    draw_rect(Rect2(p + Vector2(5, 4), Vector2(116, 62)), Color(0.43, 0.49, 0.43))
    draw_rect(Rect2(p + Vector2(15, 14), Vector2(96, 48)), Color(0.57, 0.61, 0.51))
    draw_rect(Rect2(p + Vector2(0, -5), Vector2(126, 14)), Color(0.29, 0.38, 0.34))
    draw_rect(Rect2(p + Vector2(43, 22), Vector2(40, 40)), Color(0.20, 0.31, 0.31))
    draw_rect(Rect2(p + Vector2(50, 29), Vector2(26, 26)), Color(0.46, 0.78, 0.66))
    draw_rect(Rect2(p + Vector2(57, 36), Vector2(12, 12)), Color(0.94, 0.84, 0.52))
    draw_rect(Rect2(p + Vector2(60, 39), Vector2(6, 6)), Color(1.0, 0.96, 0.73))

func _draw_rocks(camera: Vector2) -> void:
    for i in range(8):
        var p := Vector2(80 + i * 215, 850 + sin(i * 2.1) * 120) - camera
        if p.x > -40 and p.x < 680 and p.y > -30 and p.y < 390:
            draw_rect(Rect2(p, Vector2(24, 14)), Color(0.31, 0.39, 0.34))
            draw_rect(Rect2(p + Vector2(5, -5), Vector2(15, 7)), Color(0.44, 0.50, 0.41))
            draw_rect(Rect2(p + Vector2(7, -3), Vector2(5, 2)), Color(0.62, 0.64, 0.50))

func _draw_player(p: Vector2) -> void:
    var bob := int(sin(anim_time * 9.0) * 1.5)
    _draw_pixel_shadow(p + Vector2(0, 13), Vector2(10, 4))
    draw_rect(Rect2(p + Vector2(-7, -7 + bob), Vector2(14, 18)), Color(0.21, 0.35, 0.54))
    draw_rect(Rect2(p + Vector2(-6, -17 + bob), Vector2(12, 12)), Color(0.85, 0.64, 0.46))
    draw_rect(Rect2(p + Vector2(-8, -20 + bob), Vector2(16, 6)), Color(0.88, 0.55, 0.30))
    draw_rect(Rect2(p + Vector2(-7, -14 + bob), Vector2(14, 3)), Color(0.25, 0.20, 0.19))
    draw_rect(Rect2(p + Vector2(-5, 8 + bob), Vector2(4, 6)), Color(0.23, 0.20, 0.20))
    draw_rect(Rect2(p + Vector2(2, 8 + bob), Vector2(4, 6)), Color(0.23, 0.20, 0.20))
    draw_rect(Rect2(p + Vector2(-4, -12 + bob), Vector2(2, 2)), COL_INK)
    draw_rect(Rect2(p + Vector2(3, -12 + bob), Vector2(2, 2)), COL_INK)

func _draw_pixel_shadow(center: Vector2, radius: Vector2) -> void:
    draw_rect(Rect2(center - radius, radius * 2.0), Color(0.09, 0.18, 0.14, 0.55))

func _draw_companion(p: Vector2) -> void:
    var bob := int(sin(anim_time * 6.0 + 1.0) * 2.0)
    draw_rect(Rect2(p + Vector2(-10, 2 + bob), Vector2(22, 12)), Color(0.08, 0.21, 0.22, 0.6))
    draw_rect(Rect2(p + Vector2(-8, -7 + bob), Vector2(17, 15)), Color(0.28, 0.72, 0.63))
    draw_rect(Rect2(p + Vector2(-7, -15 + bob), Vector2(7, 10)), Color(0.20, 0.56, 0.53))
    draw_rect(Rect2(p + Vector2(3, -15 + bob), Vector2(7, 10)), Color(0.20, 0.56, 0.53))
    draw_rect(Rect2(p + Vector2(-6, -17 + bob), Vector2(5, 5)), Color(0.94, 0.78, 0.54))
    draw_rect(Rect2(p + Vector2(4, -17 + bob), Vector2(5, 5)), Color(0.94, 0.78, 0.54))
    draw_rect(Rect2(p + Vector2(-5, -2 + bob), Vector2(2, 2)), COL_INK)
    draw_rect(Rect2(p + Vector2(4, -2 + bob), Vector2(2, 2)), COL_INK)
    draw_rect(Rect2(p + Vector2(10, -2 + bob), Vector2(8, 5)), Color(0.95, 0.71, 0.37))
    draw_rect(Rect2(p + Vector2(15, -6 + bob), Vector2(9, 7)), Color(1.0, 0.85, 0.52))
    draw_rect(Rect2(p + Vector2(-4, 7 + bob), Vector2(4, 5)), Color(0.18, 0.47, 0.44))
    draw_rect(Rect2(p + Vector2(4, 7 + bob), Vector2(4, 5)), Color(0.18, 0.47, 0.44))

func _draw_hud() -> void:
    draw_rect(Rect2(10, 10, 204, 47), Color(0.045, 0.09, 0.11, 0.92))
    draw_rect(Rect2(10, 10, 204, 47), Color(0.39, 0.63, 0.52), false, 1.0)
    draw_string(ThemeDB.fallback_font, Vector2(21, 27), "LUMIPUP  ·  NIVEL %d" % player_level, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, COL_CREAM)
    _draw_bar(Vector2(21, 34), 110, float(player_hp) / float(player_max_hp), Color(0.36, 0.78, 0.57))
    draw_string(ThemeDB.fallback_font, Vector2(139, 43), "%d/%d PV" % [player_hp, player_max_hp], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, COL_CREAM)
    draw_rect(Rect2(426, 10, 204, 35), Color(0.045, 0.09, 0.11, 0.88))
    draw_string(ThemeDB.fallback_font, Vector2(438, 24), "VALLE DE LUMEN", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, COL_GOLD)
    draw_string(ThemeDB.fallback_font, Vector2(438, 37), "Vínculos: %d   ·   Eco: %d" % [captured_count, player_xp], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, COL_CREAM)
    draw_rect(Rect2(10, 326, 620, 24), Color(0.045, 0.09, 0.11, 0.82))
    draw_string(ThemeDB.fallback_font, Vector2(20, 342), "WASD / FLECHAS  Mover     E  Interactuar     ESC  Cerrar", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, COL_CREAM)
    if quest_complete:
        draw_string(ThemeDB.fallback_font, Vector2(465, 62), "ECO ENCONTRADO", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, COL_GOLD)

func _draw_bar(pos: Vector2, width: float, ratio: float, fill: Color) -> void:
    draw_rect(Rect2(pos, Vector2(width, 7)), Color(0.13, 0.17, 0.17))
    draw_rect(Rect2(pos + Vector2(1, 1), Vector2((width - 2) * clampf(ratio, 0.0, 1.0), 5)), fill)

func _draw_dialogue() -> void:
    draw_rect(Rect2(18, 250, 604, 66), Color(0.035, 0.07, 0.09, 0.96))
    draw_rect(Rect2(18, 250, 604, 66), Color(0.65, 0.72, 0.56), false, 1.0)
    _draw_wrapped_text(dialogue, Vector2(31, 272), 77, 11, COL_CREAM)
    draw_string(ThemeDB.fallback_font, Vector2(580, 305), "E / ESC", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, COL_GOLD)

func _draw_wrapped_text(value: String, origin: Vector2, max_chars: int, font_size: int, color: Color) -> void:
    var words := value.split(" ")
    var line := ""
    var row := 0
    for word in words:
        if line.length() + word.length() + 1 > max_chars:
            draw_string(ThemeDB.fallback_font, origin + Vector2(0, row * 14), line, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
            line = word
            row += 1
        else:
            if line != "":
                line += " "
            line += word
    if line != "":
        draw_string(ThemeDB.fallback_font, origin + Vector2(0, row * 14), line, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)

func _draw_battle_screen() -> void:
    draw_rect(Rect2(Vector2.ZERO, VIEW_SIZE), Color(0.075, 0.16, 0.19))
    for i in range(9):
        draw_rect(Rect2(i * 80, 0, 40, 210), Color(0.10, 0.22 + (i % 2) * 0.025, 0.22))
    draw_rect(Rect2(0, 210, 640, 150), Color(0.17, 0.29, 0.22))
    draw_rect(Rect2(0, 224, 640, 136), Color(0.22, 0.34, 0.25))
    _draw_pixel_shadow(Vector2(180, 218), Vector2(78, 14))
    _draw_pixel_shadow(Vector2(485, 130), Vector2(65, 12))
    _draw_creature_art(Vector2(180, 190), 0, 2.0, false)
    _draw_creature_art(Vector2(485, 112), enemy_kind, 1.7, true)
    draw_rect(Rect2(20, 18, 228, 56), Color(0.045, 0.085, 0.10, 0.94))
    draw_rect(Rect2(20, 18, 228, 56), Color(0.56, 0.70, 0.57), false, 1.0)
    draw_string(ThemeDB.fallback_font, Vector2(32, 36), "%s  NIVEL %d" % [enemy_name, enemy_level], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, COL_CREAM)
    _draw_bar(Vector2(32, 48), 150, float(enemy_hp) / float(enemy_max_hp), Color(0.89, 0.58, 0.36))
    draw_string(ThemeDB.fallback_font, Vector2(188, 56), "%d/%d" % [enemy_hp, enemy_max_hp], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, COL_CREAM)
    draw_rect(Rect2(365, 190, 255, 54), Color(0.045, 0.085, 0.10, 0.94))
    draw_rect(Rect2(365, 190, 255, 54), Color(0.56, 0.70, 0.57), false, 1.0)
    draw_string(ThemeDB.fallback_font, Vector2(378, 208), "LUMIPUP  NIVEL %d" % player_level, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, COL_CREAM)
    _draw_bar(Vector2(378, 218), 150, float(player_hp) / float(player_max_hp), Color(0.36, 0.78, 0.57))
    draw_string(ThemeDB.fallback_font, Vector2(538, 226), "%d/%d PV" % [player_hp, player_max_hp], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, COL_CREAM)
    draw_rect(Rect2(12, 260, 616, 88), Color(0.035, 0.07, 0.09, 0.97))
    draw_rect(Rect2(12, 260, 616, 88), Color(0.60, 0.70, 0.55), false, 1.0)
    if game_state == "battle":
        _draw_wrapped_text(battle_message, Vector2(26, 280), 86, 10, COL_CREAM)
        draw_string(ThemeDB.fallback_font, Vector2(27, 334), "1 Pulso solar   2 Zarpazo veloz   3 Destello astral   4 Crear vínculo", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, COL_GOLD)
    else:
        _draw_wrapped_text(battle_message, Vector2(26, 289), 88, 11, COL_CREAM)
        draw_string(ThemeDB.fallback_font, Vector2(27, 334), "Pulsa ENTER para continuar", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, COL_GOLD)

func _draw_creature_art(center: Vector2, kind: int, scale: float, enemy_facing: bool) -> void:
    var flip := -1.0 if enemy_facing else 1.0
    var body := Color(0.28, 0.72, 0.63)
    var dark := Color(0.13, 0.42, 0.43)
    var accent := Color(0.98, 0.78, 0.43)
    if kind == 1:
        body = Color(0.88, 0.43, 0.27)
        dark = Color(0.52, 0.22, 0.20)
        accent = Color(1.0, 0.78, 0.36)
    elif kind == 2:
        body = Color(0.38, 0.62, 0.86)
        dark = Color(0.20, 0.36, 0.61)
        accent = Color(0.77, 0.91, 0.96)
    var s := scale
    draw_rect(Rect2(center + Vector2(-20 * s, -5 * s), Vector2(40 * s, 25 * s)), body)
    draw_rect(Rect2(center + Vector2(-14 * s, -17 * s), Vector2(28 * s, 18 * s)), body)
    draw_rect(Rect2(center + Vector2(-17 * s, -25 * s), Vector2(10 * s, 14 * s)), dark)
    draw_rect(Rect2(center + Vector2(7 * s, -25 * s), Vector2(10 * s, 14 * s)), dark)
    draw_rect(Rect2(center + Vector2(-15 * s, -25 * s), Vector2(6 * s, 7 * s)), accent)
    draw_rect(Rect2(center + Vector2(9 * s, -25 * s), Vector2(6 * s, 7 * s)), accent)
    draw_rect(Rect2(center + Vector2(-12 * s, -9 * s), Vector2(5 * s, 5 * s)), COL_INK)
    draw_rect(Rect2(center + Vector2(7 * s, -9 * s), Vector2(5 * s, 5 * s)), COL_INK)
    draw_rect(Rect2(center + Vector2(-11 * s, 14 * s), Vector2(8 * s, 10 * s)), dark)
    draw_rect(Rect2(center + Vector2(5 * s, 14 * s), Vector2(8 * s, 10 * s)), dark)
    draw_rect(Rect2(center + Vector2(16 * s * flip, -2 * s), Vector2(17 * s, 7 * s)), accent)
    draw_rect(Rect2(center + Vector2(28 * s * flip, -8 * s), Vector2(9 * s, 9 * s)), accent)


func _save_game() -> void:
    var data := ConfigFile.new()
    data.set_value("player", "x", player_pos.x)
    data.set_value("player", "y", player_pos.y)
    data.set_value("player", "hp", player_hp)
    data.set_value("player", "max_hp", player_max_hp)
    data.set_value("player", "level", player_level)
    data.set_value("player", "xp", player_xp)
    data.set_value("progress", "quest_complete", quest_complete)
    data.set_value("collection", "species", collection)
    var error := data.save("user://valle_lumen_save.cfg")
    save_notice = "PARTIDA GUARDADA" if error == OK else "ERROR AL GUARDAR"
    save_notice_timer = 2.5

func _load_game() -> void:
    var data := ConfigFile.new()
    var error := data.load("user://valle_lumen_save.cfg")
    if error != OK:
        save_notice = "NO HAY PARTIDA GUARDADA"
        save_notice_timer = 2.5
        return
    player_pos = Vector2(
        float(data.get_value("player", "x", 420.0)),
        float(data.get_value("player", "y", 650.0))
    )
    player_hp = int(data.get_value("player", "hp", player_max_hp))
    player_max_hp = int(data.get_value("player", "max_hp", 42))
    player_hp = clampi(player_hp, 1, player_max_hp)
    player_level = int(data.get_value("player", "level", 3))
    player_xp = int(data.get_value("player", "xp", 0))
    quest_complete = bool(data.get_value("progress", "quest_complete", false))
    collection = data.get_value("collection", "species", ["Lumipup"])
    captured_count = collection.size()
    dialogue = ""
    show_codex = false
    save_notice = "PARTIDA CARGADA"
    save_notice_timer = 2.5

func _draw_codex() -> void:
    draw_rect(Rect2(72, 38, 496, 284), Color(0.025, 0.055, 0.07, 0.97))
    draw_rect(Rect2(72, 38, 496, 284), Color(0.61, 0.75, 0.60), false, 2.0)
    draw_string(ThemeDB.fallback_font, Vector2(94, 68), "CUADERNO DE VÍNCULOS", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, COL_GOLD)
    draw_string(ThemeDB.fallback_font, Vector2(94, 91), "Criaturas que han decidido viajar contigo", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, COL_CREAM)
    var row := 0
    for species in collection:
        var y := 120 + row * 25
        draw_rect(Rect2(94, y - 13, 450, 21), Color(0.10, 0.17, 0.16, 0.88))
        draw_rect(Rect2(101, y - 7, 8, 8), COL_MINT if row == 0 else COL_GOLD)
        draw_string(ThemeDB.fallback_font, Vector2(120, y), str(species), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, COL_CREAM)
        row += 1
        if row >= 7:
            break
    draw_string(ThemeDB.fallback_font, Vector2(94, 295), "F5 Guardar    F9 Cargar    C / ESC Cerrar", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, COL_GOLD)
