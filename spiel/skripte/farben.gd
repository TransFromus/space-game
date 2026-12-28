class_name Farben
## Die Farbpalette des Spiels. Mehr als diese fünf gibt es nicht, nur hellere, dunklere und durchsichtige Stufen davon.
## Die Regeln dazu stehen in docs/stil.md. Wer hier etwas ändert, startet danach szenen/werkzeuge/thema.tscn.

## Fenster, Leisten, Schatten
const TINTE := Color("1b2430")
## Schrift und helle Flächen
const PAPIER := Color("efe9dc")
## Raumschiff, Leben, Warnungen und alles, was gerade gewählt ist
const SIGNAL := Color("d9532c")
## Sauerstoff, Kuppeln, Wegweiser und Begleiter
const LUFT := Color("5ba7c7")
## Geht, ist frei, ist fertig
const MOOS := Color("7a9e4b")

## Stufen von Tinte: Flächen, die auf einem Fenster liegen, und ihre Ränder.
const TINTE_HELL := Color("2b3746")
const TINTE_RAND := Color("4a586a")
## Für Schrift auf Tinte. Das normale Signalrot ist dafür zu dunkel.
const SIGNAL_SCHRIFT := Color("f08a63")
const MOOS_SCHRIFT := Color("a9c982")
