import Hummingbird
import LiquidHummingbird

struct Product: Encodable, Sendable {
    let name: String
    let price: Double
}

struct ProductPage: Encodable, Sendable {
    let title: String
    let products: [Product]
}

// Reads and parses every .liquid file once, before the server starts.
let templates = try LiquidHummingbirdTemplates(directory: "Templates")
let renderer = LiquidHummingbirdRenderer(templates: templates)

let router = Router()
router.get("/") { _, _ -> LiquidHummingbirdView in
    try await renderer.render("products", ProductPage(title: "Tea & cake", products: [
        Product(name: "Green tea", price: 4.5),
        Product(name: "Lemon <cake>", price: 3.25),
    ]))
}
router.get("typo") { _, _ -> LiquidHummingbirdView in
    try await renderer.render("prodcuts", context: [:])
}

let port = CommandLine.arguments.dropFirst().first.flatMap(Int.init) ?? 8080
let app = Application(
    router: router,
    configuration: .init(address: .hostname("127.0.0.1", port: port)))
try await app.runService()
