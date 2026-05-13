# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.2.0] - 2026-05-13

### Added
- `URI.Host.asciiDomain: String?` — ACE (Punycode) form of a `.domain(_)` host. Wraps swift-idna 0.1.0's `IDNA.toASCII`. Returns `nil` for `.ipv4` / `.ipv6` / `.opaque` hosts.
- `URI.Host.unicodeDomain: String?` — Unicode-decoded form of a `.domain(_)` host. Decodes `xn--*` labels via swift-idna; malformed labels pass through raw (matches WHATWG URL § 3.5 "rendering" behavior).
- 13 tests covering accessor behavior on Unicode / ACE / mixed / non-domain hosts plus composition round-trip.

### Changed
- swift-idna 0.1.0 added as a direct dependency (Phase 13 Tranche 13C per RFC-0018).

### Unchanged
- `URI.parse` and `URI.serialized` behavior is bit-for-bit identical to v0.1. v0.2 is purely additive on the READ side.
- All v0.1 tests still pass (100 tests in 16 suites).
- The v0.1 parser continues to throw `URIError.idnaNotSupported` for Unicode hostnames; callers must pre-encode via `IDNA.toASCII` (or compose `URI(host: .domain(ace), ...)` directly). Auto-encode during parse is a v0.3 decision.

### Notes
- Pre-normalization (lowercase + NFC) remains the caller's responsibility per swift-idna v0.1's scope cut (UTS #46 deferred to swift-idna v0.2). v0.3 may integrate UTS #46 mapping once swift-idna v0.2 ships.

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
