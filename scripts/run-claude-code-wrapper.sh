#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
ENV_FILE="${CLAUDE_CODE_WRAPPER_ENV_FILE:-${ROOT_DIR}/.env.claude-code-wrapper}"

if [[ -f "${ENV_FILE}" ]]; then
  set -a
  # shellcheck disable=SC1090
  source "${ENV_FILE}"
  set +a
fi

: "${OPENAI_COMPAT_API_BASE:=${CLAUDE_CODE_WRAPPER_API_BASE:-http://localhost:8000/v1}}"
: "${OPENAI_COMPAT_API_KEY:=${CLAUDE_CODE_WRAPPER_API_KEY:-x}}"
: "${CLAUDE_CODE_WRAPPER_API_BASE:=${OPENAI_COMPAT_API_BASE}}"
: "${CLAUDE_CODE_WRAPPER_API_KEY:=${OPENAI_COMPAT_API_KEY}}"
: "${HARBOR_MODEL:=claude-code/claude-sonnet-4-5-20250929}"
: "${HARBOR_DATASET:=hello-world@1.0}"
: "${HARBOR_TASK:=}"

export OPENAI_COMPAT_API_BASE
export OPENAI_COMPAT_API_KEY
export CLAUDE_CODE_WRAPPER_API_BASE
export CLAUDE_CODE_WRAPPER_API_KEY

cd "${ROOT_DIR}"

if [[ $# -eq 0 ]]; then
  cmd=(
    harbor run
    -d "${HARBOR_DATASET}"
    --agent-import-path agent:AgentHarness
    -m "${HARBOR_MODEL}"
    -n 1
  )
  if [[ -n "${HARBOR_TASK}" ]]; then
    cmd+=(-t "${HARBOR_TASK}")
  fi
  exec "${cmd[@]}"
fi

exec harbor run \
  --agent-import-path agent:AgentHarness \
  -m "${HARBOR_MODEL}" \
  "$@"
