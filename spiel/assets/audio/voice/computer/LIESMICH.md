# Stimme des Bordcomputers

Was er sagt, steht in `skripte/sprueche.gd` unter `COMPUTER` und `INTRO`. Die Datei heißt wie das Ereignis. Gibt es
mehrere Sätze zu einem Ereignis, bekommen die weiteren `_2`, `_3` und so weiter.

| Datei | Wann sie kommt |
| --- | --- |
| `schiff_status` | Man betritt das Raumschiff zum ersten Mal |
| `es_fehlen_6` bis `es_fehlen_1` | Man betritt das Raumschiff später wieder (höchstens alle zwei Minuten) |
| `schiff_bereit` | Man betritt das Raumschiff, und alles ist eingebaut |
| `sauerstoff_niedrig` | Der Sauerstoff wird knapp |
| `leben_niedrig` | Weniger als 30 Prozent Leben |
| `teil_gefunden` | Ein Schiffsteil wurde aufgehoben oder eingeladen |
| `teil_eingebaut` | Ein Teil wurde ins Schiff eingebaut |
| `weg_aktiv` | Der Wegweiser zum Schiff ist angegangen |
| `intro_1` bis `intro_4` | Die vier Sätze im Vorspann |
| `lobby_willkommen`, `lobby_zurueck` | Man kommt in die Lobby, ohne oder mit Spielstand |
| `planet_nah`, `planet_gesperrt` | Man fliegt nah an einen Planeten, den es schon oder noch nicht gibt |
| `landeanflug` | Man wählt einen Planeten aus |
| `cockpit_start` | Man drückt „Triebwerke starten“ |
| `cockpit_abheben` | Man drückt „Abheben“. Er zählt, danach steigt das Schiff |
| `cockpit_grenze` | Das Schiff kommt beim Rundflug an die Grenze der Flugzone |
| `cockpit_ausfall` | Das Haupttriebwerk fällt aus |
| `cockpit_orbit` | Man drückt „In den Orbit“ |
| `im_weltraum` | Der Abspann beginnt |

Von den fünf Zeilen aus dem Cockpit ist bisher nur `cockpit_abheben` aufgenommen. Bei den anderen steht der Text im
Bild, und es bleibt still. Es reicht, die fehlenden Dateien mit diesen Namen hier abzulegen.

Jede Datei braucht eine Zeile in `assets/LIZENZ.md`, sonst bindet das Spiel sie nicht ein.
