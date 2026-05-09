// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import URI

@Suite("URIQueryParameters")
struct URIQueryParametersTests {
    @Test("parse simple key=value")
    func simple() {
        let q = URIQueryParameters.parse("foo=bar")
        #expect(q.pairs.count == 1)
        #expect(q.pairs[0].name == "foo")
        #expect(q.pairs[0].value == "bar")
    }

    @Test("parse multiple key-value pairs")
    func multiple() {
        let q = URIQueryParameters.parse("a=1&b=2&c=3")
        #expect(q.pairs.count == 3)
        #expect(q.first(named: "b") == "2")
    }

    @Test("decodes percent-encoded values")
    func percentDecoded() {
        let q = URIQueryParameters.parse("name=alice%20smith")
        #expect(q.first(named: "name") == "alice smith")
    }

    @Test("handles + as space (application/x-www-form-urlencoded)")
    func plusAsSpace() {
        let q = URIQueryParameters.parse("name=alice+smith")
        #expect(q.first(named: "name") == "alice smith")
    }

    @Test("handles key without value")
    func keyOnly() {
        let q = URIQueryParameters.parse("foo")
        #expect(q.pairs.count == 1)
        #expect(q.pairs[0].name == "foo")
        #expect(q.pairs[0].value == "")
    }

    @Test("all(named:) returns multiple values for repeated key")
    func multipleSameKey() {
        let q = URIQueryParameters.parse("tag=a&tag=b&tag=c")
        #expect(q.all(named: "tag") == ["a", "b", "c"])
    }

    @Test("serialize back to wire form")
    func serialize() {
        let q = URIQueryParameters([
            URIQueryParameters.Pair(name: "foo", value: "bar"),
            URIQueryParameters.Pair(name: "key", value: "with space"),
        ])
        let s = q.serialized()
        #expect(s == "foo=bar&key=with+space")
    }
}
