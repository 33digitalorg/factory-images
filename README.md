# factory-images

Container images of the 33Digital software factory. Tools only: no application code and no
secret goes into an image built here.

## runner

`runner/Dockerfile` is the GitHub Actions runner of the self-hosted scale set `factory` (ARC,
in the 33Digital cluster) plus what a build needs: the Docker client and buildx (no daemon),
Node 22 with corepack, trivy, cosign, crane, and the Chromium headless shell of Playwright. Every
tool is pinned by digest or by SHA-256.

- Built by `.github/workflows/runner.yml` on a GitHub-hosted runner, on a push to `main` that
  touches `runner/`, or by hand.
- Tried on every pull request that touches it: the image is built, Chromium opens a page
  (`runner/test-chromium.sh`), and nothing is pushed.
- Pushed to `ghcr.io/33digitalorg/factory-runner:<runner version>-<run number>`, with
  provenance and an SBOM. The cluster pins the digest.
- The package is public: it holds open-source tools only.

**Chromium** belongs to one Playwright version, the tag of the `playwright` stage. A project on that
version runs `playwright install --only-shell chromium`, which then downloads nothing. A project on
another version downloads its own browser with the same command, and needs `--with-deps` only if
that version asks for new system packages. When the projects move to a new version, bump the stage,
the two folder numbers under it, and the package list.

To change a tool, edit its pin in `runner/Dockerfile`, open a pull request, and read the build
log. The cluster only moves to a new image through a merge request in the infrastructure
repository.
