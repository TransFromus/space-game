class_name Bordwerte
## Was die Bildschirme auf der Brücke zeigen (bordbild.gd). Auf dem Planeten füllt cockpit.gd das aus, im Weltraum lobby.gd.

## Die große Meldung und der Satz darunter. Mit warnung ist der Bildschirm orange.
var titel: String = "Bereitschaft"
var text: String = "Triebwerke aus"
var warnung: bool = false
## Leistung der Triebwerke, von 0 bis 1.
var haupt: float = 0.0
var duesen: float = 0.0
## Meter über dem Boden, Meter pro Sekunde und Meter bis zur Grenze der Flugzone. Unter 0 heißt: Das gibt es gerade nicht.
var hoehe: float = -1.0
var tempo: float = 0.0
var rest: float = -1.0
## Wohin das Schiff zeigt: Nase nach oben, Drehung nach links und Neigung nach links, in Radiant.
var lage := Vector3.ZERO
## Sechs Felder, jedes ist [Name, Wert, Farbe].
var systeme: Array = []
## Die Karte: auf dem Planeten die Flugzone und wo das Schiff darüber ist, in Metern.
var zone: Flugzone
var ort := Vector2.ZERO
## Im Weltraum die Planeten, jeder ist [Name, Ort vom Schiff aus (x nach rechts, y nach hinten), Radius, Farbe].
var planeten: Array = []
## Der Sauerstoff im Anzug, von 0 bis 1. Unter 0 heißt: Man trägt gerade keinen.
var anzug: float = -1.0
