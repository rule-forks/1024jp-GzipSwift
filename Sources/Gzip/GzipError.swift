//
//  GzipError.swift
//
//  GzipSwift
//  https://github.com/1024jp/GzipSwift
//
//  ---------------------------------------------------------------------------
//
//  The MIT License (MIT)
//
//  © 2014-2026 1024jp
//
//  Permission is hereby granted, free of charge, to any person obtaining a copy
//  of this software and associated documentation files (the "Software"), to deal
//  in the Software without restriction, including without limitation the rights
//  to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
//  copies of the Software, and to permit persons to whom the Software is
//  furnished to do so, subject to the following conditions:
//
//  The above copyright notice and this permission notice shall be included in
//  all copies or substantial portions of the Software.
//
//  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
//  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
//  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
//  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
//  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
//  OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
//  THE SOFTWARE.
//

public struct GzipError: Swift.Error, Hashable, Sendable {

    public enum Kind: Hashable, Sendable {
        case stream

        case data

        case memory

        case buffer

        case version

        case unknown(code: Int)
    }

    public var kind: Kind

    public var message: String

    public var localizedDescription: String {

        self.message
    }
}

extension GzipError {

    init(code: Int32, msg: String?) {

        self.kind = Kind(code: code)
        self.message = msg ?? self.kind.fallbackMessage
    }
}

extension GzipError.Kind {

    fileprivate init(code: Int32) {

        self =
            switch code {
            case -2: .stream
            case -3: .data
            case -4: .memory
            case -5: .buffer
            case -6: .version
            default: .unknown(code: Int(code))
            }
    }

    fileprivate var fallbackMessage: String {

        switch self {
        case .buffer:
            "No progress is possible; the input data may be incomplete or the output buffer may be full."

        default:
            "Unknown gzip error"
        }
    }
}
