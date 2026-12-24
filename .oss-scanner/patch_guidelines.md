# Patch guidelines: setup-rattle

- Keep fixes narrow. Do not change inputs, outputs, the pinned revision or the pinned digest unless the finding is about them.
- Never interpolate `${{ inputs.* }}` or `${{ github.event.* }}` into `run:`; pass values through `env:`.
- Every path that installs a compiler must compare its SHA-256 before installation.
- Pin third-party actions to a full commit SHA with the tag in a comment.
- Add a regression case to `test/install.sh` (a `rejects` line or a positive check).
- Run: `bash -n install.sh && bash test/install.sh` on Linux x86-64, or the Docker check in `.oss-scanner/Dockerfile`. Optionally `shellcheck install.sh test/install.sh`. No formatter; match the surrounding style.
