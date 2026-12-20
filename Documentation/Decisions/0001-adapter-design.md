# ADR 0001: Adapter design

- Status: proposed on 2026-12-20

## Context

Swift-Liquid 4.0.0 renders templates from parsed `LiquidTemplate`s, an exact-name `LiquidTemplateRegistry` for partials, and `LiquidObject` contexts that it can build from any `Encodable` model through Swift-JSON. Swift-Liquid-Vapor offers Liquid to Vapor through Vapor's `ViewRenderer`. Hummingbird 2 has no view-renderer abstraction: routes return a `ResponseGenerator`, and template libraries (for example hummingbird-mustache) are plain values the application owns.

## Decision

1. One library product, `LiquidHummingbird`, with three types: `LiquidHummingbirdTemplates` (an immutable, parsed set backed by `LiquidTemplateRegistry`), `LiquidHummingbirdRenderer` (engine plus templates, an immutable `Sendable` value) and `LiquidHummingbirdView` (a `ResponseGenerator`). Errors the adapter raises itself are `LiquidHummingbirdError`.
2. Rendering is `async` and happens in the route; the view only carries the finished text. `ResponseGenerator.response(from:context:)` is synchronous, so it cannot render.
3. Contexts come from `LiquidObject(encoding:)` in Swift-Liquid. The adapter has no encoder of its own (Swift-Liquid-Vapor's 450-line encoder is not repeated).
4. Names follow `LiquidTemplateRegistry`: exact UTF-8 bytes, then the same name with `.liquid` appended. Root and partial lookup use the same registry.
5. `LiquidHummingbirdTemplates(directory:)` loads `.liquid` files once at startup. Rendering never reads files or the network. Hidden files and symbolic links are skipped; a missing directory is an error, not an empty set.
6. Template source capacity is checked at startup the way a render counts it (every template plus the largest one as root), so a too-large set fails at launch.
7. Adapter, Liquid and encoding errors are not `HTTPResponseError`s: Hummingbird answers 500 and does not send their text. Routes that want a 404 page render it with `status: .notFound`.
8. Views default to `text/html; charset=utf-8` and always set `Content-Length`.
9. No Swift-JSON type appears in the public API, so Swift-Liquid's move to Swift-JSON 2.0 does not change this package's API.

## Consequences

- The adapter is about 250 lines and works with any request context.
- Applications that want Liquid's rich `LiquidSystemEnvironment` path (for example from Swift-Content-Collections) need a later, additive API.
- Hummingbird's response-encoder path (`ResponseEncodable`) is not used; returning a model still means JSON, returning a view means HTML.
