# Contributing to NOVA OS

1. Fork and clone the repository (GitHub Desktop works fine).
2. Create a branch: `feature/<short-name>` or `fix/<short-name>`.
3. Run `./scripts/test.sh` before committing. It must pass.
4. Use meaningful commit messages, e.g. `desktop: add Plank autostart`.
5. Never commit ISOs, disk images, credentials or other secrets (see `.gitignore`).
6. Open a pull request describing what you changed and how you tested it.

Rules of the project: no fake features, no placeholder buttons, claim a feature
works only after it was tested in a VM. Report what you tested in the PR.
