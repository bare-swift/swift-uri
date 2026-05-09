// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

import Bytes

/// Sendable, Foundation-free WHATWG URL parser + serializer.
///
/// See ``URI/parse(_:)`` for the entry point.
public struct URI: Sendable, Equatable, Hashable {
    /// The host component of an authority.
    public enum Host: Sendable, Equatable, Hashable {
        case domain(String)
        case ipv4(UInt32)
        case ipv6(IPv6Address)
        case opaque(String)
    }

    // Full struct body fills in Task 10.
    private init() {}
}
