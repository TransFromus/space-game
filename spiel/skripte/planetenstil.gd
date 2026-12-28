class_name Planetenstil
extends Resource
## Himmel, Nebel und Licht eines Planeten. Jeder Planet hat eine eigene Datei im Ordner planeten/.
## Die Szene szenen/umgebung.tscn liest sie und stellt danach alles ein.

@export_group("Himmel")
@export var himmel_oben := Color("2f67a0")
@export var himmel_horizont := Color("b4d0de")
@export_range(0.0, 1.0) var wolken: float = 0.42

@export_group("Nebel")
@export var nebelfarbe := Color("a4c0d2")
@export_range(0.0, 0.05, 0.0001) var nebeldichte: float = 0.0014

@export_group("Licht")
@export var sonnenfarbe := Color("fff0d9")
@export var sonnenstaerke: float = 1.6
## Das kühle Fülllicht kommt von der Gegenseite und wirft keinen Schatten.
@export var fuellfarbe := Color("9cc4d8")
@export var fuellstaerke: float = 0.1
## Helligkeit im Schatten.
@export var grundfarbe := Color("b4c8dc")
@export var grundstaerke: float = 0.35
## 1 zeigt die Farben, wie sie sind. Weniger macht das ganze Bild ruhiger.
@export_range(0.0, 1.5) var saettigung: float = 1.05
