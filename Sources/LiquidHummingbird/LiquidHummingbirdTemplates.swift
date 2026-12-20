// SPDX-License-Identifier: Apache-2.0
import Foundation
import Liquid

/// An immutable set of parsed Liquid templates, addressed by name.
///
/// Every template is parsed once, when the set is created. The same set serves
/// the template you render and every `{% render %}` and `{% include %}` partial
/// inside it. A name is looked up exactly as written, then with `.liquid`
/// appended, so `"home"` finds a template named `"home.liquid"`.
///
/// ```swift
/// let templates = try LiquidHummingbirdTemplates([
///     .init("layout", "<main>{{ content }}</main>"),
///     .init("home", "<h1>{{ title | escape }}</h1>"),
/// ])
/// ```
///
/// Rendering never reads files or the network. To keep templates on disk, load
/// them once at startup with ``init(directory:syntaxMode:limits:registryLimits:)``.
public struct LiquidHummingbirdTemplates: Sendable {
    /// One named template source.
    public struct Source: Sendable {
        /// The name used to render it and to refer to it as a partial.
        public let name: String
        /// The Liquid source text.
        public let text: String

        /// Creates a source from text.
        /// - Parameters:
        ///   - name: The template's name.
        ///   - text: The Liquid source text.
        public init(_ name: String, _ text: String) {
            self.name = name
            self.text = text
        }

        /// Creates a source from UTF-8 bytes, rejecting invalid UTF-8 instead of
        /// replacing it.
        /// - Parameters:
        ///   - name: The template's name.
        ///   - utf8: The Liquid source as UTF-8 bytes.
        /// - Throws: ``LiquidHummingbirdError/invalidTemplateUTF8(_:)``.
        public init(_ name: String, utf8: some Collection<UInt8>) throws {
            guard let text = String(validating: utf8, as: UTF8.self) else {
                throw LiquidHummingbirdError.invalidTemplateUTF8(name)
            }
            self.init(name, text)
        }
    }

    /// The parsed templates, in the order they were given.
    public let registry: LiquidTemplateRegistry
    /// The parser mode every template was parsed with.
    public let syntaxMode: LiquidSyntaxMode
    /// The number of templates.
    public var count: Int { registry.count }
    /// The template names, in the order they were given.
    public var names: [String] { registry.entries.map(\.name) }

    /// Parses templates from source text.
    ///
    /// The whole set is checked against `limits.sourceBytes` the way a render
    /// counts it: every template once, plus the largest one again as the root.
    /// - Parameters:
    ///   - sources: The templates. Names must be unique.
    ///   - syntaxMode: The Liquid parser mode. Defaults to `.lax`, like Shopify Liquid.
    ///   - limits: Liquid's parsing and rendering limits.
    ///   - registryLimits: Limits on the number of templates and their name lengths.
    /// - Throws: A Liquid syntax error naming the template's line, or a
    ///   ``LiquidHummingbirdError`` for duplicate names and exceeded capacities.
    public init(
        _ sources: [Source],
        syntaxMode: LiquidSyntaxMode = .lax,
        limits: LiquidLimits = .default,
        registryLimits: LiquidTemplateRegistry.Limits = .default
    ) throws {
        try Task.checkCancellation()
        var total = 0
        var longest = 0
        var entries: [LiquidTemplateRegistry.Entry] = []
        entries.reserveCapacity(sources.count)
        for source in sources {
            try Task.checkCancellation()
            let bytes = source.text.utf8.count
            guard bytes <= limits.sourceBytes - total else {
                throw LiquidHummingbirdError.templateSourceCapacityExceeded
            }
            total += bytes
            longest = max(longest, bytes)
            let parsed = try LiquidTemplate(source.text, syntaxMode: syntaxMode, limits: limits)
            entries.append(.init(source.name, .parsed(parsed)))
        }
        // A render admits every partial plus the selected root.
        guard longest <= limits.sourceBytes - total else {
            throw LiquidHummingbirdError.templateSourceCapacityExceeded
        }
        do {
            self.registry = try LiquidTemplateRegistry(entries, limits: registryLimits)
        } catch LiquidTemplateRegistry.AdmissionError.duplicateName(let name) {
            throw LiquidHummingbirdError.duplicateTemplateName(name)
        } catch is LiquidTemplateRegistry.AdmissionError {
            throw LiquidHummingbirdError.templateNameCapacityExceeded
        }
        self.syntaxMode = syntaxMode
    }

    /// Loads and parses every `.liquid` file below a directory.
    ///
    /// Call this once at startup. Each file's name is its path relative to
    /// `directory`, with `/` as separator and the `.liquid` suffix kept:
    /// `Templates/partials/card.liquid` becomes `"partials/card.liquid"`, which
    /// you render as `"partials/card"`. Files are read in sorted name order.
    /// Other files, hidden files and symbolic links are skipped.
    /// - Parameters:
    ///   - directory: The template directory.
    ///   - syntaxMode: The Liquid parser mode. Defaults to `.lax`.
    ///   - limits: Liquid's parsing and rendering limits.
    ///   - registryLimits: Limits on the number of templates and their name lengths.
    /// - Throws: ``LiquidHummingbirdError/unreadableDirectory(_:)``, a file
    ///   system error, or anything ``init(_:syntaxMode:limits:registryLimits:)`` throws.
    public init(
        directory: String,
        syntaxMode: LiquidSyntaxMode = .lax,
        limits: LiquidLimits = .default,
        registryLimits: LiquidTemplateRegistry.Limits = .default
    ) throws {
        let root = URL(fileURLWithPath: directory, isDirectory: true).standardizedFileURL
        // A missing directory must not quietly become an empty template set.
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: root.path, isDirectory: &isDirectory),
              isDirectory.boolValue else {
            throw LiquidHummingbirdError.unreadableDirectory(directory)
        }
        let keys: [URLResourceKey] = [.isRegularFileKey, .isSymbolicLinkKey]
        guard let walker = FileManager.default.enumerator(
            at: root, includingPropertiesForKeys: keys, options: [.skipsHiddenFiles]
        ) else {
            throw LiquidHummingbirdError.unreadableDirectory(directory)
        }
        let prefix = root.path.hasSuffix("/") ? root.path : root.path + "/"
        var files: [(name: String, url: URL)] = []
        while let url = walker.nextObject() as? URL {
            try Task.checkCancellation()
            guard url.pathExtension == "liquid" else { continue }
            let values = try url.resourceValues(forKeys: Set(keys))
            guard values.isRegularFile == true, values.isSymbolicLink != true else { continue }
            let path = url.standardizedFileURL.path
            guard path.hasPrefix(prefix) else { continue }
            files.append((String(path.dropFirst(prefix.count)), url))
            guard files.count <= registryLimits.entryCount else {
                throw LiquidHummingbirdError.templateNameCapacityExceeded
            }
        }
        files.sort { $0.name.utf8.lexicographicallyPrecedes($1.name.utf8) }
        var sources: [Source] = []
        sources.reserveCapacity(files.count)
        var total = 0
        for file in files {
            try Task.checkCancellation()
            let data = try Data(contentsOf: file.url)
            total += data.count
            guard total <= limits.sourceBytes else {
                throw LiquidHummingbirdError.templateSourceCapacityExceeded
            }
            sources.append(try Source(file.name, utf8: data))
        }
        try self.init(sources, syntaxMode: syntaxMode, limits: limits, registryLimits: registryLimits)
    }

    /// Returns the parsed template with this name.
    /// - Parameter name: The name as given, or without its `.liquid` suffix.
    /// - Returns: The parsed template.
    /// - Throws: ``LiquidHummingbirdError/templateNotFound(_:)``, or
    ///   ``LiquidHummingbirdError/templateNameCapacityExceeded`` for an overlong name.
    public func template(named name: String) throws -> LiquidTemplate {
        let resolved: LiquidTemplateRegistry.Resolved?
        do {
            resolved = try registry.resolve(name)
        } catch is LiquidTemplateRegistry.AdmissionError {
            throw LiquidHummingbirdError.templateNameCapacityExceeded
        }
        guard let resolved, case .parsed(let template) = resolved.content else {
            throw LiquidHummingbirdError.templateNotFound(name)
        }
        return template
    }
}
