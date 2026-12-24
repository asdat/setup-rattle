#!/usr/bin/env bash
# Exercise install.sh outside GitHub Actions with a harmless fixture binary.
# Needs Linux x86-64 with AVX2, Git and access to the pinned upstream revision
# (network, or a local mirror configured with git url.<mirror>.insteadOf).
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export RUNNER_TEMP=$tmp GITHUB_ENV=$tmp/env GITHUB_PATH=$tmp/path GITHUB_OUTPUT=$tmp/output
fixture=/usr/bin/true
digest=$(sha256sum "$fixture" | cut -d' ' -f1)
rejects() {
    local want=$1; shift
    if env "$@" bash "$here/install.sh" 2>"$tmp/err"; then
        echo "FAIL: accepted $*" >&2; exit 1
    fi
    grep -qF -- "$want" "$tmp/err" || { echo "FAIL: $* -> $(cat "$tmp/err")" >&2; exit 1; }
}
rejects 'checksum mismatch' BINARY="$fixture" EXPECTED="$(printf '%064d' 0)"
rejects 'lowercase SHA-256' BINARY="$fixture" EXPECTED="${digest^^}"
rejects 'lowercase SHA-256' BINARY="$fixture" EXPECTED=''
rejects 'HTTPS or an absolute path' BINARY="http://example.com/rattle" EXPECTED="$digest"
rejects 'HTTPS or an absolute path' BINARY="relative/rattle" EXPECTED="$digest"
rejects 'a digest requires a binary' BINARY='' EXPECTED="$digest"
BINARY=$fixture EXPECTED=$digest bash "$here/install.sh"
home=$(sed -n 's/^RATTLE_HOME=//p' "$GITHUB_ENV")
test -x "$home/build/rattle"
test -f "$home/MODULE.bazel"
test "$(cat "$GITHUB_PATH")" = "$home/build"
grep -qx "sha256=$digest" "$GITHUB_OUTPUT"
test "$(git -C "$home/.." rev-parse HEAD)" = "$(sed -n 's/^rev=//p' "$here/install.sh")"
"$home/build/rattle"
echo 'install.sh: all checks passed'
