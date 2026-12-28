#!/bin/sh
set -eu
base=http://127.0.0.1:4000
wget -q -O /dev/null "$base/healthcheck"

# The generic endpoint can pass with only non-log providers registered.
# Probe one known event per chain once per server start, including restarts.
started=$(awk '{print $22}' /proc/1/stat)
[ "$(cat /tmp/erpc-ready 2>/dev/null || true)" != "$started" ] || exit 0
probe() {
  payload=$(printf '{"jsonrpc":"2.0","id":1,"method":"eth_getLogs","params":[{"address":"%s","fromBlock":"%s","toBlock":"%s"}]}' "$2" "$3" "$3")
  wget -qO- --header='Content-Type: application/json' --post-data="$payload" "$base/proposalsapp/evm/$1" | grep -Fq "$4"
}
probe 1 0x1f9840a85d5af5bf1d1762f925bdaddc4201f984 0x19793d8 \
  0xba1d86aff811c045d1a32b39e152410c69e0c860989e76077d50a46c917134d6
probe 42161 0x912ce59144191c1204e64559fe8253a0e49e6548 0x20005496 \
  0x81f7f68b5864755da8e1ec1f7bed64c38ff9557a761d21161f3e056ef05cf9d6
echo "$started" > /tmp/erpc-ready
