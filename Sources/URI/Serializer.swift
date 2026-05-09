// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

import Bytes

/// WHATWG URL serializer. https://url.spec.whatwg.org/#url-serializing
enum Serializer {
    private static let specialSchemes: Set<String> = ["http", "https", "ws", "wss", "ftp", "file"]

    static func serialize(_ uri: URI) -> Bytes {
        var out = Bytes(reservingCapacity: 64)
        out.append(contentsOf: uri.scheme.utf8)
        out.append(0x3A) // ':'

        let isSpecial = specialSchemes.contains(uri.scheme)
        let hasAuthority = uri.host != nil || isSpecial

        if hasAuthority {
            out.append(0x2F)
            out.append(0x2F)
            if !uri.username.isEmpty || !uri.password.isEmpty {
                out.append(contentsOf: PercentEncoding.encode(uri.username, in: .userinfo).utf8)
                if !uri.password.isEmpty {
                    out.append(0x3A)
                    out.append(contentsOf: PercentEncoding.encode(uri.password, in: .userinfo).utf8)
                }
                out.append(0x40) // '@'
            }
            if let h = uri.host {
                serializeHost(h, into: &out)
            }
            if let p = uri.port {
                out.append(0x3A)
                out.append(contentsOf: String(p).utf8)
            }
        }

        if hasAuthority {
            if uri.path.isEmpty {
                out.append(0x2F)
            } else {
                for seg in uri.path {
                    out.append(0x2F)
                    out.append(contentsOf: PercentEncoding.encode(seg, in: .path).utf8)
                }
            }
        } else {
            // Opaque path (non-special scheme, no authority): emit raw segments
            // without leading or interleaving slashes.
            for seg in uri.path {
                out.append(contentsOf: PercentEncoding.encode(seg, in: .c0).utf8)
            }
        }

        if let q = uri.query {
            out.append(0x3F)
            out.append(contentsOf: q.utf8)
        }
        if let f = uri.fragment {
            out.append(0x23)
            out.append(contentsOf: PercentEncoding.encode(f, in: .fragment).utf8)
        }
        return out
    }

    private static func serializeHost(_ host: URI.Host, into out: inout Bytes) {
        switch host {
        case .domain(let d):
            out.append(contentsOf: d.utf8)
        case .opaque(let s):
            out.append(contentsOf: PercentEncoding.encode(s, in: .c0).utf8)
        case .ipv4(let v):
            let oct1 = UInt8((v >> 24) & 0xFF)
            let oct2 = UInt8((v >> 16) & 0xFF)
            let oct3 = UInt8((v >> 8) & 0xFF)
            let oct4 = UInt8(v & 0xFF)
            out.append(contentsOf: "\(oct1).\(oct2).\(oct3).\(oct4)".utf8)
        case .ipv6(let addr):
            out.append(0x5B) // '['
            out.append(contentsOf: ipv6String(addr.segments).utf8)
            out.append(0x5D) // ']'
        }
    }

    private static func ipv6String(_ segments: [UInt16]) -> String {
        var bestStart = -1
        var bestLen = 0
        var curStart = -1
        var curLen = 0
        for i in 0..<segments.count {
            if segments[i] == 0 {
                if curStart == -1 { curStart = i; curLen = 1 } else { curLen += 1 }
                if curLen > bestLen { bestLen = curLen; bestStart = curStart }
            } else {
                curStart = -1
                curLen = 0
            }
        }
        var out = ""
        var i = 0
        while i < segments.count {
            if i == bestStart && bestLen >= 2 {
                out += "::"
                i += bestLen
            } else {
                if i > 0 && !out.hasSuffix(":") { out += ":" }
                out += String(segments[i], radix: 16)
                i += 1
            }
        }
        return out
    }
}
