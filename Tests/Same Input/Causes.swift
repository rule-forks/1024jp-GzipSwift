extension Case {
    static let causes: [(name: String, without: (Case) -> Case)] = [
        (
            "a damaged stream cut short",
            { input in
                var input = input
                if input.isDamaged { input.stream.tail += [UInt8](repeating: 0, count: 70_000) }
                return input
            }
        ),
        (
            "a distance beyond the window",
            { input in
                var input = input
                input.reading =
                    switch input.reading {
                    case -14 ... -8: -15
                    case 16, 24...30: 31
                    case 40...46: 47
                    default: input.reading
                    }
                return input
            }
        ),
        (
            "31 or 32 distance codes",
            { input in
                var input = input
                for index in input.stream.members.indices { input.stream.members[index].distances = 30 }
                return input
            }
        ),
    ]
}

extension Case {
    var isDamaged: Bool {
        if !stream.changes.isEmpty || !stream.tail.isEmpty || stream.members.isEmpty { return true }
        return !stream.members.allSatisfy { member in
            switch member.format {
            case .raw: -15 ... -8 ~= reading
            case .zlib: reading == 0 || 8...15 ~= reading || 32 == reading || 40...47 ~= reading
            case .gzip: reading == 16 || 24...31 ~= reading || 32 == reading || 40...47 ~= reading
            }
        }
    }
}
