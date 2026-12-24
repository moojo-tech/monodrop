#!/usr/bin/env bash
set -euo pipefail

# Publish monodrop to npm, using monodrop itself (the freshly built code, not a previously published version)
# Steps:
# 1. Clean build
# 2. Run tests (skipped by build-raptor if they already passed on this very code)
# 3. Run "monodrop publish": bumps the minor of the latest published version, and publishes
# 4. Add git tag 'published@x.y.z' and push

PACKAGE_NAME="monodrop"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
MODULE_DIR="$PROJECT_ROOT/modules/monodrop"

# When invoked via "yarn publish-to-npm", yarn points npm at registry.yarnpkg.com which cannot be published to. Setting
# this variable (rather than unsetting it) also takes precedence over any registry defined in .npmrc.
export npm_config_registry="https://registry.npmjs.org/"

cd "$PROJECT_ROOT"

echo "==> Checking for uncommitted changes..."
if ! git diff --quiet || ! git diff --cached --quiet; then
    echo "Error: You have uncommitted changes. Please commit or stash them first."
    exit 1
fi

echo "==> Installing dependencies..."
yarn install --frozen-lockfile

echo "==> Clean build + tests..."
rm -rf "$MODULE_DIR/dist"
yarn test

REPORT_DIR=$(mktemp -d)
trap 'rm -rf "$REPORT_DIR" "$MODULE_DIR/README.md" "$MODULE_DIR/LICENSE"' EXIT

# npm only picks these files up from the package's own directory. The copies are git-ignored, and removed on exit.
cp README.md LICENSE "$MODULE_DIR/"

echo "==> Publishing to npm (via monodrop)..."
node "$MODULE_DIR/dist/src/main.js" publish "$MODULE_DIR" --bump minor --report "$REPORT_DIR/report"
NEW_VERSION=$(cat "$REPORT_DIR/report")
NEW_VERSION="${NEW_VERSION#"$PACKAGE_NAME@"}" # The report's format is <name>@<version>

echo "==> Creating and pushing git tag..."
TAG_NAME="published@$NEW_VERSION"
git tag "$TAG_NAME"
git push --tags

echo ""
echo "==> Successfully published $PACKAGE_NAME@$NEW_VERSION"
echo "==> Tag '$TAG_NAME' pushed to origin"
