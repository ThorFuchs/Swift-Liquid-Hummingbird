// SPDX-License-Identifier: Apache-2.0
import Hummingbird

/// A rendered page, ready to return from a Hummingbird route.
///
/// ```swift
/// router.get("/") { _, _ -> LiquidHummingbirdView in
///     try await renderer.render("home", Page(title: "Hello"))
/// }
/// ```
///
/// The response has `Content-Type: text/html; charset=utf-8` and a
/// `Content-Length`, unless you choose another content type.
public struct LiquidHummingbirdView: ResponseGenerator, Sendable {
    /// The rendered text.
    public let html: String
    /// The response status.
    public var status: HTTPResponse.Status
    /// The `Content-Type` header value.
    public var contentType: String

    /// Creates a view from text you already have.
    /// - Parameters:
    ///   - html: The response body.
    ///   - status: The response status. Defaults to `200 OK`.
    ///   - contentType: The `Content-Type`. Defaults to `text/html; charset=utf-8`.
    public init(_ html: String, status: HTTPResponse.Status = .ok,
                contentType: String = "text/html; charset=utf-8") {
        self.html = html
        self.status = status
        self.contentType = contentType
    }

    /// Builds the response.
    /// - Parameters:
    ///   - request: The request being answered. Not read.
    ///   - context: The request context. Not read.
    /// - Returns: The complete response.
    public func response(from request: Request, context: some RequestContext) throws -> Response {
        let buffer = ByteBuffer(string: html)
        return Response(
            status: status,
            headers: [.contentType: contentType, .contentLength: String(buffer.readableBytes)],
            body: .init(byteBuffer: buffer)
        )
    }
}
