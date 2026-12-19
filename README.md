# setup-rattle

[All Rattle projects](https://github.com/asdat/awesome-rattle) · [Installer tests](https://github.com/asdat/setup-rattle/actions) · [Apache 2.0](LICENSE)

Install a compiler and the matching standard-library source tree in a GitHub Actions job. This community action pins [Anthropic Rattle](https://github.com/anthropics/rattle/tree/3237c1496bb7566637d2bacf51c67d8c984d4e56) to one revision.

## Reuse a compiler

Supply a trusted raw executable built from that revision and a digest recorded at build time. An absolute local file works too. The action checks the digest before installation. It never executes a supplied binary during setup.

```yaml
- uses: asdat/setup-rattle@v1
  with:
    binary: ${{ vars.RATTLE_BINARY_URL }}
    sha256: ${{ vars.RATTLE_BINARY_SHA256 }}
- run: |
    cd "$RATTLE_HOME"
    bazel build //tests/runner/halves:halves
```

Set both variables for the fast path. Without either input the action builds from source using upstream bootstrap.sh. No prebuilt executable is bundled. Pin the action to a reviewed commit in sensitive workflows.

## Build from source

```yaml
- uses: asdat/setup-rattle@v1
  id: toolchain
- run: sha256sum "$RATTLE_HOME/build/rattle"
```

Use a dedicated Linux x86-64 AVX2 runner with rustup, GCC, Git, GNU utilities, Bash and 32 GiB RAM. Upstream estimates four to six hours on 12 cores. Standard hosted jobs can time out. Install Bazelisk as bazel separately for proof jobs. The action exports RATTLE_HOME, adds its build directory to PATH, and sets home and sha256 outputs.

[CI](.github/workflows/test.yml) checks installation with a harmless fixture, including rejection of a wrong digest. It does not certify the compiler. Use only trusted source code with this research toolchain.
