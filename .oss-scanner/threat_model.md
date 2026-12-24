# Threat model: setup-rattle

## What the project is

A composite GitHub Action (`action.yml` + `install.sh`) that installs the Rattle compiler at one pinned upstream revision (`rev=` in `install.sh`) into `$RUNNER_TEMP`, exports `RATTLE_HOME`, adds the compiler to `PATH` and sets `home`/`sha256` outputs. The compiler comes from one of four places, and every path must end with an executable whose SHA-256 is either the pinned digest or the caller's `sha256` input:

1. `actions/cache` restore (fixed key).
2. A compiler artifact from `asdat/rattle-ledger` downloaded with the job's `github.token`.
3. A caller-supplied `binary` (absolute path or HTTPS URL) plus `sha256`.
4. A full source bootstrap of the pinned revision (`from-source: true`, or as the fallback).

## In scope

- `action.yml`: step conditions, how inputs reach the shell, cache key and path, the artifact download.
- `install.sh`: input validation, download, checksum comparison, source fetch and revision check, writes to `GITHUB_ENV`, `GITHUB_PATH`, `GITHUB_OUTPUT`.
- `.github/workflows/test.yml`: permissions and triggers of this repository's own CI.

## Adversarial inputs

- The `binary`, `sha256` and `from-source` inputs. Callers often wire them to `vars`, but treat them as attacker-influenced strings: newlines, shell metacharacters, `${{ }}` expressions, option-like values (`-o`, `--config`), `file://`, `http://`, relative paths, upper-case or short digests.
- Content served at the HTTPS `binary` URL, including redirects to other schemes or hosts.
- The cache entry and the rattle-ledger artifact: assume an attacker can make them hold any bytes (for example a poisoned cache written from another branch, or a replaced artifact).
- The upstream Git server response for the pinned revision.
- Pre-existing files under `$RUNNER_TEMP` on self-hosted runners.

## Trusted

- The GitHub Actions runner, `actions/cache` and `actions/checkout` at the pinned commits, the `gh` CLI on hosted runners.
- The pinned upstream revision once its commit hash matches, and its `bootstrap.sh`.
- The pinned digest in `action.yml`.

## Out of scope

- Bugs in the Rattle compiler or AnTT themselves (report upstream).
- A caller who deliberately supplies a malicious binary together with its matching digest.
- Workflows of consumers that grant extra permissions or use `pull_request_target` on their own.
- Denial of service by an expired artifact or upstream outage (documented fallback to source build).

## Severity rubric

- Critical: an input value or downloaded content runs arbitrary commands in the job before or without the checksum check (script injection, option injection into `curl`/`git`/`cp`), or an executable with a non-matching digest is installed and put on `PATH`.
- High: the cache or artifact path can be made to install unverified bytes; the source checkout can end on a revision other than `rev`; `GITHUB_ENV`/`GITHUB_PATH` can be injected with extra variables (for example via a newline in a value).
- Medium: `github.token` is exposed beyond the download step, or the action needs more permissions than `contents: read` and `actions: read`; an HTTPS URL can be downgraded to plain HTTP through redirects.
- Low: validation gaps that only produce confusing failures, unpinned third-party actions, missing hardening flags.

## Useful proof-of-concept types

- A shell run of `install.sh` with crafted `BINARY`/`EXPECTED`/`RUNNER_TEMP` environment, like `test/install.sh`, showing an unverified file installed or a command executed.
- A minimal workflow YAML that uses `./` with crafted inputs and shows the effect in the log.
- A poisoned file at `$RUNNER_TEMP/asdat-rattle/compiler` that reaches `build/rattle` without matching the digest.
