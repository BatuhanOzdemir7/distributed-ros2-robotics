#!/usr/bin/env bash
set -euo pipefail

usage() {
  printf 'Usage: %s <experiment-id> key=value [key=value ...]\n' "$0" >&2
  printf 'Example: %s E5 loss=5 qos=reliable depth=10\n' "$0" >&2
}

if (( $# < 2 )); then
  usage
  exit 2
fi

experiment_id="$1"
if [[ ! "$experiment_id" =~ ^E[0-9]+$ ]]; then
  printf 'Invalid experiment id: %s (expected E followed by digits)\n' "$experiment_id" >&2
  usage
  exit 2
fi
shift

declare -A seen_keys=()
for argument in "$@"; do
  if [[ "$argument" != *=* ]]; then
    printf 'Invalid argument: %s (expected key=value)\n' "$argument" >&2
    usage
    exit 2
  fi

  key="${argument%%=*}"
  value="${argument#*=}"
  if [[ ! "$key" =~ ^[a-zA-Z][a-zA-Z0-9_]*$ || -z "$value" ]]; then
    printf 'Invalid argument: %s (key and value must be non-empty)\n' "$argument" >&2
    usage
    exit 2
  fi
  if [[ -n "${seen_keys[$key]:-}" ]]; then
    printf 'Duplicate argument key: %s\n' "$key" >&2
    usage
    exit 2
  fi
  seen_keys["$key"]=1
done

printf 'Arguments validated for %s. Experiment execution will be added later.\n' "$experiment_id"
