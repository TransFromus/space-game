class_name Rohstoffe
## Alle Rohstoffarten im Spiel. Welche davon es wo gibt, steht in planeten.gd.
##
## Ein neuer Rohstoff braucht hier einen Eintrag und eine Szene nach dem Vorbild von baum.tscn:
##   szene:     was in der Landschaft steht
##   faellt_um: true kippt am Ende um wie ein Baum, false wird bei jedem Schlag kleiner wie ein Stein
##   schlag:    Ton bei jedem Schlag
##   bruch:     Ton beim letzten Schlag
##   erster_fund: was der Begleiter beim ersten Fund kommentiert (siehe sprueche.gd)

const LISTE: Dictionary[String, Dictionary] = {
	"Holz": {
		"szene": "res://szenen/baum.tscn", "faellt_um": true,
		"schlag": "holz", "bruch": "baum_faellt", "erster_fund": "erstes_holz",
	},
	"Stein": {
		"szene": "res://szenen/stein.tscn", "faellt_um": false,
		"schlag": "stein", "bruch": "stein_bricht", "erster_fund": "erster_stein",
	},
}
