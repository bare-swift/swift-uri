// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import IDNA
import Testing
@testable import URI

@Suite("URIError")
struct URIErrorTests {
    @Test("URIError is Sendable, Equatable, Error")
    func conformances() {
        let a: URIError = .invalidScheme("bad")
        let b: URIError = .invalidScheme("bad")
        let c: URIError = .invalidScheme("other")
        let d: URIError = .missingScheme
        #expect(a == b)
        #expect(a != c)
        #expect(a != d)
        let _: any Error = a
        let _: any Sendable = a
    }

    @Test("All 9 cases are distinguishable")
    func cases() {
        let xs: [URIError] = [
            .missingScheme,
            .invalidScheme("x"),
            .invalidHost("x"),
            .invalidPort("x"),
            .invalidIPv4("x"),
            .invalidIPv6("x"),
            .invalidPercentEncoding("x"),
            .idnaProcessing(.labelTooLong),
            .malformedURL("x"),
        ]
        for i in 0..<xs.count {
            for j in 0..<xs.count where i != j {
                #expect(xs[i] != xs[j])
            }
        }
    }
}
