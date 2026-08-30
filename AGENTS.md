# Agent Handoff: Kawari 7.55h2 Docker Deployment

## Objective

- **Confirmed:** This repository's active implementation is Kawari, not Sapphire.
- **Confirmed:** The first acceptance milestone is to run Kawari in Docker and connect the installed Windows FFXIV client through Astra, enter a world, move in the initial zone, remain connected for at least 60 seconds, and log out cleanly.
- **Confirmed:** No Sapphire compatibility, migration, or legacy service layout is required.

## Version and Repository Baseline

- **Confirmed:** Active branch: `codex/docker-7.55h2`.
- **Confirmed:** Historical Sapphire rollback remains only on local `master` at `674ec684c7e8b751c8fc02ddf6ef9261322f0293`.
- **Confirmed:** Kawari base commit: `95e695a950d317a520c0624bd334b0b39a8c0b46`.
- **Confirmed:** Upstream remote: `https://github.com/redstrate/Kawari.git`.
- **Confirmed:** Fork/origin: `https://github.com/anikatoblue/Kawari.git`; only `codex/docker-7.55h2` was pushed and the local feature branch tracks that remote branch.
- **Confirmed:** Target game version: `2026.08.11.0000.0000` (7.55h2), program version `13841312`.
- **Confirmed:** Target boot version: `2026.07.13.0000.0001`.
- **Confirmed:** EX1: `2026.07.03.0000.0000`; EX2: `2026.07.06.0000.0000`; EX3/EX4/EX5: `2026.08.11.0000.0000`.
- **Confirmed:** Installed game directory: `C:\SquareEnix\FINAL FANTASY XIV - A Realm Reborn\game`.
- **Confirmed:** Oodle source is WorkingRobot/OodleUE release `2026-06-04-1357`, asset `clang-x64-release.zip`.
- **Confirmed:** Kawari workspace version is 7.55.2. Oodle archive SHA-256 is `6f1faacc3064c4db4e3cd772cd9ae6ef29d65df3f36744d59555e2b8b44bb3a4`.
- **Confirmed:** Rust is pinned to 1.98.0 in `rust-toolchain.toml` and the Docker builder image.

## Architecture

- **Confirmed:** Root `Dockerfile` builds the full Cargo workspace with Rust 1.98.0 and `--locked --release --features oodle`, after running source tests.
- **Confirmed:** Root `docker-compose.yml` runs the `kawari-run` supervisor as one local-only `server` service.
- **Confirmed:** Game data is mounted read-only at `/game`.
- **Confirmed:** Runtime state uses named volume `kawari-755h2_state` at `/var/lib/kawari`; this includes `login.db`, `world.db`, navimeshes, backups, patches, and temporary files.
- **Confirmed:** TCP ports 21057-21065 bind only to host `127.0.0.1`; world health is checked on port 21064.
- **Confirmed:** The runtime root filesystem is read-only and the process runs as UID/GID 10001.
- **Confirmed:** Kawari reads `config.yaml` from its working directory. Its SQLite databases and other relative state are also written to that directory.
- **Confirmed:** `.env` selects the Windows game directory and optional config path. Compose mounts that config read-only as `/var/lib/kawari/config.yaml`; `docker-entrypoint.sh` creates state directories and links packaged resources and Oodle into the working directory.
- **Confirmed:** `.gitattributes` forces LF checkouts for shell entrypoints and Dockerfiles so Windows Git settings cannot introduce a broken CRLF shebang into the Linux image.
- **Confirmed:** `kawari-run` starts the admin, frontier, launcher, lobby, login, patch, web, and world executables concurrently.

## Commands

Commands below are updated as they become verified.

- **Confirmed build:** `docker compose build --no-cache server`
- **Confirmed start:** `./scripts/start.ps1` (or `./scripts/start.ps1 -NoBuild` after a successful build).
- **Confirmed status:** `docker compose ps`.
- **Confirmed logs:** `docker compose logs --no-color server`.
- **Confirmed stop:** `./scripts/stop.ps1` preserves the state volume.
- **Confirmed reset:** `./scripts/reset.ps1`; interactive use requires typing `RESET`, while automation may explicitly pass `-Force`. The helper removed only the Compose stack and `kawari-755h2_state`, and the next start recreated healthy fresh databases.
- **Confirmed source tests:** `cargo test --locked`
- **Confirmed Compose validation:** `docker compose config --quiet`

## Windows Client Setup

- **Confirmed:** `scripts/preflight.ps1` verifies `ffxivgame.ver`, `ffxivboot.ver`, and expansion version files before starting Compose.
- **Confirmed:** `scripts/hosts.ps1` manages a tagged hosts-file block and takes a backup before editing.
- **Confirmed:** The hosts helper preserves the original encoding, line endings, trailing-newline state, and unrelated entries. An elevated install/status/remove cycle restored the hosts file byte-for-byte to its backup.
- **Confirmed:** Managed hostnames are `admin.ffxiv.localhost`, `ffxiv.localhost`, `launcher.ffxiv.localhost`, `config-dl.ffxiv.localhost`, `frontier.ffxiv.localhost`, `patch.ffxiv.localhost`, `ffxiv-login.square.localhost`, and `dctravel.ffxiv.localhost`; all resolve to `127.0.0.1` for local testing.
- **Pending:** Use an experimental Windows Astra build, register a disposable local account at `http://ffxiv.localhost:21062`, set that as Astra's server URL, and download the server configuration.

## Validation State

- **Confirmed:** The repository was clean before branch replacement.
- **Confirmed:** The active tree is the pinned Kawari source and contains no Sapphire wrapper files.
- **Confirmed:** Kawari's committed constants match the installed 7.55h2 client versions.
- **Confirmed:** `cargo test --locked` passed the complete workspace suite during the clean Docker build (70 core, 1 lobby, 4 login, 1 patch, and 23 world tests; no failures).
- **Confirmed:** The pinned Oodle archive SHA-256 is `6f1faacc3064c4db4e3cd772cd9ae6ef29d65df3f36744d59555e2b8b44bb3a4`.
- **Confirmed:** `cargo build --locked --release --features oodle` completed with Rust 1.98.0 during the clean image build.
- **Confirmed:** `docker compose config --quiet` and `docker compose build --no-cache server` completed successfully.
- **Confirmed:** The container runs as UID/GID 10001 with a read-only root filesystem, no new privileges, a writable state volume, and a read-only `/game` mount.
- **Confirmed:** All eight supervisor children start without panic. Docker reaches `healthy`, and `http://127.0.0.1:21064/healthcheck` returns HTTP 200 with body `1`.
- **Confirmed:** The web root, setup, login, and registration pages return HTTP 200 on their configured ports.
- **Confirmed:** `login.db` and `world.db` were created as valid SQLite databases. Both retained byte-identical SHA-256 values through a complete helper-driven Compose down/up cycle.
- **Confirmed:** The initial Oodle loader failure was corrected by linking the packaged `liboodle-network-shared.so` under the exact name expected by the child processes; the clean restart has no unresolved server-side failure.
- **Confirmed:** The elevated hosts install/status/remove cycle succeeded, flushed DNS, removed the managed block, and restored the original hosts file byte-for-byte.
- **Confirmed:** The destructive reset helper was tested against test-only databases with no user account or character. The deleted test state is not recoverable, and a subsequent `./scripts/start.ps1 -NoBuild` created a fresh healthy volume and migrations.
- **Pending:** Astra login, character creation/selection, world entry, movement, 60-second stability, and clean logout.
- **Pending reproduction:** Start with `./scripts/start.ps1`, install hosts with elevated `./scripts/hosts.ps1 -Action Install`, open `http://ffxiv.localhost:21062/setup`, register a disposable account, download the server configuration in an experimental Windows Astra build, and launch the installed client. Record any panic, disconnect, or unknown/wrong opcode from `docker compose logs --no-color server` as a failed milestone.

## Security and Repository Hygiene

- Never commit credentials, passwords, session IDs, packet captures, game files, SQLite databases, navimeshes, Oodle binaries, or generated client arguments.
- Use a disposable local Kawari account; do not reuse Square Enix credentials.
- Bind all published services to loopback unless the project scope is explicitly changed.
- Treat persisted Kawari data as experimental and disposable.
- Keep the Oodle release and SHA-256 pinned in the Docker build; do not use an unversioned `latest` download.

## Research References

- Kawari: <https://github.com/redstrate/Kawari>
- Kawari setup: <https://github.com/redstrate/Kawari/tree/master/docs/src/setup>
- Astra: <https://github.com/redstrate/Astra>
- OodleUE: <https://github.com/WorkingRobot/OodleUE/releases/tag/2026-06-04-1357>
- Current opcodes: <https://github.com/karashiiro/FFXIVOpcodes>
- Opcode diff tooling: <https://github.com/xivdev/opcodediff>
- EXD schemas: <https://github.com/xivdev/EXDSchema>
- Dalamud reverse engineering: <https://dalamud.dev/plugin-development/reverse-engineering/>
- Local FFXIV datamining checkout: `C:\Users\Ani\IdeaProjects\ffxiv-datamining`

## Rollback and Cleanup

- Stop containers with `docker compose down`.
- Remove the managed hosts-file block with elevated `./scripts/hosts.ps1 -Action Remove` before returning to retail services.
- Do not remove the named state volume during ordinary shutdown.
- Delete disposable state with `./scripts/reset.ps1` only after its explicit confirmation; remove the local image separately with `docker image rm kawari:7.55h2` if a complete Docker cleanup is required.
- Switch back to local `master` only if the historical Sapphire wrapper is explicitly needed; no Sapphire files are maintained on this branch.
