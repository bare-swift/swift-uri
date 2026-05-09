// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

extension ParserContext {
    /// Drive the WHATWG URL state machine. v0.1 implements a streamlined
    /// version focused on absolute URLs (no base-URL relative resolution).
    mutating func run() throws(URIError) {
        try parseScheme()
        // Special schemes go through "//" then authority. Non-special schemes
        // either go to authority via "//" or to opaque-path.
        if scheme == "file" {
            try parseFileSchemeBody()
        } else if isSpecial {
            try parseSpecialSchemeBody()
        } else {
            try parseNonSpecialSchemeBody()
        }
    }

    /// Parse the scheme component up to and including the ":".
    /// Per https://url.spec.whatwg.org/#scheme-state
    mutating func parseScheme() throws(URIError) {
        if cursor >= input.count {
            throw .missingScheme
        }
        let first = input[cursor]
        if !isASCIIAlpha(first) {
            // Not even a valid scheme-start char → no scheme present.
            throw .missingScheme
        }
        var buffer: String = ""
        buffer.unicodeScalars.append(asciiLowercase(first))
        cursor += 1
        while cursor < input.count {
            let c = input[cursor]
            if c == ":" {
                cursor += 1
                scheme = buffer
                return
            }
            if isASCIIAlpha(c) || isASCIIDigit(c) || c == "+" || c == "-" || c == "." {
                buffer.unicodeScalars.append(asciiLowercase(c))
                cursor += 1
            } else if c == "/" || c == "?" || c == "#" {
                // URL terminator before ':' → no scheme present.
                throw .missingScheme
            } else {
                // Invalid char in scheme → invalid scheme.
                throw .invalidScheme(buffer + String(c))
            }
        }
        throw .missingScheme
    }

    /// Special-scheme (http/https/ws/wss/ftp) body: //authority/path?query#fragment.
    mutating func parseSpecialSchemeBody() throws(URIError) {
        // Skip leading "//" (per spec also tolerate "/" or "\" in any number for special).
        skipLeadingAuthoritySlashes()
        try parseAuthority(isSpecial: true)
        try parseAfterAuthority()
        applyDefaultPortElision()
    }

    /// File-scheme body: file://[host]/path?query#fragment. Host may be empty.
    mutating func parseFileSchemeBody() throws(URIError) {
        skipLeadingAuthoritySlashes()
        // For file://, host may be empty (file:///path). Don't require it.
        try parseFileAuthority()
        try parseAfterAuthority()
    }

    /// Non-special scheme: either //authority/... or opaque-path.
    mutating func parseNonSpecialSchemeBody() throws(URIError) {
        if cursor + 1 < input.count && input[cursor] == "/" && input[cursor + 1] == "/" {
            cursor += 2
            try parseAuthority(isSpecial: false)
            try parseAfterAuthority()
        } else {
            try parseOpaquePath()
        }
    }

    /// Skip up to two leading '/' or '\' (the "//" authority marker).
    /// A third slash is the path's leading slash and must remain in the buffer.
    mutating func skipLeadingAuthoritySlashes() {
        for _ in 0..<2 {
            guard cursor < input.count else { return }
            let c = input[cursor]
            if c == "/" || c == "\\" {
                cursor += 1
            } else {
                return
            }
        }
    }

    /// Parse [userinfo@]host[:port]. Stops at '/', '?', '#', or end.
    mutating func parseAuthority(isSpecial: Bool) throws(URIError) {
        var auth: String = ""
        while cursor < input.count {
            let c = input[cursor]
            if c == "/" || c == "?" || c == "#" {
                break
            }
            auth.unicodeScalars.append(c)
            cursor += 1
        }
        // Split userinfo (last '@') and host[:port].
        let hostAndPort: String
        if let atIdx = auth.lastIndex(of: "@") {
            let userinfo = String(auth[..<atIdx])
            hostAndPort = String(auth[auth.index(after: atIdx)...])
            if let colonIdx = userinfo.firstIndex(of: ":") {
                username = String(userinfo[..<colonIdx])
                password = String(userinfo[userinfo.index(after: colonIdx)...])
            } else {
                username = userinfo
            }
        } else {
            hostAndPort = auth
        }
        // Empty authority (e.g. "http://") → no host. WHATWG flags this as a
        // validation error but parsers accept it; treat host as nil.
        if hostAndPort.isEmpty && username.isEmpty && password.isEmpty {
            host = nil
            return
        }
        try parseHostAndPort(hostAndPort, isSpecial: isSpecial)
    }

    /// File-scheme authority: just a host (no userinfo, no port for file://).
    mutating func parseFileAuthority() throws(URIError) {
        var auth: String = ""
        while cursor < input.count {
            let c = input[cursor]
            if c == "/" || c == "\\" || c == "?" || c == "#" {
                break
            }
            auth.unicodeScalars.append(c)
            cursor += 1
        }
        if auth.isEmpty {
            // file:///path — empty host
            host = nil
        } else {
            host = try HostParser.parse(auth, isSpecial: true)
        }
    }

    /// Split "host[:port]" honoring IPv6 brackets, then parse each.
    mutating func parseHostAndPort(_ s: String, isSpecial: Bool) throws(URIError) {
        var hostStr = s
        var portStr: String? = nil
        if s.hasPrefix("[") {
            if let close = s.firstIndex(of: "]") {
                let after = s.index(after: close)
                if after < s.endIndex && s[after] == ":" {
                    hostStr = String(s[...close])
                    portStr = String(s[s.index(after: after)...])
                }
            }
        } else if let colon = s.firstIndex(of: ":") {
            hostStr = String(s[..<colon])
            portStr = String(s[s.index(after: colon)...])
        }
        host = try HostParser.parse(hostStr, isSpecial: isSpecial)
        if let portStr {
            if portStr.isEmpty {
                port = nil
            } else {
                guard let p = UInt32(portStr), p <= 65535 else {
                    throw .invalidPort(portStr)
                }
                port = UInt16(p)
            }
        }
    }

    /// After authority: parse path / query / fragment.
    mutating func parseAfterAuthority() throws(URIError) {
        // path
        if cursor < input.count {
            if input[cursor] == "?" {
                cursor += 1
                try parseQuery()
                return
            }
            if input[cursor] == "#" {
                cursor += 1
                try parseFragment()
                return
            }
            // Skip leading '/' before path segments.
            if input[cursor] == "/" || input[cursor] == "\\" {
                cursor += 1
            }
        }
        try parsePath()
    }

    /// Parse path segments, applying ./.. normalization. Stops at '?'/'#'/end.
    mutating func parsePath() throws(URIError) {
        var seg: String = ""
        while cursor < input.count {
            let c = input[cursor]
            if c == "/" || c == "\\" {
                addPathSegment(seg)
                seg = ""
                cursor += 1
            } else if c == "?" {
                addPathSegment(seg)
                cursor += 1
                try parseQuery()
                return
            } else if c == "#" {
                addPathSegment(seg)
                cursor += 1
                try parseFragment()
                return
            } else {
                seg.unicodeScalars.append(c)
                cursor += 1
            }
        }
        addPathSegment(seg)
    }

    mutating func addPathSegment(_ seg: String) {
        switch seg {
        case ".":
            break  // dot segment dropped per WHATWG path-state
        case "..":
            if !path.isEmpty { path.removeLast() }
        default:
            path.append(seg)  // empties preserved (trailing slash, "//")
        }
    }

    /// Opaque path (non-special scheme without "//" after ":").
    mutating func parseOpaquePath() throws(URIError) {
        var s: String = ""
        while cursor < input.count {
            let c = input[cursor]
            if c == "?" {
                cursor += 1
                if !s.isEmpty { path = [s] }
                try parseQuery()
                return
            }
            if c == "#" {
                cursor += 1
                if !s.isEmpty { path = [s] }
                try parseFragment()
                return
            }
            s.unicodeScalars.append(c)
            cursor += 1
        }
        if !s.isEmpty { path = [s] }
    }

    mutating func parseQuery() throws(URIError) {
        var q: String = ""
        while cursor < input.count {
            let c = input[cursor]
            if c == "#" {
                cursor += 1
                query = q
                try parseFragment()
                return
            }
            q.unicodeScalars.append(c)
            cursor += 1
        }
        query = q
    }

    mutating func parseFragment() throws(URIError) {
        var f: String = ""
        while cursor < input.count {
            f.unicodeScalars.append(input[cursor])
            cursor += 1
        }
        fragment = f
    }

    mutating func applyDefaultPortElision() {
        if let p = port, let dp = ParserContext.defaultPorts[scheme], p == dp {
            port = nil
        }
    }

    // MARK: - Helpers

    func scanToColonOrEnd() -> String {
        var s: String = ""
        var i = cursor
        while i < input.count && input[i] != ":" {
            s.unicodeScalars.append(input[i])
            i += 1
        }
        return s
    }

    func isASCIIAlpha(_ c: Unicode.Scalar) -> Bool {
        (c.value >= 0x41 && c.value <= 0x5A) || (c.value >= 0x61 && c.value <= 0x7A)
    }

    func isASCIIDigit(_ c: Unicode.Scalar) -> Bool {
        c.value >= 0x30 && c.value <= 0x39
    }

    func asciiLowercase(_ c: Unicode.Scalar) -> Unicode.Scalar {
        if c.value >= 0x41 && c.value <= 0x5A {
            return Unicode.Scalar(c.value + 0x20)!
        }
        return c
    }
}
