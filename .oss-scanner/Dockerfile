# Offline test image for setup-rattle.
# install.sh only supports Linux x86-64 with AVX2, so the image is amd64
# (it runs under emulation on Apple silicon hosts).
# Build: docker build --platform linux/amd64 -f .oss-scanner/Dockerfile -t oss-setup-rattle .
# Test:  docker run --rm --platform linux/amd64 --network none oss-setup-rattle bash test/install.sh
FROM --platform=linux/amd64 debian:bookworm-slim@sha256:8fc23199a66929a35c183c2592c022cd5a99f07fd512fc0e1b9cee4b7329fe2c
RUN apt-get update \
 && apt-get install -y --no-install-recommends bash ca-certificates curl git coreutils grep sed \
 && rm -rf /var/lib/apt/lists/*
# Mirror the pinned upstream Rattle revision at build time so install.sh can
# fetch it with the network disabled. The revision is read from install.sh.
COPY install.sh /tmp/install.sh
RUN rev=$(sed -n 's/^rev=//p' /tmp/install.sh) \
 && git init -q --bare /opt/mirror/rattle.git \
 && git -C /opt/mirror/rattle.git fetch -q --depth=1 https://github.com/anthropics/rattle.git "$rev" \
 && git -C /opt/mirror/rattle.git update-ref refs/heads/pinned "$rev" \
 && git -C /opt/mirror/rattle.git config uploadpack.allowAnySHA1InWant true \
 && git config --system url.file:///opt/mirror/rattle.git.insteadOf https://github.com/anthropics/rattle.git
WORKDIR /src
COPY . .
CMD ["bash", "test/install.sh"]
