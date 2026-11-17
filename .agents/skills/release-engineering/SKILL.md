---
name: release-engineering
description: Cuts releases — version bump, changelog, tag, publish, and post-release verification. Use after git-workflow finishes a branch and changes are merged, ready to ship to users/registries.
---

Releases are irreversible from the user's perspective once published. Verify before tag; tag before publish; publish before announce.

## Pre-flight

Copy and check off as you go:

- [ ] Step 1: Switch to default branch and sync
- [ ] Step 2: Run verification gate
- [ ] Step 3: Run dependency audit
- [ ] Step 4: Confirm CI is green

1. On default branch, clean tree, fully synced: `git switch main && git pull --ff-only`.
2. Run full verification gate: [verification-before-completion](../verification-before-completion/SKILL.md).
3. Run dependency audit: [dependency-hygiene](../dependency-hygiene/SKILL.md).
4. Confirm CI is green for the commit being released.

## Release Plan

Before executing any version bump, tag, or publish step, produce a `release-plan.md` with:

- **File path**: which files will be modified for the version bump
- **Commit list**: merged commits/PRs since last tag (source from `git log`)
- **Version-bump type**: MAJOR, MINOR, or PATCH — with justification
- **Changelog draft**: pre-populated entries grouped by Added/Changed/Fixed/Removed/Security

### Validate

- Version string follows SemVer format (no leading zeros, valid pre-release tags)
- Commit list has no merge commits (rebase before tagging)
- Dry-run publish succeeds (`--dry-run` or equivalent)

Only proceed to the next section after validation passes.

## Version Bump

Use the project's convention. Prefer SemVer: MAJOR.MINOR.PATCH.

| Ecosystem | File / command |
|-----------|----------------|
| Rust | `Cargo.toml` `version` + `cargo update -p <crate>` |
| JS/TS | `npm version <patch\|minor\|major> --no-git-tag-version` |
| Python | `pyproject.toml` `version` (or hatch/poetry equivalent) |
| Go | tag-only (no manifest) |

Commit: `chore(release): vX.Y.Z`.

## Changelog

- Append a new section dated today (resolve relative dates to absolute).
- Group by `Added / Changed / Fixed / Removed / Security` (Keep a Changelog style) or follow project convention.
- Source entries from merged commits/PRs since the last tag: `git log --oneline <last-tag>..HEAD`.
- Link issues/PRs where the project does so already.

## Tag

- Annotated tag, signed when the project signs: `git tag -s vX.Y.Z -m "vX.Y.Z"`.
- Push tag: `git push origin vX.Y.Z`.
- Never move a published tag. Cut a new one if a fix is needed.

## Publish

| Ecosystem | Command |
|-----------|---------|
| Rust (crates.io) | `cargo publish --dry-run` then `cargo publish` |
| JS/TS (npm) | `npm publish --dry-run` then `npm publish --access public` |
| Python (PyPI) | `uv build && uv publish` (or `python -m build && twine upload`) |
| Container | `docker buildx build --push -t <repo>:vX.Y.Z .` |
| GitHub Release | `gh release create vX.Y.Z --notes-file CHANGELOG-vX.Y.Z.md` |

Always run the dry-run / `--dry-run` variant first when available.

## Post-release

Copy and check off as you go:

- [ ] Step 1: Verify artifact is fetchable
- [ ] Step 2: Smoke-test published artifact
- [ ] Step 3: Announce per project convention
- [ ] Step 4: Open tracking issue for deferred work
- [ ] Step 5: Capture lessons via retrospective

1. Verify the artifact is fetchable: install/pull from a clean environment.
2. Smoke-test the published artifact (not the local source).
3. Announce per project convention (release notes link, Slack, mailing list).
4. Open a tracking issue if any follow-up work was deferred.
5. Capture lessons via [retrospective](../retrospective/SKILL.md).

## Hotfix releases

Branch from the release tag, not main:
```bash
git switch -c hotfix/vX.Y.Z+1 vX.Y.Z
```
Apply the fix, bump PATCH, tag, publish. Then forward-port the fix to main via cherry-pick.