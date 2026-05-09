// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

import Bytes

/// A WHATWG URL value. All fields are pre-decoded (Swift Strings).
/// Serialize via ``serialized()`` for the canonical wire form.
public struct URI: Sendable, Equatable, Hashable {
    /// The host component of an authority.
    public enum Host: Sendable, Equatable, Hashable {
        case domain(String)
        case ipv4(UInt32)
        case ipv6(IPv6Address)
        case opaque(String)
    }

    public var scheme: String
    public var username: String
    public var password: String
    public var host: Host?
    public var port: UInt16?
    public var path: [String]
    public var query: String?
    public var fragment: String?

    public init(
        scheme: String = "",
        username: String = "",
        password: String = "",
        host: Host? = nil,
        port: UInt16? = nil,
        path: [String] = [],
        query: String? = nil,
        fragment: String? = nil
    ) {
        self.scheme = scheme
        self.username = username
        self.password = password
        self.host = host
        self.port = port
        self.path = path
        self.query = query
        self.fragment = fragment
    }

    /// Parse a WHATWG URL string.
    public static func parse(_ string: String) throws(URIError) -> URI {
        try Parser.parse(string)
    }

    /// Serialize back to bytes per the WHATWG URL serializer.
    public func serialized() -> Bytes {
        Serializer.serialize(self)
    }

    /// Convenience: serialize and decode as a String.
    public func string() -> String {
        let bytes = serialized()
        return String(decoding: bytes.storage, as: UTF8.self)
    }
}
