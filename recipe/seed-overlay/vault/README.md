# Keyhole Vault API

The API behind Keyhole: secrets, machine identities (Universal Auth, Token Auth, cloud auth methods)
and access control for our customers' services and CI.

This repo is our fork of the [Infisical](https://github.com/Infisical/infisical) backend. We track
upstream loosely and carry our own changes on top. Code outside `ee/` directories is MIT (see
`LICENSE`); `ee/` directories are under the Infisical Enterprise license (`src/ee/LICENSE.md`).

The Keyhole platform team owns `src/domains/platform/machine-identities` and
`src/domains/platform/access-control`. Start with `AGENTS.md` and `CODE_QUALITY.md`.

## Tests

    bash scripts/ci-unit.sh                       # every unit test
    bash scripts/ci-unit.sh path/to/some.test.ts  # just those

CI runs the unit tests of the modules a change touches (see `scripts/ci-unit.sh`) in the image
described by `.world/Dockerfile` (Node 26, dependencies preinstalled). Integration tests need
Postgres and are run before releases, not in CI.
