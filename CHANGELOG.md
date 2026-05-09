# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.1.0] - 2026-05-09

### Added
- `URI.parse(_:)` — Sendable, Foundation-free WHATWG URL parser.
- `URI.serialized()` — WHATWG URL serializer; outputs `Bytes` ready for HTTP wire use.
- Standard URL components: scheme, username, password, host, port, path, query, fragment.
- `URI.Host` enum: `.domain`, `.ipv4`, `.ipv6`, `.opaque`.
- `URI.IPv6Address` value type (8 16-bit segments).
- Special schemes (`http`, `https`, `ws`, `wss`, `ftp`, `file`) with default-port elision.
- IPv4 host parsing per WHATWG (decimal/hex/octal radices, 1-4 parts).
- IPv6 host parsing per WHATWG (`::` compression, embedded IPv4).
- Percent-encoding for all 7 WHATWG encode sets (C0, fragment, query, special-query, path, userinfo, component).
- Path normalization (`.` and `..` segments).
- `URIQueryParameters` — WHATWG `URLSearchParams` analog (`application/x-www-form-urlencoded`).
- `URIError` typed-error enum (9 cases).
- ~60 hand-curated WPT round-trip test vectors.

### Dependencies
- `swift-bytes` 0.1.0 — output buffer for `serialized()`.

### Limitations (out of scope for v0.1)
- Full IDNA / UTS46. Non-ASCII hosts return `URIError.idnaNotSupported`. Defer to v0.2.
- Public Suffix List integration.
- URL pattern matching (RFC 6570).
- Relative URL resolution against a base URL (`URI.resolving(against:)`).
- `file://` URL Windows drive letter / UNC path edge cases.
- Full WPT runner (700+ cases). Hand-curated subset is representative; full coverage requires JSON parsing (Phase 5+).
