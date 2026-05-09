// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import URI

@Suite("IPv6Address")
struct IPv6AddressTests {
    @Test("IPv6Address is Sendable, Equatable, Hashable")
    func conformances() {
        let a = URI.IPv6Address(segments: [0,0,0,0,0,0,0,1])
        let b = URI.IPv6Address(segments: [0,0,0,0,0,0,0,1])
        #expect(a == b)
        let _: any Sendable = a
    }
}

@Suite("IPv6Parser")
struct IPv6ParserTests {
    @Test("loopback ::1")
    func loopback() throws {
        let addr = try IPv6Parser.parse("::1")
        #expect(addr.segments == [0,0,0,0,0,0,0,1])
    }

    @Test("fully expanded address")
    func fullyExpanded() throws {
        let addr = try IPv6Parser.parse("2001:0db8:0000:0000:0000:0000:0000:0001")
        #expect(addr.segments == [0x2001, 0x0db8, 0, 0, 0, 0, 0, 1])
    }

    @Test("collapsed in middle 2001:db8::1")
    func collapsedMiddle() throws {
        let addr = try IPv6Parser.parse("2001:db8::1")
        #expect(addr.segments == [0x2001, 0x0db8, 0, 0, 0, 0, 0, 1])
    }

    @Test("collapsed leading ::ffff:1234")
    func collapsedLeading() throws {
        let addr = try IPv6Parser.parse("::ffff:1234")
        #expect(addr.segments == [0, 0, 0, 0, 0, 0, 0xffff, 0x1234])
    }

    @Test("collapsed trailing 2001::")
    func collapsedTrailing() throws {
        let addr = try IPv6Parser.parse("2001::")
        #expect(addr.segments == [0x2001, 0, 0, 0, 0, 0, 0, 0])
    }

    @Test("all zeros ::")
    func allZeros() throws {
        let addr = try IPv6Parser.parse("::")
        #expect(addr.segments == [0, 0, 0, 0, 0, 0, 0, 0])
    }

    @Test("IPv4-in-IPv6 ::ffff:192.168.1.1")
    func ipv4InIPv6() throws {
        let addr = try IPv6Parser.parse("::ffff:192.168.1.1")
        #expect(addr.segments == [0, 0, 0, 0, 0, 0xffff, 0xC0A8, 0x0101])
    }

    @Test("more than 8 segments fails")
    func tooManySegments() {
        #expect(throws: URIError.invalidIPv6("1:2:3:4:5:6:7:8:9")) {
            try IPv6Parser.parse("1:2:3:4:5:6:7:8:9")
        }
    }

    @Test("less than 8 segments without :: fails")
    func tooFewSegments() {
        #expect(throws: URIError.invalidIPv6("1:2:3:4:5:6:7")) {
            try IPv6Parser.parse("1:2:3:4:5:6:7")
        }
    }

    @Test("multiple :: fails")
    func multipleCollapse() {
        #expect(throws: URIError.invalidIPv6("1::2::3")) {
            try IPv6Parser.parse("1::2::3")
        }
    }

    @Test("segment > 0xFFFF fails")
    func segmentTooLarge() {
        #expect(throws: URIError.invalidIPv6("10000::")) {
            try IPv6Parser.parse("10000::")
        }
    }

    @Test("non-hex character fails")
    func nonHex() {
        #expect(throws: URIError.invalidIPv6("xyz::")) {
            try IPv6Parser.parse("xyz::")
        }
    }
}
