extends Node
## Hilfen für schnelleres Testen: Material ist unendlich, und F10 füllt den Rucksack.
## Nur in der Entwicklerversion, vor dem Release entfernen. Wie das geht, steht im Vault in space-game-entwickler.md.

const TASTE := KEY_F10
const MENGE := 50

@onready var spieler: Spieler = $"../Spieler"


func _ready() -> void:
	var an := OS.has_feature("editor") or OS.has_feature("entwickler")
	set_process_unhandled_key_input(an)
	spieler.inventar.unendlich = an


func _unhandled_key_input(event: InputEvent) -> void:
	if event.pressed and not event.echo and event.physical_keycode == TASTE and not spieler.tot:
		for art: String in Planeten.rohstoffe() + Rohstoffe.ERZEUGNISSE.keys():
			spieler.inventar.hinzufuegen(art, MENGE)
