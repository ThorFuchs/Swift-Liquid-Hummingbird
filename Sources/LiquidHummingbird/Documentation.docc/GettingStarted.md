# Getting started

Add the package, load your templates and render them from a route.

## Add the package

```swift
// Package.swift
.package(url: "https://github.com/ThorFuchs/Swift-Liquid-Hummingbird.git", from: "1.0.0-beta.1"),

// target dependencies
.product(name: "LiquidHummingbird", package: "Swift-Liquid-Hummingbird"),
```

## Load templates

Keep templates in a directory and load them once at startup:

```swift
let templates = try LiquidHummingbirdTemplates(directory: "Templates")
```

Every `.liquid` file below the directory becomes a template named by its relative path, so `Templates/partials/card.liquid` is `"partials/card"`. You can also pass sources directly, for example from resources:

```swift
let templates = try LiquidHummingbirdTemplates([
    .init("layout", "<main>{{ content }}</main>"),
    .init("home", "<h1>{{ title | escape }}</h1>"),
])
```

Syntax errors, duplicate names and oversized template sets fail here, at startup, not on the first request.

## Render

```swift
struct Page: Encodable, Sendable {
    let title: String
}

let renderer = LiquidHummingbirdRenderer(templates: templates)

router.get("/") { _, _ -> LiquidHummingbirdView in
    try await renderer.render("home", Page(title: "Hello from Liquid"))
}
```

The model must encode as a keyed object. Integers stay integers (up to `Int64`) and `Double` values stay floating-point. If you already have a `LiquidObject`, for example from a JSON file with `LiquidObject(json)`, call ``LiquidHummingbirdRenderer/render(_:context:status:)``.

## Request data

Templates only see what you pass. To show a query parameter, put it into the context yourself, and escape it in the template:

```swift
router.get("search") { request, _ -> LiquidHummingbirdView in
    let query = request.uri.queryParameters["q"].map(String.init) ?? ""
    return try await renderer.render("search", context: ["query": .string(query)])
}
```

## Status and errors

Pass `status:` to render an error page, or change ``LiquidHummingbirdView/status`` and ``LiquidHummingbirdView/contentType`` on the returned view. A missing template, a Liquid runtime error or an exceeded limit throws; Hummingbird answers `500` without the error text. A failed render never sends partial output.
