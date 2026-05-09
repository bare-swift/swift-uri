// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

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
            for scalar in input.unicodeScalars where scalar.value > 0x7F {
                throw .idnaNotSupported(input)
            }
            return .opaque(input)
        }
        for scalar in input.unicodeScalars where scalar.value > 0x7F {
            throw .idnaNotSupported(input)
        }
        // Try IPv4 — if succeeds, host is IPv4; else fall back to domain.
        do {
            let v = try IPv4Parser.parse(input)
            return .ipv4(v)
        } catch {
            // not IPv4; treat as domain
        }
        return .domain(input)
    }
}
