// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import URI
import Bytes

@Suite("End-to-end")
struct EndToEndTests {
    @Test("full realistic URL round-trips through parse + serialize")
    func realistic() throws {
        let s = "https://alice:secret@example.com:8443/api/v1/users?include=posts&lang=en#header-2"
        let u = try URI.parse(s)
        #expect(u.scheme == "https")
        #expect(u.username == "alice")
        #expect(u.password == "secret")
        #expect(u.host == .domain("example.com"))
        #expect(u.port == 8443)
        #expect(u.path == ["api", "v1", "users"])
        #expect(u.query == "include=posts&lang=en")
        #expect(u.fragment == "header-2")
        #expect(u.string() == s)
    }

    @Test("query parameters round-trip through parse + URIQueryParameters")
    func queryParameters() throws {
        let u = try URI.parse("http://example.com/?foo=bar&baz=qux")
        let qp = URIQueryParameters.parse(u.query!)
        #expect(qp.first(named: "foo") == "bar")
        #expect(qp.first(named: "baz") == "qux")
    }
}
