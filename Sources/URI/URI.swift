// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

import Bytes

/// Sendable, Foundation-free WHATWG URL parser + serializer.
///
/// See ``URI/parse(_:)`` for the entry point. The full struct definition
/// (with components, Host enum, IPv6Address) lands as the package matures.
public struct URI: Sendable, Equatable, Hashable {
    // Definition completed in Task 10.
    private init() {}
}
