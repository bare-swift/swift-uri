// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import URI
import Bytes

@Suite("Serializer")
struct SerializerTests {
    @Test("simple URL round-trip")
    func simple() throws {
        let u = try URI.parse("http://example.com/path")
        #expect(u.string() == "http://example.com/path")
    }

    @Test("URL with query and fragment")
    func queryFragment() throws {
        let u = try URI.parse("http://example.com/path?q=1#f")
        #expect(u.string() == "http://example.com/path?q=1#f")
    }

    @Test("URL with userinfo")
    func userinfo() throws {
        let u = try URI.parse("http://alice:pass@example.com/")
        #expect(u.string() == "http://alice:pass@example.com/")
    }

    @Test("URL with port (non-default)")
    func nonDefaultPort() throws {
        let u = try URI.parse("http://example.com:8080/")
        #expect(u.string() == "http://example.com:8080/")
    }

    @Test("URL with IPv6 host (default port elided)")
    func ipv6() throws {
        let u = try URI.parse("http://[::1]:80/")
        #expect(u.string() == "http://[::1]/")
    }

    @Test("Component construction round-trip")
    func componentBuild() {
        let u = URI(
            scheme: "https",
            host: .domain("example.com"),
            path: ["api", "v1"]
        )
        #expect(u.string() == "https://example.com/api/v1")
    }
}
