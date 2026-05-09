// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// Errors thrown by ``URI/parse(_:)`` and host-level parsers.
public enum URIError: Error, Equatable, Sendable {
    case missingScheme
    case invalidScheme(String)
    case invalidHost(String)
    case invalidPort(String)
    case invalidIPv4(String)
    case invalidIPv6(String)
    case invalidPercentEncoding(String)
    case idnaNotSupported(String)
    case malformedURL(String)
}
