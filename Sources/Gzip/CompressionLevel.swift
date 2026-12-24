//
//  CompressionLevel.swift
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

internal import IETF_RFC_1951

public struct CompressionLevel: RawRepresentable, Hashable, Sendable {

    public var rawValue: Int32

    public init(rawValue: Int32) {

        self.rawValue = rawValue
    }

    public init(_ rawValue: Int32) {

        self.rawValue = rawValue
    }
}

extension CompressionLevel: Comparable {

    public static func < (lhs: Self, rhs: Self) -> Bool {

        lhs.rawValue < rhs.rawValue
    }
}

extension CompressionLevel {

    var effort: IETF.RFC.`1951`.Level? {

        switch rawValue {
        case 0: IETF.RFC.`1951`.Level.none
        case 1...3: .fast
        case -1, 4...6: .balanced
        case 7...9: .best
        default: nil
        }
    }
}

extension CompressionLevel {

    public static let noCompression = Self(0)
    public static let bestSpeed = Self(1)
    public static let bestCompression = Self(9)

    public static let defaultCompression = Self(-1)
}
