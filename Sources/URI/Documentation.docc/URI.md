# ``URI``

Sendable, Foundation-free WHATWG URL parser + serializer.

## Overview

`swift-uri` parses and serializes URLs per the WHATWG URL Living Standard.
Pure parser/serializer — no networking, no IDNA Unicode handling in v0.1
(ASCII-only hosts).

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
