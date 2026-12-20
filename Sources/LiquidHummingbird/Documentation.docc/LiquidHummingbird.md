# ``LiquidHummingbird``

Shopify Liquid templates as Hummingbird 2 responses, built on Swift-Liquid.

## Overview

`LiquidHummingbird` parses your Liquid templates once at startup and renders them into responses from any Hummingbird route. It works with every request context, including `BasicRequestContext`, and adds nothing to Hummingbird's own types.

```swift
let renderer = LiquidHummingbirdRenderer(templates: try .init(directory: "Templates"))

let router = Router()
router.get("/") { _, _ -> LiquidHummingbirdView in
    try await renderer.render("home", Page(title: "Hello"))
}
```

Output, filters, numbers and errors are Swift-Liquid's. Liquid does not escape output on its own: use `| escape` for every value that is not trusted HTML.

## Topics

### Essentials

- <doc:GettingStarted>
- ``LiquidHummingbirdRenderer``
- ``LiquidHummingbirdView``

### Templates

- ``LiquidHummingbirdTemplates``

### Errors

- ``LiquidHummingbirdError``
