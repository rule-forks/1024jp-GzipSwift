import Foundation

struct Case {
    let plain: Data
    let level: Int32
    let writing: Int32
    var reading: Int32
    var stream: Stream

    init(_ random: inout Random) {
        plain = Data(Self.content(&random, count: Self.size(&random)))
        level = random.chance(90) ? random.pick([-1, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9]) : random.pick([-3, -2, 10, 11, 100])
        writing = random.chance(80) ? random.pick([-15, -12, -9, 8, 9, 12, 15, 25, 28, 31]) : Int32(random.number(-20...50))
        stream = Stream(&random)
        let fitting: [Int32] =
            switch stream.members.first?.format {
            case .zlib: [15, 47, 0, 32]
            case .gzip: [31, 47, 16, 32]
            case .raw: [-15]
            case nil: [15, 31, 47, -15]
            }
        reading = random.chance(70) ? random.pick(fitting) : random.chance(75) ? random.pick([-12, -9, -8, 8, 9, 12, 24, 28, 40, 44]) : Int32(random.number(-20...50))
    }

    var text: String {
        "level \(level), writing \(writing), reading \(reading), plain \(plain.count) bytes \(Self.hex(plain)), stream \(stream.text), bytes \(Self.hex(stream.data))"
    }

    static func hex(_ data: Data) -> String {
        data.prefix(48).map { String($0 >> 4, radix: 16) + String($0 & 15, radix: 16) }.joined() + (data.count > 48 ? "…" : "")
    }

    static func size(_ random: inout Random) -> Int {
        switch random.number(0...999) {
        case 0..<40: 0
        case 40..<400: random.number(1...64)
        case 400..<850: random.number(65...4_096)
        case 850..<980: random.number(4_097...65_536)
        case 980..<998: random.number(65_537...300_000)
        default: random.number(1_000_000...4_000_000)
        }
    }

    static func content(_ random: inout Random, count: Int) -> [UInt8] {
        var bytes: [UInt8] = []
        bytes.reserveCapacity(count)
        let words = ["the ", "gzip ", "stream ", "of ", "bytes ", "a ", "é ", "\n", "0123456789 ", "compression "]
        let kind = random.number(0...4)
        while bytes.count < count {
            switch kind == 4 ? random.number(0...3) : kind {
            case 0:
                for _ in 0..<min(count - bytes.count, 512) { bytes.append(UInt8(truncatingIfNeeded: random.next())) }
            case 1:
                let period = (0..<random.pick([1, 1, 2, 3, 7, 258, 259, 1_000])).map { _ in UInt8(truncatingIfNeeded: random.next()) }
                for _ in 0..<random.number(1...200) where bytes.count < count { bytes.append(contentsOf: period) }
            case 2:
                for _ in 0..<64 where bytes.count < count { bytes.append(contentsOf: random.pick(words).utf8) }
            default:
                if bytes.count > 1 {
                    let start = bytes.count - min(bytes.count, random.pick([1, 4, 200, 511, 513, 4_096, 32_767, 32_768]))
                    for index in 0..<random.number(3...600) { bytes.append(bytes[start + index]) }
                } else {
                    bytes.append(0)
                }
            }
        }
        bytes.removeLast(bytes.count - count)
        return bytes
    }
}
