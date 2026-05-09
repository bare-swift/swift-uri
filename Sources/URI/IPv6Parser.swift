// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// Internal: IPv6 parser per WHATWG URL spec § "concept-ipv6-parser".
/// https://url.spec.whatwg.org/#concept-ipv6-parser
enum IPv6Parser {
    static func parse(_ input: String) throws(URIError) -> URI.IPv6Address {
        var segments: [UInt16] = Array(repeating: 0, count: 8)
        var pieceIndex: Int = 0
        var compressIndex: Int? = nil
        let chars = Array(input.unicodeScalars)
        var i: Int = 0

        // Handle leading "::"
        if i < chars.count && chars[i] == ":" {
            if i + 1 >= chars.count || chars[i + 1] != ":" {
                throw .invalidIPv6(input)
            }
            i += 2
            pieceIndex = 0
            compressIndex = pieceIndex
        }

        while i < chars.count {
            if pieceIndex == 8 {
                throw .invalidIPv6(input)
            }
            if chars[i] == ":" {
                if compressIndex != nil {
                    throw .invalidIPv6(input)
                }
                i += 1
                compressIndex = pieceIndex
                continue
            }
            // Parse 1-4 hex digits
            var value: UInt32 = 0
            var length: Int = 0
            while length < 4 && i < chars.count, let d = hexDigit(chars[i]) {
                value = value * 16 + UInt32(d)
                length += 1
                i += 1
            }
            if length == 0 {
                throw .invalidIPv6(input)
            }
            // Embedded IPv4: "." follows
            if i < chars.count && chars[i] == "." {
                if pieceIndex > 6 { throw .invalidIPv6(input) }
                let ipv4Start = i - length
                let ipv4String = String(String.UnicodeScalarView(chars[ipv4Start..<chars.count]))
                let ipv4Value: UInt32
                do {
                    ipv4Value = try IPv4Parser.parse(ipv4String)
                } catch {
                    throw .invalidIPv6(input)
                }
                segments[pieceIndex] = UInt16(ipv4Value >> 16)
                segments[pieceIndex + 1] = UInt16(ipv4Value & 0xFFFF)
                pieceIndex += 2
                i = chars.count
                break
            }
            if value > 0xFFFF {
                throw .invalidIPv6(input)
            }
            segments[pieceIndex] = UInt16(value)
            if i < chars.count {
                if chars[i] == ":" {
                    pieceIndex += 1
                    i += 1
                    if i >= chars.count {
                        throw .invalidIPv6(input)
                    }
                } else {
                    throw .invalidIPv6(input)
                }
            } else {
                pieceIndex += 1
            }
        }

        if let ci = compressIndex {
            let swaps = pieceIndex - ci
            var j: Int = pieceIndex - 1
            var k: Int = 7
            for _ in 0..<swaps {
                segments[k] = segments[j]
                segments[j] = 0
                j -= 1
                k -= 1
            }
        } else if pieceIndex != 8 {
            throw .invalidIPv6(input)
        }

        return URI.IPv6Address(segments: segments)
    }

    private static func hexDigit(_ c: Unicode.Scalar) -> UInt8? {
        switch c {
        case "0"..."9": return UInt8(c.value - 0x30)
        case "a"..."f": return UInt8(c.value - 0x61 + 10)
        case "A"..."F": return UInt8(c.value - 0x41 + 10)
        default: return nil
        }
    }
}
