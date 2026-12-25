import Foundation
import Gzip

enum Operation {
    struct Words: Error, CustomStringConvertible {
        let description: String
    }

    static func compressed(_ input: Case) throws -> String {
        let data = try refusing { () throws(GzipError) in
            try input.plain.gzipped(level: CompressionLevel(input.level), wBits: input.writing)
        }
        let back = try read(data, bits: input.writing == 8 ? 9 : input.writing)
        let found = input.writing > 0 ? try read(data, bits: maxWindowBits + 32) : "raw"
        return "gzipped \(data.isGzipped) back \(back) found \(found) plain \(described(input.plain))"
    }

    static func read(_ data: Data, bits: Int32) throws -> String {
        try described(refusing { () throws(GzipError) in try data.gunzipped(wBits: bits) })
    }

    private static func refusing(_ work: () throws(GzipError) -> Data) throws -> Data {
        do throws(GzipError) {
            return try work()
        } catch {
            let localized = error.localizedDescription == error.message && error.errorDescription == error.message
            throw Refusal(given: ["\(error.kind)", "\(localized)"], error: Words(description: error.message))
        }
    }

    private static func described(_ data: Data) -> String {
        let digest = data.reduce(0xCBF2_9CE4_8422_2325 as UInt64) { ($0 ^ UInt64($1)) &* 0x100_0000_01B3 }
        return "\(data.count) bytes \(String(digest, radix: 16))"
    }
}
