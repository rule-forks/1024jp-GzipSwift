import Foundation
import Gzip
import Testing

@Suite struct `Gzip Adapter Tests` {
    let text = Data(String(repeating: "Hello, gzip and zlib. ", count: 3_000).utf8)

    @Test(arguments: [-15, -9, 8, 9, 15, 25, 31] as [Int32], [-1, 0, 1, 3, 6, 9] as [Int32])
    func `each window zlib accepts is written and read back`(bits: Int32, level: Int32) throws {
        let data = try text.gzipped(level: CompressionLevel(level), wBits: bits)
        #expect(try data.gunzipped(wBits: bits == 8 ? 9 : bits) == text)
        #expect(data.isGzipped == (bits > 15))
        if bits > 0 { #expect(try data.gunzipped() == text) }
    }

    @Test(arguments: [-16, -8, -1, 0, 7, 16, 24, 32, 47] as [Int32])
    func `a window zlib refuses to write is a stream error`(bits: Int32) {
        let error = #expect(throws: GzipError.self) { try text.gzipped(wBits: bits) }
        #expect(error?.kind == .stream && error?.message == "Unknown gzip error")
    }

    @Test(arguments: [-16, -7, 7, 17, 23, 33, 39, 48] as [Int32])
    func `a window zlib refuses to read is a stream error`(bits: Int32) {
        let error = #expect(throws: GzipError.self) { try text.gunzipped(wBits: bits) }
        #expect(error?.kind == .stream && error?.message == "Unknown gzip error")
    }

    @Test(arguments: [-2, 10] as [Int32])
    func `a level zlib does not know is a stream error`(level: Int32) {
        let error = #expect(throws: GzipError.self) { try text.gzipped(level: CompressionLevel(level)) }
        #expect(error?.kind == .stream && error?.message == "Unknown gzip error")
    }

    @Test
    func `each fault has zlib's kind and message`() throws {
        let gzip = try text.gzipped()
        let zlib = try text.gzipped(wBits: 15)
        func changed(_ data: Data, _ index: Int, _ value: UInt8) -> Data {
            var data = data
            data[index < 0 ? data.count + index : index] ^= value
            return data
        }
        let cases: [(Data, Int32, String)] = [
            (changed(gzip, 2, 1), 47, "unknown compression method"),
            (changed(gzip, 3, 0x80), 47, "unknown header flags set"),
            (changed(gzip, -8, 1), 47, "incorrect data check"),
            (changed(gzip, -1, 1), 47, "incorrect length check"),
            (changed(zlib, 1, 1), 15, "incorrect header check"),
            (changed(zlib, -1, 1), 15, "incorrect data check"),
            (zlib, 9, "invalid window size"),
            (gzip + Data([1, 2, 3]), 47, "incorrect header check"),
            (Data([7]), -15, "invalid block type"),
            (Data([0xFD, 0, 0]), -15, "invalid literal/lengths set"),
            (changed(gzip, -8, 1).dropLast(4), 47, "incorrect data check"),
        ]
        for (data, bits, message) in cases {
            let error = #expect(throws: GzipError.self) { try data.gunzipped(wBits: bits) }
            #expect(error?.kind == .data && error?.message == message)
        }
        for data in [gzip.prefix(1), gzip.prefix(40), gzip.dropLast(), zlib.dropLast()] {
            #expect(#expect(throws: GzipError.self) { try data.gunzipped() }?.kind == .buffer)
        }
    }

    @Test
    func `streams of both formats are read one after another`() throws {
        let data = try text.gzipped() + text.gzipped(wBits: 15) + text.gzipped()
        #expect(try data.gunzipped() == text + text + text)
    }
}
