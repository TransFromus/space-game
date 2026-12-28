class_name Assets
## Holt Dateien aus res://assets/. Es kommt nur ins Spiel, was in assets/LIZENZ.md mit „ja“ eingetragen ist.
## Fehlt etwas, kommt null zurück und das Spiel läuft ohne diese Datei weiter.

const ORDNER := "res://assets/"
const LIZENZLISTE := "res://assets/LIZENZ.md"
const TONFORMATE: Array[String] = [".mp3", ".ogg", ".wav"]

## Alle Dateien, die eingebunden werden dürfen.
static var _erlaubt: Dictionary[String, bool] = {}
static var _gelesen: bool = false


## Ein Ton ohne Endung im Namen, zum Beispiel "audio/music/bau".
static func ton(name_: String) -> AudioStream:
	for endung in TONFORMATE:
		var datei := name_ + endung
		if ResourceLoader.exists(ORDNER + datei) and ist_erlaubt(datei):
			return load(ORDNER + datei) as AudioStream
	return null


static func bild(datei: String) -> Texture2D:
	if ResourceLoader.exists(ORDNER + datei) and ist_erlaubt(datei):
		return load(ORDNER + datei) as Texture2D
	return null


static func ist_erlaubt(datei: String) -> bool:
	if not _gelesen:
		_gelesen = true
		_erlaubt = eintraege(FileAccess.get_file_as_string(LIZENZLISTE))
	if not _erlaubt.has(datei) and OS.has_feature("editor"):
		# Steht nur in der Ausgabe von Godot, nie im Spiel.
		print("Nicht eingebunden, weil in assets/LIZENZ.md kein Eintrag mit ja steht: ", datei)
	return _erlaubt.has(datei)


## Liest die Tabelle: Datei, Werkzeug, Tarif, Datum, Kommerziell. Halb ausgefüllte Zeilen zählen nicht.
static func eintraege(text: String) -> Dictionary[String, bool]:
	var ergebnis: Dictionary[String, bool] = {}
	for zeile in text.split("\n"):
		var spalten := zeile.strip_edges().trim_prefix("|").trim_suffix("|").split("|")
		if spalten.size() != 5:
			continue
		var voll := true
		for spalte in spalten:
			voll = voll and not spalte.strip_edges().is_empty()
		if voll and spalten[4].strip_edges().to_lower() == "ja":
			ergebnis[spalten[0].strip_edges().trim_prefix("`").trim_suffix("`")] = true
	return ergebnis
