class_name Farben
## Die Farbpalette des Spiels. Mehr als diese fünf gibt es nicht, nur hellere, dunklere und durchsichtige Stufen davon.
## Die Regeln dazu stehen in docs/stil.md. Wer hier etwas ändert, startet danach szenen/werkzeuge/thema.tscn.

## Gedämpftes Blau-Grau: Fenster und Leisten
const TINTE := Color("3a4a5c")
## Creme: Schrift und helle Flächen
const PAPIER := Color("fbf1e1")
## Orange: Leben, Warnungen und alles, was gerade gewählt ist
const SIGNAL := Color("ee8b4e")
## Türkis: Sauerstoff, Kuppeln, Wegpunkte
const LUFT := Color("4db6ac")
## Weiches Grün: geht, ist frei, ist fertig
const MOOS := Color("8db580")

## Stufen von Tinte: Umrandung von Schrift und Schrift auf Orange, Flächen, die auf einem Fenster liegen, und ihre Ränder.
const TINTE_TIEF := Color("26323f")
const TINTE_HELL := Color("4a5c70")
const TINTE_RAND := Color("5f7489")
## Für Schrift auf Tinte. Die normalen Töne sind dafür zu dunkel.
const SIGNAL_SCHRIFT := Color("ffb487")
const MOOS_SCHRIFT := Color("b9dba6")
