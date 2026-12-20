// SPDX-License-Identifier: Apache-2.0
import Foundation
import Hummingbird
import HummingbirdTesting
import Liquid
import LiquidHummingbird
import Testing

private struct Product: Encodable, Sendable {
    let name: String
    let price: Double
}

private struct Page: Encodable, Sendable {
    let title: String
    let product: Product
}

private struct Counter: Encodable, Sendable {
    let id: Int64
}

private func makeApp(engine: LiquidEngine = .init()) throws -> some ApplicationProtocol {
    let templates = try LiquidHummingbirdTemplates(directory: TemplatesTests.fixtures)
    let inline = try LiquidHummingbirdTemplates([
        .init("count", "{{ id }}"),
        .init("filter", "{{ 'x' | no_such_filter }}"),
        .init("plain", "Hello"),
    ])
    let renderer = LiquidHummingbirdRenderer(engine: engine, templates: templates)
    let other = LiquidHummingbirdRenderer(engine: engine, templates: inline)
    let router = Router()
    router.get("page") { _, _ -> LiquidHummingbirdView in
        try await renderer.render("page", Page(
            title: "<Tea & Cake>", product: Product(name: "<b>Cake</b>", price: 3.5)))
    }
    router.get("missing") { _, _ -> LiquidHummingbirdView in
        try await renderer.render("secret-name", context: [:])
    }
    router.get("count") { _, _ -> LiquidHummingbirdView in
        try await other.render("count", Counter(id: 9_007_199_254_740_993))
    }
    router.get("array") { _, _ -> LiquidHummingbirdView in
        try await other.render("count", [1, 2, 3])
    }
    router.get("filter") { _, _ -> LiquidHummingbirdView in
        try await other.render("filter")
    }
    router.get("gone") { _, _ -> LiquidHummingbirdView in
        var view = try await other.render("plain", status: .notFound)
        view.contentType = "text/plain; charset=utf-8"
        return view
    }
    return Application(router: router)
}

@Suite("HTTP")
struct HTTPTests {
    @Test func rendersPageWithPartial() async throws {
        try await makeApp().test(.router) { client in
            let response = try await client.execute(uri: "/page", method: .get)
            #expect(response.status == .ok)
            #expect(response.headers[.contentType] == "text/html; charset=utf-8")
            let body = String(buffer: response.body)
            #expect(response.headers[.contentLength] == String(body.utf8.count))
            #expect(body == "<!doctype html><title>&lt;Tea &amp; Cake&gt;</title><div class=\"card\">&lt;b&gt;Cake&lt;/b&gt;: 3.5</div>\n")
        }
    }

    @Test func largeIntegersStayExact() async throws {
        try await makeApp().test(.router) { client in
            let response = try await client.execute(uri: "/count", method: .get)
            #expect(String(buffer: response.body) == "9007199254740993")
        }
    }

    @Test func missingTemplateAnswers500WithoutItsName() async throws {
        try await makeApp().test(.router) { client in
            let response = try await client.execute(uri: "/missing", method: .get)
            #expect(response.status == .internalServerError)
            #expect(!String(buffer: response.body).contains("secret-name"))
        }
    }

    @Test func nonObjectContextIsAnError() async throws {
        try await makeApp().test(.router) { client in
            let response = try await client.execute(uri: "/array", method: .get)
            #expect(response.status == .internalServerError)
        }
    }

    @Test func strictFiltersFailTheRender() async throws {
        try await makeApp(engine: LiquidEngine(strictFilters: true)).test(.router) { client in
            let response = try await client.execute(uri: "/filter", method: .get)
            #expect(response.status == .internalServerError)
        }
    }

    @Test func laxFiltersFollowLiquid() async throws {
        try await makeApp().test(.router) { client in
            let response = try await client.execute(uri: "/filter", method: .get)
            #expect(response.status == .ok)
            #expect(String(buffer: response.body) == "x")
        }
    }

    @Test func statusAndContentTypeCanChange() async throws {
        try await makeApp().test(.router) { client in
            let response = try await client.execute(uri: "/gone", method: .get)
            #expect(response.status == .notFound)
            #expect(response.headers[.contentType] == "text/plain; charset=utf-8")
            #expect(String(buffer: response.body) == "Hello")
        }
    }

    @Test func concurrentRequestsShareOneRenderer() async throws {
        try await makeApp().test(.router) { client in
            try await withThrowingTaskGroup(of: String.self) { group in
                for _ in 0..<32 {
                    group.addTask { String(buffer: try await client.execute(uri: "/count", method: .get).body) }
                }
                for try await body in group { #expect(body == "9007199254740993") }
            }
        }
    }
}
