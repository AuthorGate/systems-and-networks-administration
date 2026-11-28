#!/usr/bin/env bash
# Local demo on ONE laptop (no real cluster needed). Requires: nomad + docker installed.
# Usage:  ./scripts/dev-demo.sh
#
# The dev agent is started with config/dev.hcl so its datacenter ("hospital-dc1"),
# node class ("storage") and host volumes match what the job files ask for.
# Only the monitoring job is run: the HIS needs the hospital's file server and
# Nomad Variables, and the report job needs a private image.
set -euo pipefail

cd "$(dirname "$0")/.."

for tool in nomad docker; do
  command -v "$tool" >/dev/null || { echo "ERROR: '$tool' is not installed"; exit 1; }
done
docker info >/dev/null 2>&1 || { echo "ERROR: Docker is installed but not running"; exit 1; }

mkdir -p /tmp/medinomad/pacs /tmp/medinomad/backup

echo "==> Starting a single-node dev agent in the background"
nomad agent -dev -bind 0.0.0.0 -log-level INFO -config=config/dev.hcl > /tmp/nomad-dev.log 2>&1 &
AGENT_PID=$!
trap 'kill $AGENT_PID 2>/dev/null || true' EXIT

export NOMAD_ADDR=http://127.0.0.1:4646

echo "==> Waiting for the node to be ready"
for _ in $(seq 1 30); do
  if nomad node status 2>/dev/null | grep -q "hospital-dc1.*ready"; then break; fi
  sleep 2
done
nomad node status | grep -q "hospital-dc1.*ready" || {
  echo "ERROR: node did not become ready in datacenter hospital-dc1. See /tmp/nomad-dev.log"
  exit 1
}

echo "==> Validating every job file"
for f in jobs/*.nomad.hcl; do
  nomad job validate "$f"
done

echo "==> Running the monitoring job (system job, runs on every node)"
nomad job run jobs/monitor.nomad.hcl

echo "==> Status"
nomad job status node-exporter

echo "==> UI: http://127.0.0.1:4646   (Ctrl+C to stop the demo)"
wait $AGENT_PID
