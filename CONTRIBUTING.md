# Contributing to Sovran_Bitcoin

Sovran_Bitcoin is the Bitcoin and Lightning stack used by [SovranOS](https://github.com/sovransystems/SovranOS). Report problems with the operating system, installer or Hub there.

## Submitting changes

1. Create a branch and open a pull request against `main`. Keep it to one fix or feature.
2. Run the same checks as CI:

   ```bash
   nix flake check -L
   ```

   If you changed Mempool or updated `nixpkgs`, also build `.#mempool-backend` and `.#mempool-frontend` (the frontend needs about 4 GB of free memory).
3. Add or update a test in `tests/` or `packages/sovran-nwc/tests/`.
4. Describe the change under `[Unreleased]` in `CHANGELOG.md`.

Pin upstream sources by revision and hash, and update `THIRD_PARTY_NOTICES.md` when importing code.

## Security

Report vulnerabilities privately as described in [`SECURITY.md`](SECURITY.md). Changes to network exposure, permissions or secrets must also update that file.

## Releases (maintainers)

1. Move `[Unreleased]` in `CHANGELOG.md` to the new version and update the compare links.
2. Merge once CI passes, then tag that commit on `main` and publish a GitHub release.
3. In SovranOS, update `sovran-bitcoin` and `nixpkgs` together.
