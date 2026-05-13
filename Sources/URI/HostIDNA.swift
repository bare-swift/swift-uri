// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

import IDNA

extension URI.Host {
    /// ACE (Punycode) form of a domain host, or `nil` for non-domain hosts.
    ///
    /// Pure-ASCII domains pass through unchanged. Unicode domains are
    /// UTS #46-encoded on demand via swift-idna 0.2 (v0.3 onwards — the
    /// non-throwing accessor surfaces encode failures as `nil`).
    /// Returns `nil` for IPv4 / IPv6 / opaque hosts.
    public var asciiDomain: String? {
        guard case .domain(let s) = self else { return nil }
        return try? IDNA.toASCII(s)
    }

    /// Unicode-decoded form of a domain host, or `nil` for non-domain hosts.
    ///
    /// Pure-ASCII domains without `xn--` prefix pass through. Labels with
    /// `xn--` prefix are Punycode-decoded.
    ///
    /// If a label has malformed `xn--*` Punycode, this accessor returns
    /// the raw label unchanged rather than throwing — non-throwing
    /// accessors are easier to use in display contexts (matches WHATWG
    /// URL § 3.5 "rendering" behavior).
    public var unicodeDomain: String? {
        guard case .domain(let s) = self else { return nil }
        var out: [String] = []
        out.reserveCapacity(8)
        for label in s.split(separator: ".", omittingEmptySubsequences: false) {
            let labelStr = String(label)
            if labelStr.lowercased().hasPrefix("xn--") {
                if let decoded = try? IDNA.Punycode.decodeLabel(labelStr) {
                    out.append(decoded)
                } else {
                    out.append(labelStr)
                }
            } else {
                out.append(labelStr)
            }
        }
        return out.joined(separator: ".")
    }
}
