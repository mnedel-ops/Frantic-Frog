extends SceneTree
## Smoke test do fluxo. Rodar: godot --headless --path . --script res://tests/test_flow.gd

var m: StateManager
var fails := 0

func _initialize() -> void:
    m = load("res://main.tscn").instantiate()
    root.add_child(m)
    _run()

func wait(t := 0.5) -> void:
    await create_timer(t).timeout

func expect(cond: bool, msg: String) -> void:
    print(("PASS  " if cond else "FAIL  ") + msg)
    if not cond: fails += 1

func st() -> String:
    return UI.State.keys()[m.state]

func press(path: String) -> void:
    (m.get_node(path) as BaseButton).pressed.emit()
    await wait(0.5)

func vis(n: String) -> bool:
    return (m.get_node(n) as Control).visible

func _run() -> void:
    await wait(0.2)
    expect(st() == "START_LOADING" and vis("StartLoading"), "inicia em START_LOADING")
    var ev := InputEventMouseButton.new()
    ev.button_index = MOUSE_BUTTON_LEFT
    ev.pressed = true
    m.get_node("StartLoading")._gui_input(ev)
    await wait(0.3)
    expect(st() == "START_LOADING", "toque antes da barra encher e ignorado")
    await wait(2.2)
    m.get_node("StartLoading")._gui_input(ev)
    await wait(0.5)
    expect(st() == "MENU" and vis("Menu") and not vis("StartLoading"), "toque -> MENU")

    await press("Menu/Ajustes")
    expect(st() == "SETTINGS" and not vis("Menu"), "MENU -> SETTINGS")
    var sfx := m.get_node("Settings/SfxToggle") as BaseButton
    sfx.button_pressed = false
    expect(SettingsStore.sfx_on == false, "toggle audio persiste no SettingsStore")
    sfx.button_pressed = true
    await press("Settings/Voltar")
    expect(st() == "MENU", "SETTINGS -Voltar-> MENU")

    await press("Menu/Aliados")
    expect(st() == "ALBUM_ALIADOS", "MENU -> ALBUM_ALIADOS")
    var car := m.get_node("AlbumAliados/Carousel") as SwipeCarousel
    expect(car.card_count() == 12, "carrossel tem 12 cards (%d)" % car.card_count())
    var down := InputEventMouseButton.new()
    down.button_index = MOUSE_BUTTON_LEFT
    down.pressed = true
    down.position = Vector2(500, 200)
    car._gui_input(down)
    for i in 6:
        var mv := InputEventMouseMotion.new()
        mv.position = Vector2(500 - 50 * (i + 1), 200)
        mv.relative = Vector2(-50, 0)
        car._gui_input(mv)
        await wait(0.016)
    var up := InputEventMouseButton.new()
    up.button_index = MOUSE_BUTTON_LEFT
    up.pressed = false
    car._gui_input(up)
    await wait(0.6)
    expect(car.page >= 1, "arrastar para o lado muda a pagina (page=%d)" % car.page)
    var dots := m.get_node("AlbumAliados/Dots") as PageDots
    expect(dots.current == car.page, "dots acompanham pagina")
    await press("AlbumAliados/Menu")
    expect(st() == "MENU", "ALBUM -> MENU")
    await press("Menu/Adversarios")
    expect(st() == "ALBUM_INIMIGOS", "MENU -> ALBUM_INIMIGOS")
    await press("AlbumInimigos/Voltar")
    expect(st() == "MENU", "Voltar volta ao MENU")

    await press("Menu/Jogar")
    expect(st() == "SAVE", "MENU -> SAVE")
    SaveManager.delete_slot(0)
    await press("Save/Slot0")
    expect(st() == "LOADING", "slot -> LOADING")
    await wait(2.5)
    expect(st() == "HUD" and vis("HUD"), "LOADING -> HUD (barra terminou)")
    expect(m.session.slot == 0 and m.session.lives == 3, "sessao criada")
    for i in 10:
        m.session.collect_insect()
    await wait(0.6)
    expect(st() == "VITORIA" and vis("HUD") and vis("Vitoria"), "10 insetos -> VITORIA sobre HUD")
    await press("Vitoria/Again")
    await wait(2.5)
    expect(st() == "HUD" and m.session.insects == 0, "Continuar -> LOADING -> HUD, partida zerada")
    await press("HUD/Gear")
    expect(st() == "PAUSE" and vis("HUD") and vis("Pause"), "gear -> PAUSE sobre HUD")
    await press("Pause/Configuracoes")
    expect(st() == "SETTINGS" and not vis("HUD"), "PAUSE -> SETTINGS")
    await press("Settings/Voltar")
    expect(st() == "PAUSE" and vis("HUD"), "SETTINGS -Voltar-> PAUSE com HUD por baixo")
    await press("Pause/Continuar")
    expect(st() == "HUD" and not vis("Pause"), "Continuar -> HUD")
    m.session.lose_life(); m.session.lose_life(); m.session.lose_life()
    await wait(0.6)
    expect(st() == "DERROTA", "0 vidas -> DERROTA")
    await press("Derrota/Menu")
    expect(st() == "MENU" and not vis("HUD") and not vis("Derrota"), "DERROTA -> MENU")
    m.change_state(UI.State.HUD)
    await wait(0.4)
    expect(st() == "MENU", "transicao invalida MENU -> HUD barrada")
    expect(not SaveManager.is_empty(0), "save do slot 0 gravado")
    SaveManager.delete_slot(0)
    print("FALHAS: %d" % fails)
    quit(1 if fails > 0 else 0)
