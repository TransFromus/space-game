class_name Planetenstil
extends Resource
## Himmel, Nebel und Licht eines Planeten oder des Weltraums. Jeder hat eine eigene Datei im Ordner planeten/.
## Es gibt nur eine Umgebung für das ganze Spiel (szenen/umgebung.tscn). Sie liest diese Werte und stellt danach alles ein.

@export_group("Himmel")
@export var himmel_horizont := Color("f6b088")
@export var himmel_mitte := Color("f5bfb2")
@export var himmel_oben := Color("fde4d6")
## 0 ist Tag, 1 zeigt Sterne.
@export_range(0.0, 1.0) var sterne: float = 0.0
## Wie deutlich man den blassen Planeten am Himmel sieht.
@export_range(0.0, 1.0) var mond: float = 1.0

@export_group("Nebel")
@export var nebelfarbe := Color("f3b596")
@export_range(0.0, 0.05, 0.0001) var nebeldichte: float = 0.0028

@export_group("Sonne")
@export var sonnenfarbe := Color("ffc48c")
@export var sonnenstaerke: float = 2.4
## Farbe der Scheibe am Himmel, ihre Größe und wie stark sie den Himmel um sich herum färbt.
@export var scheibenfarbe := Color("ff9a52")
@export_range(0.0, 0.3) var scheibengroesse: float = 0.055
@export_range(0.0, 1.0) var schein: float = 0.6
## Wo die Sonne steht, in Grad: Himmelsrichtung (0 ist hinter dem Heck des Raumschiffs) und Höhe über dem Horizont.
@export_range(-180.0, 180.0) var sonnenrichtung: float = 24.0
@export_range(2.0, 90.0) var sonnenhoehe: float = 17.0

@export_group("Licht im Schatten")
## Das Fülllicht kommt von oben von der Gegenseite und wirft keinen Schatten.
@export var fuellfarbe := Color("e3c6dc")
@export var fuellstaerke: float = 0.35
@export var grundfarbe := Color("e2c3c8")
@export var grundstaerke: float = 0.75
## 1 zeigt die Farben, wie sie sind. Weniger macht das ganze Bild ruhiger.
@export_range(0.0, 1.5) var saettigung: float = 1.0
