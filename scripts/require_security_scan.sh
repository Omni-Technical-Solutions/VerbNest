#!/usr/bin/env bash
# The release gate: a release build or package is not made unless
# scripts/security_scan.sh passes (docs/release/checklist.md, phase-commit step
# 8c). Sourced by the release scripts (notarize_macos.sh, package_macos.sh,
# package_linux.sh, package_windows.sh), not by build.sh, so ordinary
# development builds are not slowed down.
#
# A pass is remembered for the same commit for 2 hours (.git/security_scan.ok),
# so notarising, packaging and the store builds of one release run the scan
# once. A new commit, or a later hour, runs it again: advisories appear between
# two releases.
#
# SKIP_SECURITY_SCAN=1 skips it with a loud warning (use only for a build that
# will not be published; the release rule in the checklist still applies).
#
# Usage: scripts/require_security_scan.sh   (exit 0 = passed or skipped)
set -u
cd "$(git rev-parse --show-toplevel)"

if [ "${SKIP_SECURITY_SCAN:-}" = 1 ]; then
  echo "WARNING: SKIP_SECURITY_SCAN=1: the security scan was NOT run. Do not publish this build." >&2
  exit 0
fi

stamp="$(git rev-parse --git-dir)/security_scan.ok"
head="$(git rev-parse HEAD)"
now="$(date +%s)"
if [ -f "$stamp" ]; then
  read -r sha when < "$stamp" || true
  if [ "${sha:-}" = "$head" ] && [ $((now - ${when:-0})) -lt 7200 ]; then
    echo "security scan: passed for $head (cached, under 2 hours old)"
    exit 0
  fi
fi

if scripts/security_scan.sh; then
  echo "$head $now" > "$stamp"
  exit 0
fi
rm -f "$stamp"
echo >&2
echo "Release build refused: the security scan failed. Fix every finding (see above), commit the fix, run again." >&2
echo "(A build that will not be published can set SKIP_SECURITY_SCAN=1.)" >&2
exit 1
