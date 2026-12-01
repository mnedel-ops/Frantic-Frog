class_name UI
extends RefCounted
## Enum + regras do fluxo dos menus. Unico lugar para mexer quando o fluxo mudar.

enum State {
	START_LOADING,
	MENU,
	SETTINGS,
	ALBUM_ALIADOS,
	ALBUM_INIMIGOS,
	SAVE,
	LOADING,
	HUD,
	PAUSE,
	VITORIA,
	DERROTA,
}

## Transicoes permitidas por botao GO_TO. O botao BACK ignora a tabela (usa o historico).
const FLOW := {
	State.START_LOADING: [State.MENU],
	State.MENU: [State.SETTINGS, State.ALBUM_ALIADOS, State.ALBUM_INIMIGOS, State.SAVE],
	State.SETTINGS: [State.MENU],
	State.ALBUM_ALIADOS: [State.MENU],
	State.ALBUM_INIMIGOS: [State.MENU],
	State.SAVE: [State.LOADING, State.MENU],
	State.LOADING: [State.HUD],
	State.HUD: [State.PAUSE, State.VITORIA, State.DERROTA],
	State.PAUSE: [State.HUD, State.SETTINGS, State.LOADING, State.MENU],
	State.VITORIA: [State.LOADING, State.MENU],
	State.DERROTA: [State.LOADING, State.MENU],
}

## Estados desenhados por cima de outro: o "base" continua visivel por baixo.
const BASE_OF := {
	State.PAUSE: State.HUD,
	State.VITORIA: State.HUD,
	State.DERROTA: State.HUD,
}

## Entrar nesses estados zera o historico do Voltar.
const ROOTS: Array[State] = [State.MENU, State.HUD]
## Nunca viram destino do Voltar.
const TRANSIENT: Array[State] = [State.START_LOADING, State.LOADING]


static func can_go(from: State, to: State) -> bool:
	return to in FLOW.get(from, [])


## Telas que precisam estar visiveis quando `s` e o estado atual.
static func visible_set(s: State) -> Array[State]:
	var out: Array[State] = []
	if BASE_OF.has(s):
		out.append(BASE_OF[s])
	out.append(s)
	return out
