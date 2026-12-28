class_name Vorschaubilder
## Alle Bilder für Bauteile, Verbesserungen und Laser. Sie sind aus den echten Modellen gerendert und liegen in
## assets/ui/vorschau/. Nach einer Änderung am Aussehen macht szenen/werkzeuge/vorschaubilder.tscn sie neu.

const ORDNER := "res://assets/ui/vorschau/"
## Kamera und Blickwinkel sind für alle Bilder einer Art gleich.
const LASERBLICK := Vector3(-1, 0.4, -0.5)


## Alle Bilder: Dateiname zu bauen (macht das Modell) und blick (von wo die Kamera schaut).
static func alle() -> Dictionary[String, Dictionary]:
	var liste: Dictionary[String, Dictionary] = {}
	for rezept in Rezepte.LISTE:
		liste[datei(rezept.name)] = {
			"bauen": Aussehen.bauteil.bind(rezept),
			"blick": Vorschau.VORN if rezept.art == "werkzeug" else Vorschau.SCHRAEG,
		}
	for eintrag: Dictionary in Verbesserungen.LISTE + Drohnenstation.VERBESSERUNGEN:
		for stufe in range(1, eintrag.hoechstens + 1):
			liste[datei(eintrag.name, stufe)] = {
				"bauen": Aussehen.verbesserung.bind(eintrag.name, stufe), "blick": _blick(eintrag.name),
			}
	liste[datei(Laser.GERAET)] = {"bauen": Aussehen.laser, "blick": LASERBLICK}
	for laser in Laser.LISTE:
		liste[datei(laser)] = {"bauen": Aussehen.laser.bind(laser), "blick": LASERBLICK}
	return liste


## Der Dateiname ohne Ordner, zum Beispiel "groesseres_kraftfeld_2.png".
static func datei(name_: String, stufe: int = 0) -> String:
	var klein := name_.to_lower().replace("ä", "ae").replace("ö", "oe").replace("ü", "ue").replace("ß", "ss").replace(" ", "_")
	return klein + ("_%d.png" % stufe if stufe > 0 else ".png")


## Das fertige Bild oder null, wenn es noch keines gibt.
static func laden(name_: String, stufe: int = 0) -> Texture2D:
	var pfad := ORDNER + datei(name_, stufe)
	return load(pfad) if ResourceLoader.exists(pfad) else null


## Was hinten sitzt, sieht man nur von hinten.
static func _blick(titel: String) -> Vector3:
	if Anbauten.LISTE[titel].an == "Werkzeug":
		return Vorschau.VORN
	match titel:
		"Rucksack", "Sauerstoffflasche": return Vector3(0.7, 0.35, 1.0)
		"Reinigungsfilter", "Drohnenmotor": return Vector3(0.9, 0.5, 1.0)
		"Dünger": return Vector3(-0.8, 0.5, -1.0)
		"Helmlampen": return Vector3(-0.75, 0.3, -1.0)
		"Drohnengreifer": return Vector3(-0.8, 0.5, -1.0)
	return Vorschau.SCHRAEG
