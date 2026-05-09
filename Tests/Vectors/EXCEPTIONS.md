# Test-parity exceptions

Per [RFC-0002](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0002-test-parity-policy.md) and its 2026-05-07 amendment per [RFC-0004](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0004-inline-test-vectors.md), this file documents how `swift-uri` validates correctness.

## Source: WHATWG URL Living Standard + WPT URL test suite

There is no upstream Rust crate to track parity against directly. Two layers:

1. **WHATWG URL spec** — https://url.spec.whatwg.org/. The state machine,
   percent-encoding sets, IPv4/IPv6 parsing rules, and serializer
   algorithm are defined there.

2. **WPT URL test suite** — https://github.com/web-platform-tests/wpt/blob/master/url/resources/urltestdata.json
   is the de-facto test corpus shared by WHATWG implementations.
   v0.1 hand-curates ~80 representative cases inline.

Test layout: see Tests/URITests/.

## Out of scope for v0.1

- Full IDNA / UTS46. Non-ASCII hosts → `URIError.idnaNotSupported`.
- Public Suffix List.
- URL pattern matching (RFC 6570).
- Relative URL resolution against a base URL.
- `file://` URL Windows drive letter / UNC path edge cases.
- WPT test runner (700+ cases via JSON parsing).
- Punycode encoder/decoder helpers (subsumed by IDNA).

## Refresh

When the WHATWG spec changes or WPT vectors are updated, re-curate the inline subset.
