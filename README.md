# swift-uri

Sendable, Foundation-free [WHATWG URL Living Standard](https://url.spec.whatwg.org/) parser + serializer for Swift 6. Output is [`Bytes`](https://github.com/bare-swift/swift-bytes) ready for HTTP wire use.

Foundation's `URL` is pre-WHATWG and has well-known compliance gaps. swift-uri is WHATWG-compliant + Foundation-free + lightweight.

Part of the [bare-swift](https://github.com/bare-swift) ecosystem. Phase 4 Tranche 4A.

## Install

```swift
.package(url: "https://github.com/bare-swift/swift-uri.git", from: "0.5.0")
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

// Unicode hostnames auto-encode at parse time via swift-idna (UTS #46 with its validity checks).
let unicode = try URI.parse("https://Bücher.Example/")
unicode.host?.asciiDomain   // "xn--bcher-kva.example"
unicode.host?.unicodeDomain // "bücher.example"
```

## Scope

**v0.1 covers:** Full WHATWG URL parser state machine; standard components (scheme, userinfo, host, port, path, query, fragment); special schemes (http, https, ws, wss, ftp, file); IPv4 + IPv6 host parsing; percent-encoding for all 7 WHATWG encode sets; path normalization; URL serializer; `URIQueryParameters` (the WHATWG `URLSearchParams` analog).

**v0.2 adds:** `URI.Host.asciiDomain` and `URI.Host.unicodeDomain` IDNA-aware accessors via swift-idna 0.1.0.

**v0.3 adds:** Unicode hostname auto-encode at parse time via swift-idna 0.2 (UTS #46 + NFC). `URI.parse("https://Bücher.Example/")` now succeeds — the host stores the ACE form. **Breaking:** `URIError.idnaNotSupported` → `URIError.idnaProcessing(IDNAError)`.

**v0.5 adds:** the UTS #46 validity checks from swift-idna 0.3 (bidi rule, joiners, combining marks, `xn--` labels). Hyphens are not checked, as in the URL Standard.

**Out of scope (deferred to v0.4 or later):**
- Bidi rule (RFC 5893) and ContextJ/O rules. Awaits swift-idna v0.3.
- Public Suffix List integration (composes with swift-publicsuffix separately).
- URL pattern matching (RFC 6570).
- Relative URL resolution against a base URL.
- `file://` Windows drive letter / UNC path edge cases.

## Documentation

Full DocC documentation: <https://bare-swift.github.io/swift-uri/>

## License

Apache 2.0 with LLVM exception. See [LICENSE](./LICENSE) and [NOTICE](./NOTICE).
