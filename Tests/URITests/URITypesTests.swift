// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import URI

@Suite("URI public types")
struct URITypesTests {
    @Test("URI.init holds all components")
    func basicInit() {
        let u = URI(
            scheme: "https",
            username: "alice",
            password: "secret",
            host: .domain("example.com"),
            port: 8443,
            path: ["api", "v1"],
            query: "q=1",
            fragment: "section"
        )
        #expect(u.scheme == "https")
        #expect(u.username == "alice")
        #expect(u.password == "secret")
        #expect(u.host == .domain("example.com"))
        #expect(u.port == 8443)
        #expect(u.path == ["api", "v1"])
        #expect(u.query == "q=1")
        #expect(u.fragment == "section")
    }

    @Test("URI is Equatable")
    func equatable() {
        let a = URI(scheme: "http")
        let b = URI(scheme: "http")
        let c = URI(scheme: "https")
        #expect(a == b)
        #expect(a != c)
    }

    @Test("URI is Hashable")
    func hashable() {
        let a = URI(scheme: "http", host: .domain("a.com"))
        let b = URI(scheme: "http", host: .domain("a.com"))
        let s: Set<URI> = [a, b]
        #expect(s.count == 1)
    }

    @Test("URI is Sendable")
    func sendable() {
        let _: any Sendable = URI(scheme: "http")
    }

    @Test("URI default-init uses empty/nil component values")
    func defaults() {
        let u = URI(scheme: "x")
        #expect(u.username == "")
        #expect(u.password == "")
        #expect(u.host == nil)
        #expect(u.port == nil)
        #expect(u.path == [])
        #expect(u.query == nil)
        #expect(u.fragment == nil)
    }
}
