# targets/ — per-target adapters

Each subdirectory brings one comparison target up and down. Following
[ClickBench](https://github.com/ClickHouse/ClickBench), every target exposes the
**same scripts**, so the driver manages any target by folder name alone.

```
targets/
├── _common.sh   # shared helpers (sourced): log, port_listening, wait_for_port, write_pid, kill_by_pidfile, apt_missing
├── mysql/       # single MySQL (InnoDB) baseline  ← reference implementation
│   ├── prerequisites.sh setup.sh env.sh up.sh down.sh
├── tsurugi/     # Tsurugi single-node (own wire protocol — no MySQL/Postgres profile)
│   ├── prerequisites.sh setup.sh env.sh up.sh down.sh
├── helios/      # (to add — 2-stage: lineairdb-server :9999 then mysqld+plugin :3307)
└── tidb/        # (to add — also needs fixup.sh)
```

## Contract

Every `targets/<name>/` MUST provide:

| Script | Rules |
|---|---|
| `prerequisites.sh` | System packages for this target. Default: check and report only. **The only script allowed to sudo** (`--install`, or upstream installer where no dry-run exists). |
| `setup.sh` | Make the target runnable: build the submodule or fetch+install a release. Idempotent (skips when already built). Never sudo. |
| `env.sh` | Sourced by the others for config. When **executed directly**, prints `TARGET/HOST/PORT/EXTERNAL/DSN` (one `KEY=value` per line) to stdout for discovery. Keep stdout clean — use `log` (stderr). |
| `up.sh`  | **Idempotent**: no-op if our process is already up; refuse if the port is held by someone else. Returns only once the port accepts. Records each launched process with `write_pid` (or delegates to the target's own process manager, e.g. tgctl). |
| `down.sh`| Safe when already down. Stops every process it started (reverse order for multi-process targets like Helios). |

MAY provide `fixup.sh`: post-start corrections isolated to this target — e.g. TiDB's
`SET GLOBAL tidb_skip_isolation_level_check=1` (it rejects SERIALIZABLE otherwise,
docs/run-benchmarks.md §9). **The driver runs `fixup.sh` after `up.sh`; it must be idempotent.**

## Conventions

- **Ports** (no collisions): MySQL `3306`, Helios `3307`, TiDB `4000`, lineairdb-server `9999`, Tsurugi `12345`.
- **`EXTERNAL=true`** everywhere: benchrun.py always runs with `--external-server` (harness owns lifecycle).
- **Runtime state** (pidfiles/logs/sockets) → `$RUN_DIR` = `<repo>/.run/` (gitignored), one pidfile per process. Datadirs live next to their binary.
- **Installed artifacts**: source-built targets build inside their submodule; fetched releases go to `.install/<target>/` (gitignored). `env.sh` knows the paths either way.
- **Shared logic → `_common.sh`**, not copied per target.

## Add a target / try it

Copy `mysql/`, adjust `env.sh` (port, binary, DSN), rewrite `up.sh` to launch + `wait_for_port`, add `fixup.sh` only if needed.

```bash
bash targets/mysql/prerequisites.sh   # report missing packages (--install to fix, sudo)
bash targets/mysql/setup.sh           # build / fetch+install
bash targets/mysql/up.sh              # start
bash targets/mysql/env.sh             # show PORT/DSN
bash targets/mysql/down.sh            # stop
```
