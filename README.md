# helios-arena

Benchmark harness for comparing the disaggregated database
[Helios](https://github.com/Noxy3301/helios) against MySQL, TiDB, and others.

## Matrix

| Axis | Values |
|---|---|
| Workload | TPC-C, TPC-H, TATP |
| Optimization | Batched, Prefetch |
| Distance | Local, Remote |

## Quick Start

```bash
git submodule update --init --recursive   # fetch targets into third_party/

bash targets/mysql/up.sh                   # bring a target up
bash targets/mysql/down.sh                 # and down
```
