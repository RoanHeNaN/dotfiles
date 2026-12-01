---
name: local-db-cluster
description: >-
  Spin up, manage, and inspect a local Doris or ClickHouse cluster for debugging
  freshly built code. Use when the user wants to start/stop/restart/rebuild a
  local Doris (FE/BE) or ClickHouse (+ ZooKeeper, MinIO/S3) cluster, build or deploy a
  newly built binary into the workspace, connect a SQL client, check ports or
  status, or otherwise drive the cluster commands provided by ~/code/dotfiles
  (build-ch, deploy-ch, start-ch, rebuild-doris, client-doris, client-ch, etc.).
---

# local-db-cluster

Drive the local Doris / ClickHouse clusters that this machine's dotfiles
(`~/code/dotfiles`) provision, so you can run code you just built and debug it.

All commands below are scripts in `~/code/dotfiles/bin` (on `PATH`). Matching
shell functions with underscores (`start_ch`, `rebuild_doris`, …) exist after
`source ~/.bashrc`. When running from a non-interactive shell, call the
`bin/` scripts directly (e.g. `~/code/dotfiles/bin/start-ch`).

Run `dothelp` for the full command index, `help-doris` / `help-ch` for
component detail.

## Picking the workflow

- Debugging **Doris** (FE/BE, Java + C++) → see "Doris".
- Debugging **ClickHouse** (C++) → see "ClickHouse".
- Ask the user which, and whether they've already built the code, if unclear.

---

## Doris

Workspace: `~/workspace/doris/{fe,be}`. The workspace's `bin/` and `lib/` are
symlinks into the build output at `~/code/doris/output/{fe,be}`, so a rebuild
of the source is picked up automatically once the workspace exists.

### First-time / after-clean setup
1. Build Doris so `~/code/doris/output/{fe,be}` exist (user does this).
2. Create the workspace (symlinks output in, copies conf/meta):
   `bash ~/code/dotfiles/install/doris-workspace.sh`

### Bring the cluster up (destroy + rebuild, the usual debug reset)
`rebuild-doris [-y]` — stops FE/BE, wipes metadata + storage + logs,
re-creates dirs, forces `priority_networks = 127.0.0.1/8`, starts FE, waits
for it, starts BE, and registers the BE. Use `-y` to skip the confirm prompt.
This is the go-to when you want a clean cluster against newly built binaries.

### Incremental control (keep data)
- `restart-fe` / `restart-be` — restart one daemon (defaults to `--daemon`).
- `add-be [host] [heartbeat_port]` — `ALTER SYSTEM ADD BACKEND` (defaults
  `127.0.0.1` + `heartbeat_service_port` from `be.conf`).

### Inspect / query
- `ports-doris` — print FE (http/rpc/query/edit_log) and BE ports.
- `client-doris [mysql args...]` — `mysql -h127.0.0.1 -P<query_port> -uroot`.
  e.g. `client-doris -e "SHOW BACKENDS\G"`.

### Logs
FE: `~/workspace/doris/fe/log/`  BE: `~/workspace/doris/be/log/`.

---

## ClickHouse

Workspace: `~/workspace/clickhouse`. The binary is a symlink at
`~/workspace/clickhouse/bin/clickhouse` pointing at the built binary
(`~/code/ClickHouse/build/programs/clickhouse` by default). A multi-node
cluster (node1/node2) uses ZooKeeper; a single node does not.

### Build and deploy a freshly built binary
`build-ch debug [target]` — configures `~/code/ClickHouse/build-debug` with
`-O0 -g` and builds the target (`clickhouse` by default).

`build-ch release [target]` — builds the existing `~/code/ClickHouse/build`
tree, configuring it as `RelWithDebInfo` only if missing.

`deploy-ch [debug|release] [override]` — prepares the workspace layout and
re-links `bin/clickhouse` to the built binary (`debug` →
`build-debug/programs/clickhouse`, `release` → `build/programs/clickhouse`).
**Re-run this whenever you rebuild ClickHouse** so the new binary is used.
`override` deletes workspace `storage/`, `logs/`, `run/` first; it refuses if
any node is running or the target binary is missing.

`deploy-zk [override]` — checks the ZooKeeper install/config and creates data
dirs; `override` wipes ZK data/txn-log/logs (refuses while ZK is running).

### Bring it up
- `start-zk` — start ZooKeeper (needed only for the node1/node2 cluster).
- `start-ch [all|node1|node2|single]` — start node(s). Default is `all` when
  node configs exist, else `single`. For a replicated cluster start ZK first.
- `restart-ch [TARGET]` / `stop-ch [--force] [TARGET]`.

### Inspect / query
- `status-ch [TARGET]` — pid / http / tcp ports per node. `status-zk` for ZK.
- `client-ch [node1|node2|single] [clickhouse-client args...]` — connects via
  the workspace binary to that node's TCP port (default `node1`).

### S3 / MinIO disk testing (optional)
1. `deploy-minio` then `start-minio` (api `19900`, console `19901`; creates bucket).
2. `configure-ch-s3-minio [single|node1|node2|all]` — rewrite each node's
   `<storage_configuration>` to use MinIO as an S3 disk + 10Gi local cache
   (per-node prefix). Backs up the config first.
3. `restart-ch <node>` to apply.
- `status-minio` / `stop-minio` / `restart-minio` to manage MinIO.

### Logs
`~/workspace/clickhouse/logs/<node>/{stdout,stderr}.log` plus the paths in
each `conf/*.xml`.

---

## Environment overrides

ClickHouse: `CLICKHOUSE_WORKSPACE`, `CLICKHOUSE_BINARY`, `CLICKHOUSE_BUILD_DIR`,
`ZOOKEEPER_HOME`. Doris rebuild timeout: `DORIS_REBUILD_FE_TIMEOUT` (default 30s).
ClickHouse S3 cache size: `CH_S3_CACHE_SIZE` (default `10Gi`).

## Tips
- If a command "is not found" interactively, run `source ~/.bashrc`.
- Don't run `rebuild-doris` without warning the user — it destroys all local
  cluster data. Prefer `-y` only when the user explicitly wants a clean reset.
- After a code rebuild: ClickHouse needs `deploy-ch`; Doris picks up new
  artifacts automatically via the output symlinks (just restart / rebuild).
