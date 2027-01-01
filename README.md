# Gerüst für rundenbasierte Spiele

Was Fogfront und Weltraumschlacht gemeinsam haben. Jedes Spiel bindet einen festen Stand ein. Der Code stammt aus Fogfront und wurde vom Spielinhalt getrennt.

| Paket | Inhalt | Lizenz |
|---|---|---|
| `packages/turn_frame` | reines Dart: Links, Serveradressen, Rechtliches, Anfragen an den Server | GPL-3.0 |
| `packages/turn_frame_app` | Flutter: gemeinsame Seiten und Bausteine, mit eigenen Texten (Deutsch, Englisch) | GPL-3.0 |
| `packages/turn_frame_server` | Einstellungen aus der Umgebung, Bremse gegen Raten, Start und Ende | AGPL-3.0 |

## Regeln

- **Kein Spielinhalt.** Regeln, Karten, Computergegner, Bilder und Spieltexte bleiben im Spiel. Was nur ein Spiel braucht, auch.
- **Das Spiel gibt vor, was gespeichert wird:** Schlüssel und Namen kommen vom Spiel, damit vorhandene Daten lesbar bleiben. Gespeicherte Kennungen sind Text, keine Enums.
- **Texte:** Gemeinsame stehen in `turn_frame_app/lib/l10n/frame_*.arb`, alles andere reicht das Spiel hinein. Nach Änderungen dort `flutter gen-l10n`.
- **Die Geschichte wird nie umgeschrieben,** sonst lassen sich alte Fassungen der Spiele nicht mehr bauen.
- Vor jedem Commit `./check.sh`. Eine Änderung zählt erst, wenn auch die Tests beider Spiele damit bestehen. Freigeben tut sie Christoph.
- Bezeichner, Kommentare und Commits auf Englisch, Dokumente auf Deutsch.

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
