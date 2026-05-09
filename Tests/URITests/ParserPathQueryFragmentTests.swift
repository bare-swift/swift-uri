// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import URI

@Suite("Parser — path / query / fragment")
struct ParserPathQueryFragmentTests {
    @Test("empty path on http://example.com")
    func emptyPath() throws {
        let u = try URI.parse("http://example.com")
        // Per WHATWG, the empty trailing segment is preserved so the path
        // round-trips back to "/" via the serializer.
        #expect(u.path == [""])
    }

    @Test("single segment path")
    func singleSegment() throws {
        let u = try URI.parse("http://example.com/foo")
        #expect(u.path == ["foo"])
    }

    @Test("multi-segment path")
    func multiSegment() throws {
        let u = try URI.parse("http://example.com/foo/bar/baz")
        #expect(u.path == ["foo", "bar", "baz"])
    }

    @Test("path normalization: . removed")
    func dotSegment() throws {
        let u = try URI.parse("http://example.com/a/./b")
        #expect(u.path == ["a", "b"])
    }

    @Test("path normalization: .. pops previous segment")
    func dotDotSegment() throws {
        let u = try URI.parse("http://example.com/a/b/../c")
        #expect(u.path == ["a", "c"])
    }

    @Test("query alone")
    func queryAlone() throws {
        let u = try URI.parse("http://example.com/?q=1&lang=en")
        #expect(u.query == "q=1&lang=en")
    }

    @Test("fragment alone")
    func fragmentAlone() throws {
        let u = try URI.parse("http://example.com/#section")
        #expect(u.fragment == "section")
    }

    @Test("query and fragment together")
    func queryAndFragment() throws {
        let u = try URI.parse("http://example.com/?q=1#f")
        #expect(u.query == "q=1")
        #expect(u.fragment == "f")
    }
}
