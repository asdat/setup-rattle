#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
rev=3237c1496bb7566637d2bacf51c67d8c984d4e56
fail() { echo "setup-rattle: $*" >&2; exit 1; }
if [[ -n ${BINARY:-} ]]; then
    [[ ${EXPECTED:-} =~ ^[0-9a-f]{64}$ ]] || fail 'supply a lowercase SHA-256 digest'
    [[ $BINARY == https://* || $BINARY == /* ]] || fail 'use HTTPS or an absolute path'
elif [[ -n ${EXPECTED:-} ]]; then
    fail 'a digest requires a binary'
fi
[[ $(uname -sm) == 'Linux x86_64' ]] && grep -qw avx2 /proc/cpuinfo || fail 'requires Linux x86-64 with AVX2'
work=$(mktemp -d "${RUNNER_TEMP:?}/rattle.XXXXXXXX")
if [[ -n ${BINARY:-} ]]; then
    if [[ $BINARY == /* ]]; then
        cp -- "$BINARY" "$work/compiler"
    else
        curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' --retry 3 -o "$work/compiler" -- "$BINARY"
    fi
    actual=$(sha256sum "$work/compiler" | cut -d' ' -f1)
    [[ $actual == "$EXPECTED" ]] || fail 'checksum mismatch'
fi
git init -q "$work/source"
git -C "$work/source" fetch --quiet --depth=1 https://github.com/anthropics/rattle.git "$rev"
git -C "$work/source" checkout --quiet --detach FETCH_HEAD
[[ $(git -C "$work/source" rev-parse HEAD) == "$rev" ]] || fail 'wrong source revision'
home=$work/source/rattle
if [[ -n ${BINARY:-} ]]; then
    install -D -m 755 "$work/compiler" "$home/build/rattle"
else
    (cd "$work/source/antt" && rustup target add x86_64-unknown-linux-musl)
    (cd "$home" && ./bootstrap.sh)
fi
test -x "$home/build/rattle"
digest=$(sha256sum "$home/build/rattle" | cut -d' ' -f1)
if [[ -n ${CACHE_OUTPUT:-} && $digest == "$CACHE_SHA" ]]; then
    install -D -m 755 "$home/build/rattle" "$CACHE_OUTPUT"
fi
echo "RATTLE_HOME=$home" >> "$GITHUB_ENV"
echo "$home/build" >> "$GITHUB_PATH"
printf 'home=%s\nsha256=%s\n' "$home" "$digest" >> "$GITHUB_OUTPUT"
