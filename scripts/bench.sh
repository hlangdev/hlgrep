#!/usr/bin/env sh
set -eu

BIN="${BIN:-./build/hlgrep}"
TREE="${TREE:-.}"
if [ ! -x "$BIN" ]; then
  echo "error: build hlgrep first (make build)" >&2
  exit 1
fi

python3 - "$BIN" "$TREE" << 'PY'
import os, sys, subprocess, time, statistics

bin_path = sys.argv[1]
tree = sys.argv[2]
log = "/tmp/hlgrep_bench_50mb.log"

if not os.path.exists(log) or os.path.getsize(log) < 50_000_000:
    lines = [
        "2026-12-23T01:00:01Z INFO  worker-04 processed request id=8849201 latency_ms=1.42 status=200\n",
        "2026-12-23T01:00:02Z DEBUG cache-hit key=session:994120 ttl=3600 region=us-east-1\n",
        "2026-12-23T01:00:03Z INFO  scheduler tick active=128 queued=4 mem_kib=14820\n",
        "2026-12-23T01:00:04Z WARN  retry attempt=1 endpoint=/v1/ingest status=429\n",
        "2026-12-23T01:00:05Z INFO  compaction completed segments=12 reclaimed_mb=48.2\n",
    ]
    rare = "2026-12-23T01:00:09Z ERROR fatal_timeout node=shard-07 code=504 latency_ms=4912.8\n"
    buf = []
    sz = 0
    i = 0
    while sz < 52_428_800:
        ln = rare if (i % 1000 == 777) else lines[i % len(lines)]
        buf.append(ln)
        sz += len(ln)
        i += 1
    with open(log, "w") as f:
        f.write("".join(buf))
print(f"Prepared {log}: {os.path.getsize(log):,} bytes")

def bench(name, cmd, warmup=2, runs=7):
    for _ in range(warmup):
        subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
    times = []
    out_bytes = 0
    for _ in range(runs):
        t0 = time.perf_counter()
        r = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
        dt = (time.perf_counter() - t0) * 1000.0
        times.append(dt)
        out_bytes = len(r.stdout)
    med = statistics.median(times)
    print(f"  {name:24s} median={med:7.2f} ms  min={min(times):7.2f} ms  out={out_bytes} B  samples={[round(x,2) for x in times]}")
    return med

print("=== Workload 1: 50 MiB log, literal (-F -c 'ERROR fatal_timeout') ===")
m_h = bench("hlgrep -F -c", [bin_path, "-F", "-c", "ERROR fatal_timeout", log])
m_g = bench("grep -F -c", ["grep", "-F", "-c", "ERROR fatal_timeout", log])
print(f"  -> speedup vs GNU grep: {m_g / m_h:.2f}x")

print("\n=== Workload 2: 50 MiB log, regex (-c 'ERROR .*code=504') ===")
m_h2 = bench("hlgrep -c regex", [bin_path, "-c", "ERROR .*code=504", log])
m_g2 = bench("grep -E -c", ["grep", "-E", "-c", "ERROR .*code=504", log])
print(f"  -> speedup vs GNU grep: {m_g2 / m_h2:.2f}x")

print(f"\n=== Workload 3: Directory tree ({tree}, -l 'with_arena') ===")
m_h3 = bench("hlgrep -l tree", [bin_path, "-l", "with_arena", tree])
m_g3 = bench("grep -rl tree", ["grep", "-rl", "--exclude-dir=.git", "--exclude-dir=build", "with_arena", tree])
print(f"  -> speedup vs GNU grep: {m_g3 / m_h3:.2f}x")
PY
