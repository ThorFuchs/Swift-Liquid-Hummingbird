// SPDX-License-Identifier: Apache-2.0

/// Errors raised by the adapter itself.
///
/// Liquid's own errors (syntax, runtime, limits), Hummingbird's errors and
/// cancellation pass through unchanged. None of these errors is an
/// `HTTPResponseError`: Hummingbird answers them with `500 Internal Server Error`
/// and does not send the message to the client.
public enum LiquidHummingbirdError: Error, Sendable, Equatable, CustomStringConvertible {
    /// No template has this name, with or without a `.liquid` suffix.
    case templateNotFound(String)
    /// Two templates have the same name.
    case duplicateTemplateName(String)
    /// The templates' source text together exceeds `LiquidLimits.sourceBytes`.
    case templateSourceCapacityExceeded
    /// A template name or the number of templates exceeds the registry limits.
    case templateNameCapacityExceeded
    /// A template file or byte source is not valid UTF-8.
    case invalidTemplateUTF8(String)
    /// The template directory could not be read.
    case unreadableDirectory(String)

    /// A short message that names the template or limit, never context data.
    public var description: String {
        switch self {
        case .templateNotFound(let name): "Template not found: \(name)"
        case .duplicateTemplateName(let name): "Duplicate template name: \(name)"
        case .templateSourceCapacityExceeded: "Template source bytes exceed LiquidLimits.sourceBytes"
        case .templateNameCapacityExceeded: "Template names exceed the registry limits"
        case .invalidTemplateUTF8(let name): "Template is not valid UTF-8: \(name)"
        case .unreadableDirectory(let path): "Template directory cannot be read: \(path)"
        }
    }
}
