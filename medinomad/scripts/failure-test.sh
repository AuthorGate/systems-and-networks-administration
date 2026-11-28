#!/usr/bin/env bash
# Failure test for the real cluster: simulate "a machine goes down" and watch Nomad react.
# Usage:  ./scripts/failure-test.sh <node-id>      (find ids with: nomad node status)
set -euo pipefail

NODE_ID="${1:?usage: failure-test.sh <node-id>}"

echo "==> Before: where is the HIS running?"
nomad job status his

echo "==> Draining node $NODE_ID (same effect as the machine leaving: work moves elsewhere)"
nomad node drain -enable -yes "$NODE_ID"

echo "==> Waiting 60s for rescheduling and health checks"
sleep 60

echo "==> After: HIS should still show 2 running allocations on OTHER nodes"
nomad job status his

echo "==> Restoring the node"
nomad node drain -disable "$NODE_ID"
nomad node eligibility -enable "$NODE_ID"
