# Maintainer hand-off

## Triage and review

Use `needs reproduction` for a bug without a fixture-driven reproduction, `detection` for rules or field mappings, and `documentation` for learning and deployment guidance. Mark small, well-scoped issues `good first issue` and use `help wanted` for reviewed work. Route security issues through the [private disclosure policy](../SECURITY.md) and keep evidence redacted.

For each pull request, review its source fidelity, benign alternatives, data provenance and safety. Require fixtures and precise assertions for rule changes. Run the matching checks from [Testing and validation](TESTING_AND_VALIDATION.md). A successful fixture test supports its published synthetic scope.

## Refresh dependencies and references

Use separate changes for Python locks, npm locks, Docker image digest pins and upstream ATT&CK metadata. Regenerate hashed `infra/docker/requirements.txt` with `uv export --locked --no-dev --no-emit-project --no-header`. Rerun the full lab and static showcase on the new base images and inspect security scan and SBOM output. Verify upstream terms when bundling new third-party material.

## Prepare a release

1. Verify local and CI evidence on the exact revision. Run the README from a fresh checkout. Record remaining live integration and platform work.
2. Review the case studies, media, test outputs, disclosure links and third-party notices. Ask a new learner to use the first-hunt instructions and capture any friction.
3. Update the release notes, commit the intended source and run `./scripts/package-release.sh` on Linux. Verify the checksums with `(cd build/release && sha256sum -c SHA256SUMS)`. Run `bash scripts/check-install.sh` to test installation from a local mirror.
4. After approval, tag the exact commit recorded in `SOURCE_COMMIT.txt` and attach the matching artifacts. Check the public clone and downloads from a signed-out session.

Keep Pages hosting optional. The static artifacts served by Pages contain educational sample data. Keep the writable Community Lab on localhost. [Release notes](RELEASE_NOTES.md) · [Roadmap](../ROADMAP.md)

## Community v2 review sequence

Preserve the existing v0.1.0 draft. The [v0.2.0 candidate](RELEASE_0_2.md) tracks its own source commit and checksums. Record the independent first-hunt walkthrough before publication. For repository metadata, an administrator can open the repository's **About** panel and edit its description and topics. For required checks, use **Settings → Rules → Rulesets** after the default branch has the reviewed workflow. Follow the [Pages setup](../public-demo/README.md) for the read-only showcase.

### Stage a verified candidate

Create an empty release draft tagged `vX.Y.Z` with the full tested commit SHA as its target. From **Actions → Attach verified assets to a draft**, choose `main` and enter the numeric run ID of a successful push to `main` in the CI workflow. Use the number after `/runs/` in the CI link.

The manual job validates the source revision and checksums, then attaches the ten files from the CI bundle. It does not publish, replace existing assets or run code from the bundle. If an upload is interrupted, review the draft and its existing files before retrying. The original CI artifact must still be available.
