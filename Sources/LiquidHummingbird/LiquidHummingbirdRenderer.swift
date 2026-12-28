// SPDX-License-Identifier: Apache-2.0
import Hummingbird
import Liquid

/// Renders Liquid templates into Hummingbird responses.
///
/// Create one renderer at startup and share it: it is an immutable `Sendable`
/// value, so every route and every request can use it at once.
///
/// ```swift
/// let renderer = LiquidHummingbirdRenderer(templates: try .init(directory: "Templates"))
/// let router = Router()
/// router.get("/") { _, _ -> LiquidHummingbirdView in
///     try await renderer.render("home", Page(title: "Hello"))
/// }
/// ```
///
/// Request data never reaches a template unless your route puts it into the
/// context. Liquid does not escape output on its own: use `| escape` for every
/// value that is not trusted HTML.
public struct LiquidHummingbirdRenderer: Sendable {
    /// The Liquid engine: filters, limits, strict filters and reference time.
    public let engine: LiquidEngine
    /// The templates this renderer can render.
    public let templates: LiquidHummingbirdTemplates

    /// Creates a renderer.
    /// - Parameters:
    ///   - engine: The Liquid engine. Defaults to Liquid's standard filters and limits.
    ///   - templates: The templates, also used for partials.
    public init(engine: LiquidEngine = .init(), templates: LiquidHummingbirdTemplates) {
        self.engine = engine
        self.templates = templates
    }

    /// Renders a template with an `Encodable` model as its context.
    ///
    /// The model is converted with Swift-Liquid's `LiquidObject(encoding:)`:
    /// integers stay integers, `Double` values stay floating-point, and the model
    /// must encode as a keyed object. A failed render never returns partial output.
    /// - Parameters:
    ///   - name: The template's name, with or without `.liquid`.
    ///   - context: The model whose properties become template variables.
    ///   - status: The response status. Defaults to `200 OK`.
    /// - Returns: The rendered view.
    /// - Throws: ``LiquidHummingbirdError``, a Liquid JSON conversion failure
    ///   when the model does not encode as an object or holds a number Liquid
    ///   cannot represent, the model's `EncodingError`, a Liquid error, or
    ///   `CancellationError`.
    public func render(_ name: String, _ context: some Encodable,
                       status: HTTPResponse.Status = .ok) async throws -> LiquidHummingbirdView {
        try await render(name, context: try LiquidObject(encoding: context), status: status)
    }

    /// Renders a template with a context you built yourself.
    ///
    /// Use this for contexts from `LiquidObject(json)`, for custom encoding
    /// options, or to reuse one converted context for many renders.
    /// - Parameters:
    ///   - name: The template's name, with or without `.liquid`.
    ///   - context: The template variables.
    ///   - status: The response status. Defaults to `200 OK`.
    /// - Returns: The rendered view.
    /// - Throws: ``LiquidHummingbirdError``, a Liquid error, or `CancellationError`.
    public func render(_ name: String, context: LiquidObject = [:],
                       status: HTTPResponse.Status = .ok) async throws -> LiquidHummingbirdView {
        try Task.checkCancellation()
        let template = try templates.template(named: name)
        let output = try await engine.render(template, context: context, registry: templates.registry,
                                             syntaxMode: templates.syntaxMode)
        try Task.checkCancellation()
        return LiquidHummingbirdView(output, status: status)
    }
}
