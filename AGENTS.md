# AGENTS.md

## Releasing

Workflows use this action as `nullplatform/github-action-build@v1`, so moving the `v1` tag publishes to all of them at once. [`release.yml`](.github/workflows/release.yml) does it when a release PR is merged.

### Steps

1. **Give each change a [conventional](https://www.conventionalcommits.org) commit title on `main`.** It decides the next version: `fix:` is a patch, `feat:` a minor and `feat!:` a major. `chore:`, `docs:`, `ci:` and the like release nothing. When a PR has one commit, GitHub proposes that commit's title for the squash, not the PR's: check it before merging. A change in `src/` carries its rebuilt `dist/` (`npm ci && npm run prepare`), because a release ships `dist/` as it is on `main`.
2. **Find the release PR.** Each push to `main` opens it or updates it. No PR means there is nothing to release.

   ```bash
   gh pr list --label "autorelease: pending"
   ```

3. **Check it.** The version fits the changes since the last release, the diff touches only `package.json`, `package-lock.json` and `CHANGELOG.md`, and the checks on `main` pass. The PR's own checks do not start, because a bot opens it.
4. **Ask a person to merge it.** Tell them the version, what changes for whoever uses the action, and anything you doubt.
5. **Check the result** when the `Release` run ends. `v1` and the new version must show the same commit:

   ```bash
   git ls-remote --tags origin v1 v1.3.0
   ```

   If the `major-tag` job failed, the version is published but `v1` is still on the previous one. Run that job again: `gh run rerun <run-id> --failed`.

### What a person decides

- **The version.** To change the one proposed, merge a PR with a commit that has `Release-As: x.y.z` in its body.
- **The merge of the release PR.** It publishes, so never merge it without their explicit yes to that version.

### Never

- Create, move or delete a tag, or create a GitHub release, by hand.
- Edit the version in `package.json`, or `CHANGELOG.md`.
