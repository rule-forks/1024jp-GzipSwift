enum Block {
    case stored
    case fixed
    case dynamic
}

extension Stream.Member {
    var bytes: [UInt8] {
        switch format {
        case .raw: deflated
        case .zlib: zlib
        case .gzip: gzip
        }
    }

    private var zlib: [UInt8] {
        let method = UInt8((window - 8) << 4 | 8)
        let level = Int(seed % 4) << 6
        let check = (31 - (Int(method) << 8 | level) % 31) % 31
        let sum = content.reduce((low: 1 as UInt32, high: 0 as UInt32)) { sum, byte in
            let low = (sum.low + UInt32(byte)) % 65_521
            return (low, (sum.high + low) % 65_521)
        }
        let trailer = sum.high << 16 | sum.low
        return [method, UInt8(level | check)] + deflated + (0..<4).map { UInt8(truncatingIfNeeded: trailer >> (24 - 8 * $0)) }
    }

    private var gzip: [UInt8] {
        var header: [UInt8] = [0x1f, 0x8b, 8, flags]
        header += (0..<6).map { UInt8(truncatingIfNeeded: seed >> (8 * $0)) }
        if flags & 4 != 0 {
            let extra = Int(seed % 9)
            header += [UInt8(extra), 0] + Array(repeating: 7, count: extra)
        }
        if flags & 8 != 0 { header += Array("name".utf8) + [0] }
        if flags & 16 != 0 { header += Array("comment".utf8) + [0] }
        if flags & 2 != 0 {
            let sum = Self.sum(header)
            header += [UInt8(truncatingIfNeeded: sum), UInt8(truncatingIfNeeded: sum >> 8)]
        }
        let trailer = [Self.sum(content), UInt32(truncatingIfNeeded: content.count)]
        return header + deflated + trailer.flatMap { value in (0..<4).map { UInt8(truncatingIfNeeded: value >> (8 * $0)) } }
    }

    private static let table: [UInt32] = (0..<256).map { index in
        (0..<8).reduce(UInt32(index)) { value, _ in value & 1 == 1 ? 0xEDB8_8320 ^ (value >> 1) : value >> 1 }
    }

    private static func sum(_ bytes: [UInt8]) -> UInt32 {
        ~bytes.reduce(~0) { sum, byte in table[Int((sum ^ UInt32(byte)) & 255)] ^ (sum >> 8) }
    }

    private var deflated: [UInt8] {
        var writer = Writer(content: content, window: 1 << window)
        var choice = Random(seed: seed)
        var start = 0
        for (index, block) in blocks.enumerated() {
            let isLast = index == blocks.count - 1
            var end = isLast ? content.count : start + choice.number(0...(content.count - start))
            if block == .stored, end - start > 65_535 { end = start + 65_535 }
            writer.write(block, from: start, to: end, isLast: isLast && end == content.count, distances: distances)
            start = end
        }
        if !writer.isFinished {
            writer.write(.fixed, from: start, to: content.count, isLast: true, distances: distances)
        }
        return writer.bytes
    }
}
