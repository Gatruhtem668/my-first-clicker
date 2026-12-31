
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

var rebirths: int = 0
var diamond_rebirths: int = 0
var cheat_enabled: bool = false

var save_timer: float = 0.0
var meme_timer: float = 0.0

var coin_label: Label
var stats_label: Label
var meme_label: Label
var click_button: Button
var cheat_button: Button
var rebirth_button: Button
var diamond_button: Button
var upgrade_buttons: Array[Button] = []

const MEMES = [
	"67. Просто 67.",
	"AURA +1000",
	"СИГМА РЕЖИМ АКТИВИРОВАН",
	"БАЗА. ИМБА. ПОН.",
	"SKIBIDI ECONOMY",
	"BRO IS COOKING",
	"МИНУС 500 АУРЫ",
	"ОНЛИ IN OHIO",
	"СТОИМОСТЬ: 67",
	"УЛЬТРА МЕГА КЛИК",
	"МЕМЫ НЕ КОНЧАЮТСЯ",
	"ПОВЫШЕНИЕ РИЗЗА"
]


func _ready() -> void:
	randomize()
	_build_ui()
	_load_game()
	_refresh()


func _build_ui() -> void:
	var bg = ColorRect.new()
	bg.color = BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var margin = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	add_child(margin)

	var layout = HBoxContainer.new()
	layout.add_theme_constant_override("separation", 14)
	margin.add_child(layout)

	# ЛЕВАЯ ЧАСТЬ: СЧЁТЧИК И МЕМЫ

	var left = VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 1.0
	left.add_theme_constant_override("separation", 10)
	layout.add_child(left)

	left.add_child(_label("67 CLICKER", 30, PINK, HORIZONTAL_ALIGNMENT_CENTER))
	left.add_child(_label("BRAINROT EDITION", 13, CYAN, HORIZONTAL_ALIGNMENT_CENTER))

	var counter = _panel()
	counter.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(counter)

	var counter_box = VBoxContainer.new()
	counter_box.alignment = BoxContainer.ALIGNMENT_CENTER
	counter_box.add_theme_constant_override("separation", 10)
	counter.add_child(counter_box)

	counter_box.add_child(_label("ТВОИ МЕМКОИНЫ", 15, CYAN, HORIZONTAL_ALIGNMENT_CENTER))

	coin_label = _label("0", 40, YELLOW, HORIZONTAL_ALIGNMENT_CENTER)
	counter_box.add_child(coin_label)

	stats_label = _label("", 12, WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	counter_box.add_child(stats_label)

	meme_label = _label("ЗАГРУЗКА АУРЫ...", 15, PINK, HORIZONTAL_ALIGNMENT_CENTER)
	left.add_child(meme_label)

	# ЦЕНТР: КНОПКА КЛИКА

	var center = VBoxContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_stretch_ratio = 1.2
	center.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_theme_constant_override("separation", 12)
	layout.add_child(center)

	click_button = Button.new()
	click_button.custom_minimum_size = Vector2(0, 190)
	click_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	click_button.text = "НАЖМИ\n67"
	click_button.add_theme_font_size_override("font_size", 34)
	click_button.add_theme_color_override("font_color", Color("#171321"))
	click_button.add_theme_stylebox_override("normal", _style(PINK, 22, 5, Color("#a52c69")))
	click_button.add_theme_stylebox_override("hover", _style(Color("#ff80bd"), 22, 5, Color("#a52c69")))
	click_button.add_theme_stylebox_override("pressed", _style(Color("#d93688"), 22, 2, Color("#a52c69")))
	click_button.pressed.connect(_click)
	center.add_child(click_button)

	cheat_button = Button.new()
	cheat_button.custom_minimum_size = Vector2(130, 38)
	cheat_button.add_theme_font_size_override("font_size", 13)
	cheat_button.pressed.connect(_toggle_cheat)
	center.add_child(cheat_button)

	center.add_child(_label("67 • OHIO • SIGMA • AURA", 11, Color("#8986a6"), HORIZONTAL_ALIGNMENT_CENTER))

	# ПРАВАЯ ЧАСТЬ: УЛУЧШЕНИЯ И ПЕРЕРОЖДЕНИЯ

	var right = VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_stretch_ratio = 1.15
	right.add_theme_constant_override("separation", 8)
	layout.add_child(right)

	right.add_child(_label("АПГРЕЙДЫ", 19, CYAN, HORIZONTAL_ALIGNMENT_CENTER))

	var b1 = _upgrade_button()
	b1.pressed.connect(_buy_click)
	right.add_child(b1)
	upgrade_buttons.append(b1)

	var b2 = _upgrade_button()
	b2.pressed.connect(_buy_passive)
	right.add_child(b2)
	upgrade_buttons.append(b2)

	var b3 = _upgrade_button()
	b3.pressed.connect(_buy_multi)
	right.add_child(b3)
	upgrade_buttons.append(b3)

	right.add_child(_label("ПЕРЕРОЖДЕНИЯ", 16, PINK, HORIZONTAL_ALIGNMENT_CENTER))

	rebirth_button = _upgrade_button()
	rebirth_button.custom_minimum_size.y = 58
	rebirth_button.pressed.connect(_rebirth)
	right.add_child(rebirth_button)

	diamond_button = _upgrade_button()
	diamond_button.custom_minimum_size.y = 58
	diamond_button.pressed.connect(_diamond_rebirth)
	right.add_child(diamond_button)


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
	p.add_theme_constant_override("margin_left", 12)
	p.add_theme_constant_override("margin_right", 12)
	p.add_theme_constant_override("margin_top", 12)
	p.add_theme_constant_override("margin_bottom", 12)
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
	b.custom_minimum_size = Vector2(0, 65)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 13)
	b.add_theme_color_override("font_color", WHITE)
	b.add_theme_color_override("font_disabled_color", Color("#77748b"))
	b.add_theme_stylebox_override("normal", _style(PANEL, 13, 2, Color("#444363")))
	b.add_theme_stylebox_override("hover", _style(Color("#2b2b49"), 13, 2, CYAN))
	b.add_theme_stylebox_override("disabled", _style(Color("#191927"), 13, 1, Color("#34344a")))
	return b


# ОБЩИЙ МНОЖИТЕЛЬ ЗАРАБОТКА

func _income_multiplier() -> float:
	var result = pow(2.0, rebirths)
	result *= pow(1.25, diamond_rebirths)

	if cheat_enabled:
		result *= 1000.0

	return result


# ЭФФЕКТ БРИЛЛИАНТОВОГО ПЕРЕРОЖДЕНИЯ

func _upgrade_bonus() -> float:
	return pow(1.25, diamond_rebirths)


func _click() -> void:
	coins += click_power * multiplier * _income_multiplier()

	if randf() < 0.22:
		meme_label.text = MEMES[randi() % MEMES.size()]

	_refresh()


func _buy_click() -> void:
	if coins < click_cost:
		return

	coins -= click_cost
	level_click += 1
	click_power = 1.0 + level_click * _upgrade_bonus()
	click_cost = int(ceil(click_cost * 1.65))

	meme_label.text = "КЛИК СТАЛ СИЛЬНЕЕ!"
	_refresh()


func _buy_passive() -> void:
	if coins < passive_cost:
		return

	coins -= passive_cost
	level_passive += 1
	passive = level_passive * _upgrade_bonus()
	passive_cost = int(ceil(passive_cost * 1.8))

	meme_label.text = "ПАССИВНЫЙ РИЗЗ!"
	_refresh()


func _buy_multi() -> void:
	if coins < multi_cost:
		return

	coins -= multi_cost
	level_multi += 1
	multiplier = 1.0 + level_multi * 0.5 * _upgrade_bonus()
	multi_cost = int(ceil(multi_cost * 2.2))

	meme_label.text = "МНОЖИТЕЛЬ УСИЛЕН!"
	_refresh()


# ЧИТ

func _toggle_cheat() -> void:
	cheat_enabled = not cheat_enabled

	if cheat_enabled:
		meme_label.text = "ЧИТЕРСКАЯ АУРА ×1000"
	else:
		meme_label.text = "ЧИТ ОТКЛЮЧЁН"

	_refresh()


# ОБЫЧНОЕ ПЕРЕРОЖДЕНИЕ

func _rebirth_cost() -> int:
	return 10000 * int(pow(2.0, rebirths))


func _rebirth() -> void:
	var cost = _rebirth_cost()

	if coins < cost:
		return

	coins = 0.0
	rebirths += 1

	_reset_upgrades()

	meme_label.text = "ПЕРЕРОЖДЕНИЕ! ОБЩИЙ БОНУС ×%s" % str(pow(2.0, rebirths))

	_refresh()
	_save_game()


# БРИЛЛИАНТОВОЕ ПЕРЕРОЖДЕНИЕ

func _diamond_rebirth() -> void:
	if rebirths < 5:
		return

	coins = 0.0
	rebirths -= 5
	diamond_rebirths += 1

	_reset_upgrades()

	meme_label.text = "БРИЛЛИАНТОВАЯ ЭВОЛЮЦИЯ! +25% К УЛУЧШЕНИЯМ"

	_refresh()
	_save_game()


func _reset_upgrades() -> void:
	click_power = 1.0
	passive = 0.0
	multiplier = 1.0

	level_click = 0
	level_passive = 0
	level_multi = 0

	click_cost = 15
	passive_cost = 67
	multi_cost = 250


func _refresh() -> void:
	if not is_instance_valid(coin_label):
		return

	coin_label.text = str(int(coins))

	var income = _income_multiplier()

	stats_label.text = "Клик: %s • Сек/сек: %s\nОбщий бонус: ×%s" % [
		str(click_power * multiplier * income),
		str(passive * multiplier * income),
		str(income)
	]

	upgrade_buttons[0].text = "1. СИЛА КЛИКА\nЦена: %d • Ур. %d" % [click_cost, level_click]
	upgrade_buttons[1].text = "2. ПАССИВНЫЙ ДОХОД\nЦена: %d • Ур. %d" % [passive_cost, level_passive]
	upgrade_buttons[2].text = "3. МНОЖИТЕЛЬ\nЦена: %d • Ур. %d" % [multi_cost, level_multi]

	upgrade_buttons[0].disabled = coins < click_cost
	upgrade_buttons[1].disabled = coins < passive_cost
	upgrade_buttons[2].disabled = coins < multi_cost

	cheat_button.text = "ЧИТ ×1000: ВКЛ" if cheat_enabled else "ЧИТ ×1000: ВЫКЛ"

	var cost = _rebirth_cost()
	rebirth_button.text = "ПЕРЕРОЖДЕНИЕ\nЦена: %d • Всего: %d" % [cost, rebirths]
	rebirth_button.disabled = coins < cost

	diamond_button.text = "💎 БРИЛЛИАНТОВОЕ\nНужно 5 перерождений • Есть: %d" % rebirths
	diamond_button.disabled = rebirths < 5


func _process(delta: float) -> void:
	if passive > 0.0:
		coins += passive * multiplier * _income_multiplier() * delta

	save_timer += delta
	meme_timer += delta

	if save_timer >= 5.0:
		save_timer = 0.0
		_save_game()

	if meme_timer >= 12.0:
		meme_timer = 0.0
		meme_label.text = MEMES[randi() % MEMES.size()]

	_refresh()


# СОХРАНЕНИЕ

func _save_game() -> void:
	var data = {
		"coins": coins,
		"click_power": click_power,
		"passive": passive,
		"multiplier": multiplier,
		"level_click": level_click,
		"level_passive": level_passive,
		"level_multi": level_multi,
		"click_cost": click_cost,
		"passive_cost": passive_cost,
		"multi_cost": multi_cost,
		"rebirths": rebirths,
		"diamond_rebirths": diamond_rebirths,
		"cheat_enabled": cheat_enabled
	}

	var f = FileAccess.open("user://save.json", FileAccess.WRITE)

	if f:
		f.store_string(JSON.stringify(data))


func _load_game() -> void:
	if not FileAccess.file_exists("user://save.json"):
		return

	var f = FileAccess.open("user://save.json", FileAccess.READ)

	if not f:
		return

	var parsed = JSON.parse_string(f.get_as_text())

	if typeof(parsed) != TYPE_DICTIONARY:
		return

	coins = float(parsed.get("coins", 0))
	level_click = int(parsed.get("level_click", 0))
	level_passive = int(parsed.get("level_passive", 0))
	level_multi = int(parsed.get("level_multi", 0))

	click_cost = int(parsed.get("click_cost", 15))
	passive_cost = int(parsed.get("passive_cost", 67))
	multi_cost = int(parsed.get("multi_cost", 250))

	rebirths = int(parsed.get("rebirths", 0))
	diamond_rebirths = int(parsed.get("diamond_rebirths", 0))
	cheat_enabled = bool(parsed.get("cheat_enabled", false))

	click_power = 1.0 + level_click * _upgrade_bonus()
	passive = level_passive * _upgrade_bonus()
	multiplier = 1.0 + level_multi * 0.5 * _upgrade_bonus()
