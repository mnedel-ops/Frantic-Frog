# Backend da UI — guia rápido

## Fluxo (UI.FLOW em SCRIPTS/ui.gd)
START_LOADING → MENU → {SETTINGS, ALBUM_ALIADOS, ALBUM_INIMIGOS, SAVE}
SAVE → LOADING → HUD → {PAUSE, VITORIA, DERROTA}
PAUSE → {HUD, SETTINGS, LOADING, MENU}; VITORIA/DERROTA → {LOADING, MENU}
PAUSE, VITORIA e DERROTA são overlays: o HUD fica por baixo (UI.BASE_OF).
Voltar usa o histórico (ignora FLOW). Esc / botão Voltar do Android: HUD→Pause, demais→Voltar.

## Peças
- main.gd (StateManager): raiz Control. Filhos `Screen` viram telas. `change_state()`, `back()`, sinal `state_changed`.
- Screen (screen.gd): base. Defina `state` em `_init`; use `_setup/_on_enter/_on_leave/_on_action`. Não sobrescreva `_ready`.
- UIButton (ui_button.tscn): Button + TextureRect `Icon` + Label `Text`. Exports: label_text, icon_texture, icon_ratio, font_size, tint, action (NONE/GO_TO/BACK/CUSTOM), target, action_id.
- SwipeCarousel + PageDots: álbum por arrasto. Cards = filhos Control; chame `refresh()` ao mudar.
- AlbumEntry (.tres em ALBUM/): nome, texto, retrato (AtlasTexture), cor, locked.
- GameSession / SaveManager / SettingsStore: partida, 3 slots JSON em user://, opções de áudio (buses "SFX" e "Music").
- VirtualStick: joystick de toque sem Containers.

## Theme (ui_theme.tres) — todo o visual
Button → botao.png (tint por botão via `tint`) · CardFrame → Carta.png · CardPlate → CartaTexto.png ·
SlotButton → CaixaSalvamento.png + ícones `content` (SaveNeutro) e `selected` (SaveSelecionado) ·
Board → pausePainel.png · ProgressBar · PageDots (cores/raio) · LabelTitle/CardName/CardText.

## Teste
godot --headless --path . --script res://tests/test_flow.gd
