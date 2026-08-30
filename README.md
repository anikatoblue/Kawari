# Kawari

Modern server emulator for FFXIV. Updates on the project can be found [on my blog](https://redstrate.com/blog/series/kawari-progress-report/).

Kawari currently supports patch **7.55h2** (2026.08.11.0000.0000). We only support the Windows client. If you're looking for a 1.x server, check out our sister project [Kodama](https://codeberg.org/redstrate/Kodama).

To get started, there is a guide to [running Kawari in our documentation](https://docs.xiv.zone/kawari/setup/overview.html).

## Docker quick start for 7.55h2

This branch provides a local-only Docker deployment for the Windows 7.55h2 client. It builds Kawari from source, verifies a pinned OodleUE archive, mounts the installed game data read-only, and keeps accounts and characters in a Docker volume.

Requirements:

- Docker Desktop using Linux containers
- An installed FFXIV client at `2026.08.11.0000.0000`
- An experimental Windows build of [Astra](https://github.com/redstrate/Astra)

From PowerShell:

```powershell
Copy-Item .env.example .env
# Edit .env if the game is installed elsewhere.
./scripts/start.ps1
```

In elevated PowerShell, install the local hostname mappings:

```powershell
./scripts/hosts.ps1 -Action Install
```

After the container is healthy, open <http://ffxiv.localhost:21062/setup>, register a disposable local account, and use that URL as Astra's Server URL. Stop the server with `./scripts/stop.ps1`; add `-RemoveHosts` from an elevated shell to remove the hostname mappings. `./scripts/reset.ps1` explicitly deletes all persisted local server data.

See [AGENTS.md](AGENTS.md) for the current implementation and validation state.

## Features

It's hard to write down what we support, since the project is always in flux. But here's a basic idea of where we're at:
* The opening sequence
* Basic zone exploration
* Multiplayer
* Instanced content

If you want to implement something that's missing, [see our Contributing guide](https://docs.xiv.zone/kawari/contributing.html)!

## Credits & Thank You

* [Sapphire](https://github.com/SapphireServer/Sapphire) for reference.
* [iolite](https://github.com/0xbbadbeef/iolite) for inspiration & reference.
* [TemporalStasis](https://github.com/NotNite/TemporalStasis) for tooling and reference.
* [Project Chronofoil](https://github.com/ProjectChronofoil/) for easy packet capture.
* [FFXIVClientStructs](https://github.com/aers/FFXIVClientStructs/) for being an invaluable resource for the client's internals.

## License

This project is licensed under the [GNU Affero General Public License 3](LICENSE). Some code or assets may be licensed differently.
