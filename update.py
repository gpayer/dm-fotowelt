#!/usr/bin/env python3

import io
import json
import re
import subprocess
import sys
import tarfile
from pathlib import Path
from tempfile import TemporaryDirectory
from urllib.request import urlopen


SERVER = "https://dls.photoprintit.com"
DM_PATH = "/download/Data/1320-de_DE/hps"
CLIENT = "38"
INSTALLER = f"{SERVER}{DM_PATH}/setup_dm_Foto_by_CEWE.tgz"
VERSION = r"[0-9]+\.[0-9]+\.[0-9]+"
PACKAGE_VERSION = re.compile(rf'(?m)^  version = "({VERSION})";$')
SOURCES = re.compile(r"(?ms)^  srcs = \[\n.*?^  \];$")


def fetch(url):
    with urlopen(url, timeout=60) as response:
        return response.read()


def installer_version():
    with tarfile.open(fileobj=io.BytesIO(fetch(INSTALLER)), mode="r:gz") as archive:
        installer_file = archive.extractfile("install.pl")
        if installer_file is None:
            raise ValueError("The CEWE installer is missing install.pl.")
        with installer_file:
            installer = installer_file.read().decode("latin-1")

    match = re.search(rf"""(?m)^my \$HPS_VER\s*=\s*(['"])({VERSION})\1;""", installer)
    if match is None:
        raise ValueError("Could not read HPS_VER from the CEWE installer.")
    return match[2]


def linux_archives(version):
    index = fetch(f"{SERVER}{DM_PATH}/{CLIENT}-index-{version}.txt")
    channel_names = {"1320-de_DE": "dm", "generic-data": "generic"}
    archive_path = re.compile(
        rf"/?download/Data/(1320-de_DE|generic-data)/hps/{re.escape(version)}/"
        rf"{CLIENT}-([a-z0-9_-]+)-{re.escape(version)}_([0-9a-f]+)\.7z"
    )

    archives = {}
    for line in index.splitlines():
        fields = line.decode("latin-1").split(";")
        if fields[-1] not in ("l64", "a"):
            continue
        path = fields[0]
        match = archive_path.fullmatch(path)
        if len(fields) != 4 or match is None:
            raise ValueError(f"Unexpected archive path in the CEWE index ({path}).")
        channel, component, upstream_id = match.groups()
        if component in archives:
            raise ValueError(f"Duplicate archive in the CEWE index ({component}).")
        archives[component] = (channel_names[channel], upstream_id, path)

    if not {"linuxexe64", "linuxlib64"} <= archives.keys():
        raise ValueError("The CEWE index is missing Linux x86_64 archives.")
    return archives


def prefetch_hash(path):
    url = f"{SERVER}/{path.lstrip('/')}"
    result = subprocess.run(
        ["nix", "store", "prefetch-file", "--json", url],
        check=True,
        stdout=subprocess.PIPE,
        text=True,
    )
    return json.loads(result.stdout)["hash"]


def update(package):
    original = package.read_text(encoding="utf-8")
    versions = PACKAGE_VERSION.findall(original)
    if len(versions) != 1 or len(SOURCES.findall(original)) != 1:
        raise ValueError("Could not locate the version and srcs in package.nix.")

    current = versions[0]
    latest = installer_version()
    if tuple(map(int, latest.split("."))) <= tuple(map(int, current.split("."))):
        print(f"No newer version available (package {current}, CEWE installer {latest}).")
        return

    print(f"Updating dm-fotowelt from {current} to {latest}.", flush=True)
    sources = ["  srcs = ["]
    for component, (channel, upstream_id, path) in linux_archives(latest).items():
        print(f"Fetching {component}…", flush=True)
        hash_value = prefetch_hash(path)
        sources.extend([
            f'    ({channel} "{component}" "{upstream_id}"',
            f'      "{hash_value}"',
            "    )",
        ])
    sources.append("  ];")

    updated = PACKAGE_VERSION.sub(f'  version = "{latest}";', original)
    updated = SOURCES.sub("\n".join(sources), updated)
    with TemporaryDirectory(dir=package.parent) as temp:
        replacement = Path(temp) / package.name
        replacement.write_text(updated, encoding="utf-8")
        replacement.chmod(package.stat().st_mode)
        replacement.replace(package)
    print(f"Updated {package.name} to {latest}.")


if __name__ == "__main__":
    try:
        update(Path(__file__).resolve().with_name("package.nix"))
    except (OSError, ValueError, KeyError, tarfile.TarError, subprocess.SubprocessError) as error:
        sys.exit(f"Update failed ({error}).")
