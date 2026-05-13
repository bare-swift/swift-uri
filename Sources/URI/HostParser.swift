// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

import IDNA

/// Internal: host parser dispatching to IPv4/IPv6/domain/opaque.
/// https://url.spec.whatwg.org/#host-parsing
enum HostParser {
    static func parse(_ input: String, isSpecial: Bool) throws(URIError) -> URI.Host {
        if input.hasPrefix("[") {
            guard input.hasSuffix("]") else {
                throw .invalidHost(input)
            }
            let inner = String(input.dropFirst().dropLast())
            let addr = try IPv6Parser.parse(inner)
            return .ipv6(addr)
        }
        if input.isEmpty {
            if isSpecial {
                throw .invalidHost(input)
            } else {
                return .opaque("")
            }
        }
        if !isSpecial {
            // Opaque host: non-ASCII passes through (per WHATWG; no auto-encode).
            return .opaque(input)
        }
        // Special-scheme host: if input contains non-ASCII, auto-encode via UTS #46.
        let containsNonASCII = input.unicodeScalars.contains { $0.value > 0x7F }
        let asciiInput: String
        if containsNonASCII {
            let ace: String
            do {
                ace = try IDNA.toASCII(input)
            } catch {
                throw URIError.idnaProcessing(error)
            }
            asciiInput = ace
        } else {
            asciiInput = input
        }
        // Try IPv4 — if succeeds, host is IPv4; else fall back to domain.
        do {
            let v = try IPv4Parser.parse(asciiInput)
            return .ipv4(v)
        } catch {
            // not IPv4; treat as domain
        }
        return .domain(asciiInput)
    }
}
