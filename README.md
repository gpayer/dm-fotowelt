# dm Foto by CEWE für NixOS

Die Flake paketiert die deutsche Bestellsoftware „dm Foto by CEWE“ 8.2.1
für `x86_64-linux`.
Nix lädt die zur Version gehörenden Programm- und Datenarchive direkt von CEWE
und prüft deren SHA-256-Prüfsummen.

Aus diesem Verzeichnis starten:

```sh
nix run .
```

Für einen Eintrag im Anwendungsmenü und den Befehl `dm-fotowelt` ins Benutzerprofil installieren:

```sh
nix profile install .#dm-fotowelt
```

Aus einer anderen NixOS-Flake lässt sich das Paket über
`inputs.dm-fotobuch.packages.x86_64-linux.dm-fotowelt` in
`environment.systemPackages` aufnehmen, wenn der Flake-Input `dm-fotobuch`
auf dieses Verzeichnis zeigt.

Die Software ist proprietär. Die Nutzungsbedingungen liegen im Paket unter
`opt/dm-fotowelt/Resources/keyaccount/EULA.txt` und im
[Linux-Installer von dm](https://dls.photoprintit.com/download/Data/1320-de_DE/hps/setup_dm_Foto_by_CEWE.tgz).

Die installierte Programmversion wird über die Flake verwaltet. Für ein Update
von dm-Fotowelt werden die Archivpfade und Prüfsummen in `package.nix`
entsprechend dem neuen CEWE-Index aktualisiert.
