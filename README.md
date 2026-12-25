# setup-rattle

[All Rattle projects](https://github.com/asdat/awesome-rattle) · [Installer tests](https://github.com/asdat/setup-rattle/actions) · [Apache 2.0](LICENSE)

Install a compiler and the matching standard-library source tree in a GitHub Actions job. This community action pins [Anthropic Rattle](https://github.com/anthropics/rattle/tree/3237c1496bb7566637d2bacf51c67d8c984d4e56) to one revision.

## Quick start

```yaml
permissions:
  contents: read
  actions: read
jobs:
  verify:
    runs-on: ubuntu-24.04
    timeout-minutes: 360
    steps:
      - uses: asdat/setup-rattle@v1.1.0
      - run: |
          cd "$RATTLE_HOME"
          bazel build //tests/runner/halves:halves
```

The action checks the runner cache, then downloads the [prebuilt compiler release](https://github.com/asdat/setup-rattle/releases/tag/compiler-f33002fb), then a short-lived [compiler artifact](https://github.com/asdat/rattle-ledger/actions/runs/50486337014). Every path requires SHA-256 `f33002fbf311d44a0c1d4df229dbcbed5bdb06e401a992fb12f615fdc35747e0`, also reproduced in a [second bootstrap](https://github.com/asdat-games/rattle-economy/actions/runs/50486340054). If none of them is reachable, cold runners do a full source build. A wrong digest fails installation. For predictable cold starts provide your own trusted binary.

## Reuse a compiler

Supply a trusted raw executable built from that revision and a digest recorded at build time. An absolute local file works too. The action checks the digest before installation. It never executes a supplied binary during setup.

```yaml
- uses: asdat/setup-rattle@v1.1.0
  with:
    binary: ${{ vars.RATTLE_BINARY_URL }}
    sha256: ${{ vars.RATTLE_BINARY_SHA256 }}
- run: |
    cd "$RATTLE_HOME"
    bazel build //tests/runner/halves:halves
```

Set both variables for the fast path. No prebuilt executable is bundled. Pin the action to a reviewed commit in sensitive workflows.

## Build from source

```yaml
- uses: asdat/setup-rattle@v1.1.0
  id: toolchain
  with:
    from-source: true
- run: sha256sum "$RATTLE_HOME/build/rattle"
```

Use a dedicated Linux x86-64 AVX2 runner with rustup, GCC, Git, GNU utilities, Bash and 32 GiB RAM. Upstream estimates four to six hours on 12 cores. Standard hosted jobs can time out. Install Bazelisk as bazel separately for proof jobs. The action exports RATTLE_HOME, adds its build directory to PATH, and sets home and sha256 outputs.

[CI](.github/workflows/test.yml) checks installation with a harmless fixture, including rejection of a wrong digest. A separate job exercises the default installation and builds the upstream halves example. Use only trusted source code with this research toolchain.
