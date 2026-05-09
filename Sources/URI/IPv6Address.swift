// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

extension URI {
    /// IPv6 address: 8 16-bit segments in network byte order.
    public struct IPv6Address: Sendable, Equatable, Hashable {
        public let segments: [UInt16]

        public init(segments: [UInt16]) {
            precondition(segments.count == 8, "IPv6 must have exactly 8 segments")
            self.segments = segments
        }
    }
}
