// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import URI

@Suite("Parser — authority (userinfo + host + port)")
struct ParserAuthorityTests {
    @Test("simple host")
    func simpleHost() throws {
        let u = try URI.parse("http://example.com")
        #expect(u.host == .domain("example.com"))
    }

    @Test("host with port")
    func hostPort() throws {
        let u = try URI.parse("http://example.com:8080")
        #expect(u.host == .domain("example.com"))
        #expect(u.port == 8080)
    }

    @Test("userinfo with host and port")
    func userinfoHostPort() throws {
        let u = try URI.parse("http://alice:secret@example.com:8443")
        #expect(u.username == "alice")
        #expect(u.password == "secret")
        #expect(u.host == .domain("example.com"))
        #expect(u.port == 8443)
    }

    @Test("username only (no password)")
    func usernameOnly() throws {
        let u = try URI.parse("http://alice@example.com")
        #expect(u.username == "alice")
        #expect(u.password == "")
    }

    @Test("IPv4 host")
    func ipv4Host() throws {
        let u = try URI.parse("http://192.168.1.1")
        #expect(u.host == .ipv4(0xC0A80101))
    }

    @Test("IPv6 host")
    func ipv6Host() throws {
        let u = try URI.parse("http://[::1]:80")
        if case .ipv6(let addr) = u.host {
            #expect(addr.segments[7] == 1)
        } else {
            Issue.record("expected ipv6 host")
        }
        // Port 80 is the default for http, so it gets elided.
        #expect(u.port == nil)
    }

    @Test("invalid port (non-numeric)")
    func invalidPort() {
        #expect(throws: URIError.invalidPort("foo")) {
            try URI.parse("http://example.com:foo")
        }
    }

    @Test("port too large (> 65535)")
    func portTooLarge() {
        #expect(throws: URIError.invalidPort("99999")) {
            try URI.parse("http://example.com:99999")
        }
    }
}
