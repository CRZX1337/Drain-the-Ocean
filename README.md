# Drain the Ocean

Ein absurdes Incremental-Game für iPhone: Leere den Ozean mit einem Eimer, Sektor für Sektor, und finde Atlantis.

## Version 1

- Hexkarte mit Strand, Basis-Insel und Atlantis-Silhouette
- Boot folgt dem Finger und saugt automatisch Wasser
- Sektoren wechseln mit sinkender Tiefe die Farbe und bleiben trocken
- Tank, Wasserverkauf, Coins und Fortschrittsanzeige
- Deutscher Text, dunkle Neon-Optik, Haptik und lokaler Spielstand

## Bauen

Voraussetzungen: Xcode 16 oder neuer, iOS 17 oder neuer. Keine externen Abhängigkeiten.

```sh
xcodebuild -project DrainTheOcean.xcodeproj -scheme DrainTheOcean \
  -configuration Release -sdk iphoneos \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" build
```

Die GitHub Actions baut zusätzlich eine unsignierte IPA und veröffentlicht sie im Release `unsigned-latest`.

## Steuerung

Ziehe das Boot auf ein Wasserfeld. Der Eimer saugt automatisch. Ist der Tank voll, fahre zurück zur Basis und verkaufe das Wasser.
