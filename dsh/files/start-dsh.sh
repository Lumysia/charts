#!/usr/bin/env bash
set -euo pipefail

host="${DSH_LISTEN_HOST:-$(hostname -i | awk '{print $1}')}"
args=(--profile "${DSH_PROFILE:-web}" --no-open --host "$host" --port "${DSH_PORT:-3080}")
[ -n "${DSH_PUBLIC_URL:-}" ] && args+=(--public-url "$DSH_PUBLIC_URL")
for authority in ${DSH_TRUSTED_HOSTS:-}; do
    args+=(--trusted-host "$authority")
done

cd "$HOME"
pre_start="${DSH_HOME:-$HOME/.dsh}/pre-start"
if [ -x "$pre_start" ]; then
    "$pre_start" || echo "pre-start exited with $?; starting DSH anyway" >&2
fi
exec dsh "${args[@]}"
