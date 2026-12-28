class_name Planetenstil
extends Resource
## Himmel, Nebel und Licht eines Planeten. Jeder Planet hat eine eigene Datei im Ordner planeten/.
## Die Szene szenen/umgebung.tscn liest sie und stellt danach alles ein.

@export_group("Himmel")
@export var himmel_oben := Color("3f6f9c")
@export var himmel_horizont := Color("b4ccd4")
@export_range(0.0, 1.0) var wolken: float = 0.42

@export_group("Nebel")
@export var nebelfarbe := Color("a9c0c9")
@export_range(0.0, 0.05, 0.0001) var nebeldichte: float = 0.0022

@export_group("Licht")
@export var sonnenfarbe := Color("fff0d9")
@export var sonnenstaerke: float = 1.2
## Das kühle Fülllicht kommt von der Gegenseite und wirft keinen Schatten.
@export var fuellfarbe := Color("9cc4d8")
@export var fuellstaerke: float = 0.25
## Helligkeit im Schatten.
@export var grundfarbe := Color("cbd8dd")
@export var grundstaerke: float = 0.85
## 1 zeigt die Farben, wie sie sind. Weniger macht das ganze Bild ruhiger.
@export_range(0.0, 1.5) var saettigung: float = 0.88
