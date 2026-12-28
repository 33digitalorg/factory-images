# syntax=docker/dockerfile:1.29
#
# Runner image of the 33Digital software factory: the plain GitHub Actions runner plus the
# tools a build needs, with no Docker daemon in it.
#
#   docker + buildx   client only. A build talks to a BuildKit daemon (remote driver); the
#                     image carries no daemon and needs no privilege.
#   Node 22, corepack pnpm and yarn shims come from the project's `packageManager` field.
#   trivy, cosign, crane   scan, sign and copy images.
#   Chromium headless shell   for the browser tests of a project on the same Playwright version.
#                     Another version still works: `playwright install` downloads its own.
#
# Every tool is pinned: the tool images by digest, Node by the SHA-256 that nodejs.org
# publishes. Nothing here holds a secret. Bump a pin in its own change.
ARG RUNNER_VERSION=2.339.1
ARG RUNNER_DIGEST=sha256:c42d2486c3e48af611257202bf1616cceaa916d5b56d5a1c84a5a138d206e84f

FROM --platform=linux/amd64 docker:29.10.2-cli@sha256:cc8dfc3346c62e18fef4a763004e6a4a09edbe23c2796b5a531bc416fea27439 AS docker-cli
FROM --platform=linux/amd64 ghcr.io/aquasecurity/trivy:0.77.0@sha256:6c905f47039ccead7e05e9c452b9a880e02d5a410d7eb6b70fa71fd9f7f54a36 AS trivy
FROM --platform=linux/amd64 ghcr.io/sigstore/cosign/cosign:v3.1.7@sha256:14c59b6bf8c81a92558aef3628978860e0ca4997797cff8d1bb363d61266134d AS cosign
FROM --platform=linux/amd64 gcr.io/go-containerregistry/crane:v0.22.1@sha256:1f968817b95790bed063f71175aa6b8ff879fa17064020415f3e18bb6e6a36e1 AS crane
# The tag is the Playwright version of the projects: bump both together.
FROM --platform=linux/amd64 mcr.microsoft.com/playwright:v1.59.0-noble@sha256:11707c5282fec52f0705aad3a23f46b3409b3de4aed378b3dbe118d8b8c87b67 AS playwright

FROM --platform=linux/amd64 ghcr.io/actions/actions-runner:${RUNNER_VERSION}@${RUNNER_DIGEST}

USER root

ARG NODE_VERSION=22.24.0
ARG NODE_SHA256=d97f6cf3dcda8aac8401ffc168b0e6b6debb387a10816752e40e4bc88de33fa2
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends xz-utils; \
    rm -rf /var/lib/apt/lists/*; \
    curl -fsSL -o /tmp/node.tar.xz "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-x64.tar.xz"; \
    echo "${NODE_SHA256}  /tmp/node.tar.xz" | sha256sum -c -; \
    tar -xJf /tmp/node.tar.xz -C /usr/local --strip-components=1 --no-same-owner; \
    rm /tmp/node.tar.xz; \
    corepack enable

# The packages of `playwright install-deps chromium` 1.59.0 on Ubuntu 24.04, without xvfb: the
# headless shell needs no display.
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        libasound2t64 libatk-bridge2.0-0t64 libatk1.0-0t64 libatspi2.0-0t64 libcairo2 \
        libcups2t64 libdbus-1-3 libdrm2 libgbm1 libglib2.0-0t64 libnspr4 libnss3 \
        libpango-1.0-0 libx11-6 libxcb1 libxcomposite1 libxdamage1 libxext6 libxfixes3 \
        libxkbcommon0 libxrandr2 \
        fonts-noto-color-emoji fonts-unifont libfontconfig1 libfreetype6 xfonts-cyrillic \
        xfonts-scalable fonts-liberation fonts-ipafont-gothic fonts-wqy-zenhei \
        fonts-tlwg-loma-otf fonts-freefont-ttf; \
    rm -rf /var/lib/apt/lists/*

# The runner user owns the folder: a project on another version downloads its browser there.
ENV PLAYWRIGHT_BROWSERS_PATH=/ms-playwright
RUN install -d -o runner -g runner "$PLAYWRIGHT_BROWSERS_PATH"
COPY --from=playwright --chown=runner:runner /ms-playwright/chromium_headless_shell-1217 /ms-playwright/chromium_headless_shell-1217
COPY --from=playwright --chown=runner:runner /ms-playwright/ffmpeg-1011 /ms-playwright/ffmpeg-1011

COPY --from=docker-cli /usr/local/bin/docker /usr/local/bin/docker
COPY --from=docker-cli /usr/local/libexec/docker/cli-plugins/docker-buildx /usr/local/libexec/docker/cli-plugins/docker-buildx
COPY --from=trivy /usr/local/bin/trivy /usr/local/bin/trivy
COPY --from=cosign /ko-app/cosign /usr/local/bin/cosign
COPY --from=crane /ko-app/crane /usr/local/bin/crane

# Fail the build if a tool does not start on this base.
RUN docker --version \
    && docker buildx version \
    && trivy --version \
    && cosign version \
    && crane version \
    && node --version \
    && corepack --version

USER runner
