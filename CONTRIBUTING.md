# Contributing to Fame

## Branches

Fame has only one long-lived branch, `master`. It holds the code that we release, and it is the branch that pull requests target.

Every change is made on a feature branch created from `master`, named after the change, for example `fix-default-value-export`. The feature branch is merged back into `master` through a pull request. We do not use a `development` branch anymore, so a pull request must not target it.

## Dependencies on floating versions

Fame depends on other Pharo projects through Metacello baselines in `src/BaselineOfFame/BaselineOfFame.class.st`. Whenever a project provides one, we depend on a floating version rather than a branch or an exact version.

A floating version is a Git tag that moves to the newest release of its line:

- `vX.Y.x` points to the latest release `vX.Y.Z`, so it receives patch releases automatically.
- `vX.x.x` points to the latest release `vX.Y.Z` of its major version, so it receives minor and patch releases automatically.

Depending on `v1.x.x` therefore means "the latest compatible release of version 1". A project that publishes these tags keeps them up to date with a workflow that runs on every release.

We do not depend on branches of other projects, including Moose. A branch can change at any time and is not reproducible, so a change that should reach Fame through a dependency must be released first.

## Changes that must reach Moose need a release

Fame is part of Moose. When a change in Fame must be available in Moose, Fame must be released first. Moose then picks up the release through its floating version of Fame.

Before merging a change, ask whether Moose needs it. If it does, the change needs a release before Moose can use it.
