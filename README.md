# The monodrop repository

[![CI](https://github.com/moojo-tech/monodrop/actions/workflows/ci.yml/badge.svg)](https://github.com/moojo-tech/monodrop/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

This is the development repository of [monodrop](https://www.npmjs.com/package/monodrop), a CLI that publishes a package
from a monorepo to npm, along with the in-repo dependencies it needs.

**Looking to use monodrop?** See the [package's README](modules/monodrop/README.md) for the quickstart, examples, and the
CLI and API references.

## Repository Layout

| Path | What's there |
|------|--------------|
| [`modules/monodrop`](modules/monodrop) | The `monodrop` npm package: sources, tests, and user documentation |
| [`docs`](docs) | Design documents |
| [`scripts`](scripts) | Maintenance scripts, including the one that publishes monodrop |
| [`tools`](tools) | Build tooling |

## Development

This is a yarn (v1) monorepo, built with [build-raptor](https://github.com/imaman/build-raptor). It requires Node.js 22
or later.

```bash
yarn install
yarn build   # Run this first: linting and type checking depend on files it generates
yarn test
yarn lint
yarn typecheck
```

See [CONTRIBUTING.md](CONTRIBUTING.md) for the contribution guidelines.

## Publishing

Maintainers publish a new minor version by running `yarn publish-to-npm`. It uses the freshly built monodrop to publish
monodrop itself, and then pushes a `published@x.y.z` git tag.

## License

[MIT](LICENSE)
