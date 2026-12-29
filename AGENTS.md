# AGENTS.md

## Releasing

Workflows use this action as `nullplatform/github-action-build@v1`, so moving the `v1` tag publishes to all of them at once. [`release.yml`](.github/workflows/release.yml) does it when a release PR is merged.

### Steps

1. **Give each change a [conventional](https://www.conventionalcommits.org) commit title on `main`.** It decides the next version: `fix:` is a patch, `feat:` a minor, and a `!` after any type (`feat!:`) a major, which gets its own tag (`v2`) and leaves `v1` where it is. `chore:`, `docs:`, `ci:` and the like release nothing, and neither does a title without a type. Every title that lands on `main` counts, so read the message in the merge box. A squash leaves one title: for a PR with one commit, GitHub proposes that commit's, not the PR's. A merge commit or a rebase brings every commit of the PR, and the merge commit's message adds the PR's title. A change in `src/` carries its rebuilt `dist/` (`npm run prepare`), because a release ships `dist/` as it is on `main`.
2. **Find the release PR.** Each push to `main` starts a `Release` run that opens the PR or updates it. Until the run of the latest commit on `main` succeeds, the PR may be missing or out of date.

   ```bash
   gh run list --workflow release.yml --branch main --event push --limit 1 --json headSha,status,conclusion
   gh pr list --label "autorelease: pending"
   ```

   A successful run and no PR means there is nothing to release.

3. **Check it.** The version fits the changes since the last release, the diff touches only `package.json`, `package-lock.json` and `CHANGELOG.md`, and the checks on `main` pass. The PR's own checks do not start, because a bot opens it.
4. **Ask a person to merge it.** Tell them the version, what changes for whoever uses the action, and anything you doubt. If `main` moves before the merge, go back to step 2.
5. **Check the result** when the `Release` run ends. The version and its major tag must show the same commit:

   ```bash
   git ls-remote --tags origin v1 v1.3.0
   ```

   If the version is there and `v1` did not follow, finish the release: `gh workflow run release.yml -f tag=v1.3.0`. Not when a person moved `v1` back on purpose, because this undoes it.

To take back a bad version, merge its revert with a `fix:` title and release that.

### What a person decides

- **The version.** To change the one proposed, a commit on `main` must have a title with a type and a message that ends with the line `Release-As: x.y.z`. Check it in the merge box: GitHub adds other commits and co-authors after it.
- **The merge of the release PR.** It publishes, so never merge it without their explicit yes to that version.
- **Moving `v1` back by hand**, when a bad version cannot wait for the next release: `git push origin '+v1.2.0^{commit}:refs/tags/v1'`. The next release moves it forward again.

### Never

- Create, move or delete a tag, or create a GitHub release, by hand. Moving `v1` back is the only exception.
- Edit the version in `package.json`, or `CHANGELOG.md`.
