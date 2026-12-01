# dm Foto by CEWE for NixOS

[Deutsch](README.de.md)

This flake packages the German edition of the dm Foto by CEWE photo ordering
software for `x86_64-linux`. Nix downloads the program and data archives
directly from CEWE and verifies their SHA-256 checksums.

Run the application from this directory.

```sh
nix run .
```

Install it in your user profile to add the application menu entry and the
`dm-fotowelt` command.

```sh
nix profile install .#dm-fotowelt
```

To install the application system-wide from another NixOS flake, point its
`dm-fotobuch` input at this repository and add
`inputs.dm-fotobuch.packages.x86_64-linux.dm-fotowelt` to
`environment.systemPackages`.

The software is proprietary. The license terms are available in the package at
`opt/dm-fotowelt/Resources/keyaccount/EULA.txt` and in the
[dm Linux installer](https://dls.photoprintit.com/download/Data/1320-de_DE/hps/setup_dm_Foto_by_CEWE.tgz).

## Updating the package

Run the updater with Python 3 and Nix available.

```sh
./update.py
```

The script checks the version published in the dm Linux installer. When that
version is newer, it downloads and hashes the archives listed in CEWE's index
and updates `version` and `srcs` in `package.nix`. Then run `nix flake check`
and `nix build --no-link`, and launch the application with `nix run .` to verify
the update. See the [packaging notes](AGENTS.md#anwendung-aktualisieren) if the
build or launch fails.
