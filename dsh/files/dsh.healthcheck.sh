#!/usr/bin/env bash
set -euo pipefail
ss -Hltn "sport = :${DSH_PORT:-3080}" | grep -q .
