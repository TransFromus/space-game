extends Node
## Hilfen für schnelleres Testen: Material ist unendlich, und F10 füllt den Rucksack. Sitzt man im Cockpit,
## baut F10 stattdessen alle fehlenden Schiffsteile ein, dann kann man sofort starten.
## Nur in der Entwicklerversion, vor dem Release entfernen. Wie das geht, steht im Vault in space-game-entwickler.md.

const TASTE := KEY_F10
const MENGE := 50

@onready var spieler: Spieler = $"../Spieler"
@onready var reparatur: Reparatur = $"../Reparatur"


func _ready() -> void:
	var an := OS.has_feature("editor") or OS.has_feature("entwickler")
	set_process_unhandled_key_input(an)
	spieler.inventar.unendlich = an


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.pressed or event.echo or event.physical_keycode != TASTE or spieler.tot:
		return
	if spieler.sitz is Cockpit:
		reparatur.zustand.fill("eingebaut")
		reparatur.geaendert.emit()
		spieler.anzeige.melden("Zum Testen: Alle Schiffsteile sind eingebaut")
	else:
		for art: String in Planeten.rohstoffe() + Rohstoffe.ERZEUGNISSE.keys():
			spieler.inventar.hinzufuegen(art, MENGE)
