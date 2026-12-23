// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import URI

@Suite("URI.Host IDNA accessors (v0.2)")
struct HostIDNATests {
    @Test("asciiDomain: pure-ASCII passes through")
    func asciiDomainASCIIPassthrough() {
        let host = URI.Host.domain("example.com")
        #expect(host.asciiDomain == "example.com")
    }

    @Test("asciiDomain: Unicode → ACE")
    func asciiDomainUnicode() {
        let host = URI.Host.domain("bücher.example")
        #expect(host.asciiDomain == "xn--bcher-kva.example")
    }

    @Test("asciiDomain: multi-Unicode labels")
    func asciiDomainMultiUnicode() {
        let host = URI.Host.domain("bücher.müller")
        #expect(host.asciiDomain == "xn--bcher-kva.xn--mller-kva")
    }

    @Test("asciiDomain: returns nil for .ipv4")
    func asciiDomainIPv4Nil() {
        let host = URI.Host.ipv4(0xC0000201)  // 192.0.2.1
        #expect(host.asciiDomain == nil)
    }

    @Test("asciiDomain: returns nil for .ipv6")
    func asciiDomainIPv6Nil() {
        let host = URI.Host.ipv6(URI.IPv6Address(segments: [0, 0, 0, 0, 0, 0, 0, 1]))
        #expect(host.asciiDomain == nil)
    }

    @Test("asciiDomain: returns nil for .opaque")
    func asciiDomainOpaqueNil() {
        let host = URI.Host.opaque("custom-host")
        #expect(host.asciiDomain == nil)
    }

    @Test("unicodeDomain: ACE → Unicode")
    func unicodeDomainACE() {
        let host = URI.Host.domain("xn--bcher-kva.example")
        #expect(host.unicodeDomain == "bücher.example")
    }

    @Test("unicodeDomain: pure-ASCII passes through")
    func unicodeDomainASCIIPassthrough() {
        let host = URI.Host.domain("example.com")
        #expect(host.unicodeDomain == "example.com")
    }

    @Test("unicodeDomain: multi-ACE labels")
    func unicodeDomainMultiACE() {
        let host = URI.Host.domain("xn--bcher-kva.xn--mller-kva")
        #expect(host.unicodeDomain == "bücher.müller")
    }

    @Test("unicodeDomain: malformed xn-- passes through raw")
    func unicodeDomainMalformed() {
        // "xn--!!!.example" — invalid Punycode (`!` is not a base-36 digit).
        let host = URI.Host.domain("xn--!!!.example")
        let result = host.unicodeDomain
        // We expect either the raw `xn--!!!` label preserved, OR the
        // full hostname if the second label also passes through.
        #expect(result == "xn--!!!.example")
    }

    @Test("unicodeDomain: returns nil for .ipv4")
    func unicodeDomainIPv4Nil() {
        let host = URI.Host.ipv4(0xC0000201)
        #expect(host.unicodeDomain == nil)
    }

    @Test("parse pre-encoded ACE then access unicodeDomain")
    func parseACEAndDecode() throws {
        // v0.3: parser auto-encodes Unicode hostnames via UTS #46. ACE input
        // also still works — it round-trips through IDNA.toASCII unchanged.
        let uri = try URI.parse("https://xn--bcher-kva.example/")
        #expect(uri.host == .domain("xn--bcher-kva.example"))
        #expect(uri.host?.asciiDomain == "xn--bcher-kva.example")
        #expect(uri.host?.unicodeDomain == "bücher.example")
    }

    @Test("compose URI with IDNA-encoded host (bypassing parser)")
    func composeWithIDNAHost() {
        // v0.2 callers needing Unicode hostnames pre-encode via IDNA.toASCII
        // and either compose the URI directly or pre-substitute in the input
        // string before parse.
        let host = URI.Host.domain("bücher.example")
        let uri = URI(scheme: "https", host: host, path: [""])
        #expect(uri.host?.asciiDomain == "xn--bcher-kva.example")
        #expect(uri.host?.unicodeDomain == "bücher.example")
    }

    @Test("v0.3: parse Unicode hostname auto-encodes via UTS #46")
    func parseUnicodeHostnameAutoEncodes() throws {
        let uri = try URI.parse("https://Bücher.Example/")
        #expect(uri.host?.asciiDomain == "xn--bcher-kva.example")
        #expect(uri.host?.unicodeDomain == "bücher.example")
    }

    @Test("v0.3: multi-label Unicode hostname auto-encodes")
    func parseMultiLabelUnicode() throws {
        let uri = try URI.parse("https://例子.müller/")
        #expect(uri.host?.asciiDomain?.hasPrefix("xn--") == true)
        #expect(uri.host?.unicodeDomain == "例子.müller")
    }

    @Test("v0.3: case-different Unicode hostname normalizes")
    func parseCaseDifferentNormalizes() throws {
        let lower = try URI.parse("https://bücher.example/")
        let upper = try URI.parse("https://BÜCHER.example/")
        #expect(lower.host?.asciiDomain == upper.host?.asciiDomain)
    }

    @Test("v0.3: disallowed character throws idnaProcessing")
    func parseDisallowedThrowsIDNAProcessing() {
        let bad = String(Unicode.Scalar(0xFDD0)!)
        let input = "https://a" + bad + "b.com/"
        do {
            _ = try URI.parse(input)
            Issue.record("Expected throw")
        } catch URIError.idnaProcessing(let idnaError) {
            if case .disallowedCharacter = idnaError { /* expected */ }
            else { Issue.record("Wrong inner IDNAError: \(idnaError)") }
        } catch {
            Issue.record("Wrong error: \(error)")
        }
    }

    @Test("v0.5: UTS #46 validity rejects a joiner between Latin letters")
    func parseInvalidJoinerThrows() {
        #expect(throws: URIError.idnaProcessing(.invalidJoiner)) {
            try URI.parse("https://a\u{200D}b\u{00FC}.com/")
        }
    }

    @Test("v0.5: UTS #46 validity rejects a bidi rule break")
    func parseBidiBreakThrows() {
        // An LTR label starting with a digit in a name with Hebrew.
        #expect(throws: URIError.idnaProcessing(.bidiRule)) {
            try URI.parse("https://1a.\u{05D0}\u{05D1}/")
        }
    }

    @Test("v0.5: hyphens are not checked (WHATWG, beStrict false)")
    func parseLeadingHyphenUnicode() throws {
        let uri = try URI.parse("https://-b\u{00FC}cher-.example/")
        #expect(uri.host?.asciiDomain?.hasPrefix("xn---") == true)
    }
}
