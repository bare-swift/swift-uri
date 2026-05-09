# swift-uri

Sendable, Foundation-free [WHATWG URL Living Standard](https://url.spec.whatwg.org/) parser + serializer for Swift 6. Output is [`Bytes`](https://github.com/bare-swift/swift-bytes) ready for HTTP wire use.

Foundation's `URL` is pre-WHATWG and has well-known compliance gaps. swift-uri is WHATWG-compliant + Foundation-free + lightweight.

Part of the [bare-swift](https://github.com/bare-swift) ecosystem. Phase 4 Tranche 4A.

## Install

```swift
.package(url: "https://github.com/bare-swift/swift-uri.git", from: "0.1.0")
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
```

## Scope

**v0.1 covers:** Full WHATWG URL parser state machine; standard components (scheme, userinfo, host, port, path, query, fragment); special schemes (http, https, ws, wss, ftp, file); IPv4 + IPv6 host parsing; percent-encoding for all 7 WHATWG encode sets; path normalization; URL serializer; `URIQueryParameters` (the WHATWG `URLSearchParams` analog).

**Out of scope (deferred to v0.2 or later):**
- Full IDNA / UTS46. v0.1 is **ASCII-fast-path only**: non-ASCII hosts return `URIError.idnaNotSupported`. Foreshadowed v0.2 path: embedded UTS46 mapping table.
- Public Suffix List integration.
- URL pattern matching (RFC 6570).
- Relative URL resolution against a base URL.
- `file://` Windows drive letter / UNC path edge cases.

## Documentation

Full DocC documentation: <https://bare-swift.github.io/swift-uri/>

## License

Apache 2.0 with LLVM exception. See [LICENSE](./LICENSE) and [NOTICE](./NOTICE).
