# Releasing

Releases are tagged by the maintainer. CI never creates tags or releases.

1. **Prepare.** In a pull request: move the changelog's "Unreleased" entries under the new version and date, add release notes in `Documentation/ReleaseNotes/<version>.md`, and update the version in README.md (badge, quick start) and in the DocC "Getting started" article.
2. **Merge.** Merge the pull request after CI is green: Linux x86_64, Linux arm64, macOS, Documentation / build.
3. **Tag.** Create an annotated tag on the merge commit, without a `v` prefix:

   ```sh
   git fetch origin
   git tag -a <version> origin/main -m "Swift-Liquid-Hummingbird <version>"
   git push origin <version>
   ```

4. **Publish.** Create the GitHub release from the notes. Mark betas as pre-releases:

   ```sh
   gh release create <version> --repo ThorFuchs/Swift-Liquid-Hummingbird \
     --title "Swift-Liquid-Hummingbird <version>" \
     --notes-file Documentation/ReleaseNotes/<version>.md --prerelease
   ```

5. **Verify.** Resolve the tag from a fresh SwiftPM package with `from: "<version>"` and build it.

Versioning follows [ADR 0002](Documentation/Decisions/0002-release-lines.md): the major tracks the Hummingbird major.
