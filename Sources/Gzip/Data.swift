//
//  Data+Gzip.swift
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

internal import Byte
internal import IETF_RFC_1950
internal import IETF_RFC_1951
internal import IETF_RFC_1952

public import struct Foundation.Data

public let maxWindowBits: Int32 = 15

extension Data {

    public var isGzipped: Bool {

        self.starts(with: [0x1f, 0x8b])
    }

    public func gzipped(level: CompressionLevel = .defaultCompression, wBits: Int32 = maxWindowBits + 16) throws(GzipError) -> Data {

        guard self.count <= Int(UInt32.max) else {
            throw GzipError(kind: .stream, message: "Input data is too large to compress.")
        }
        guard let format = Format(compressing: wBits), let effort = level.effort else {
            throw GzipError(code: -2, msg: nil)
        }

        return Data([UInt8](bitPatterns: format.compress([Byte](bitPatterns: self), level: effort)))
    }

    public func gunzipped(wBits: Int32 = maxWindowBits + 32) throws(GzipError) -> Data {

        guard !self.isEmpty else {
            throw GzipError(kind: .data, message: "Input data is empty.")
        }

        guard let format = Format(decompressing: wBits) else {
            throw GzipError(code: -2, msg: nil)
        }

        var input = [Byte](bitPatterns: self)[...]
        var output: [Byte] = []
        repeat {
            try format.decompress(&input, into: &output)
        } while !input.isEmpty

        return Data([UInt8](bitPatterns: output))
    }
}
