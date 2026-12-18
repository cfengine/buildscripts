#!/usr/bin/env bash
set -e

shellcheck_dirs() {
  local rc=0
  while read -r file; do
      shellcheck --external-sources --source-path=build-scripts "$file" || rc=1
  done < <(grep -Erl '^(#!/(bin|usr/bin)/(env )?(sh|bash))' "$1")
  return $rc
}

shellcheck_dirs build-scripts/
shellcheck_dirs deps-packaging/cache-sftp
shellcheck_dirs deps-packaging/pkg-cache

# some dirs are "dirty" aka need some work so don't fail on those yet
shellcheck_dirs ci/ packaging/ || true

cfengine format --check
cfengine lint --strict no ./
