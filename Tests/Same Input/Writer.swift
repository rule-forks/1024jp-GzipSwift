struct Writer {
    let content: [UInt8]
    let window: Int
    var bytes: [UInt8] = []
    var isFinished = false
    private var held: UInt32 = 0
    private var count = 0
    private var seen = [Int](repeating: -1, count: 1 << 15)

    init(content: [UInt8], window: Int) {
        self.content = content
        self.window = window
    }

    private static let lengths = [3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 23, 27, 31, 35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258]
    private static let distances = [
        1, 2, 3, 4, 5, 7, 9, 13, 17, 25, 33, 49, 65, 97, 129, 193, 257, 385, 513, 769, 1_025, 1_537, 2_049, 3_073, 4_097, 6_145, 8_193, 12_289, 16_385, 24_577,
    ]

    mutating func write(_ block: Block, from start: Int, to end: Int, isLast: Bool, distances: Int) {
        put(isLast ? 1 : 0, 1)
        switch block {
        case .stored:
            put(0, 2)
            align()
            let length = end - start
            bytes += [UInt8(length & 255), UInt8(length >> 8), UInt8(~length & 255), UInt8(~length >> 8 & 255)]
            bytes += content[start..<end]
        case .fixed:
            put(1, 2)
            let literals = Self.codes((0..<288).map { $0 < 144 ? 8 : $0 < 256 ? 9 : $0 < 280 ? 7 : 8 })
            compress(from: start, to: end, literals: literals, far: Self.codes(Array(repeating: 5, count: 32)))
        case .dynamic:
            put(2, 2)
            let literals = (0..<286).map { $0 >= 144 && $0 < 204 ? 9 : 8 }
            let far = (0..<distances).map { $0 >= 30 ? 0 : $0 < 2 ? 4 : 5 }
            put(286 - 257, 5)
            put(distances - 1, 5)
            put(19 - 4, 4)
            let spelled = [0: 3, 4: 2, 5: 2, 8: 2, 9: 3]
            let order = [16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15]
            for symbol in order { put(spelled[symbol] ?? 0, 3) }
            let alphabet = Self.codes((0..<19).map { spelled[$0] ?? 0 })
            for length in literals + far { put(alphabet[length]) }
            compress(from: start, to: end, literals: Self.codes(literals), far: Self.codes(far))
        }
        if isLast {
            align()
            isFinished = true
        }
    }

    private mutating func compress(from start: Int, to end: Int, literals: [(code: Int, width: Int)], far: [(code: Int, width: Int)]) {
        var index = start
        while index < end {
            var length = 0
            var distance = 0
            if index + 2 < end {
                let key = (Int(content[index]) << 10 ^ Int(content[index + 1]) << 5 ^ Int(content[index + 2])) & 0x7FFF
                let earlier = seen[key]
                seen[key] = index
                if earlier >= 0, index - earlier <= min(window, 32_768) {
                    while length < 258, index + length < end, content[earlier + length] == content[index + length] { length += 1 }
                    distance = index - earlier
                }
            }
            if length >= 3 {
                let code = Self.lengths.lastIndex { $0 <= length }!
                put(literals[257 + code])
                put(length - Self.lengths[code], code < 8 || code == 28 ? 0 : code / 4 - 1)
                let step = Self.distances.lastIndex { $0 <= distance }!
                put(far[step])
                put(distance - Self.distances[step], step < 4 ? 0 : step / 2 - 1)
                index += length
            } else {
                put(literals[Int(content[index])])
                index += 1
            }
        }
        put(literals[256])
    }

    private static func codes(_ widths: [Int]) -> [(code: Int, width: Int)] {
        var next = [Int](repeating: 0, count: 16)
        var code = 0
        for width in 1..<16 {
            code = (code + widths.count { $0 == width - 1 && width > 1 }) << 1
            next[width] = code
        }
        return widths.map { width in
            guard width > 0 else { return (0, 0) }
            var value = next[width]
            next[width] += 1
            var reversed = 0
            for _ in 0..<width {
                reversed = reversed << 1 | value & 1
                value >>= 1
            }
            return (reversed, width)
        }
    }

    private mutating func put(_ symbol: (code: Int, width: Int)) { put(symbol.code, symbol.width) }

    private mutating func put(_ value: Int, _ width: Int) {
        held |= UInt32(value) << count
        count += width
        while count >= 8 {
            bytes.append(UInt8(truncatingIfNeeded: held))
            held >>= 8
            count -= 8
        }
    }

    private mutating func align() {
        if count > 0 { put(0, 8 - count) }
    }
}
