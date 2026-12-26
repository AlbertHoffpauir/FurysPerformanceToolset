# Fury's Performance Toolset

**Eingestellt.** Dieses Addon ist jetzt Teil von [Fury's Quality of Life](https://github.com/AlbertHoffpauir/Fury-s-Quality-of-Life): Der Addon-Checker darin macht dasselbe. Dieses Repository bleibt als Archiv und bekommt keine Updates mehr.

[English](README.md) | **Deutsch** | [Français](README.fr.md) | [Español](README.es.md) | [Русский](README.ru.md) | [日本語](README.jp.md) | [简体中文](README.zh.md)

**KI-Hinweis:** Der Code dieses Addons wurde mit Hilfe von KI geschrieben, nach meinen Entwürfen und Vorgaben. Ich teste jede Version selbst im Spiel mit meinen eigenen Charakteren, bevor sie erscheint, und ich pflege sie.

**Finde im Spiel heraus, was dein Spiel ausbremst.**

Nimm eine Minute Spielzeit oder deine nächste Anmeldung auf, und ein Fenster zeigt, wie viel Zeit jedes Addon gebraucht hat, welche Funktionen am langsamsten waren und wie flüssig jede Sekunde lief. Alles wird im Spiel gezählt. Es werden keine Rohdaten gespeichert, die Speicherdatei bleibt also klein, und es gibt kein Neuladen zum Exportieren und kein Programm außerhalb des Spiels.

## Was du brauchst

Du brauchst diese kostenlosen Bibliotheken. Suche in Minion nach jeder und installiere sie.

- [LibAddonMenu-2.0](https://www.esoui.com/downloads/info7-LibAddonMenu.html) (Version 43 oder neuer). Sie erstellt die Einstellungsseite.
- [LibFury](https://www.esoui.com/downloads/info5161-LibFury.html) (2026.12.22.02 oder neuer). Sie enthält das Aussehen, die Pop-ups und Einstellungsfenster aller Fury-Addons.
- [LibAsync](https://www.esoui.com/downloads/info2125-LibAsync.html) (3.1.6 oder neuer), von votan, Sharlikran und Dack. LibFury braucht sie.

Das Addon ist für Tastatur und Maus gemacht. Für den Gamepad-Modus ist es nicht gebaut oder getestet.

## So benutzt du es

1. Gib `/fperf` in den Chat ein und drücke Enter. Das Fenster öffnet sich.
2. Klicke auf **Aufnehmen** und spiele eine Minute wie gewohnt: öffne die Fenster, die du nutzt, kämpfe, stelle her. Während der Aufnahme läuft das Spiel langsamer. Das ist der Rekorder des Spiels, nicht dieses Addon.
3. Wenn sie endet, zählt es in jedem Frame ein Stück und zeigt dann das Ergebnis.

Für Ruckeln direkt nach der Anmeldung klicke auf **Neuladen aufnehmen**. Es fragt zuerst und lädt die Oberfläche neu. Eine Stoppuhr misst, wie lange jedes Addon zum Laden braucht, und die Aufnahme beginnt, sobald du wieder in der Welt bist, und läuft eine Minute. Oder schalte **Performance Toolset-Einstellungen > Meinen nächsten Login aufnehmen** ein: Es macht dasselbe einmal bei deiner nächsten Anmeldung oder deinem nächsten Neuladen und schaltet sich dann selbst aus. Während des Ladens selbst bleibt der Rekorder aus: Bei vielen Addons bremst er das Laden so stark, dass der Server dich trennen kann.

## Das Fenster

- **Addons**: die eigene Zeit jedes Addons, seine Zeit mit den Spielaufrufen, die es gemacht hat, seine geschäftigste Sekunde und sein Anteil an der ganzen Arbeit. Klicke auf ein Addon, um seine langsamsten Funktionen zu sehen.
- **Funktionen**: die 200 langsamsten Funktionen der Aufnahme, mit Datei und Zeile. Spielfunktionen stehen bei dem Addon, das sie aufgerufen hat.
- **Sekunden**: Bildrate, längster Frame, Lua-Arbeit, das geschäftigste Addon und die geschäftigste Funktion jeder Sekunde. Das Diagramm oben zeigt dasselbe; fahre über einen Balken für die geschäftigsten Addons. Eine Anmeldeaufnahme markiert die Sekunde deiner Ankunft.
- **Laden** (nur bei Neuladen aufnehmen): wie lange jedes Addon zum Laden brauchte, mit einer Stoppuhr gemessen, und der Rest des Ladens, den das Spiel brauchte, bis du in der Welt warst.
- **Vergleichen mit** stellt eine ältere Aufnahme neben diese, damit du siehst, was eine Änderung bewirkt hat.
- **Exportieren** kopiert jede Liste als Text, mit Tabulatoren zwischen den Spalten.

Deine letzten 10 Aufnahmen werden behalten.

## Befehle

- `/fperf` öffnet das Fenster
- `/fperf record [Sekunden]` nimmt jetzt auf (60 Sekunden ohne Zahl, bis zu 300)
- `/fperf stop` beendet eine Aufnahme früher
- `/fperf reload` lädt neu, misst die Ladezeit jedes Addons und nimmt dann die erste Minute danach auf
- `/fperf start` öffnet „Hier starten“
- `/fperf settings` öffnet die Einstellungen

Unter Steuerung gibt es auch Tasten für das Fenster und für Aufnehmen / Stoppen.

## Gut zu wissen

- Die Zeiten gelten für die ganze Aufnahme, und das Spiel läuft während der Aufnahme langsamer. Vergleiche Addons miteinander, nicht mit deiner üblichen Bildrate.
- Addons, die vor diesem laden (meist Bibliotheken), stehen nicht in der Laden-Liste.

## Sprachen

Englisch, Deutsch, Französisch, Spanisch, Russisch, Japanisch und vereinfachtes Chinesisch. Die Übersetzungen sind maschinell. Bessere Formulierungen sind willkommen.

## Dank

Die Idee, die Leistung von Addons im Spiel anzusehen, verdankt viel ESO Profiler von sirinsidiator und votan. Dieses Addon nutzt keinen Code daraus. Es liest den Skript-Profiler des Spiels auf seine eigene Weise.

## Lizenz

[PolyForm Noncommercial 1.0.0](LICENSE).

## Disclaimer

This Add-on is not created by, affiliated with or sponsored by ZeniMax Media Inc. or its affiliates. The Elder Scrolls® and related logos are registered trademarks or trademarks of ZeniMax Media Inc. in the United States and/or other countries. All rights reserved.
