# swift-uri

Sendable, Foundation-free [WHATWG URL Living Standard](https://url.spec.whatwg.org/) parser + serializer for Swift 6. Output is [`Bytes`](https://github.com/bare-swift/swift-bytes) ready for HTTP wire use.

Foundation's `URL` is pre-WHATWG and has well-known compliance gaps. swift-uri is WHATWG-compliant + Foundation-free + lightweight.

Part of the [bare-swift](https://github.com/bare-swift) ecosystem. Phase 4 Tranche 4A.

## Install

```swift
.package(url: "https://github.com/bare-swift/swift-uri.git", from: "0.2.0")
```

```swift
.product(name: "URI", package: "swift-uri")
```

## Usage

```swift
import URI

let url = try URI.parse("https://user:pass@example.com:8443/path/to/resource?q=hello&lang=en#section")

print(url.scheme)              // "https"
print(url.username)            // "user"
print(url.host)                // .domain("example.com")
print(url.port)                // 8443
print(url.path)                // ["path", "to", "resource"]
print(url.query)               // "q=hello&lang=en"
print(url.fragment)            // "section"

// Round-trip back to wire form (Bytes for HTTP).
let payload: Bytes = url.serialized()

// v0.2: IDNA-aware host accessors (Phase 13 Tranche 13C).
let host = URI.Host.domain("bücher.example")
host.asciiDomain   // "xn--bcher-kva.example" (via swift-idna RFC 3492)
host.unicodeDomain // "bücher.example"
```

## Scope

**v0.1 covers:** Full WHATWG URL parser state machine; standard components (scheme, userinfo, host, port, path, query, fragment); special schemes (http, https, ws, wss, ftp, file); IPv4 + IPv6 host parsing; percent-encoding for all 7 WHATWG encode sets; path normalization; URL serializer; `URIQueryParameters` (the WHATWG `URLSearchParams` analog).

**v0.2 adds (additive only):** `URI.Host.asciiDomain` and `URI.Host.unicodeDomain` IDNA-aware accessors via swift-idna 0.1.0. v0.1 parse/serialize behavior is unchanged — Unicode hostnames still must be pre-encoded to ACE before `URI.parse`. Auto-encode during parse is a v0.3 decision.

**Out of scope (deferred to v0.3 or later):**
- Full UTS #46 (case folding, NFC normalization, Bidi rule). Awaits swift-idna v0.2.
- Auto-encode of Unicode hostnames during `URI.parse`.
- Public Suffix List integration (composes with swift-publicsuffix separately).
- URL pattern matching (RFC 6570).
- Relative URL resolution against a base URL.
- `file://` Windows drive letter / UNC path edge cases.

## Documentation

Full DocC documentation: <https://bare-swift.github.io/swift-uri/>

## License

Apache 2.0 with LLVM exception. See [LICENSE](./LICENSE) and [NOTICE](./NOTICE).
