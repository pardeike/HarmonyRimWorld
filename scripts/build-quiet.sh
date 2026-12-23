#!/usr/bin/env bash
# Builds the 1.7 mod offline from the downloaded Harmony packages, runs both runtime
# smoke checks and writes the ZIP in dist/. Only the Release configuration exists.
# With RIMWORLD_MOD_DIR set, it also installs the mod.
# Prints "ok", or the failed step and the log path.
# scripts/build-release.sh is the command that first downloads the newest Harmony.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"
export PYTHONDONTWRITEBYTECODE=1
mkdir -p .builds
log="$root/.builds/build.log"
exec 3>&1
exec >"$log" 2>&1
step="arguments"
child=""
finish() {
	local status=$?
	if ((status == 0)); then
		printf 'ok\n' >&3
	else
		printf 'Failed: %s (exit %s). Log: %s\n' "$step" "$status" "$log" >&3
		tail -25 "$log" >&3
	fi
}
cancel() {
	if [[ -n "$child" ]]; then
		kill -TERM -- "-$child" 2>/dev/null || true
		wait "$child" 2>/dev/null || true
	fi
	exit "$1"
}
# A job of its own gives each step a process group, so a cancellation also reaches dotnet.
set -m
run() {
	step="$1"
	shift
	"$@" &
	child=$!
	wait "$child"
	child=""
}
trap finish EXIT
trap 'cancel 130' INT
trap 'cancel 143' TERM

case "$*" in
	"" | "-c Release") ;;
	*)
		printf 'The only option is -c Release. Set RIMWORLD_MOD_DIR in the environment to install the mod.\n'
		exit 2
		;;
esac

if [[ -n "${RIMWORLD_MOD_DIR:-}" ]]; then
	run "build, smoke checks and deploy" scripts/build-offline.sh
else
	run "build and smoke checks" scripts/build-offline.sh --no-deploy
fi
