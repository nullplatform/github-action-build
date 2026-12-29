#!/usr/bin/env bash
set -euo pipefail

NEW_VERSION="${1:-}"
if [[ ! "$NEW_VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Usage: $0 <x.y.z>" >&2
  echo "Example: $0 1.3.0" >&2
  exit 1
fi

VERSION="v$NEW_VERSION"
BRANCH="release/$VERSION"

# Pre-flight
if [ "$(git branch --show-current)" != "main" ]; then
  echo "Must be on main branch" >&2
  exit 1
fi
if [ -n "$(git status --porcelain)" ]; then
  echo "Working tree must be clean" >&2
  exit 1
fi
if ! gh auth status --hostname github.com >/dev/null 2>&1; then
  echo "gh must be installed and logged in (run: gh auth login)" >&2
  exit 1
fi
git fetch origin --quiet
if [ "$(git rev-parse HEAD)" != "$(git rev-parse origin/main)" ]; then
  echo "Local main must equal origin/main (run: git pull)" >&2
  exit 1
fi
PUBLISHED_TAG=$(git ls-remote origin "refs/tags/$VERSION")
if [ -n "$PUBLISHED_TAG" ]; then
  echo "$VERSION is already published" >&2
  exit 1
fi
PACKAGE_VERSION=$(grep '"version"' package.json | cut -d '"' -f 4)
if [ "$PACKAGE_VERSION" = "$NEW_VERSION" ]; then
  echo "main is already at $NEW_VERSION, only its tags are missing (run: ./tag-release.sh $NEW_VERSION)" >&2
  exit 1
fi
REMOTE_BRANCH=$(git ls-remote origin "refs/heads/$BRANCH")
if [ -n "$REMOTE_BRANCH" ] || git show-ref --verify --quiet "refs/heads/$BRANCH"; then
  echo "Branch $BRANCH already exists, locally or on origin: delete it to start over" >&2
  exit 1
fi

git checkout -b "$BRANCH"
trap 'echo "Release $VERSION stopped halfway. To start over:
  git checkout -f main && git branch -D $BRANCH
  git push origin --delete $BRANCH   # only if it was pushed" >&2' EXIT

# Bump and rebuild
npm version "$NEW_VERSION" --no-git-tag-version
npm run prepare

# Commit + push
git add package.json package-lock.json dist/
git commit -m "Version $VERSION"
git push -u origin "$BRANCH"

# Open PR
gh pr create \
  --title "Version $VERSION" \
  --body "Release commit for $VERSION. Tags will be created and pushed after merge via \`tag-release.sh\`."
trap - EXIT

echo ""
echo "Next steps:"
echo "  1. Squash and merge the PR opened above"
echo "  2. git checkout main && git pull"
echo "  3. ./tag-release.sh $NEW_VERSION"
