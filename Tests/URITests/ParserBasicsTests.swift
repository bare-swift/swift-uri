// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import URI

@Suite("Parser — basics (scheme + dispatch)")
struct ParserBasicsTests {
    @Test("simple http: URL with empty everything else")
    func schemeOnly() throws {
        let u = try URI.parse("http://")
        #expect(u.scheme == "http")
    }

    @Test("URL with all components")
    func allComponents() throws {
        let u = try URI.parse("https://example.com/p?q=1#f")
        #expect(u.scheme == "https")
        #expect(u.host == .domain("example.com"))
        #expect(u.path == ["p"])
        #expect(u.query == "q=1")
        #expect(u.fragment == "f")
    }

    @Test("missing scheme fails")
    func missingScheme() {
        #expect(throws: URIError.missingScheme) {
            try URI.parse("example.com/path")
        }
    }

    @Test("invalid scheme character fails")
    func invalidScheme() {
        #expect(throws: (any Error).self) {
            try URI.parse("ht_tp://example.com")
        }
    }

    @Test("scheme starting with digit fails")
    func schemeStartsWithDigit() {
        #expect(throws: (any Error).self) {
            try URI.parse("1http://example.com")
        }
    }

    @Test("scheme is lowercased")
    func schemeLowercase() throws {
        let u = try URI.parse("HTTPS://example.com")
        #expect(u.scheme == "https")
    }

    @Test("scheme allows + . - characters after first")
    func schemeAllowedChars() throws {
        let u = try URI.parse("git+ssh://example.com/repo")
        #expect(u.scheme == "git+ssh")
    }

    @Test("empty input fails")
    func empty() {
        #expect(throws: URIError.missingScheme) {
            try URI.parse("")
        }
    }
}
