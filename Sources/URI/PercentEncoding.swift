// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

import Bytes

/// Internal: percent-encoding per WHATWG URL spec § 1.3.
/// https://url.spec.whatwg.org/#percent-encoded-bytes
///
/// Encode sets are NOT strictly nested. Backtick is in the fragment set
/// but NOT the query set; it returns in the path set. Each set's
/// membership is checked explicitly.
enum PercentEncoding {
    enum Set {
        case c0
        case fragment
        case query
        case specialQuery
        case path
        case userinfo
        case component
    }

    static func mustEncode(_ c: Unicode.Scalar, in set: Set) -> Bool {
        // C0 control set: 0x00..0x1F + > 0x7E. Always encoded.
        if c.value <= 0x1F || c.value > 0x7E {
            return true
        }
        let v = c.value
        switch set {
        case .c0:
            return false
        case .fragment:
            return v == 0x20 || v == 0x22 || v == 0x3C || v == 0x3E || v == 0x60
        case .query:
            return v == 0x20 || v == 0x22 || v == 0x23 || v == 0x3C || v == 0x3E
        case .specialQuery:
            return v == 0x20 || v == 0x22 || v == 0x23 || v == 0x3C || v == 0x3E || v == 0x27
        case .path:
            return v == 0x20 || v == 0x22 || v == 0x23 || v == 0x3C || v == 0x3E
                || v == 0x3F || v == 0x60 || v == 0x7B || v == 0x7D
        case .userinfo:
            return v == 0x20 || v == 0x22 || v == 0x23 || v == 0x3C || v == 0x3E
                || v == 0x3F || v == 0x60 || v == 0x7B || v == 0x7D
                || v == 0x2F || v == 0x3A || v == 0x3B || v == 0x3D || v == 0x40
                || v == 0x5B || v == 0x5C || v == 0x5D || v == 0x5E || v == 0x7C
        case .component:
            return v == 0x20 || v == 0x22 || v == 0x23 || v == 0x3C || v == 0x3E
                || v == 0x3F || v == 0x60 || v == 0x7B || v == 0x7D
                || v == 0x2F || v == 0x3A || v == 0x3B || v == 0x3D || v == 0x40
                || v == 0x5B || v == 0x5C || v == 0x5D || v == 0x5E || v == 0x7C
                || v == 0x24 || v == 0x25 || v == 0x26 || v == 0x2B || v == 0x2C
        }
    }

    static func encode(_ string: String, in set: Set) -> String {
        var out: String = ""
        out.reserveCapacity(string.utf8.count)
        for scalar in string.unicodeScalars {
            if !mustEncode(scalar, in: set) {
                out.unicodeScalars.append(scalar)
            } else {
                for byte in String(scalar).utf8 {
                    out.append(percentEncodedByte(byte))
                }
            }
        }
        return out
    }

    static func percentEncodedByte(_ byte: UInt8) -> String {
        let hex = "0123456789ABCDEF"
        let hi = hex[hex.index(hex.startIndex, offsetBy: Int(byte >> 4))]
        let lo = hex[hex.index(hex.startIndex, offsetBy: Int(byte & 0x0F))]
        return "%\(hi)\(lo)"
    }

    static func decode(_ string: String) throws(URIError) -> Bytes {
        var out: Bytes = Bytes()
        let utf8 = Array(string.utf8)
        var i: Int = 0
        while i < utf8.count {
            let b = utf8[i]
            if b == 0x25 {
                guard i + 2 < utf8.count else {
                    throw .invalidPercentEncoding(string)
                }
                let hi = utf8[i + 1]
                let lo = utf8[i + 2]
                guard let hiVal = hexValue(hi), let loVal = hexValue(lo) else {
                    throw .invalidPercentEncoding(string)
                }
                out.append(UInt8(hiVal << 4 | loVal))
                i += 3
            } else {
                out.append(b)
                i += 1
            }
        }
        return out
    }

    private static func hexValue(_ b: UInt8) -> UInt8? {
        switch b {
        case 0x30...0x39: return b - 0x30
        case 0x41...0x46: return b - 0x41 + 10
        case 0x61...0x66: return b - 0x61 + 10
        default: return nil
        }
    }
}
