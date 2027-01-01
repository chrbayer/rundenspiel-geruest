# Gerüst für rundenbasierte Spiele

Was Fogfront und Weltraumschlacht gemeinsam haben. Jedes Spiel bindet einen festen Stand ein. Der Code stammt aus Fogfront und wurde vom Spielinhalt getrennt.

| Paket | Inhalt | Lizenz |
|---|---|---|
| `packages/turn_frame` | reines Dart: Links, Serveradressen, Rechtliches, Anfragen an den Server | GPL-3.0 |
| `packages/turn_frame_app` | Flutter: Startseite, Einstellungen, Anleitung, Datensicherung, Erfolge, Missionsliste, Online-Liste, Formulare und Rückfragen, mit eigenen Texten (Deutsch, Englisch); für Android ein kleines Plugin zum Speichern von Dateien, für Schleifen ohne Lücke und für Benachrichtigungen | GPL-3.0 |
| `packages/turn_frame_scanner` | Flutter-Plugin für Android: QR-Codes mit der Kamera lesen. Eigenes Paket, weil es das Kamerarecht in die App bringt | GPL-3.0 |
| `packages/turn_frame_server` | Einstellungen aus der Umgebung, Bremse gegen Raten, Wecken der Mitspieler, Start und Ende | AGPL-3.0 |

## Regeln

- **Kein Spielinhalt.** Regeln, Karten, Computergegner, Bilder und Spieltexte bleiben im Spiel. Was nur ein Spiel braucht, auch.
- **Das Spiel gibt vor, was gespeichert wird:** Schlüssel und Namen kommen vom Spiel, damit vorhandene Daten lesbar bleiben. Gespeicherte Kennungen sind Text, keine Enums.
- **Texte:** Gemeinsame stehen in `turn_frame_app/lib/l10n/frame_*.arb`, alles andere reicht das Spiel hinein. Nach Änderungen dort `flutter gen-l10n`.
- **Die Geschichte wird nie umgeschrieben,** sonst lassen sich alte Fassungen der Spiele nicht mehr bauen.
- Vor jedem Commit `./check.sh`. Eine Änderung zählt erst, wenn auch die Tests beider Spiele damit bestehen. Freigeben tut sie Christoph.
- Bezeichner, Kommentare und Commits auf Englisch, Dokumente auf Deutsch.

## Was das Spiel liefert

| Baustein | vom Spiel | vom Gerüst |
|---|---|---|
| `StartPage`, `TitleBanner`, `PlayMenu`, `SavedGames`, `PageLinks` | Bild, Schrift, zu jeder Partie Spieler, Art, Stand und Datum (`SavedGame`), Ziele der Knöpfe | Aufbau, feste Reihenfolge (Spielen, Erfolge, gespeicherte Spiele, Verweise), Rückfragen. `PlayMenu` legt auch die Knöpfe fest: Weiterspielen, Neues Spiel, Missionen, weitere Spielarten (`others`), Online spielen |
| `PlayerField` | Vorgabe für den Namen, Zeichen in der Farbe, Auswahl der Art | Zeile für einen Spieler an diesem Gerät |
| `MenuButton` | Symbol, Text, für neue Spieler eine Einladung (`invitation`) | Hervorheben für neue Spieler; auf der Startseite setzt `PlayMenu` ihn ein |
| `frameTheme` | Farben (`ColorScheme`), eigene Schrift über `copyWith` | Form von Knöpfen und Karten, in allen Spielen gleich, solange ein Spiel keine eigene nennt (`corners`, `buttons`) |
| `OnlineGames`, `OnlineWays` | Abfrage am Server, Beschreibung einer Partie, Seiten | Abfragen im Takt, wartende Partien zuerst, Rückweg zur Startseite |
| `TurnAlerts`, `AlertSwitch` | Version der Nachrichten, Schema der Links (auch als `intent-filter` im Manifest, sonst verwirft Flutter sie in Release-Fassungen vor Android 14), `seen` beim Ansehen einer Runde; eigene Texte und Symbol als Android-Ressourcen `turn_frame_*` | Benachrichtigungen auf Android, ganz in Kotlin, auch nach einem Update ohne Öffnen der App: etwa alle 15 Minuten, mit einer UnifiedPush-App sofort; Schalter über der Online-Liste, mit `AlertSwitch.section` auch in den Einstellungen (`alerts` an `Frame` geben) |
| `Waker`, `WakeStore` (Server) | wen etwas angeht, Ablage der Adressen, die Anfragen `notify` und `news` (`GameNews`) | leeres Wecksignal, Wiederholung, Schutz des eigenen Netzes |
| `TicketStore` | Speicher, üblicher Server | Tickets, letzter Name und Server |
| `Settings`, `SettingsSheet` | `Toggle`s, `Level`s und `OneOf`s mit Schlüssel, Abschnitte | Speichern, Schalter, Schieberegler |
| `LookChoice`, `LookSetting` | Schlüssel, Vorgabe, helle und dunkle Farben (`theme`, `darkTheme`) | Auswahl System, Hell, Dunkel; `modeIn` für `themeMode` |
| `SoundEffects`, `SoundButton` | `assets/sounds/<Name>.wav`, wann was zu hören ist | Abspielen, Lautstärke, Knöpfe zum Stummschalten von allem und nur der Musik |
| `Music` | `Track`s (`assets/music/ogg` und `mp3`), was die Karte gerade zeigt | Überblenden, Pause im Hintergrund, Rücksicht auf andere Apps, lückenlose Schleifen auf Android |
| `ResultPage`, `StatsPage`, `CurveChart` | Bild, Texte, Zahlen, was die Knöpfe tun | Aufbau, Kurven, Auswahl des Spielers |
| `ManualPage`, `ManualChapter` | Kapitel, Symbole, Bilder | Aufbau, Aufschlagen an einer Stelle (`startsHere`) |
| `Records` | Schlüsselanfang, Prüfung eines Eintrags | Ablage von Ergebnissen, jedes nur einmal, samt Sicherung |
| `CareerPage`, `AwardStrip`, `NewAwards` | Erfolge mit Titel, Hinweis, Stand und Ziel; Siege, Niederlagen und Zahlen aus allen Partien | Anzeige, Erfolge und Bilanz als zwei Reiter |
| `MissionsHome`, `MissionsArea`, `CampaignCard` | Inhalt der Bereiche: Übungen (`MissionGroupView` oder `CampaignCard`), Kampagnen, weitere (`others`) | die eine Seite hinter „Missionen“: zuerst Übungen, dann Kampagnen, dann der Rest; sie beginnt bei den Übungen, bis alle geschafft sind (`exercisesDone`) oder eine Kampagnenmission gewonnen ist (`hasWonMission`) |
| `MissionsPage`, `MissionCard`, `MissionSheet`, `PictureCard` | zu jeder Mission (`MissionEntry`) Bild, Geschichte, Aufgaben, Stufen und Stand, ob sie offen ist, was beim Start geschieht | Liste mit Bildern, Blatt vor dem Start, Rückfrage vor dem Neubeginn; als Haken oder mit Sternen (`hasStars`). `MissionTasks` und `MissionStars` auch einzeln |
| `HintCard` | Text des Hinweises | Hinweiskarte |
| `SystemBar` | nur bei Seiten, die unten eine andere Farbe haben als ihr Aussehen: diese Farbe | Tastenleiste von Android passend zur Seite; `Frame` macht das für alle |
| `shareText`, `canShare`, `ShareButton`, `CopyButton`, `shareTicket` | Text oder Link | Teilen-Menü (nur Android), Zwischenablage, Fenster mit QR-Code |
| `scanText`, `ScanButton`, `canScan` (`turn_frame_scanner`) | Aufforderung, was mit dem Text geschieht | Kamerarecht, Lesen auf dem Gerät ohne Google-Dienste, Meldung ohne Kamera |
| `Backup` | Kennung der Datei, Teile (`BackupPart`) | Datei, Warnung, Meldungen |

**Lizenzen:** Flutter nennt auf der Lizenzseite nur Dart-Pakete. Die Android-Bibliotheken stehen deshalb in `THIRD_PARTY_LICENSES` von `turn_frame_app` (auch die von Flutter und üblichen Plugins) und `turn_frame_scanner`. Kommt eine neue hinzu, dort ergänzen; welche in der App sind, zeigt `./gradlew :app:dependencies --configuration releaseRuntimeClasspath`.

Für Tests gibt es `package:turn_frame_app/testing.dart` (`MemoryStorage`).

## Einbinden

Mit vollem Commit-Hash, nie mit einem Zweig:

```yaml
dependencies:
  turn_frame_app:
    git:
      url: <Adresse dieses Repositorys>
      ref: <voller Commit-Hash>
      path: packages/turn_frame_app
```

Die App setzt `Frame` in den `builder` von `MaterialApp` und `FrameLocalizations.delegate` zu den `localizationsDelegates`.

Zum gleichzeitigen Arbeiten an Spiel und Gerüst im Hauptordner des Spiels eine `pubspec_overrides.yaml` mit `dependency_overrides` auf die lokalen Ordner anlegen, sie gehört nicht ins Git.
