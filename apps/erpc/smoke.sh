#!/usr/bin/env bash
# Run against a private instance after its initial upstream discovery.
set -euo pipefail
base=${1:-http://127.0.0.1:4000/proposalsapp/evm}

rpc() {
  curl -fsS --max-time 85 -H 'Content-Type: application/json' \
    --data "$(jq -cn --arg method "$2" --argjson params "$3" \
      '{jsonrpc:"2.0",id:1,$method,$params}')" "$base/$1" |
    jq -ce 'if .error then error(.error.message) else .result end'
}

# Each historical window crosses two split boundaries. Pin the ordered log
# contents agreed by independent providers, excluding provider-specific fields.
check_logs() {
  local chain=$1 address=$2 start=$3 expected=$4 params digest
  printf -v params '[{"address":"%s","fromBlock":"0x%x","toBlock":"0x%x"}]' \
    "$address" "$start" "$((start + 4000))"
  digest=$(rpc "$chain" eth_getLogs "$params" |
    jq -ceS 'select(length>0)|map([.blockHash,.transactionHash,.logIndex,.topics,.data])' |
    sha256sum)
  if [[ ${digest%% *} != "$expected" ]]; then
    echo "Unexpected logs for chain $chain at block $start" >&2
    exit 1
  fi
  echo "Chain $chain historical logs OK"
}

[[ $(rpc 1 eth_chainId '[]') == '"0x1"' ]]
[[ $(rpc 42161 eth_chainId '[]') == '"0xa4b1"' ]]
rpc 1 eth_call '[{"to":"0x408ed6354d4973f66138c91495f2f2fcbd8724c3","data":"0xda35c664"},"latest"]' |
  jq -e 'test("^0x[0-9a-fA-F]{64}$") and test("[1-9a-fA-F]")' >/dev/null
check_logs 1 0x1f9840a85d5af5bf1d1762f925bdaddc4201f984 26711000 \
  52099315c8817ab5215d908ab53ff2c2fcb9d939806d331fe17c0d1c6b297349
check_logs 42161 0x912ce59144191c1204e64559fe8253a0e49e6548 536892547 \
  d85e5a8ad4fc2e6c8cc223aa6d2f65ae5002c79bfe4055683fa8f87c76c5ae08
