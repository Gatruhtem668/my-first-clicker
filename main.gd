
extends Control

# TOKEN GARDEN — Pastel Edition

const BG := Color("#f7eff8")
const PANEL := Color("#fffaff")
const PANEL_ALT := Color("#eee3f4")
const INK := Color("#554b66")
const MUTED := Color("#94869f")
const PINK := Color("#e8a9c8")
const LILAC := Color("#c7b5e8")
const MINT := Color("#b5dfd0")
const PEACH := Color("#f2c6ad")

var tokens: float = 0.0

var click_power: float = 1.0
var passive: float = 0.0
var upgrade_multiplier: float = 1.0

var level_click: int = 0
var level_passive: int = 0
var level_multi: int = 0

var click_cost: float = 15.0
var passive_cost: float = 67.0
var multi_cost: float = 250.0

var rebirths: int = 0
var diamond_rebirths: int = 0

# Серия кликов
var streak_clicks: int = 0
var streak_bonus_clicks: int = 0
var streak_timer: float = 0.0

# Временный чит
var cheat_time: float = 0.0
var cheat_cooldown: float = 0.0
var cheat_active: bool = false

# Настройки звука
var music_enabled: bool = true
var click_sound_enabled: bool = true
var music_volume: float = 0.35
var click_volume: float = 0.65

var save_timer: float = 0.0

var music_player: AudioStreamPlayer
var click_player: AudioStreamPlayer

var token_label: Label
var stats_label: Label
var streak_label: Label
var streak_bar: ProgressBar
var click_button: Button
var cheat_button: Button
var rebirth_button: Button
var diamond_button: Button
var multiplier_label: Label
var status_label: Label

var settings_window: Window
var reset_dialog: ConfirmationDialog
var exit_dialog: ConfirmationDialog

var music_check: CheckButton
var click_check: CheckButton
var music_slider: HSlider
var click_slider: HSlider

var upgrade_buttons: Array[Button] = []

const MESSAGES := [
	"Небольшой шаг — большой результат",
	"Токены сами себя не соберут",
	"Экономика в цвете лаванды",
	"Каждый клик имеет значение",
	"Пассивный доход работает за тебя",
	"Пора улучшить свою стратегию",
	"Мягкие цвета, серьёзные цифры"
]


func _ready() -> void:
	randomize()
	_build_ui()
	_build_audio()
	_load_game()
	_refresh()


# --------------------------------------------------
# ИНТЕРФЕЙС
# --------------------------------------------------

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	margin.add_child(root)

	# Верхняя панель

	var header := HBoxContainer.new()
	root.add_child(header)

	var heading := _label(
		"TOKEN GARDEN",
		25,
		INK,
		HORIZONTAL_ALIGNMENT_LEFT
	)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(heading)

	var settings_button := _button(
		"⚙ НАСТРОЙКИ",
		LILAC,
		145,
		42
	)
	settings_button.pressed.connect(_open_settings)
	header.add_child(settings_button)

	# Основная область

	var layout := HBoxContainer.new()
	layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_theme_constant_override("separation", 12)
	root.add_child(layout)

	# Левая панель

	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 1.0
	left.add_theme_constant_override("separation", 9)
	layout.add_child(left)

	var wallet := _panel()
	wallet.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(wallet)

	var wallet_box := VBoxContainer.new()
	wallet_box.alignment = BoxContainer.ALIGNMENT_CENTER
	wallet_box.add_theme_constant_override("separation", 12)
	wallet.add_child(wallet_box)

	wallet_box.add_child(_label(
		"ТВОИ ТОКЕНЫ",
		16,
		MUTED,
		HORIZONTAL_ALIGNMENT_CENTER
	))

	token_label = _label(
		"0.00",
		39,
		INK,
		HORIZONTAL_ALIGNMENT_CENTER
	)
	wallet_box.add_child(token_label)

	stats_label = _label(
		"",
		13,
		MUTED,
		HORIZONTAL_ALIGNMENT_CENTER
	)
	wallet_box.add_child(stats_label)

	status_label = _label(
		"Добро пожаловать!",
		13,
		INK,
		HORIZONTAL_ALIGNMENT_CENTER
	)
	wallet_box.add_child(status_label)

	# Серия кликов

	var streak_panel := _panel()
	left.add_child(streak_panel)

	var streak_box := VBoxContainer.new()
	streak_box.add_theme_constant_override("separation", 6)
	streak_panel.add_child(streak_box)

	streak_label = _label(
		"СЕРИЯ: 0 / 10",
		14,
		INK,
		HORIZONTAL_ALIGNMENT_CENTER
	)
	streak_box.add_child(streak_label)

	streak_bar = ProgressBar.new()
	streak_bar.custom_minimum_size.y = 17
	streak_bar.max_value = 10
	streak_bar.show_percentage = false

	streak_bar.add_theme_stylebox_override(
		"background",
		_style(PANEL_ALT, 8, 0, PANEL_ALT)
	)

	streak_bar.add_theme_stylebox_override(
		"fill",
		_style(MINT, 8, 0, MINT)
	)

	streak_box.add_child(streak_bar)

	# Центральная панель

	var center := VBoxContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_stretch_ratio = 1.15
	center.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_theme_constant_override("separation", 12)
	layout.add_child(center)

	click_button = Button.new()
	click_button.custom_minimum_size = Vector2(0, 190)
	click_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	click_button.text = "СОБРАТЬ\nТОКЕНЫ"

	click_button.add_theme_font_size_override("font_size", 29)
	click_button.add_theme_color_override("font_color", INK)

	click_button.add_theme_stylebox_override(
		"normal",
		_style(PINK, 25, 2, Color("#d28eb1"))
	)

	click_button.add_theme_stylebox_override(
		"hover",
		_style(Color("#f0bdd5"), 25, 2, Color("#d28eb1"))
	)

	click_button.add_theme_stylebox_override(
		"pressed",
		_style(Color("#d994b8"), 25, 2, Color("#c47ca3"))
	)

	click_button.pressed.connect(_click)
	center.add_child(click_button)

	cheat_button = _button(
		"УСКОРЕНИЕ ×100",
		PEACH,
		190,
		42
	)
	cheat_button.pressed.connect(_activate_cheat)
	center.add_child(cheat_button)

	center.add_child(_label(
		"10 секунд действия • 30 секунд перезарядки",
		11,
		MUTED,
		HORIZONTAL_ALIGNMENT_CENTER
	))

	# Правая панель

	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_stretch_ratio = 1.25
	right.add_theme_constant_override("separation", 7)
	layout.add_child(right)

	right.add_child(_label(
		"УЛУЧШЕНИЯ",
		18,
		INK,
		HORIZONTAL_ALIGNMENT_CENTER
	))

	var b1 := _upgrade_button()
	b1.pressed.connect(_buy_click)
	right.add_child(b1)
	upgrade_buttons.append(b1)

	var b2 := _upgrade_button()
	b2.pressed.connect(_buy_passive)
	right.add_child(b2)
	upgrade_buttons.append(b2)

	var b3 := _upgrade_button()
	b3.pressed.connect(_buy_multi)
	right.add_child(b3)
	upgrade_buttons.append(b3)

	right.add_child(_label(
		"ПЕРЕРОЖДЕНИЯ",
		15,
		INK,
		HORIZONTAL_ALIGNMENT_CENTER
	))

	rebirth_button = _upgrade_button()
	rebirth_button.custom_minimum_size.y = 52
	rebirth_button.pressed.connect(_rebirth)
	right.add_child(rebirth_button)

	diamond_button = _upgrade_button()
	diamond_button.custom_minimum_size.y = 52
	diamond_button.pressed.connect(_diamond_rebirth)
	right.add_child(diamond_button)

	# Источники множителей

	var mult_panel := _panel()
	right.add_child(mult_panel)

	var mult_box := VBoxContainer.new()
	mult_box.add_theme_constant_override("separation", 4)
	mult_panel.add_child(mult_box)

	mult_box.add_child(_label(
		"ИСТОЧНИКИ МНОЖИТЕЛЯ",
		12,
		MUTED,
		HORIZONTAL_ALIGNMENT_CENTER
	))

	multiplier_label = _label(
		"",
		12,
		INK,
		HORIZONTAL_ALIGNMENT_LEFT
	)
	mult_box.add_child(multiplier_label)

	_build_settings()


func _label(
	t: String,
	size: int,
	color: Color,
	align: HorizontalAlignment
) -> Label:
	var l := Label.new()
	l.text = t
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _panel() -> PanelContainer:
	var p := PanelContainer.new()

	p.add_theme_stylebox_override(
		"panel",
		_style(PANEL, 18, 2, Color("#e3d6e9"))
	)

	p.add_theme_constant_override("margin_left", 12)
	p.add_theme_constant_override("margin_right", 12)
	p.add_theme_constant_override("margin_top", 10)
	p.add_theme_constant_override("margin_bottom", 10)

	return p


func _style(
	color: Color,
	radius: int,
	border: int,
	border_color: Color
) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()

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


func _button(
	t: String,
	color: Color,
	min_width: float,
	min_height: float
) -> Button:
	var b := Button.new()

	b.text = t
	b.custom_minimum_size = Vector2(min_width, min_height)

	b.add_theme_font_size_override("font_size", 13)
	b.add_theme_color_override("font_color", INK)

	b.add_theme_stylebox_override(
		"normal",
		_style(color, 13, 1, color.darkened(0.12))
	)

	b.add_theme_stylebox_override(
		"hover",
		_style(color.lightened(0.08), 13, 1, color.darkened(0.12))
	)

	b.add_theme_stylebox_override(
		"pressed",
		_style(color.darkened(0.08), 13, 1, color.darkened(0.16))
	)

	return b


func _upgrade_button() -> Button:
	var b := Button.new()

	b.custom_minimum_size = Vector2(0, 58)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	b.add_theme_font_size_override("font_size", 12)
	b.add_theme_color_override("font_color", INK)
	b.add_theme_color_override("font_disabled_color", MUTED)

	b.add_theme_stylebox_override(
		"normal",
		_style(PANEL_ALT, 12, 1, Color("#ded0e8"))
	)

	b.add_theme_stylebox_override(
		"hover",
		_style(Color("#e5d8f0"), 12, 1, LILAC)
	)

	b.add_theme_stylebox_override(
		"disabled",
		_style(Color("#f0eaf2"), 12, 1, Color("#e6dce9"))
	)

	return b


# --------------------------------------------------
# НАСТРОЙКИ
# --------------------------------------------------

func _build_settings() -> void:
	settings_window = Window.new()
	settings_window.title = "Настройки"
	settings_window.size = Vector2i(430, 390)
	settings_window.transient = true
	settings_window.exclusive = true
	settings_window.close_requested.connect(
		_close_settings
	)
	add_child(settings_window)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	box.add_theme_constant_override("margin_left", 18)
	box.add_theme_constant_override("margin_right", 18)
	box.add_theme_constant_override("margin_top", 18)
	box.add_theme_constant_override("margin_bottom", 18)
	settings_window.add_child(box)

	box.add_child(_label(
		"НАСТРОЙКИ ЗВУКА",
		18,
		INK,
		HORIZONTAL_ALIGNMENT_CENTER
	))

	music_check = CheckButton.new()
	music_check.text = "Фоновая музыка"
	music_check.button_pressed = music_enabled
	music_check.toggled.connect(_on_music_toggled)
	box.add_child(music_check)

	box.add_child(_label(
		"Громкость музыки",
		12,
		MUTED,
		HORIZONTAL_ALIGNMENT_LEFT
	))

	music_slider = HSlider.new()
	music_slider.min_value = 0
	music_slider.max_value = 1
	music_slider.step = 0.05
	music_slider.value = music_volume
	music_slider.value_changed.connect(_on_music_volume_changed)
	box.add_child(music_slider)

	click_check = CheckButton.new()
	click_check.text = "Звук нажатия"
	click_check.button_pressed = click_sound_enabled
	click_check.toggled.connect(_on_click_toggled)
	box.add_child(click_check)

	box.add_child(_label(
		"Громкость клика",
		12,
		MUTED,
		HORIZONTAL_ALIGNMENT_LEFT
	))

	click_slider = HSlider.new()
	click_slider.min_value = 0
	click_slider.max_value = 1
	click_slider.step = 0.05
	click_slider.value = click_volume
	click_slider.value_changed.connect(_on_click_volume_changed)
	box.add_child(click_slider)

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	box.add_child(actions)

	var reset_button := _button(
		"СБРОСИТЬ ПРОГРЕСС",
		PEACH,
		185,
		42
	)
	reset_button.pressed.connect(_ask_reset)
	actions.add_child(reset_button)

	var exit_button := _button(
		"ВЫЙТИ",
		LILAC,
		100,
		42
	)
	exit_button.pressed.connect(_ask_exit)
	actions.add_child(exit_button)

	reset_dialog = ConfirmationDialog.new()
	reset_dialog.title = "Сброс прогресса"
	reset_dialog.dialog_text = "Точно сбросить весь прогресс? Это действие нельзя отменить."
	reset_dialog.confirmed.connect(_reset_progress)
	add_child(reset_dialog)

	exit_dialog = ConfirmationDialog.new()
	exit_dialog.title = "Выход"
	exit_dialog.dialog_text = "Точно закрыть игру?"
	exit_dialog.confirmed.connect(_exit_game)
	add_child(exit_dialog)


func _open_settings() -> void:
	settings_window.popup_centered()


func _close_settings() -> void:
	settings_window.hide()


func _ask_reset() -> void:
	reset_dialog.popup_centered()


func _ask_exit() -> void:
	exit_dialog.popup_centered()


func _on_music_toggled(value: bool) -> void:
	music_enabled = value
	_apply_audio()
	_save_game()


func _on_click_toggled(value: bool) -> void:
	click_sound_enabled = value
	_save_game()


func _on_music_volume_changed(value: float) -> void:
	music_volume = value
	_apply_audio()
	_save_game()


func _on_click_volume_changed(value: float) -> void:
	click_volume = value
	_apply_audio()
	_save_game()


func _exit_game() -> void:
	_save_game()
	get_tree().quit()


# --------------------------------------------------
# МНОЖИТЕЛИ
# --------------------------------------------------

func _diamond_bonus() -> float:
	return pow(1.25, diamond_rebirths)


func _rebirth_multiplier() -> float:
	return pow(2.0, rebirths)


func _total_multiplier() -> float:
	var result := _rebirth_multiplier()
	result *= _diamond_bonus()
	result *= upgrade_multiplier
	result *= pow(1.02, streak_bonus_clicks)

	if cheat_active:
		result *= 100.0

	return result


# --------------------------------------------------
# КЛИКИ И СЕРИЯ
# --------------------------------------------------

func _click() -> void:
	var now := Time.get_ticks_msec() / 1000.0

	if streak_timer > 0.0 and now - streak_timer <= 1.0:
		streak_clicks += 1
	else:
		streak_clicks = 1
		streak_bonus_clicks = 0

	# После первых 10 кликов каждый следующий
	# добавляет ещё 2% к множителю.
	if streak_clicks > 10:
		streak_bonus_clicks += 1

	streak_timer = now

	var gain := click_power
	gain *= upgrade_multiplier
	gain *= _rebirth_multiplier()
	gain *= _diamond_bonus()
	gain *= pow(1.02, streak_bonus_clicks)

	if cheat_active:
		gain *= 100.0

	tokens += gain

	_play_click()

	if randf() < 0.18:
		status_label.text = MESSAGES[randi() % MESSAGES.size()]

	_refresh()


# --------------------------------------------------
# УЛУЧШЕНИЯ
# --------------------------------------------------

func _buy_click() -> void:
	if tokens < click_cost:
		return

	tokens -= click_cost
	level_click += 1

	click_power = 1.0 + level_click * _diamond_bonus()
	click_cost = ceil(click_cost * 1.16)

	status_label.text = "Сила нажатия улучшена"
	_refresh()


func _buy_passive() -> void:
	if tokens < passive_cost:
		return

	tokens -= passive_cost
	level_passive += 1

	passive = level_passive * _diamond_bonus()
	passive_cost = ceil(passive_cost * 1.18)

	status_label.text = "Пассивный доход улучшен"
	_refresh()


func _buy_multi() -> void:
	if tokens < multi_cost:
		return

	tokens -= multi_cost
	level_multi += 1

	upgrade_multiplier = 1.0 + level_multi * 0.5 * _diamond_bonus()
	multi_cost = ceil(multi_cost * 1.20)

	status_label.text = "Общий множитель улучшен"
	_refresh()


# --------------------------------------------------
# ВРЕМЕННЫЙ ЧИТ
# --------------------------------------------------

func _activate_cheat() -> void:
	if cheat_active:
		return

	if cheat_cooldown > 0.0:
		return

	cheat_active = true
	cheat_time = 10.0

	status_label.text = "Ускорение ×100 активно!"
	_refresh()


# --------------------------------------------------
# ПЕРЕРОЖДЕНИЯ
# --------------------------------------------------

func _rebirth_cost() -> float:
	return 10000.0 * pow(1.25, rebirths)


func _rebirth() -> void:
	var cost := _rebirth_cost()

	if tokens < cost:
		return

	tokens = 0.0
	rebirths += 1

	_reset_upgrades()

	status_label.text = "Перерождение: постоянный бонус ×2"

	_refresh()
	_save_game()


func _diamond_rebirth() -> void:
	if rebirths < 5:
		return

	tokens = 0.0
	rebirths -= 5
	diamond_rebirths += 1

	_reset_upgrades()

	status_label.text = "Кристальное перерождение!"

	_refresh()
	_save_game()


func _reset_upgrades() -> void:
	click_power = 1.0
	passive = 0.0
	upgrade_multiplier = 1.0

	level_click = 0
	level_passive = 0
	level_multi = 0

	click_cost = 15.0
	passive_cost = 67.0
	multi_cost = 250.0


# --------------------------------------------------
# ОБНОВЛЕНИЕ ИНТЕРФЕЙСА
# --------------------------------------------------

func _refresh() -> void:
	if not is_instance_valid(token_label):
		return

	token_label.text = "%.2f" % tokens

	var income_mult := _rebirth_multiplier()
	income_mult *= _diamond_bonus()
	income_mult *= upgrade_multiplier

	stats_label.text = "За клик: %.2f\nВ секунду: %.2f" % [
		click_power * income_mult,
		passive * income_mult
	]

	var progress: int = mini(streak_clicks, 10)
	streak_bar.value = progress

	var streak_text := "СЕРИЯ: %d / 10" % progress

	if streak_bonus_clicks > 0:
		streak_text += "  •  БОНУС ×%.2f" % pow(1.02, streak_bonus_clicks)

	streak_label.text = streak_text

	upgrade_buttons[0].text = "СИЛА НАЖАТИЯ\nЦена: %.2f • Уровень %d" % [
		click_cost,
		level_click
	]

	upgrade_buttons[1].text = "ПАССИВНЫЙ ДОХОД\nЦена: %.2f • Уровень %d" % [
		passive_cost,
		level_passive
	]

	upgrade_buttons[2].text = "УСИЛИТЬ ДОХОД\nЦена: %.2f • Уровень %d" % [
		multi_cost,
		level_multi
	]

	upgrade_buttons[0].disabled = tokens < click_cost
	upgrade_buttons[1].disabled = tokens < passive_cost
	upgrade_buttons[2].disabled = tokens < multi_cost

	# Перерождения

	var cost := _rebirth_cost()

	rebirth_button.text = "ПЕРЕРОЖДЕНИЕ ×2\nЦена: %.2f • Всего: %d" % [
		cost,
		rebirths
	]

	rebirth_button.disabled = tokens < cost

	diamond_button.text = "КРИСТАЛЬНОЕ ПЕРЕРОЖДЕНИЕ\nТребуется 5 обычных • Есть %d" % rebirths
	diamond_button.disabled = rebirths < 5

	# Чит

	if cheat_active:
		cheat_button.text = "×100 • %.1f сек" % cheat_time
		cheat_button.disabled = true

	elif cheat_cooldown > 0.0:
		cheat_button.text = "ПЕРЕЗАРЯДКА • %.1f сек" % cheat_cooldown
		cheat_button.disabled = true

	else:
		cheat_button.text = "УСКОРЕНИЕ ×100 • 10 сек"
		cheat_button.disabled = false

	# Подробные источники множителей

	multiplier_label.text = "Перерождения: ×%.2f\nКристаллы: ×%.2f\nУлучшения: ×%.2f\nСерия: ×%.2f\nЧит: ×%.2f\nИТОГО: ×%.2f" % [
		_rebirth_multiplier(),
		_diamond_bonus(),
		upgrade_multiplier,
		pow(1.02, streak_bonus_clicks),
		100.0 if cheat_active else 1.0,
		_total_multiplier()
	]


# --------------------------------------------------
# ИГРОВОЙ ЦИКЛ
# --------------------------------------------------

func _process(delta: float) -> void:
	# Пассивный доход

	if passive > 0.0:
		tokens += passive * _total_multiplier() * delta

	# Сброс серии через секунду без клика

	if streak_timer > 0.0:
		var now := Time.get_ticks_msec() / 1000.0

		if now - streak_timer > 1.0:
			streak_clicks = 0
			streak_bonus_clicks = 0
			streak_timer = 0.0

	# Время действия чита

	if cheat_active:
		cheat_time -= delta

		if cheat_time <= 0.0:
			cheat_active = false
			cheat_time = 0.0
			cheat_cooldown = 30.0
			status_label.text = "Ускорение завершено"

	# Перезарядка

	elif cheat_cooldown > 0.0:
		cheat_cooldown = max(0.0, cheat_cooldown - delta)

	# Автосохранение

	save_timer += delta

	if save_timer >= 5.0:
		save_timer = 0.0
		_save_game()

	_refresh()


# --------------------------------------------------
# ПРОЦЕДУРНЫЙ ЗВУК
# --------------------------------------------------

func _make_wav(
	frequency: float,
	duration: float,
	volume: float,
	melody: bool
) -> AudioStreamWAV:

	var rate := 22050
	var count := int(rate * duration)

	var bytes := PackedByteArray()
	bytes.resize(count * 2)

	var notes := [
		261.63,
		329.63,
		392.0,
		329.63,
		293.66,
		349.23,
		440.0,
		349.23
	]

	for i in range(count):
		var t := float(i) / rate
		var freq := frequency

		if melody:
			freq = notes[int(t / 0.5) % notes.size()]

		var envelope := 1.0

		if melody:
			envelope = 0.65 + 0.12 * sin(t * PI * 4.0)
		else:
			envelope = max(0.0, 1.0 - t / duration)

		var sample := int(
			clamp(
				sin(TAU * freq * t) * volume * envelope,
				-1.0,
				1.0
			) * 32767.0
		)

		bytes.encode_s16(i * 2, sample)

	var wav := AudioStreamWAV.new()

	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = bytes

	if melody:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = count

	return wav


func _build_audio() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.stream = _make_wav(330.0, 4.0, 0.12, true)
	add_child(music_player)

	click_player = AudioStreamPlayer.new()
	click_player.stream = _make_wav(720.0, 0.08, 0.45, false)
	add_child(click_player)

	_apply_audio()


func _apply_audio() -> void:
	if not is_instance_valid(music_player):
		return

	music_player.volume_db = linear_to_db(
		max(music_volume, 0.001)
	)

	click_player.volume_db = linear_to_db(
		max(click_volume, 0.001)
	)

	if music_enabled:
		if not music_player.playing:
			music_player.play()
	else:
		music_player.stop()


func _play_click() -> void:
	if not click_sound_enabled:
		return

	click_player.stop()
	click_player.play()


# --------------------------------------------------
# СБРОС ПРОГРЕССА
# --------------------------------------------------

func _reset_progress() -> void:
	tokens = 0.0

	rebirths = 0
	diamond_rebirths = 0

	streak_clicks = 0
	streak_bonus_clicks = 0
	streak_timer = 0.0

	cheat_active = false
	cheat_time = 0.0
	cheat_cooldown = 0.0

	_reset_upgrades()

	status_label.text = "Прогресс сброшен"

	_save_game()
	_refresh()


# --------------------------------------------------
# СОХРАНЕНИЕ
# --------------------------------------------------

func _save_game() -> void:
	var data := {
		"tokens": tokens,
		"click_power": click_power,
		"passive": passive,
		"upgrade_multiplier": upgrade_multiplier,

		"level_click": level_click,
		"level_passive": level_passive,
		"level_multi": level_multi,

		"click_cost": click_cost,
		"passive_cost": passive_cost,
		"multi_cost": multi_cost,

		"rebirths": rebirths,
		"diamond_rebirths": diamond_rebirths,

		"music_enabled": music_enabled,
		"click_sound_enabled": click_sound_enabled,
		"music_volume": music_volume,
		"click_volume": click_volume
	}

	var f := FileAccess.open(
		"user://save.json",
		FileAccess.WRITE
	)

	if f:
		f.store_string(JSON.stringify(data))


func _load_game() -> void:
	if not FileAccess.file_exists("user://save.json"):
		return

	var f := FileAccess.open(
		"user://save.json",
		FileAccess.READ
	)

	if not f:
		return

	var parsed = JSON.parse_string(f.get_as_text())

	if typeof(parsed) != TYPE_DICTIONARY:
		return

	# Поддержка старого сохранения с мемкоинами

	tokens = float(parsed.get(
		"tokens",
		parsed.get("coins", 0.0)
	))

	level_click = int(parsed.get("level_click", 0))
	level_passive = int(parsed.get("level_passive", 0))
	level_multi = int(parsed.get("level_multi", 0))

	click_cost = float(parsed.get("click_cost", 15.0))
	passive_cost = float(parsed.get("passive_cost", 67.0))
	multi_cost = float(parsed.get("multi_cost", 250.0))

	rebirths = int(parsed.get("rebirths", 0))
	diamond_rebirths = int(parsed.get("diamond_rebirths", 0))

	music_enabled = bool(parsed.get("music_enabled", true))
	click_sound_enabled = bool(parsed.get("click_sound_enabled", true))

	music_volume = float(parsed.get("music_volume", 0.35))
	click_volume = float(parsed.get("click_volume", 0.65))

	click_power = 1.0 + level_click * _diamond_bonus()
	passive = level_passive * _diamond_bonus()

	upgrade_multiplier = float(
		parsed.get(
			"upgrade_multiplier",
			1.0 + level_multi * 0.5 * _diamond_bonus()
		)
	)
