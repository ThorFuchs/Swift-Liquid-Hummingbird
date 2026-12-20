# Contributing

Thank you for helping. Bug reports, documentation fixes and focused improvements are welcome. Everyone taking part follows the [code of conduct](CODE_OF_CONDUCT.md); for questions, see [SUPPORT.md](SUPPORT.md).

## Report a problem

Open a [GitHub issue](https://github.com/ThorFuchs/Swift-Liquid-Hummingbird/issues/new/choose) with the package versions from `Package.resolved`, your OS, architecture and `swift --version`, and the smallest route, template and context that reproduce the problem. Never include credentials or real customer data. Report security issues privately; see [SECURITY.md](SECURITY.md).

## Make a change

1. Branch from `main` and open a pull request; the template lists the checks.
2. Add or update a Swift Testing test for any behavior change. Keep examples in README.md and the DocC catalog in sync with `DocumentationExampleTests`.
3. Run `swift build`, `swift test` and `Scripts/build-docs.sh` (DocC, warnings are errors).
4. Update `CHANGELOG.md` under "Unreleased".

Changes to public API, dependencies or supported platforms need a short ADR in `Documentation/Decisions/`. Releases are tagged by the maintainer; see [RELEASING.md](RELEASING.md).
