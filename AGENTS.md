# Agent Handoff: Kawari 7.58h1 Docker Deployment

## Objective

- **Confirmed:** The first acceptance milestone is to run Kawari in Docker and connect the installed Windows FFXIV client through Astra, enter a world, move in the initial zone, remain connected for at least 60 seconds, and log out cleanly.

## Version and Repository Baseline

- **Confirmed:** Active branch: `docker-7.58h1`, kept up to date by merging upstream `master`. The previous 7.55h2 deployment remains on `master`.
- **Confirmed:** Last merged upstream commit: `abc21dda2c2cc2ad32ff7984664aec14d0ac0320` (2026-12-23).
- **Confirmed:** Upstream edits its only database migrations (`servers/world/migrations/current_world/up.sql` and `servers/login/migrations/current_login/up.sql`) in place, so an existing database never gets new columns. On every merge, diff those files and add missing columns by hand. Do not create backups for this project. The 2026-12-14 merge needed `house_interior.house_style INTEGER NOT NULL DEFAULT 1`.
- **Confirmed:** Upstream remote: `https://codeberg.org/redstrate/Kawari.git`. The GitHub repository `redstrate/Kawari` is no longer updated.
- **Confirmed:** Fork/origin: `https://github.com/anikatoblue/Kawari.git`.
- **Confirmed:** Target game version: `2026.11.25.0000.0000` (7.58h1).
- **Confirmed:** Target boot version: `2026.08.18.0000.0001`.
- **Confirmed:** EX1/EX2: `2026.10.29.0000.0000`; EX3/EX4/EX5: `2026.11.25.0000.0000`.
- **Confirmed:** Installed game directory: `C:\SquareEnix\FINAL FANTASY XIV - A Realm Reborn\game`.
- **Confirmed:** Oodle source is WorkingRobot/OodleUE release `2026-06-04-1357`, asset `clang-x64-release.zip`.
- **Confirmed:** Kawari workspace version is 7.58.1. Oodle archive SHA-256 is `6f1faacc3064c4db4e3cd772cd9ae6ef29d65df3f36744d59555e2b8b44bb3a4`.
- **Confirmed:** Rust is pinned to 1.100.1 in `rust-toolchain.toml` and the Docker builder image.

## Architecture

- **Confirmed:** Root `Dockerfile` builds the full Cargo workspace with Rust 1.100.1 and `--locked --release --features oodle`, after running source tests.
- **Confirmed:** Root `docker-compose.yml` runs the `kawari-run` supervisor as one local-only `server` service.
- **Confirmed:** Game data is mounted read-only at `/game`.
- **Confirmed:** Runtime state uses named volume `kawari-758h1_state` at `/var/lib/kawari`; this includes `login.db`, `world.db`, navimeshes, backups, patches, and temporary files.
- **Confirmed:** TCP ports 21057-21064 bind only to host `127.0.0.1`; world health is checked on port 21064.
- **Confirmed:** The runtime root filesystem is read-only and the process runs as UID/GID 10001.
- **Confirmed:** Kawari reads `config.yaml` from its working directory. Its SQLite databases and other relative state are also written to that directory.
- **Confirmed:** `.env` selects the Windows game directory and optional config path. Compose mounts that config read-only as `/var/lib/kawari/config.yaml`; `docker-entrypoint.sh` creates state directories and links packaged resources and Oodle into the working directory.
- **Confirmed:** `.gitattributes` forces LF checkouts for shell entrypoints and Dockerfiles so Windows Git settings cannot introduce a broken CRLF shebang into the Linux image.
- **Confirmed:** `kawari-run` starts the admin, frontier, lobby, login, patch, web, and world executables concurrently. Upstream removed the separate launcher server (port 21065) and its `launcher` config section.

## Commands

Commands below are updated as they become verified.

- **Confirmed build:** `docker compose build server`
- **Confirmed start:** `./scripts/start.ps1` (or `./scripts/start.ps1 -NoBuild` after a successful build).
- **Confirmed status:** `docker compose ps`.
- **Confirmed logs:** `docker compose logs --no-color server`.
- **Confirmed stop:** `./scripts/stop.ps1` preserves the state volume.
- **Confirmed reset:** `./scripts/reset.ps1`; interactive use requires typing `RESET`, while automation may explicitly pass `-Force`. The helper removed only the Compose stack and its state volume, and the next start recreated healthy fresh databases.
- **Confirmed source tests:** `cargo test --locked`
- **Confirmed Compose validation:** `docker compose config --quiet`

## Windows Client Setup

- **Confirmed:** `scripts/preflight.ps1` verifies `ffxivgame.ver`, `ffxivboot.ver`, and expansion version files before starting Compose.
- **Confirmed:** `scripts/hosts.ps1` manages a tagged hosts-file block and takes a backup before editing.
- **Confirmed:** The hosts helper preserves the original encoding, line endings, trailing-newline state, and unrelated entries. An elevated install/status/remove cycle restored the hosts file byte-for-byte to its backup.
- **Confirmed:** Managed hostnames are `admin.ffxiv.localhost`, `ffxiv.localhost`, `config-dl.ffxiv.localhost`, `frontier.ffxiv.localhost`, `patch.ffxiv.localhost`, `ffxiv-login.square.localhost`, and `dctravel.ffxiv.localhost`; all resolve to `127.0.0.1` for local testing.
- **Pending:** Use a Windows Astra build, register a disposable local account at `http://ffxiv.localhost:21062`, set that as Astra's server URL, and download the server configuration.

## Validation State

- **Confirmed:** The repository was clean before branch replacement.
- **Confirmed:** The active tree is the pinned Kawari source plus the Docker deployment files.
- **Confirmed:** Kawari's committed constants match the installed 7.58h1 client versions.
- **Confirmed:** `CI=1 cargo test --locked` passed the workspace suite during the 7.58h1 Docker build (73 core, 1 lobby, 4 login, and 39 world tests; no failures). `CI=1` matches upstream CI and skips tests that need game data, which is not available at image build time.
- **Confirmed:** The pinned Oodle archive SHA-256 is `6f1faacc3064c4db4e3cd772cd9ae6ef29d65df3f36744d59555e2b8b44bb3a4`.
- **Confirmed:** `cargo build --locked --release --features oodle` completed with Rust 1.100.1 during the 7.58h1 image build.
- **Confirmed:** `docker compose config --quiet` and `docker compose build --no-cache server` completed successfully.
- **Confirmed:** The container runs as UID/GID 10001 with a read-only root filesystem, no new privileges, a writable state volume, and a read-only `/game` mount.
- **Confirmed:** On 7.58h1, all seven supervisor children start without panic and `scripts/preflight.ps1` passes against the installed client. Docker reaches `healthy`, and `http://127.0.0.1:21064/healthcheck` returns HTTP 200 with body `1`.
- **Confirmed:** The web root, setup, login, and registration pages return HTTP 200 on their configured ports.
- **Confirmed:** `login.db` and `world.db` were created as valid SQLite databases. Both retained byte-identical SHA-256 values through a complete helper-driven Compose down/up cycle.
- **Confirmed:** The initial Oodle loader failure was corrected by linking the packaged `liboodle-network-shared.so` under the exact name expected by the child processes; the clean restart has no unresolved server-side failure.
- **Confirmed:** The elevated hosts install/status/remove cycle succeeded, flushed DNS, removed the managed block, and restored the original hosts file byte-for-byte.
- **Confirmed:** The destructive reset helper was tested against test-only databases with no user account or character. The deleted test state is not recoverable, and a subsequent `./scripts/start.ps1 -NoBuild` created a fresh healthy volume and migrations.
- **Confirmed:** Astra login and character creation work on 7.58h1 with the official Astra Windows CI build of commit `0c588a5`.
- **Confirmed:** Upstream commit `0c9c87f7` (warp refactor) broke quest scripts that pass `player.position` to `WarpBuilder:with_position`, causing a black loading screen after the second starting-city quest cutscene. `with_position` now also accepts `Position` userdata (`test_build_position_userdata`).
- **Confirmed:** Leaving a zone while standing in a running FATE crashed the client (`ffxiv_dx11.exe+17836F0`), because the server terminated the FATE director but left the FATEs on the client. `remove_actor_from_instance` now sends ActorControl 2357 (`RemoveFateContext`) for each FATE first. Automatic FATEs are also off in `config.yaml.example` (`world.spawn_fates: false`); `!fate <id>` still works.
- **Confirmed:** `world.aetheryte_positions` in `config.yaml.example` overrides where 11 Dawntrail aetherytes land, to match the benchmark zones in the client at `C:\SquareEnix\FFXIV Evercold Test`. Remove it when playing with the unmodified client. The matching aetheryte names come from `BenchFreeCam/tools/zonemod/add_maps.py`.
- **Confirmed:** Those landing positions work in-game.
- **Confirmed:** `!spawnmonster <BNpcBase> <ModelChara>` shows a monster with another model, for the benchmark creatures added to that client by `BenchFreeCam/tools/zonemod/creatures.py` (ModelChara 5029, 5030, 5031, 5037, 5045, 5054, 5055).
- **Confirmed:** `world.zone_weathers` in `config.yaml.example` limits which weathers the server picks for the four benchmark zones, because the client shows a black sky for weathers a zone doesn't define. The IDs are the ones `BenchFreeCam/tools/zonemod/build_test_install.py` was given with `--weather`, so change both together. A zone's weather is picked when its first player enters. Each zone is set to the one weather the benchmark's scenes use; the weather and time of day are in the `CTIS` part of `cut/ffxiv/benchm/*/*.cutb`, at 40 and 44 bytes into its data (time in minutes).
- **Confirmed:** `world.zone_exits` in `config.yaml.example` says where a zone exit leads, by exit range instance ID. The benchmark zones need it because the server reads the regular client's layers, which don't have their exits. `BenchFreeCam/tools/zonemod/exits.py` puts the two exits between Naglfar (1190) and Fargarth (1191) back into that client, and removes the invisible wall in front of Fargarth's.
- **Confirmed:** The client draws a black sky for weather 50 in Fargarth even though the zone defines it, so its frozen sky is sent as 2. Zones in `world.zone_weathers` are sent with `ZoneInitFlags::FORCE_WEATHER`, so that the client doesn't go back to the zone's regular weathers by itself.
- **Confirmed:** Leaving Fargarth crashed the client (`BGObject.CleanupRender+0x26B`). The client never initializes the glass entry in an object's list of mesh kinds, and calls it when the zone unloads. Only models with both glass and ordinary meshes are affected; `v7t1_k1_wal05` is the only one in the four benchmark zones, and `exits.py` removes its glass.
- **Confirmed:** The client adds the `EorzeanTimeOffset` value to its clock in Eorzean seconds (read from the 7.58h1 client code). `!settime 17:00` uses this.
- **Pending:** Compare the weathers of Naglfar, Hringhorni and the Snow Area with the benchmark trailer in-game.
- **Confirmed:** In-game, the exits between Naglfar and Fargarth work in both directions without a crash, and Fargarth shows its frozen sky.
- **Pending:** Test in-game that leaving a zone from inside a FATE (`!fate <id>`) no longer crashes.
- **Pending:** Re-test the second starting-city quest after the warp fix, 60-second stability, and clean logout.
- **Pending reproduction:** Start with `./scripts/start.ps1`, install hosts with elevated `./scripts/hosts.ps1 -Action Install`, open `http://ffxiv.localhost:21062/setup`, register a disposable account, download the server configuration in an experimental Windows Astra build, and launch the installed client. Record any panic, disconnect, or unknown/wrong opcode from `docker compose logs --no-color server` as a failed milestone.

## Security and Repository Hygiene

- Never commit credentials, passwords, session IDs, packet captures, game files, SQLite databases, navimeshes, Oodle binaries, or generated client arguments.
- Use a disposable local Kawari account; do not reuse Square Enix credentials.
- Bind all published services to loopback unless the project scope is explicitly changed.
- Treat persisted Kawari data as experimental and disposable.
- Keep the Oodle release and SHA-256 pinned in the Docker build; do not use an unversioned `latest` download.

## Research References

- Kawari: <https://codeberg.org/redstrate/Kawari>
- Kawari setup: <https://codeberg.org/redstrate/Kawari/src/branch/master/docs/src/setup>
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
- Delete disposable state with `./scripts/reset.ps1` only after its explicit confirmation; remove the local image separately with `docker image rm kawari:7.58h1` if a complete Docker cleanup is required.
