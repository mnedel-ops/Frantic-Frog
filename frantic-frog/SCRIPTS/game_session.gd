class_name GameSession
extends RefCounted
## Estado da partida atual. HUD, Pause, Vitoria e Derrota leem daqui.

signal changed

const MAX_LIVES := 3
const INSECTS_PER_LEVEL := 10
const BOSSES_PER_SAVE := 3

var slot := -1
var lives := MAX_LIVES
var insects := 0
var insects_total := INSECTS_PER_LEVEL
var bosses := 0
var bosses_total := BOSSES_PER_SAVE


func new_run() -> void:
	lives = MAX_LIVES
	insects = 0
	changed.emit()


func collect_insect() -> void:
	insects = mini(insects + 1, insects_total)
	changed.emit()


func lose_life() -> void:
	lives = maxi(lives - 1, 0)
	changed.emit()


func is_won() -> bool:
	return insects >= insects_total


func is_lost() -> bool:
	return lives <= 0


func to_dict() -> Dictionary:
	return {
		"insects": insects, "insects_total": insects_total,
		"bosses": bosses, "bosses_total": bosses_total,
	}


func from_dict(d: Dictionary) -> void:
	insects = int(d.get("insects", 0))
	insects_total = int(d.get("insects_total", INSECTS_PER_LEVEL))
	bosses = int(d.get("bosses", 0))
	bosses_total = int(d.get("bosses_total", BOSSES_PER_SAVE))
	changed.emit()
