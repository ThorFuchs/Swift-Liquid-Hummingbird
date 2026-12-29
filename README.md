<h1 align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="Documentation/Identity/dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="Documentation/Identity/light.svg">
    <img alt="Swift Liquid Hummingbird" src="Documentation/Identity/light.png" width="100%">
  </picture>
</h1>

[![CI](https://github.com/ThorFuchs/Swift-Liquid-Hummingbird/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/ThorFuchs/Swift-Liquid-Hummingbird/actions/workflows/ci.yml)
[![Documentation](https://github.com/ThorFuchs/Swift-Liquid-Hummingbird/actions/workflows/website.yml/badge.svg?branch=main)](https://thorfuchs.github.io/Swift-Liquid-Hummingbird/)
[![Swift 6.4+](https://img.shields.io/badge/Swift-6.4%2B-F05138?logo=swift&logoColor=white)](#requirements)
[![Hummingbird 2](https://img.shields.io/badge/Hummingbird-2-555)](https://github.com/hummingbird-project/hummingbird)
[![Linux | macOS 15+](https://img.shields.io/badge/platforms-Linux%20%7C%20macOS%2015%2B-555)](#requirements)
[![License: Apache-2.0](https://img.shields.io/badge/license-Apache--2.0-blue)](LICENSE)

**Shopify Liquid templates for [Hummingbird 2](https://github.com/hummingbird-project/hummingbird), built on [Swift-Liquid](https://github.com/ThorFuchs/Swift-Liquid).**

`LiquidHummingbird` parses your Liquid templates once at startup and renders them into HTML responses from any route. It is an opt-in companion for Hummingbird applications that want Liquid; it does not replace Mustache or change Hummingbird's defaults.

> **Status:** beta. The current release is [`1.0.0-beta.1`](https://github.com/ThorFuchs/Swift-Liquid-Hummingbird/releases/tag/1.0.0-beta.1); a new beta may still change the API.

[Website](https://thorfuchs.github.io/Swift-Liquid-Hummingbird/) · [Documentation](https://thorfuchs.github.io/Swift-Liquid-Hummingbird/documentation/liquidhummingbird/) · [Example server](Examples/HummingbirdServer) · [Changelog](CHANGELOG.md) · [Vapor sibling](https://github.com/ThorFuchs/Swift-Liquid-Vapor)

## Quick start

```swift
// Package.swift
.package(url: "https://github.com/ThorFuchs/Swift-Liquid-Hummingbird.git", from: "1.0.0-beta.1"),

// target dependencies
.product(name: "LiquidHummingbird", package: "Swift-Liquid-Hummingbird"),
```

```swift
import Hummingbird
import LiquidHummingbird

struct Page: Encodable, Sendable {
    let title: String
}

let templates = try LiquidHummingbirdTemplates([
    .init("home", "<h1>{{ title | escape }}</h1>"),
])
let renderer = LiquidHummingbirdRenderer(templates: templates)

let router = Router()
router.get("/") { _, _ -> LiquidHummingbirdView in
    try await renderer.render("home", Page(title: "Hello from Liquid"))
}

let app = Application(router: router)
try await app.runService()
```

## Features

### Templates

`LiquidHummingbirdTemplates` is an immutable set of parsed templates. Load a directory once at startup, or pass sources yourself:

```swift
let templates = try LiquidHummingbirdTemplates(directory: "Templates")
```

`Templates/partials/card.liquid` becomes `"partials/card"`. The same set serves the template you render and every `{% render %}` and `{% include %}` partial. Syntax errors, duplicate names and template sets larger than Liquid's source limit fail at startup, not on the first request. Rendering never reads files or the network.

### Contexts

`render(_:_:)` takes any `Encodable` model that encodes as an object; Swift-Liquid converts it with `LiquidObject(encoding:)`. Integers stay integers up to `Int64`, `Double` values stay floating-point. If you already have a `LiquidObject` (for example `LiquidObject(json)` from a content file), call `render(_:context:)`.

Request data, headers and cookies never reach a template unless your route puts them into the context.

### Responses

`LiquidHummingbirdView` is a Hummingbird `ResponseGenerator`: `text/html; charset=utf-8`, a `Content-Length`, and `200 OK` unless you pass `status:`. Change `contentType` for plain text or XML. It works with every request context, including `BasicRequestContext`.

### Escaping and errors

- Liquid output is **not** HTML-escaped automatically. Use `| escape` for every value that is not trusted HTML.
- A missing template, a Liquid runtime error, an exceeded limit or a model that cannot be converted throws. Hummingbird answers `500` without the error text. A failed render never sends partial output.
- Filters, tags, numbers and limits are Swift-Liquid's. `LiquidEngine(strictFilters: true)` turns unknown filters into errors.

## Example

[`Examples/HummingbirdServer`](Examples/HummingbirdServer) renders a layout, a list, a detail page and a 404 page:

```sh
cd Examples/HummingbirdServer
swift run LiquidHummingbirdExample      # 127.0.0.1:8080, set LIQUIDHUMMINGBIRD_PORT to change
```

## Requirements

| | |
|---|---|
| Swift | 6.4 or later, Swift 6 language mode |
| Linux | Primary platform (x86_64, arm64), tested in CI |
| macOS | 15 or later, built in CI |
| Swift-Liquid | 4.0.0 or later 4.x |
| Hummingbird | 2.29.0 or later 2.x |

iOS, tvOS, watchOS, visionOS and WebAssembly are out of scope: this is a server package. The adapter enables none of Hummingbird's optional package traits.

Swift-Liquid accepts Swift-JSON 2.x since 4.0.2, so an application can use this package together with [Swift-JSON-Hummingbird](https://github.com/ThorFuchs/Swift-JSON-Hummingbird) 1.0.0 or later. SwiftPM then picks Swift-Liquid 4.0.2 or later.

## Versioning

[Semantic Versioning](https://semver.org). The major version tracks the Hummingbird major: `1.x` is Hummingbird 2 ([ADR 0002](Documentation/Decisions/0002-release-lines.md)). Releases are `1.0.0-beta.N` until the API has settled; a new beta may break the API.

## Related projects

| Project | What it is |
|---|---|
| [Swift-Liquid](https://github.com/ThorFuchs/Swift-Liquid) | The Liquid engine behind this adapter, with a Jekyll profile and a CLI. |
| [Swift-Liquid-Vapor](https://github.com/ThorFuchs/Swift-Liquid-Vapor) | The same templates as Vapor views. |
| [Swift-JSON-Hummingbird](https://github.com/ThorFuchs/Swift-JSON-Hummingbird) | Exact, strict JSON for Hummingbird. |
| [Hummingbird](https://github.com/hummingbird-project/hummingbird) | The lightweight, structured-concurrency Swift server framework this package plugs into. |

## Contributing

```sh
swift build
swift test
Scripts/build-docs.sh      # DocC, warnings are errors
```

See [CONTRIBUTING.md](CONTRIBUTING.md), the design decisions in [`Documentation/Decisions`](Documentation/Decisions) and [RELEASING.md](RELEASING.md). Report vulnerabilities privately as described in [SECURITY.md](SECURITY.md).

## License

Apache-2.0. See [LICENSE](LICENSE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
