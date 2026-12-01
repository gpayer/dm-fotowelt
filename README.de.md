# dm Foto by CEWE für NixOS

[English](README.md)

Die Flake paketiert die deutsche Bestellsoftware „dm Foto by CEWE“
für `x86_64-linux`.
Nix lädt die zur Version gehörenden Programm- und Datenarchive direkt von CEWE
und prüft deren SHA-256-Prüfsummen.

Starte die Anwendung aus diesem Verzeichnis.

```sh
nix run .
```

Für einen Eintrag im Anwendungsmenü und den Befehl `dm-fotowelt` installiere
die Anwendung im Benutzerprofil.

```sh
nix profile install .#dm-fotowelt
```

Aus einer anderen NixOS-Flake lässt sich das Paket über
`inputs.dm-fotobuch.packages.x86_64-linux.dm-fotowelt` in
`environment.systemPackages` aufnehmen, wenn der Flake-Input `dm-fotobuch`
auf dieses Repository zeigt.

Die Software ist proprietär. Die Nutzungsbedingungen liegen im Paket unter
`opt/dm-fotowelt/Resources/keyaccount/EULA.txt` und im
[Linux-Installer von dm](https://dls.photoprintit.com/download/Data/1320-de_DE/hps/setup_dm_Foto_by_CEWE.tgz).

## Paket aktualisieren

Führe das Update-Skript mit Python 3 und Nix aus.

```sh
./update.py
```

Das Skript prüft die im dm-Linux-Installer veröffentlichte Version. Ist sie
neuer, lädt es die Archive aus dem CEWE-Index, berechnet ihre Prüfsummen und
aktualisiert `version` und `srcs` in `package.nix`. Prüfe das Update danach mit
`nix flake check` und `nix build --no-link` und starte die Anwendung mit
`nix run .`. Wenn Build oder Start fehlschlagen, helfen die
[Paketierungshinweise](AGENTS.md#anwendung-aktualisieren).
