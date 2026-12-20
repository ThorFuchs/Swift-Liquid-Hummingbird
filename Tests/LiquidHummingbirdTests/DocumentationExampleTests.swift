// SPDX-License-Identifier: Apache-2.0
import Hummingbird
import HummingbirdTesting
import Liquid
import LiquidHummingbird
import Testing

// Keeps the examples in README.md and the DocC catalog compiling and true.

private struct Page: Encodable, Sendable {
    let title: String
}

@Suite("Documentation examples")
struct DocumentationExampleTests {
    @Test func quickStart() async throws {
        let templates = try LiquidHummingbirdTemplates([
            .init("home", "<h1>{{ title | escape }}</h1>"),
        ])
        let renderer = LiquidHummingbirdRenderer(templates: templates)

        let router = Router()
        router.get("/") { _, _ -> LiquidHummingbirdView in
            try await renderer.render("home", Page(title: "Hello from Liquid"))
        }
        try await Application(router: router).test(.router) { client in
            let response = try await client.execute(uri: "/", method: .get)
            #expect(String(buffer: response.body) == "<h1>Hello from Liquid</h1>")
        }
    }

    @Test func layoutWithPartial() async throws {
        let templates = try LiquidHummingbirdTemplates([
            .init("layout", "<main>{{ content }}</main>"),
            .init("greeting", "Hi {{ name | escape }}"),
            .init("home", "{% capture content %}{% render 'greeting', name: user %}{% endcapture %}{% render 'layout', content: content %}"),
        ])
        let renderer = LiquidHummingbirdRenderer(templates: templates)
        let view = try await renderer.render("home", context: ["user": "Ada"])
        #expect(view.html == "<main>Hi Ada</main>")
    }

    @Test func requestDataOnlyWhenPassed() async throws {
        let renderer = LiquidHummingbirdRenderer(templates: try .init([
            .init("search", "Results for {{ query | escape }}"),
        ]))
        let router = Router()
        router.get("search") { request, _ -> LiquidHummingbirdView in
            let query = request.uri.queryParameters["q"].map(String.init) ?? ""
            return try await renderer.render("search", context: ["query": .string(query)])
        }
        try await Application(router: router).test(.router) { client in
            let response = try await client.execute(uri: "/search?q=%3Cscript%3E", method: .get)
            #expect(String(buffer: response.body) == "Results for &lt;script&gt;")
        }
    }
}
