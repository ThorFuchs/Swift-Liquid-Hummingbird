# ADR 0002: Release lines

- Status: proposed on 2026-12-20

## Context

Swift-JSON-Hummingbird ties its major to the Hummingbird major (its ADR 0002): `1.x` is Hummingbird 2. Hummingbird's current major is 2 (2.29.0 in December 2026). Swift-Liquid 4.0.0 is released and depends on Swift-JSON 1.x; Swift-JSON 2.0 is in beta.

## Decision

1. One repository. `main` targets Hummingbird 2.
2. The adapter's major tracks the Hummingbird major: `1.x` is Hummingbird 2.
3. The first releases are `1.0.0-beta.N` against Swift-Liquid 4.x. `1.0.0` follows once the API has been used in a real application.
4. When Hummingbird 3 appears, `main` moves to it as `2.x` and a `hummingbird2` branch keeps `1.x`, with fixes on `main` first.
5. Platform floors follow the stricter of Swift-Liquid and Hummingbird: Linux and macOS 15 today.

## Consequences

- Applications depend on `from: "1.0.0-beta.1"` until `1.0.0`; a new beta may break the API.
- Until Swift-Liquid moves to Swift-JSON 2.0, an application cannot use this package together with a Swift-JSON-Hummingbird release that requires Swift-JSON 2.x.
