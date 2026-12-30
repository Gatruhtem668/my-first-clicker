extends Control

const BG = Color("#10101b")
const PANEL = Color("#202039")
const PINK = Color("#ff4fa3")
const CYAN = Color("#54e6ff")
const YELLOW = Color("#ffe66d")
const WHITE = Color("#f7f4ff")

var coins: float = 0.0
var click_power: float = 1.0
var passive: float = 0.0
var multiplier: float = 1.0
var level_click: int = 0
var level_passive: int = 0
var level_multi: int = 0
var click_cost: int = 15
var passive_cost: int = 67
var multi_cost: int = 250
var save_timer: float = 0.0
var meme_timer: float = 0.0

var coin_label: Label
var stats_label: Label
var meme_label: Label
var click_button: Button
var upgrade_buttons: Array[Button] = []

const MEMES = [
    "67. Просто 67.", "AURA +1000", "СИГМА РЕЖИМ АКТИВИРОВАН",
    "БАЗА. ИМБА. ПОН.", "SKIBIDI ECONOMY", "BRO IS COOKING",
    "МИНУС 500 АУРЫ", "НЕВОЗМОЖНО ПРОИГРАТЬ (почти)",
    "УЛЬТРА МЕГА КЛИК", "ОНЛИ IN OHIO", "СТОИМОСТЬ: 67",
    "ПОВЫШЕНИЕ РИЗЗА", "МЕМЫ НЕ КОНЧАЮТСЯ"
]

func _ready() -> void:
    get_tree().root.size_changed.connect(_on_resize)
    _build_ui()
    _load_game()
    _refresh()
    _on_resize()

func _build_ui() -> void:
    var bg = ColorRect.new()
    bg.color = BG
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(bg)

    var margin = MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margin.add_theme_constant_override("margin_left", 22)
    margin.add_theme_constant_override("margin_right", 22)
    margin.add_theme_constant_override("margin_top", 28)
    margin.add_theme_constant_override("margin_bottom", 24)
    add_child(margin)

    var v = VBoxContainer.new()
    v.add_theme_constant_override("separation", 14)
    margin.add_child(v)

    var title = _label("67 CLICKER", 34, PINK, HORIZONTAL_ALIGNMENT_CENTER)
    title.add_theme_font_size_override("font_size", 34)
    v.add_child(title)
    v.add_child(_label("BRAINROT EDITION • мемная экономика", 13, CYAN, HORIZONTAL_ALIGNMENT_CENTER))

    var counter_panel = _panel()
    v.add_child(counter_panel)
    var counter_box = VBoxContainer.new()
    counter_box.add_theme_constant_override("separation", 5)
    counter_panel.add_child(counter_box)
    counter_box.add_child(_label("ТВОИ МЕМКОИНЫ", 13, CYAN, HORIZONTAL_ALIGNMENT_CENTER))
    coin_label = _label("0", 42, YELLOW, HORIZONTAL_ALIGNMENT_CENTER)
    counter_box.add_child(coin_label)
    stats_label = _label("За клик: 1 • В секунду: 0 • x1", 13, WHITE, HORIZONTAL_ALIGNMENT_CENTER)
    counter_box.add_child(stats_label)

    meme_label = _label("ЗАГРУЗКА АУРЫ...", 17, PINK, HORIZONTAL_ALIGNMENT_CENTER)
    v.add_child(meme_label)

    click_button = Button.new()
    click_button.custom_minimum_size = Vector2(0, 170)
    click_button.text = "НАЖМИ\n67"
    click_button.add_theme_font_size_override("font_size", 34)
    click_button.add_theme_color_override("font_color", Color("#171321"))
    click_button.add_theme_color_override("font_hover_color", Color("#171321"))
    click_button.add_theme_stylebox_override("normal", _style(PINK, 22, 5, Color("#a52c69")))
    click_button.add_theme_stylebox_override("hover", _style(Color("#ff80bd"), 22, 5, Color("#a52c69")))
    click_button.add_theme_stylebox_override("pressed", _style(Color("#d93688"), 22, 2, Color("#a52c69")))
    click_button.pressed.connect(_click)
    v.add_child(click_button)

    v.add_child(_label("АПГРЕЙДЫ • покупай, пока не потерял ауру", 14, CYAN, HORIZONTAL_ALIGNMENT_CENTER))
    var upgrades = VBoxContainer.new()
    upgrades.add_theme_constant_override("separation", 9)
    v.add_child(upgrades)

    var b1 = _upgrade_button()
    b1.pressed.connect(_buy_click)
    upgrades.add_child(b1)
    upgrade_buttons.append(b1)

    var b2 = _upgrade_button()
    b2.pressed.connect(_buy_passive)
    upgrades.add_child(b2)
    upgrade_buttons.append(b2)

    var b3 = _upgrade_button()
    b3.pressed.connect(_buy_multi)
    upgrades.add_child(b3)
    upgrade_buttons.append(b3)

    var footer = _label("67 • OHIO • SIGMA • AURA • RIZZ • SKIBIDI", 11, Color("#8986a6"), HORIZONTAL_ALIGNMENT_CENTER)
    v.add_child(footer)

func _label(t: String, size: int, color: Color, align: HorizontalAlignment) -> Label:
    var l = Label.new()
    l.text = t
    l.horizontal_alignment = align
    l.add_theme_font_size_override("font_size", size)
    l.add_theme_color_override("font_color", color)
    l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    return l

func _panel() -> PanelContainer:
    var p = PanelContainer.new()
    p.add_theme_stylebox_override("panel", _style(PANEL, 18, 2, Color("#343451")))
    p.add_theme_constant_override("margin_left", 15)
    p.add_theme_constant_override("margin_right", 15)
    p.add_theme_constant_override("margin_top", 13)
    p.add_theme_constant_override("margin_bottom", 13)
    return p

func _style(color: Color, radius: int, border: int, border_color: Color) -> StyleBoxFlat:
    var s = StyleBoxFlat.new()
    s.bg_color = color
    s.corner_radius_top_left = radius
    s.corner_radius_top_right = radius
    s.corner_radius_bottom_left = radius
    s.corner_radius_bottom_right = radius
    s.border_width_left = border
    s.border_width_right = border
    s.border_width_top = border
    s.border_width_bottom = border
    s.border_color = border_color
    return s

func _upgrade_button() -> Button:
    var b = Button.new()
    b.custom_minimum_size = Vector2(0, 76)
    b.add_theme_font_size_override("font_size", 16)
    b.add_theme_color_override("font_color", WHITE)
    b.add_theme_color_override("font_disabled_color", Color("#77748b"))
    b.add_theme_stylebox_override("normal", _style(PANEL, 13, 2, Color("#444363")))
    b.add_theme_stylebox_override("hover", _style(Color("#2b2b49"), 13, 2, CYAN))
    b.add_theme_stylebox_override("disabled", _style(Color("#191927"), 13, 1, Color("#34344a")))
    return b

func _click() -> void:
    coins += click_power * multiplier
    _refresh()
    if randf() < 0.22:
        meme_label.text = MEMES[randi() % MEMES.size()]

func _buy_click() -> void:
    if coins < click_cost: return
    coins -= click_cost
    level_click += 1
    click_power += 1.0
    click_cost = int(ceil(click_cost * 1.65))
    meme_label.text = "КЛИК СТАЛ СИЛЬНЕЕ. +АУРА"
    _refresh()

func _buy_passive() -> void:
    if coins < passive_cost: return
    coins -= passive_cost
    level_passive += 1
    passive += 1.0
    passive_cost = int(ceil(passive_cost * 1.8))
    meme_label.text = "ПАССИВНЫЙ РИЗЗ ПОДКЛЮЧЁН"
    _refresh()

func _buy_multi() -> void:
    if coins < multi_cost: return
    coins -= multi_cost
    level_multi += 1
    multiplier += 0.5
    multi_cost = int(ceil(multi_cost * 2.2))
    meme_label.text = "МНОЖИТЕЛЬ АУРЫ УСИЛЕН"
    _refresh()

func _refresh() -> void:
    if not is_instance_valid(coin_label): return
    coin_label.text = str(int(coins))
    stats_label.text = "За клик: %s • В секунду: %s • x%s" % [str(click_power), str(passive), str(multiplier)]
    upgrade_buttons[0].text = "1. +1 к силе клика\nЦена: %d • Уровень: %d" % [click_cost, level_click]
    upgrade_buttons[1].text = "2. +1 мемкоин/сек\nЦена: %d • Уровень: %d" % [passive_cost, level_passive]
    upgrade_buttons[2].text = "3. +0.5 к множителю\nЦена: %d • Уровень: %d" % [multi_cost, level_multi]
    upgrade_buttons[0].disabled = coins < click_cost
    upgrade_buttons[1].disabled = coins < passive_cost
    upgrade_buttons[2].disabled = coins < multi_cost

func _process(delta: float) -> void:
    if passive > 0:
        coins += passive * multiplier * delta
        _refresh()
    save_timer += delta
    meme_timer += delta
    if save_timer >= 5.0:
        save_timer = 0.0
        _save_game()
    if meme_timer >= 12.0:
        meme_timer = 0.0
        meme_label.text = MEMES[randi() % MEMES.size()]

func _save_game() -> void:
    var data = {
        "coins": coins, "click_power": click_power, "passive": passive,
        "multiplier": multiplier, "level_click": level_click,
        "level_passive": level_passive, "level_multi": level_multi,
        "click_cost": click_cost, "passive_cost": passive_cost, "multi_cost": multi_cost
    }
    var f = FileAccess.open("user://save.json", FileAccess.WRITE)
    if f:
        f.store_string(JSON.stringify(data))

func _load_game() -> void:
    if not FileAccess.file_exists("user://save.json"): return
    var f = FileAccess.open("user://save.json", FileAccess.READ)
    if not f: return
    var parsed = JSON.parse_string(f.get_as_text())
    if typeof(parsed) != TYPE_DICTIONARY: return
    coins = float(parsed.get("coins", 0))
    click_power = float(parsed.get("click_power", 1))
    passive = float(parsed.get("passive", 0))
    multiplier = float(parsed.get("multiplier", 1))
    level_click = int(parsed.get("level_click", 0))
    level_passive = int(parsed.get("level_passive", 0))
    level_multi = int(parsed.get("level_multi", 0))
    click_cost = int(parsed.get("click_cost", 15))
    passive_cost = int(parsed.get("passive_cost", 67))
    multi_cost = int(parsed.get("multi_cost", 250))

func _on_resize() -> void:
    if not is_instance_valid(click_button): return
    var w = get_viewport_rect().size.x
    click_button.custom_minimum_size.x = max(220.0, w - 44.0)
