// SPDX-License-Identifier: Apache-2.0
import Foundation
import Hummingbird
import LiquidHummingbird

struct Product: Encodable, Sendable {
    let id: Int
    let name: String
    let price: Double
}

struct ProductList: Encodable, Sendable {
    let title: String
    let products: [Product]
}

struct ProductPage: Encodable, Sendable {
    let title: String
    let product: Product
}

let catalog = [
    Product(id: 1, name: "Green tea", price: 4.5),
    Product(id: 2, name: "Lemon <cake>", price: 3.25),
]

// Templates are read once, at startup. Rendering never touches the disk.
let directory = ProcessInfo.processInfo.environment["LIQUIDHUMMINGBIRD_TEMPLATES"] ?? "Templates"
let renderer = LiquidHummingbirdRenderer(templates: try LiquidHummingbirdTemplates(directory: directory))

let router = Router()
router.get("/") { _, _ -> LiquidHummingbirdView in
    try await renderer.render("products", ProductList(title: "Products", products: catalog))
}
router.get("products/:id") { _, context -> LiquidHummingbirdView in
    let id = try context.parameters.require("id", as: Int.self)
    guard let product = catalog.first(where: { $0.id == id }) else {
        return try await renderer.render("not-found", context: [:], status: .notFound)
    }
    return try await renderer.render("product", ProductPage(title: product.name, product: product))
}

let port = ProcessInfo.processInfo.environment["LIQUIDHUMMINGBIRD_PORT"].flatMap(Int.init) ?? 8080
let app = Application(router: router, configuration: .init(address: .hostname("127.0.0.1", port: port)))
try await app.runService()
