# factory-images

Container images of the 33Digital software factory. Tools only: no application code and no
secret goes into an image built here.

## runner

`runner/Dockerfile` is the GitHub Actions runner of the self-hosted scale set `factory` (ARC,
in the 33Digital cluster) plus what a build needs: the Docker client and buildx (no daemon),
Node 22 with corepack, trivy, cosign and crane. Every tool is pinned by digest or by SHA-256.

- Built by `.github/workflows/runner.yml` on a GitHub-hosted runner, on a push to `main` that
  touches `runner/`, or by hand.
- Pushed to `ghcr.io/33digitalorg/factory-runner:<runner version>-<run number>`, with
  provenance and an SBOM. The cluster pins the digest.
- The package is public: it holds open-source tools only.

To change a tool, edit its pin in `runner/Dockerfile`, open a pull request, and read the build
log. The cluster only moves to a new image through a merge request in the infrastructure
repository.
