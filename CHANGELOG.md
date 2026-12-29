# Changelog

All notable changes are listed here. The format follows [Keep a Changelog](https://keepachangelog.com), and versions follow [Semantic Versioning](https://semver.org).

## Unreleased

- [Website](https://thorfuchs.github.io/Swift-Liquid-Hummingbird/) with a start page. Old links to the documentation still work.
- README: banner.
- README: the package is released as a beta, and it combines with Swift-JSON 2.x.

## 1.0.0-beta.1 (2026-12-20)

### Added

- `LiquidHummingbirdTemplates`: an immutable, parsed template set, from sources or from a directory of `.liquid` files read once at startup.
- `LiquidHummingbirdRenderer`: renders a template with an `Encodable` model or a `LiquidObject` as its context.
- `LiquidHummingbirdView`: a Hummingbird `ResponseGenerator` with `text/html; charset=utf-8`, `Content-Length` and a selectable status.
- `LiquidHummingbirdError` for the adapter's own errors.
- Example server, DocC catalog, Linux and macOS CI.
