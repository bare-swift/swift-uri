// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// Internal: IPv4 parser per WHATWG URL spec § "concept-ipv4-parser".
/// https://url.spec.whatwg.org/#concept-ipv4-parser
enum IPv4Parser {
    static func parse(_ input: String) throws(URIError) -> UInt32 {
        if input.isEmpty {
            throw .invalidIPv4(input)
        }
        var parts = input.split(separator: ".", omittingEmptySubsequences: false)
            .map { String($0) }
        if parts.last == "" {
            parts.removeLast()
        }
        if parts.count > 4 {
            throw .invalidIPv4(input)
        }
        var numbers: [UInt64] = []
        for part in parts {
            if part.isEmpty {
                throw .invalidIPv4(input)
            }
            let n = try parseNumber(part, fullInput: input)
            numbers.append(n)
        }
        for i in 0..<(numbers.count - 1) {
            if numbers[i] > 255 { throw .invalidIPv4(input) }
        }
        let lastIndex = numbers.count - 1
        let lastMax: UInt64 = 1 << (8 * (5 - numbers.count))
        if numbers[lastIndex] >= lastMax {
            throw .invalidIPv4(input)
        }
        var ipv4: UInt64 = numbers[lastIndex]
        var counter: Int = 0
        for n in numbers.prefix(numbers.count - 1) {
            ipv4 |= n << (8 * (3 - counter))
            counter += 1
        }
        if ipv4 > UInt64(UInt32.max) {
            throw .invalidIPv4(input)
        }
        return UInt32(ipv4)
    }

    private static func parseNumber(_ input: String, fullInput: String) throws(URIError) -> UInt64 {
        var R: UInt64 = 10
        var s = input
        if s.count >= 2 && (s.hasPrefix("0x") || s.hasPrefix("0X")) {
            R = 16
            s = String(s.dropFirst(2))
        } else if s.count >= 2 && s.hasPrefix("0") {
            R = 8
            s = String(s.dropFirst())
        }
        if s.isEmpty {
            return 0
        }
        var result: UInt64 = 0
        for char in s.unicodeScalars {
            let digit: UInt64
            switch char {
            case "0"..."9":
                digit = UInt64(char.value - 0x30)
            case "a"..."f":
                digit = UInt64(char.value - 0x61 + 10)
            case "A"..."F":
                digit = UInt64(char.value - 0x41 + 10)
            default:
                throw .invalidIPv4(fullInput)
            }
            if digit >= R {
                throw .invalidIPv4(fullInput)
            }
            let (mul, mulOverflow) = result.multipliedReportingOverflow(by: R)
            if mulOverflow { throw .invalidIPv4(fullInput) }
            let (sum, sumOverflow) = mul.addingReportingOverflow(digit)
            if sumOverflow { throw .invalidIPv4(fullInput) }
            result = sum
        }
        return result
    }
}
