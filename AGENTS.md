# dm Foto by CEWE unter NixOS

`package.nix` paketiert die deutsche dm-Ausgabe für `x86_64-linux` (CEWE-Konto
`1320-de_DE`, Client `38`). `nix run .` startet sie, der Paket- und Befehlsname
lautet `dm-fotowelt`. Der Desktop-Eintrag verwendet den Produktnamen der
jeweiligen Version.

## Stolperfallen der ersten Paketierung

- Die Downloadseite wählt den Installer im Browser. Die alte URL
  `setup_dm_Fotowelt.tgz` lieferte weiterhin HTTP 200 mit Version 8.0.5,
  während die Anwendung bereits ein Update meldete. CEWE hatte das Produkt
  umbenannt. Der Installer `setup_dm_Foto_by_CEWE.tgz` enthielt Version 8.2.1.
  Maßgeblich sind `HPS_VER`, `KEYACCID`, `CLIENTID` und der Indexpfad in
  `install.pl`. [Downloadseite von dm](https://foto.dm.de/bestellsoftware/download.html) · [Linux-Installer von dm](https://dls.photoprintit.com/download/Data/1320-de_DE/hps/setup_dm_Foto_by_CEWE.tgz)
- Das kleine `.tgz` enthält den Perl-Installer. Die Programme, Bibliotheken
  und Ressourcen stehen in getrennten `.7z`-Archiven. Der Index markiert
  Linux-x86-64-Archive mit `l64` und gemeinsame Ressourcen mit `a`. Ein Teil
  kommt aus dem dm-Verzeichnis, der Rest aus `generic-data`.
- Der Perl-Installer legt nach dem Entpacken SONAME-Symlinks an und setzt
  Ausführungsrechte. Die Nix-Installation übernimmt diese Schritte und
  lässt `autoPatchelfHook` die ELF-Dateien der Anwendung **und** ihrer
  Hilfsprogramme, Bibliotheken und Qt-Plugins bearbeiten. Der zusätzliche
  Suchpfad zeigt auf die mitgelieferten Bibliotheken.
- Mit 8.2.1 hießen das Hauptprogramm `dm Foto by CEWE` und der Browser-Helfer
  `CWQtWebEngineProcess`. `faceRecognition` fehlte im Archiv, obwohl es noch in
  `install.pl` stand. Prüfe die ausführbaren Dateien anhand des entpackten
  Archivs. Mit dem Wechsel auf das neuere Qt kamen externe X11-, AV1- und
  GStreamer-Abhängigkeiten hinzu. Die mitgelieferten Plugins für EGLFS,
  das alte Wayland-Protokoll `wl_shell` und Qt WebView benötigten weiterhin
  fehlende Qt-Module. `package.nix` entfernt gezielt diese drei Dateien.
- `icotool` konnte das Hersteller-ICO nicht lesen. ImageMagick las den
  256-Pixel-Eintrag. Die Bildnummer im ICO änderte sich zwischen 8.0.5 und
  8.2.1 von `[11]` auf `[8]`. Ermittle sie bei einem Austausch erneut mit
  `magick identify Resources/keyaccount/32.ico`.
- Beim ersten Starttest wurde der Splashscreen als Hauptfenster gewertet.
  Tatsächlich hing 8.2.1 beim Start. `strace` zeigte einen fehlgeschlagenen
  Aufruf von `/bin/pidof AutoBookService`. Der absolute Pfad fehlt auf
  NixOS. `package.nix` ersetzt die UTF-16LE-Zeichenfolge in `libCWCore`
  durch den gleich langen Befehlsnamen `cewe-pidof`. Der Wrapper findet
  darunter das `pidof` aus Nixpkgs. Wenn die Prüfung des Binärpatches bei
  einem Update fehlschlägt, untersuche die Prozessaufrufe der neuen Version
  mit `strace -f -e trace=execve`.

## Anwendung aktualisieren

Für reguläre Updates ermittelt `./update.py` die im dm-Linux-Installer
veröffentlichte Version und aktualisiert bei einer neueren Version `version`
und `srcs` in `package.nix`. Danach folgen die Prüfungen aus Schritt 4.
Bei Änderungen am Installer oder Index und bei Build- oder Startfehlern
helfen die folgenden Schritte.

1. Ermittle den aktuellen dm-Linux-Installer. Entpacke `install.pl` in
   einem temporären Verzeichnis und lies daraus Version, Client, Konto
   und Indexpfad. Wenn das Programm bereits ein Update meldet, prüfe den
   Dateinamen des Installers auf der Downloadseite und die Version im
   offiziellen CEWE-Index. [Beispielindex für 8.2.1](https://dls.photoprintit.com/download/Data/1320-de_DE/hps/38-index-8.2.1.txt)
2. Lade den Index und verwende seine Einträge mit `l64` und `a`. Übernimm
   für jeden Eintrag den Pfad einschließlich Archivkennung aus dem Index.
   Lade jedes Archiv über HTTPS und ermittle dessen eigene SHA-256-Prüfsumme
   mit `nix hash file <archiv.7z>`. Die Kennung im Dateinamen gehört zur
   Hersteller-URL. Nix verwendet den separat berechneten `sha256-…`-Wert.
   So lassen sich die relevanten Zeilen für das aktuelle Indexformat anzeigen:

   ```sh
   awk -F ';' '{ sub(/\r$/, "", $4) } $4 == "l64" || $4 == "a" { print $1 }' index.txt
   ```

3. Aktualisiere `version` und sämtliche `srcs` in `package.nix`. Prüfe nach dem
   Entpacken `appName`, die ausführbaren Hilfsprogramme, das Icon, die EULA und
   die Qt-Plugins.
   Ordne fehlende ELF-Abhängigkeiten aus dem Build-Protokoll mit
   `readelf -d` den betroffenen Dateien zu und
   ergänze die passenden Nixpkgs-Laufzeitbibliotheken. Prüfe die drei
   ausgelassenen Qt-Plugins neu, wenn sich deren Abhängigkeiten ändern.
   Die Anwendungsversion wird durch `package.nix` festgelegt.
   `flake.lock` pinnt Nixpkgs unabhängig davon.
4. Führe `nix flake check` und `nix build --no-link` aus. Starte mit
   `nix run .` und einem frischen temporären Benutzerprofil. Prüfe das
   Hauptfenster nach dem Splashscreen und wechsle zu `Meine Projekte`
   oder öffne eine Produktkategorie. Wiederhole den Starttest unter
   XWayland mit `QT_QPA_PLATFORM=xcb nix run .`, wenn verfügbar. Installiere
   `nix profile install --profile "$tmp/profile" .#dm-fotowelt` mit
   `tmp="$(mktemp -d)"` und prüfe Befehl, Desktop-Datei und Icon im
   temporären Profil. Erfasse fehlende Testumgebungen und Laufzeitfehler im
   Abschlussbericht. Die installierten Dateien im Nix Store sind
   schreibgeschützt und werden über die Flake aktualisiert.
