// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import URI

@Suite("Parser — special schemes")
struct ParserSpecialSchemesTests {
    @Test("http default port (80) elided")
    func httpDefault() throws {
        let u = try URI.parse("http://example.com:80")
        #expect(u.port == nil)
    }

    @Test("https default port (443) elided")
    func httpsDefault() throws {
        let u = try URI.parse("https://example.com:443")
        #expect(u.port == nil)
    }

    @Test("ws default port (80) elided")
    func wsDefault() throws {
        let u = try URI.parse("ws://example.com:80")
        #expect(u.port == nil)
    }

    @Test("wss default port (443) elided")
    func wssDefault() throws {
        let u = try URI.parse("wss://example.com:443")
        #expect(u.port == nil)
    }

    @Test("ftp default port (21) elided")
    func ftpDefault() throws {
        let u = try URI.parse("ftp://example.com:21")
        #expect(u.port == nil)
    }

    @Test("non-default port preserved")
    func nonDefault() throws {
        let u = try URI.parse("http://example.com:8080")
        #expect(u.port == 8080)
    }

    @Test("file:///local/path has empty host")
    func fileLocal() throws {
        let u = try URI.parse("file:///local/path")
        #expect(u.scheme == "file")
        #expect(u.host == nil)
        #expect(u.path == ["local", "path"])
    }
}
