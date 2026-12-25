import Foundation

struct Stream {
    enum Format: CaseIterable {
        case gzip
        case zlib
        case raw
    }

    struct Member {
        let format: Format
        let window: Int
        let content: [UInt8]
        let blocks: [Block]
        let flags: UInt8
        let seed: UInt64
        var distances: Int
    }

    var members: [Member] = []
    var changes: [(place: Int, mask: UInt8)] = []
    var cut: Int?
    var tail: [UInt8] = []
    var noise: [UInt8] = []

    init(_ random: inout Random) {
        if random.chance(8) {
            noise = random.pick([[], [0x1f, 0x8b], [0x1f, 0x8b, 8, 0], [0x78, 0x9c], [0x78, 0x01]])
            for _ in 0..<random.pick([0, 1, 2, 3, 8, 40, 300]) { noise.append(UInt8(truncatingIfNeeded: random.next())) }
            return
        }
        let format = random.pick(Format.allCases)
        for _ in 0..<(random.chance(85) ? 1 : random.number(2...3)) {
            let count = Case.size(&random)
            members.append(
                Member(
                    format: random.chance(95) ? format : random.pick(Format.allCases),
                    window: random.chance(70) ? 15 : random.number(8...15),
                    content: Case.content(&random, count: count),
                    blocks: (0..<random.pick([1, 1, 1, 2, 3, 5])).map { _ in random.pick([.stored, .fixed, .fixed, .dynamic, .dynamic]) },
                    flags: random.chance(60) ? 0 : UInt8(random.number(0...31)),
                    seed: random.next(),
                    distances: random.chance(98) ? 30 : random.number(31...32)
                )
            )
        }
        let length = bytes.count
        if random.chance(25), length > 0 {
            for _ in 0..<random.pick([1, 1, 1, 2, 4]) {
                let edge = min(length, 12)
                let place = random.pick([random.number(0...(edge - 1)), random.number(0...(length - 1)), length - 1 - random.number(0...(edge - 1))])
                changes.append((place, random.chance(50) ? 1 << random.number(0...7) : UInt8(random.number(1...255))))
            }
        }
        if random.chance(20), length > 0 {
            cut = random.pick([random.number(0...min(length, 20)), random.number(0...length), length - random.number(1...min(length, 9))])
        }
        if random.chance(5) {
            tail = (0..<random.number(1...20)).map { _ in random.chance(50) ? 0 : UInt8(truncatingIfNeeded: random.next()) }
        }
    }

    private var bytes: [UInt8] { members.isEmpty ? noise : members.flatMap(\.bytes) }

    var data: Data {
        var bytes = bytes
        for change in changes where change.place < bytes.count { bytes[change.place] ^= change.mask }
        if let cut { bytes.removeLast(bytes.count - min(cut, bytes.count)) }
        return Data(bytes + tail)
    }

    var text: String {
        let members = members.map { "\($0.format) window \($0.window) \($0.content.count) bytes blocks \($0.blocks) flags \($0.flags) distances \($0.distances)" }
        return "[\(members.joined(separator: "; "))] changes \(changes.map { "\($0.place)^\($0.mask)" }) cut \(cut.map(String.init) ?? "-") tail \(tail.count)"
    }
}
