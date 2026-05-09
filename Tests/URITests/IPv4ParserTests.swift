// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import URI

@Suite("IPv4Parser")
struct IPv4ParserTests {
    @Test("decimal four-octet form")
    func dottedQuadDecimal() throws {
        let v = try IPv4Parser.parse("192.168.1.1")
        #expect(v == 0xC0A80101)
    }

    @Test("decimal one-octet form (whole 32-bit number)")
    func single32Bit() throws {
        let v = try IPv4Parser.parse("16909060")
        #expect(v == 0x01020304)
    }

    @Test("decimal three-octet form")
    func threeParts() throws {
        let v = try IPv4Parser.parse("192.168.1")
        #expect(v == 0xC0A80001)
    }

    @Test("hex octets")
    func hexOctets() throws {
        let v = try IPv4Parser.parse("0xC0.0xA8.0x01.0x01")
        #expect(v == 0xC0A80101)
    }

    @Test("octal octets")
    func octalOctets() throws {
        let v = try IPv4Parser.parse("0300.0250.001.001")
        #expect(v == 0xC0A80101)
    }

    @Test("octet > 255 fails")
    func octetTooLarge() {
        #expect(throws: URIError.invalidIPv4("256.1.1.1")) {
            try IPv4Parser.parse("256.1.1.1")
        }
    }

    @Test("more than 4 parts fails")
    func tooManyParts() {
        #expect(throws: URIError.invalidIPv4("1.2.3.4.5")) {
            try IPv4Parser.parse("1.2.3.4.5")
        }
    }

    @Test("empty fails")
    func empty() {
        #expect(throws: URIError.invalidIPv4("")) {
            try IPv4Parser.parse("")
        }
    }

    @Test("non-numeric part fails")
    func nonNumeric() {
        #expect(throws: URIError.invalidIPv4("foo")) {
            try IPv4Parser.parse("foo")
        }
    }

    @Test("max value 255.255.255.255")
    func max() throws {
        let v = try IPv4Parser.parse("255.255.255.255")
        #expect(v == 0xFFFFFFFF)
    }

    @Test("zero 0.0.0.0")
    func zero() throws {
        let v = try IPv4Parser.parse("0.0.0.0")
        #expect(v == 0x00000000)
    }
}
