extends Control
## Werkzeug für Entwickler: rendert alle Vorschaubilder neu. Im Editor diese Szene öffnen und F6 drücken.
## Danach liegen die Bilder in assets/ui/vorschau/ und Godot liest sie von selbst neu ein.

## Dreimal so viele Bildpunkte wie auf der Karte, damit die Bilder auch auf großen Bildschirmen scharf sind.
const GROESSE := Vector2(122, 62) * 1.5

@onready var stand: Label = $Stand


func _ready() -> void:
	# Auf den Bildern trägt die Figur immer dasselbe, egal was man am Kleiderschrank gewählt hat.
	Kleidung.anziehen({"helm": "kugel"})
	var ordner := ProjectSettings.globalize_path(Vorschaubilder.ORDNER)
	DirAccess.make_dir_recursive_absolute(ordner)
	var liste := Vorschaubilder.alle()
	# Bilder von Dingen, die es nicht mehr gibt, kommen weg.
	for alt in DirAccess.get_files_at(ordner):
		if alt.get_extension() == "png" and not liste.has(alt):
			DirAccess.remove_absolute(ordner + alt)
			DirAccess.remove_absolute(ordner + alt + ".import")
	var vorschau := Vorschau.new(GROESSE)
	vorschau.position = Vector2(40, 40)
	add_child(vorschau)
	var fertig := 0
	for datei in liste:
		vorschau.zeigen(datei, liste[datei].bauen, liste[datei].blick)
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var bild := vorschau.texture.get_image()
		bild.convert(Image.FORMAT_RGBA8)
		var fehler := bild.save_png(ordner + datei)
		if fehler != OK:
			push_error("%s ließ sich nicht speichern: %s" % [datei, error_string(fehler)])
			continue
		fertig += 1
		stand.text = "%d von %d Bildern" % [fertig, liste.size()]
	print("%d von %d Vorschaubildern gespeichert" % [fertig, liste.size()])
	get_tree().quit(0 if fertig == liste.size() else 1)
