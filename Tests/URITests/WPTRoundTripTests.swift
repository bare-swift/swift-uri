// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
// WPT URL test vectors (curated subset for v0.1).
//
// Source: https://github.com/web-platform-tests/wpt/blob/master/url/resources/urltestdata.json
//
// Curation rationale: ~60 representative absolute-URL cases covering each
// special scheme, default-port elision, IPv4/IPv6 host literals, path
// normalization, query, fragment, percent-encoding interactions, and parse
// errors. Cases that depend on a base URL (relative resolution) or on IDNA
// (non-ASCII hosts) are intentionally omitted — both are out of scope for
// v0.1 per the design spec.

import Testing
@testable import URI

@Suite("WPT round-trip — curated subset")
struct WPTRoundTripTests {
    /// Each case: (input, expectedSerialized). `nil` expected → expect throw.
    static let cases: [(input: String, expected: String?)] = [
        // --- Basic shapes (every special scheme) ---
        ("http://example.com/", "http://example.com/"),
        ("https://example.com/", "https://example.com/"),
        ("ws://example.com/", "ws://example.com/"),
        ("wss://example.com/", "wss://example.com/"),
        ("ftp://example.com/", "ftp://example.com/"),

        // --- Default port elision ---
        ("http://example.com:80/", "http://example.com/"),
        ("https://example.com:443/", "https://example.com/"),
        ("ws://example.com:80/", "ws://example.com/"),
        ("wss://example.com:443/", "wss://example.com/"),
        ("ftp://example.com:21/", "ftp://example.com/"),
        ("http://example.com:8080/", "http://example.com:8080/"),
        ("https://example.com:8443/", "https://example.com:8443/"),
        ("http://example.com:443/", "http://example.com:443/"),  // 443 is default for https, not http

        // --- Userinfo ---
        ("http://user@example.com/", "http://user@example.com/"),
        ("http://user:pass@example.com/", "http://user:pass@example.com/"),
        ("http://user:p%40ss@example.com/", "http://user:p%40ss@example.com/"),

        // --- Path basics ---
        ("http://example.com", "http://example.com/"),
        ("http://example.com/", "http://example.com/"),
        ("http://example.com/a", "http://example.com/a"),
        ("http://example.com/a/b", "http://example.com/a/b"),
        ("http://example.com/a/b/c", "http://example.com/a/b/c"),

        // --- Path normalization ---
        ("http://example.com/a/./b", "http://example.com/a/b"),
        ("http://example.com/a/b/../c", "http://example.com/a/c"),
        ("http://example.com/a/./b/./c", "http://example.com/a/b/c"),
        ("http://example.com/a/b/c/../../d", "http://example.com/a/d"),
        ("http://example.com/./a", "http://example.com/a"),

        // --- Query ---
        ("http://example.com/?q=1", "http://example.com/?q=1"),
        ("http://example.com/?a=1&b=2", "http://example.com/?a=1&b=2"),
        ("http://example.com/path?x=hello", "http://example.com/path?x=hello"),
        ("http://example.com/?", "http://example.com/?"),

        // --- Fragment ---
        ("http://example.com/#section", "http://example.com/#section"),
        ("http://example.com/#", "http://example.com/#"),
        ("http://example.com/path#anchor", "http://example.com/path#anchor"),
        ("http://example.com/?q=1#f", "http://example.com/?q=1#f"),

        // --- IPv4 hosts ---
        ("http://192.168.1.1/", "http://192.168.1.1/"),
        ("http://127.0.0.1/", "http://127.0.0.1/"),
        ("http://10.0.0.1:8080/", "http://10.0.0.1:8080/"),
        ("http://0.0.0.0/", "http://0.0.0.0/"),
        ("http://255.255.255.255/", "http://255.255.255.255/"),

        // --- IPv6 hosts ---
        ("http://[::1]/", "http://[::1]/"),
        ("http://[::1]:80/", "http://[::1]/"),
        ("http://[::1]:8080/", "http://[::1]:8080/"),
        ("http://[2001:db8::1]/", "http://[2001:db8::1]/"),
        ("http://[fe80::1]/", "http://[fe80::1]/"),
        ("http://[1:2:3:4:5:6:7:8]/", "http://[1:2:3:4:5:6:7:8]/"),

        // --- Percent-encoding in path/fragment ---
        ("http://example.com/p%20a%20th", "http://example.com/p%20a%20th"),
        ("http://example.com/#hello%20world", "http://example.com/#hello%20world"),

        // --- Trailing slashes / multiple slashes in path ---
        ("http://example.com/a/", "http://example.com/a/"),
        ("http://example.com/a//b", "http://example.com/a//b"),  // WHATWG keeps empty segments

        // --- file:// URLs (empty host) ---
        ("file:///path/to/file", "file:///path/to/file"),
        ("file:///", "file:///"),

        // --- Error cases ---
        ("", nil),                       // empty input
        ("not-a-url", nil),              // no scheme
        ("/just/a/path", nil),           // scheme-relative path
        ("?query-only", nil),            // no scheme
        ("#fragment-only", nil),         // no scheme
        ("1http://example.com/", nil),   // scheme starts with digit
        ("http://[::1", nil),            // unclosed IPv6 bracket
        ("http://example.com:99999/", nil), // port out of range
        ("http://example.com:abc/", nil),   // non-numeric port
        // ("http://exámple.com/", ...) — v0.3 auto-encodes via UTS #46; no longer rejected.
    ]

    @Test("WPT round-trip cases", arguments: cases)
    func wptRoundTrip(input: String, expected: String?) {
        if let expected {
            do {
                let u = try URI.parse(input)
                #expect(u.string() == expected, "parse('\(input)') → '\(u.string())' (want '\(expected)')")
            } catch {
                Issue.record("expected '\(input)' to parse to '\(expected)' but threw \(error)")
            }
        } else {
            #expect(throws: (any Error).self) {
                try URI.parse(input)
            }
        }
    }
}
