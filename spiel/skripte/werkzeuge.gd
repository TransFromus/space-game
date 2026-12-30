class_name Werkzeuge
## Alles, was in die Hotbar passt, und wie viele Schläge man damit braucht.
##
##   sorte:    Axt für Bäume, Spitzhacke für Steine und Erz, Laser für das Lasergerät, Farbe für den Farbroller
##   schlaege: so oft muss man zuschlagen, bis ein Baum oder Stein weg ist
##   ertrag:   so viel Material gibt ein ganzer Baum oder Stein

const LISTE: Dictionary[String, Dictionary] = {
	"Holzaxt": {"sorte": "Axt", "schlaege": 4, "ertrag": 8, "modell": "holzaxt"},
	"Holzspitzhacke": {"sorte": "Spitzhacke", "schlaege": 4, "ertrag": 8, "modell": "holzspitzhacke"},
	"Steinaxt": {"sorte": "Axt", "schlaege": 3, "ertrag": 9, "modell": "steinaxt"},
	"Steinspitzhacke": {"sorte": "Spitzhacke", "schlaege": 3, "ertrag": 9, "modell": "steinspitzhacke"},
	"Eisenaxt": {"sorte": "Axt", "schlaege": 2, "ertrag": 12, "modell": "eisenaxt"},
	"Eisenspitzhacke": {"sorte": "Spitzhacke", "schlaege": 2, "ertrag": 12, "modell": "eisenspitzhacke"},
	"Lasergerät": {"sorte": "Laser", "modell": "lasergeraet"},
	"Farbroller": {"sorte": "Farbe", "modell": "farbroller"},
}

## Mit der Hand oder dem falschen Werkzeug.
const HAND_SCHLAEGE := 5
const HAND_ERTRAG := 5


static func passt(werkzeug: String, rohstoff: Rohstoff) -> bool:
	return LISTE.has(werkzeug) and LISTE[werkzeug].sorte == rohstoff.werkzeug


## So viele Schläge braucht dieser Spieler mit diesem Werkzeug.
static func schlaege(werkzeug: String, rohstoff: Rohstoff, spieler: Spieler) -> int:
	if not passt(werkzeug, rohstoff):
		return HAND_SCHLAEGE
	if werkzeug.begins_with("Eisen") and spieler.verbesserungen.stufe("Gehärtetes Eisen") > 0:
		return 1
	return LISTE[werkzeug].schlaege


## Das gibt ein ganzer Baum oder Stein.
static func ertrag(werkzeug: String, rohstoff: Rohstoff, spieler: Spieler) -> int:
	if not passt(werkzeug, rohstoff):
		return HAND_ERTRAG
	return LISTE[werkzeug].ertrag + 3 * spieler.verbesserungen.stufe("Scharfe Klingen")
