# Musik

| Datei | Wann sie läuft |
| --- | --- |
| `titel` | Im Titelbild |
| `lobby` | In der Lobby und am Anfang des Vorspanns |
| `erkundung` | Unterwegs |
| `bau` | Beim Bauen |
| `gefahr` | Der Sauerstoff ist knapp, oder das Schiff stürzt ab |
| `ruhe` | Am Raumschiff |
| `abflug` | Das reparierte Schiff hebt ab |

Zu jedem Zustand darf es mehrere Stücke geben: `ruhe`, `ruhe_2`, `ruhe_3` und so weiter. Sie wechseln sich ab.
Erlaubt sind `.mp3`, `.ogg` und `.wav`. Fehlt ein Stück, läuft ein ähnliches oder es bleibt still.
Jede Datei braucht eine Zeile in `assets/LIZENZ.md`, sonst bindet das Spiel sie nicht ein.

Im öffentlichen Repository liegt nur `erkundung.ogg`. Die übrigen Stücke kommen aus Eleven Music. Sie dürfen im
fertigen Spiel laufen, aber nicht als einzelne Datei zum Herunterladen angeboten werden
(elevenlabs.io/eleven-music-model-specific-terms). Sie liegen als Archiv im privaten Projektordner.
