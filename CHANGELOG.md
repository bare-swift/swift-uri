# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [0.5.0] - 2026-12-25

### Changed
- **BREAKING: depends on swift-idna 0.3** ([RFC-0057](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0057-idna-validity.md)). `URIError.idnaProcessing` wraps `IDNAError`, which has six new cases, so exhaustive switches over it need updating.
- Non-ASCII hosts of special-scheme URLs now get the UTS #46 validity checks: a host that breaks the bidi rule, misuses U+200C/U+200D, starts a label with a combining mark, or has an invalid `xn--` label throws `idnaProcessing`. Hyphens are no longer checked, matching the URL Standard's "domain to ASCII" with `beStrict` false.

## [0.4.0] - 2026-12-20

### Changed
- Depends on swift-bytes 1.0 (was 0.x), so the package can share a build with the rest of the ecosystem (RFC-0054). In SwiftPM, `from: "0.1.0"` stops below 1.0.0. The 1.0 APIs match the last 0.x, so nothing else changes.
- Minimum toolchain raised to Swift 6.4 (`swift-tools-version: 6.4`), per [RFC-0044](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0044-swift-6.4-toolchain-floor.md). CI now builds and tests on Swift 6.4 on macOS and Linux. No source or API changes.

## [0.3.0] - 2026-05-13

### Added
- **Unicode hostname auto-encode at parse time.** `URI.parse(_:)` now applies `IDNA.toASCII(_:)` (UTS #46 + NFC, via swift-idna 0.2) automatically when the host portion of a special-scheme URL contains non-ASCII. The stored `.domain(_)` host is the ACE form; `URI.Host.unicodeDomain` decodes back. Closes the Phase 4 IDNA deferral end-to-end.
- 4 new tests covering parse + auto-encode (single label, multi-label, case-normalization, disallowed-character error path).

### Changed
- **BREAKING: `URIError.idnaNotSupported(String)` is replaced by `URIError.idnaProcessing(IDNAError)`.** Adopters that previously caught `.idnaNotSupported` now catch `.idnaProcessing` and may inspect the wrapped `IDNAError` for the specific cause (`disallowedCharacter`, `invalidPunycode`, `labelTooLong`, etc.).
- `URI.Host.asciiDomain: String?` now encodes on demand via UTS #46 (was unchanged-from-stored in v0.2). Pure-ASCII domains still pass through unchanged. Returns `nil` on UTS #46 encode failure (rather than throwing — keeps the property-accessor API).

### Dependencies
- swift-idna bumped 0.1.0 → 0.2.0 (UTS #46 + NFC).

### Migration (v0.2 → v0.3)
- Replace `catch URIError.idnaNotSupported(let s)` with `catch URIError.idnaProcessing(let idnaError)` (or wildcard `catch URIError.idnaProcessing` if the inner cause is uninteresting).
- Adopters that previously pre-encoded hostnames with `IDNA.toASCII` before `URI.parse(_:)` can now pass the Unicode form directly; the parser handles it.

### Phase 15
- Tranche 15B (stretch) of [RFC-0020](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0020-phase-15-anchor-swift-idna-uts46.md). Phase 15 closes — swift-uri's Phase 4 IDNA deferral is now fully resolved.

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
