# Working in Swift-Liquid-Hummingbird

`LiquidHummingbird` is a small opt-in adapter: Shopify Liquid templates from [Swift-Liquid](https://github.com/ThorFuchs/Swift-Liquid) as Hummingbird 2 responses. It is the Hummingbird sibling of [Swift-Liquid-Vapor](https://github.com/ThorFuchs/Swift-Liquid-Vapor) and sits next to [Swift-JSON-Hummingbird](https://github.com/ThorFuchs/Swift-JSON-Hummingbird). It is an option for the Swift on Server community, not a replacement for Mustache or any other template engine.

## Build and test

```sh
swift build
swift test
Scripts/build-docs.sh
```

A change is done when its tests exist, `swift test` passes, `Scripts/build-docs.sh` builds the DocC site without warnings and CI is green on Linux and macOS. Do not create evidence folders, dossiers, receipts or manifests; CI and tests are the evidence.

## Rules

- **Package boundary:** one library product, `LiquidHummingbird`; direct dependencies are Swift-Liquid and Hummingbird only. A new dependency needs an ADR.
- **Versions:** depend on version ranges (`from:`), not exact pins.
- **Platforms:** Linux first, macOS 15 (Swift-Liquid's server floor). No iOS, tvOS, watchOS, visionOS or WebAssembly.
- **Hummingbird traits:** the adapter enables none of Hummingbird's optional traits (`traits: []`).
- **Liquid semantics:** this is an adapter, not a Liquid engine. Output, escaping, numbers and errors are Swift-Liquid's. Output is not HTML-escaped automatically; templates use `| escape`.
- **No implicit data or I/O while rendering:** request data reaches templates only through the context the route builds. Templates are an immutable, parsed set; the only file access is the explicit startup loader `LiquidHummingbirdTemplates(directory:)`.
- **Thin surface:** no Swift-JSON types in the public API, no retroactive conformances on Liquid or Hummingbird types.
- **Errors:** Liquid errors, adapter errors and cancellation stay distinct and reach Hummingbird as 500s without their text. A failed render never sends partial output.
- **Concurrency:** Swift 6 language mode, strict concurrency, no `@unchecked Sendable`.
- **Documentation:** every public symbol has a doc comment. Examples in README.md and the DocC catalog are compiled by `DocumentationExampleTests`; keep them in sync.
- **Decisions:** short ADRs in `Documentation/Decisions/`, only for public API, dependency or platform changes.
- **Versioning:** SemVer tags without `v` prefix; the major tracks the Hummingbird major (ADR 0002): `1.x` = Hummingbird 2.
- **Owner approval:** don't push to `main`, tag, publish or open upstream issues/PRs without the owner's approval.
- **Gotcha:** the clone directory name is the package identity. Keep it `Swift-Liquid-Hummingbird`, or the example's `.package(path: "../..")` reference breaks.
