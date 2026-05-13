// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import URI

@Suite("HostParser")
struct HostParserTests {
    @Test("ASCII domain")
    func domain() throws {
        let h = try HostParser.parse("example.com", isSpecial: true)
        if case .domain(let s) = h { #expect(s == "example.com") } else { Issue.record("expected domain") }
    }

    @Test("IPv4 dotted quad")
    func ipv4() throws {
        let h = try HostParser.parse("192.168.1.1", isSpecial: true)
        if case .ipv4(let v) = h { #expect(v == 0xC0A80101) } else { Issue.record("expected ipv4") }
    }

    @Test("IPv6 in brackets")
    func ipv6() throws {
        let h = try HostParser.parse("[::1]", isSpecial: true)
        if case .ipv6(let addr) = h { #expect(addr.segments[7] == 1) } else { Issue.record("expected ipv6") }
    }

    @Test("opaque host for non-special scheme")
    func opaque() throws {
        let h = try HostParser.parse("example.com", isSpecial: false)
        if case .opaque(let s) = h { #expect(s == "example.com") } else { Issue.record("expected opaque") }
    }

    @Test("non-ASCII host on special scheme auto-encodes via UTS #46 (v0.3)")
    func nonASCIIDomain() throws(URIError) {
        let h = try HostParser.parse("példa.com", isSpecial: true)
        if case .domain(let s) = h {
            #expect(s.hasPrefix("xn--"))
            #expect(s.hasSuffix(".com"))
        } else {
            Issue.record("expected .domain, got \(h)")
        }
    }

    @Test("IPv6 missing closing bracket fails")
    func ipv6NoClose() {
        #expect(throws: URIError.invalidHost("[::1")) {
            try HostParser.parse("[::1", isSpecial: true)
        }
    }

    @Test("empty host on special scheme fails")
    func emptySpecial() {
        #expect(throws: URIError.invalidHost("")) {
            try HostParser.parse("", isSpecial: true)
        }
    }

    @Test("empty host on non-special scheme is opaque empty")
    func emptyNonSpecial() throws {
        let h = try HostParser.parse("", isSpecial: false)
        if case .opaque(let s) = h { #expect(s == "") } else { Issue.record("expected opaque empty") }
    }
}
