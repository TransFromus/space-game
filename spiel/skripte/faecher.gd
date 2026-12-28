class_name Faecher
extends RefCounted
## Fächer für Materialien, wie in einem Rucksack oder einer Kiste. In jedes Fach passt ein Stapel.

signal geaendert

## So viel passt auf einen Stapel, dann beginnt ein neues Fach.
const STAPEL := 100

## Jedes Fach ist entweder leer ({}) oder hat eine art und eine anzahl.
var inhalt: Array[Dictionary] = []


func _init(anzahl_faecher: int) -> void:
	groesse_setzen(anzahl_faecher)


## Macht den Platz größer. Kleiner wird er nie, damit nichts verloren geht.
func groesse_setzen(anzahl_faecher: int) -> void:
	while inhalt.size() < anzahl_faecher:
		inhalt.append({})
	geaendert.emit()


func anzahl(art: String) -> int:
	var summe := 0
	for fach in inhalt:
		if not fach.is_empty() and fach.art == art:
			summe += fach.anzahl
	return summe


## Legt etwas hinein und gibt zurück, wie viel nicht mehr gepasst hat.
func hineinlegen(art: String, menge: int) -> int:
	# Erst angefangene Stapel auffüllen, dann leere Fächer benutzen.
	for fach in inhalt:
		if not fach.is_empty() and fach.art == art:
			var dazu := mini(menge, STAPEL - fach.anzahl)
			fach.anzahl += dazu
			menge -= dazu
	for i in inhalt.size():
		if menge > 0 and inhalt[i].is_empty():
			inhalt[i] = {"art": art, "anzahl": mini(menge, STAPEL)}
			menge -= inhalt[i].anzahl
	geaendert.emit()
	return menge


## Nimmt etwas heraus und gibt zurück, wie viel es wirklich war.
func herausnehmen(art: String, menge: int) -> int:
	var offen := menge
	for i in range(inhalt.size() - 1, -1, -1):
		if offen > 0 and not inhalt[i].is_empty() and inhalt[i].art == art:
			var weg := mini(offen, inhalt[i].anzahl)
			inhalt[i].anzahl -= weg
			offen -= weg
			if inhalt[i].anzahl == 0:
				inhalt[i] = {}
	geaendert.emit()
	return menge - offen


## Passt von dieser Art noch mindestens ein Stück hinein?
func hat_platz(art: String) -> bool:
	return inhalt.any(func(fach: Dictionary) -> bool:
		return fach.is_empty() or (fach.art == art and fach.anzahl < STAPEL))


func ist_leer() -> bool:
	return inhalt.all(func(fach: Dictionary) -> bool: return fach.is_empty())


func leeren() -> void:
	for i in inhalt.size():
		inhalt[i] = {}
	geaendert.emit()


func laden(daten: Array) -> void:
	groesse_setzen(daten.size())
	for i in daten.size():
		inhalt[i] = {} if daten[i].is_empty() else {"art": daten[i].art, "anzahl": int(daten[i].anzahl)}
	geaendert.emit()
