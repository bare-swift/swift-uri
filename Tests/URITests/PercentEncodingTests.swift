// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import URI
import Bytes

@Suite("PercentEncoding — encode")
struct PercentEncodingEncodeTests {
    @Test("encode preserves ASCII letters/digits in all sets")
    func asciiAllowed() {
        for set: PercentEncoding.Set in [.c0, .fragment, .query, .specialQuery, .path, .userinfo, .component] {
            #expect(PercentEncoding.encode("hello", in: set) == "hello")
            #expect(PercentEncoding.encode("123", in: set) == "123")
            #expect(PercentEncoding.encode("AbC", in: set) == "AbC")
        }
    }

    @Test("C0 set encodes 0x00..0x1F + > 0x7E")
    func c0Set() {
        #expect(PercentEncoding.encode("\u{01}", in: .c0) == "%01")
        #expect(PercentEncoding.encode(" ", in: .c0) == " ")
        #expect(PercentEncoding.encode("~", in: .c0) == "~")
        #expect(PercentEncoding.encode("\u{7F}", in: .c0) == "%7F")
        #expect(PercentEncoding.encode("\u{80}", in: .c0) == "%C2%80")
    }

    @Test("fragment set encodes space, double-quote, <, >, backtick")
    func fragmentSet() {
        #expect(PercentEncoding.encode(" ", in: .fragment) == "%20")
        #expect(PercentEncoding.encode("\"", in: .fragment) == "%22")
        #expect(PercentEncoding.encode("<", in: .fragment) == "%3C")
        #expect(PercentEncoding.encode(">", in: .fragment) == "%3E")
        #expect(PercentEncoding.encode("`", in: .fragment) == "%60")
    }

    @Test("query set encodes #")
    func querySet() {
        #expect(PercentEncoding.encode("#", in: .query) == "%23")
        #expect(PercentEncoding.encode("`", in: .query) == "`")
    }

    @Test("special-query set adds apostrophe")
    func specialQuerySet() {
        #expect(PercentEncoding.encode("'", in: .specialQuery) == "%27")
        #expect(PercentEncoding.encode("'", in: .query) == "'")
    }

    @Test("path set encodes ?, backtick, {, }")
    func pathSet() {
        #expect(PercentEncoding.encode("?", in: .path) == "%3F")
        #expect(PercentEncoding.encode("`", in: .path) == "%60")
        #expect(PercentEncoding.encode("{", in: .path) == "%7B")
        #expect(PercentEncoding.encode("}", in: .path) == "%7D")
    }

    @Test("userinfo set encodes @, /, etc.")
    func userinfoSet() {
        #expect(PercentEncoding.encode("@", in: .userinfo) == "%40")
        #expect(PercentEncoding.encode("/", in: .userinfo) == "%2F")
        #expect(PercentEncoding.encode(":", in: .userinfo) == "%3A")
    }

    @Test("component set encodes $, %, &, +, ,")
    func componentSet() {
        #expect(PercentEncoding.encode("$", in: .component) == "%24")
        #expect(PercentEncoding.encode("%", in: .component) == "%25")
        #expect(PercentEncoding.encode("&", in: .component) == "%26")
        #expect(PercentEncoding.encode("+", in: .component) == "%2B")
        #expect(PercentEncoding.encode(",", in: .component) == "%2C")
    }

    @Test("multi-byte UTF-8 sequences encode each byte")
    func multiByteUTF8() {
        #expect(PercentEncoding.encode("é", in: .c0) == "%C3%A9")
    }
}

@Suite("PercentEncoding — decode")
struct PercentEncodingDecodeTests {
    @Test("decode preserves ASCII letters/digits")
    func asciiPreserved() throws {
        let bytes = try PercentEncoding.decode("hello")
        #expect(Array(bytes.storage) == Array("hello".utf8))
    }

    @Test("decode resolves %20 to space, %2F to slash, etc.")
    func basicDecode() throws {
        let s = try PercentEncoding.decode("a%20b%2Fc")
        let expected = Array("a b/c".utf8)
        #expect(Array(s.storage) == expected)
    }

    @Test("decode resolves multi-byte UTF-8 sequences")
    func decodeUTF8() throws {
        let bytes = try PercentEncoding.decode("%C3%A9")
        let expected = Array("é".utf8)
        #expect(Array(bytes.storage) == expected)
    }

    @Test("decode of invalid percent-encoding throws")
    func invalidPercent() {
        #expect(throws: URIError.invalidPercentEncoding("%2")) {
            try PercentEncoding.decode("%2")
        }
        #expect(throws: URIError.invalidPercentEncoding("%XY")) {
            try PercentEncoding.decode("%XY")
        }
    }

    @Test("lone percent throws")
    func percentNotFollowed() {
        #expect(throws: URIError.invalidPercentEncoding("%")) {
            try PercentEncoding.decode("%")
        }
    }
}
