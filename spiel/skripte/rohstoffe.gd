class_name Rohstoffe
## Alle Rohstoffarten im Spiel. Welche davon es wo gibt, steht in planeten.gd.
##
## Ein neuer Rohstoff braucht hier einen Eintrag und eine Szene nach dem Vorbild von baum.tscn:
##   szene:     was in der Landschaft steht
##   icon:      Dateiname in res://icons/, dazu eine zweite Datei mit _unrein am Ende
##   faellt_um: true kippt am Ende um wie ein Baum, false zerspringt wie ein Stein
##   schlag:    Ton bei jedem Schlag
##   bruch:     Ton beim letzten Schlag
##   erster_fund: was der Begleiter beim ersten Fund kommentiert (siehe sprueche.gd)
##
## Jeden Rohstoff gibt es roh und verunreinigt. Verunreinigt heißt er im Inventar zum Beispiel "Holz unrein".

const LISTE: Dictionary[String, Dictionary] = {
	"Holz": {
		"szene": "res://szenen/baum.tscn", "icon": "holz", "faellt_um": true,
		"schlag": "holz", "bruch": "baum_faellt", "erster_fund": "erstes_holz",
	},
	"Stein": {
		"szene": "res://szenen/stein.tscn", "icon": "stein", "faellt_um": false,
		"schlag": "stein", "bruch": "stein_bricht", "erster_fund": "erster_stein",
	},
	"Eisen": {
		"szene": "res://szenen/eisenerz.tscn", "icon": "eisen", "faellt_um": false,
		"schlag": "stein", "bruch": "stein_bricht", "erster_fund": "erstes_eisen",
	},
	"Kohle": {
		"szene": "res://szenen/kohle.tscn", "icon": "kohle", "faellt_um": false,
		"schlag": "stein", "bruch": "stein_bricht", "erster_fund": "erste_kohle",
	},
}

## Was man nicht findet, sondern herstellt, und wie sein Bild in res://icons/ heißt. So etwas ist immer sauber.
const ERZEUGNISSE: Dictionary[String, String] = {"Verdichtete Kohle": "kohle_verdichtet"}

const UNREIN := " unrein"
## So viel braucht man von einem verunreinigten Rohstoff statt eines rohen.
const MEHRBEDARF := 3
## So viele Bäume, Steine und Erze sind verunreinigt (0 bis 1).
const ANTEIL_UNREIN := 0.35


static func icon(art: String) -> Texture2D:
	if ERZEUGNISSE.has(art):
		return load("res://icons/%s.svg" % ERZEUGNISSE[art])
	var datei: String = LISTE[art.trim_suffix(UNREIN)].icon
	return load("res://icons/%s%s.svg" % [datei, "_unrein" if ist_unrein(art) else ""])


static func ist_unrein(art: String) -> bool:
	return art.ends_with(UNREIN)
