# Recommended Required Checks

Use these checks in GitHub branch protection for your default branch:

- `SFC Core Sanity / core-sanity`
- `SFC Compose Build / compose-build-sfc`
- `SFC GHCR Image / ghcr-build`

## Notes

- The GHCR workflow builds on pull requests but only pushes on non-PR events.
- If you want to allow docs-only changes without CI, keep path filters as configured in each workflow.
- If you rename workflows or jobs, update branch protection to match the new check names.