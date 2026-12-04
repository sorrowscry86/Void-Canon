#!/usr/bin/env bash
set -u

repo_root="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$repo_root"

check() {
  local label="$1"
  shift
  if "$@" >/dev/null 2>&1; then
    printf 'OK   %s\n' "$label"
  else
    printf 'MISS %s\n' "$label"
  fi
}

printf 'Void Canon environment probe\n\n'
check 'git' git --version
check 'java' java -version
check 'Gradle wrapper' ./gradlew --version
check 'Node.js' node --version
check 'npm' npm --version

if [[ -n "${ANDROID_HOME:-}" || -n "${ANDROID_SDK_ROOT:-}" ]]; then
  printf 'INFO Android SDK path: %s\n' "${ANDROID_HOME:-${ANDROID_SDK_ROOT}}"
else
  printf 'MISS Android SDK path (set ANDROID_HOME or ANDROID_SDK_ROOT)\n'
fi

printf '\nRepository: %s\n' "$repo_root"
printf 'Branch: %s\n' "$(git branch --show-current || true)"
printf 'Commit: %s\n' "$(git rev-parse --short HEAD 2>/dev/null || true)"
