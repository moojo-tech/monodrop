#!/usr/bin/env bash
set -euo pipefail

# Publish monodrop to npm, using monodrop itself (the freshly built code, not a previously published version)
# Steps:
# 1. Clean build
# 2. Run tests (skipped by build-raptor if they already passed on this very code)
# 3. Run "monodrop publish": bumps the minor of the latest published version, and publishes
# 4. Add git tag 'published@x.y.z' and push

cd "$(dirname "$0")/.."

# When invoked via "yarn publish-to-npm", yarn points npm at registry.yarnpkg.com which cannot be published to. Setting
# this variable (rather than unsetting it) also takes precedence over any registry defined in .npmrc.
export npm_config_registry="https://registry.npmjs.org/"

echo "==> Checking for uncommitted changes..."
if ! git diff --quiet || ! git diff --cached --quiet; then
    echo "Error: You have uncommitted changes. Please commit or stash them first."
    exit 1
fi

echo "==> Installing dependencies..."
yarn install --frozen-lockfile

echo "==> Clean build + tests..."
rm -rf modules/monodrop/dist
yarn test

echo "==> Publishing to npm (via monodrop)..."
# --max makes the report contain just the version, without the package name. The report file is git-ignored.
node modules/monodrop/dist/src/main.js publish modules/monodrop --bump minor --max --report published-version.tmp
TAG="published@$(cat published-version.tmp)"
rm published-version.tmp

echo "==> Creating and pushing git tag..."
git tag "$TAG"
git push --tags

echo "==> Successfully published. Tag '$TAG' pushed to origin"
