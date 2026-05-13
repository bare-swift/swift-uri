# ``URI``

Sendable, Foundation-free WHATWG URL parser + serializer.

## Overview

`swift-uri` parses and serializes URLs per the WHATWG URL Living Standard.
Pure parser/serializer — no networking. From v0.3 onwards, Unicode hostnames
auto-encode at parse time via swift-idna 0.2 (UTS #46 + NFC).

```swift
import URI

let url = try URI.parse("https://example.com/path?q=1")
let bytes = url.serialized()  // Bytes ready for HTTP wire use
```

The public types mirror WHATWG concepts: `URI` for the URL value,
`Host` for the authority host (domain / IPv4 / IPv6 / opaque),
`URIQueryParameters` for the WHATWG `URLSearchParams` analog,
`URIError` for typed parse errors.

## Topics

### Top-level

- ``URI``
- ``URIError``
- ``URIQueryParameters``
