// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// WHATWG `URLSearchParams` analog: parse and serialize
/// `application/x-www-form-urlencoded` query strings.
public struct URIQueryParameters: Sendable, Equatable {
    public struct Pair: Sendable, Equatable, Hashable {
        public let name: String
        public let value: String
        public init(name: String, value: String) {
            self.name = name
            self.value = value
        }
    }

    public var pairs: [Pair]

    public init(_ pairs: [Pair] = []) {
        self.pairs = pairs
    }

    /// Parse `application/x-www-form-urlencoded` query string. `+` decodes to
    /// space; `%XX` is decoded; pairs split on `&`.
    public static func parse(_ raw: String) -> URIQueryParameters {
        var pairs: [Pair] = []
        for token in raw.split(separator: "&", omittingEmptySubsequences: true) {
            let s = String(token)
            if let eq = s.firstIndex(of: "=") {
                let name = decodeFormComponent(String(s[..<eq]))
                let value = decodeFormComponent(String(s[s.index(after: eq)...]))
                pairs.append(Pair(name: name, value: value))
            } else {
                pairs.append(Pair(name: decodeFormComponent(s), value: ""))
            }
        }
        return URIQueryParameters(pairs)
    }

    /// Serialize back to `application/x-www-form-urlencoded`.
    public func serialized() -> String {
        var out = ""
        var first = true
        for pair in pairs {
            if !first { out.append("&") }
            first = false
            out.append(Self.encodeFormComponent(pair.name))
            out.append("=")
            out.append(Self.encodeFormComponent(pair.value))
        }
        return out
    }

    public func first(named: String) -> String? {
        pairs.first { $0.name == named }?.value
    }

    public func all(named: String) -> [String] {
        pairs.filter { $0.name == named }.map { $0.value }
    }

    private static func encodeFormComponent(_ s: String) -> String {
        var out = ""
        for scalar in s.unicodeScalars {
            if scalar == " " {
                out.append("+")
            } else if scalar.value < 0x80 && (
                (scalar.value >= 0x30 && scalar.value <= 0x39) ||
                (scalar.value >= 0x41 && scalar.value <= 0x5A) ||
                (scalar.value >= 0x61 && scalar.value <= 0x7A) ||
                scalar == "*" || scalar == "-" || scalar == "." || scalar == "_"
            ) {
                out.unicodeScalars.append(scalar)
            } else {
                for byte in String(scalar).utf8 {
                    out.append(PercentEncoding.percentEncodedByte(byte))
                }
            }
        }
        return out
    }

    private static func decodeFormComponent(_ s: String) -> String {
        var withSpaces = ""
        for scalar in s.unicodeScalars {
            if scalar == "+" {
                withSpaces.append(" ")
            } else {
                withSpaces.unicodeScalars.append(scalar)
            }
        }
        if let bytes = try? PercentEncoding.decode(withSpaces) {
            return String(decoding: bytes.storage, as: UTF8.self)
        }
        return withSpaces
    }
}
