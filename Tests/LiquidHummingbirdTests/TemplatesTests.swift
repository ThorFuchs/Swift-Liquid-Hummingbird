// SPDX-License-Identifier: Apache-2.0
import Foundation
import Liquid
import LiquidHummingbird
import Testing

@Suite("Templates")
struct TemplatesTests {
    @Test func findsTemplatesWithAndWithoutSuffix() throws {
        let templates = try LiquidHummingbirdTemplates([
            .init("home", "home"),
            .init("about.liquid", "about"),
        ])
        #expect(templates.count == 2)
        #expect(templates.names == ["home", "about.liquid"])
        _ = try templates.template(named: "home")
        _ = try templates.template(named: "about")
        _ = try templates.template(named: "about.liquid")
    }

    @Test func missingTemplateIsReported() throws {
        let templates = try LiquidHummingbirdTemplates([.init("home", "x")])
        #expect(throws: LiquidHummingbirdError.templateNotFound("missing")) {
            try templates.template(named: "missing")
        }
    }

    @Test func duplicateNamesAreRejected() {
        #expect(throws: LiquidHummingbirdError.duplicateTemplateName("home")) {
            try LiquidHummingbirdTemplates([.init("home", "a"), .init("home", "b")])
        }
    }

    @Test func canonicallyEquivalentNamesStayDistinct() throws {
        // "é" precomposed and decomposed are equal Swift Strings but different bytes.
        let templates = try LiquidHummingbirdTemplates([
            .init("caf\u{E9}", "precomposed"),
            .init("cafe\u{301}", "decomposed"),
        ])
        #expect(templates.count == 2)
    }

    @Test func sourceCapacityCountsTheRootTwice() throws {
        let limits = LiquidLimits(sourceBytes: 10)
        // 6 bytes once plus 6 again as the root is 12 > 10.
        #expect(throws: LiquidHummingbirdError.templateSourceCapacityExceeded) {
            try LiquidHummingbirdTemplates([.init("a", "123456")], limits: limits)
        }
        _ = try LiquidHummingbirdTemplates([.init("a", "12345")], limits: limits)
    }

    @Test func registryLimitsApply() {
        #expect(throws: LiquidHummingbirdError.templateNameCapacityExceeded) {
            try LiquidHummingbirdTemplates([.init("a", ""), .init("b", "")],
                                           registryLimits: .init(entryCount: 1))
        }
        #expect(throws: LiquidHummingbirdError.templateNameCapacityExceeded) {
            try LiquidHummingbirdTemplates([.init("long-name", "")],
                                           registryLimits: .init(nameUTF8Bytes: 4))
        }
    }

    @Test func overlongLookupIsACapacityError() throws {
        let templates = try LiquidHummingbirdTemplates([.init("a", "")], registryLimits: .init(nameUTF8Bytes: 4))
        #expect(throws: LiquidHummingbirdError.templateNameCapacityExceeded) {
            try templates.template(named: "much-too-long")
        }
    }

    @Test func invalidUTF8IsRejected() {
        #expect(throws: LiquidHummingbirdError.invalidTemplateUTF8("bad")) {
            try LiquidHummingbirdTemplates.Source("bad", utf8: [0x61, 0xFF])
        }
    }

    @Test func syntaxErrorsSurfaceAtStartup() {
        #expect(throws: (any Error).self) {
            try LiquidHummingbirdTemplates([.init("broken", "{% if %}")], syntaxMode: .strict)
        }
    }

    @Test func loadsADirectory() throws {
        let templates = try LiquidHummingbirdTemplates(directory: Self.fixtures)
        #expect(templates.names == ["page.liquid", "partials/card.liquid"])
        _ = try templates.template(named: "partials/card")
    }

    @Test func directorySkipsSymbolicLinks() throws {
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("liquid-hb-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        try Data("real".utf8).write(to: dir.appendingPathComponent("real.liquid"))
        try FileManager.default.createSymbolicLink(
            at: dir.appendingPathComponent("link.liquid"),
            withDestinationURL: dir.appendingPathComponent("real.liquid"))
        let templates = try LiquidHummingbirdTemplates(directory: dir.path)
        #expect(templates.names == ["real.liquid"])
    }

    @Test func missingDirectoryThrows() {
        #expect(throws: LiquidHummingbirdError.unreadableDirectory("/nonexistent/liquid-hummingbird")) {
            try LiquidHummingbirdTemplates(directory: "/nonexistent/liquid-hummingbird")
        }
    }

    @Test func directoryRespectsSourceLimit() {
        #expect(throws: LiquidHummingbirdError.templateSourceCapacityExceeded) {
            try LiquidHummingbirdTemplates(directory: Self.fixtures, limits: LiquidLimits(sourceBytes: 16))
        }
    }

    static var fixtures: String {
        Bundle.module.url(forResource: "Fixtures", withExtension: nil)!.path
    }
}
