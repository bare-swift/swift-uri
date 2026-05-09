// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

import Bytes

/// WHATWG URL parser entry. State-machine logic in ParserStates.swift.
/// https://url.spec.whatwg.org/#concept-basic-url-parser
enum Parser {
    static func parse(_ input: String) throws(URIError) -> URI {
        if input.isEmpty {
            throw .missingScheme
        }
        var ctx = ParserContext(input: input)
        try ctx.run()
        return ctx.buildURI()
    }
}

struct ParserContext {
    let input: [Unicode.Scalar]
    var cursor: Int
    var scheme: String
    var username: String
    var password: String
    var host: URI.Host?
    var port: UInt16?
    var path: [String]
    var query: String?
    var fragment: String?

    init(input: String) {
        self.input = Array(input.unicodeScalars)
        self.cursor = 0
        self.scheme = ""
        self.username = ""
        self.password = ""
        self.host = nil
        self.port = nil
        self.path = []
        self.query = nil
        self.fragment = nil
    }

    var isSpecial: Bool {
        ["http", "https", "ws", "wss", "ftp", "file"].contains(scheme)
    }

    static let defaultPorts: [String: UInt16] = [
        "ftp": 21, "http": 80, "https": 443, "ws": 80, "wss": 443
    ]

    func buildURI() -> URI {
        URI(
            scheme: scheme,
            username: username,
            password: password,
            host: host,
            port: port,
            path: path,
            query: query,
            fragment: fragment
        )
    }
}
