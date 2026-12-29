#!/usr/bin/env bash
set -euo pipefail

NEW_VERSION="${1:-}"
if [[ ! "$NEW_VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Usage: $0 <x.y.z>" >&2
  echo "Example: $0 1.3.0" >&2
  exit 1
fi

VERSION="v$NEW_VERSION"
MAJOR_VERSION="v${NEW_VERSION%%.*}"

# Pre-flight
if [ "$(git branch --show-current)" != "main" ]; then
  echo "Must be on main branch" >&2
  exit 1
fi
if [ -n "$(git status --porcelain)" ]; then
  echo "Working tree must be clean" >&2
  exit 1
fi
git fetch origin --quiet
if [ "$(git rev-parse HEAD)" != "$(git rev-parse origin/main)" ]; then
  echo "Local main must equal origin/main (run: git pull)" >&2
  exit 1
fi
if [ "$(git rev-parse --is-shallow-repository)" = "true" ]; then
  echo "The release commit is looked up in the history, so the clone must be complete (run: git fetch --unshallow)" >&2
  exit 1
fi
PACKAGE_VERSION=$(grep '"version"' package.json | cut -d '"' -f 4)
if [ "$PACKAGE_VERSION" != "$NEW_VERSION" ]; then
  echo "package.json reports version $PACKAGE_VERSION but expected $NEW_VERSION" >&2
  echo "Did you merge the PR opened by update-version.sh and pull main?" >&2
  exit 1
fi
PUBLISHED_TAG=$(git ls-remote origin "refs/tags/$VERSION")
if [ -n "$PUBLISHED_TAG" ]; then
  echo "$VERSION is already published" >&2
  exit 1
fi

# The commit that set this version on main, so that nothing merged after it is published with it
RELEASE_COMMIT=$(git log -1 -m --first-parent --format=%H -S"\"version\": \"$NEW_VERSION\"" -- package.json)

# -f moves the major tag, and replaces a version tag that a failed run left in this clone
git tag -f -a "$VERSION" -m "Version $VERSION" "$RELEASE_COMMIT"
git tag -f -a "$MAJOR_VERSION" -m "Version $MAJOR_VERSION" "$RELEASE_COMMIT"

# Both tags or none: only the major one may move
git push --atomic origin "refs/tags/$VERSION" "+refs/tags/$MAJOR_VERSION"

echo ""
echo "Published $VERSION and $MAJOR_VERSION at $(git log -1 --format='%h (%s)' "$RELEASE_COMMIT")"
LEFT_OUT=$(git log --oneline "$RELEASE_COMMIT..HEAD")
if [ -n "$LEFT_OUT" ]; then
  echo "Not published, they came to main after that commit:"
  echo "$LEFT_OUT"
fi
echo ""
echo "Optional final step, create a GitHub Release:"
echo "  gh release create $VERSION --verify-tag --title \"$VERSION\" --notes \"...\""
