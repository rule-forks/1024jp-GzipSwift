internal import Byte
internal import IETF_RFC_1950
internal import IETF_RFC_1951
internal import IETF_RFC_1952

enum Format {
    case deflate(IETF.RFC.`1951`.Window)
    case zlib(IETF.RFC.`1951`.Window)
    case gzip(IETF.RFC.`1951`.Window)
    case either(IETF.RFC.`1951`.Window)
}

extension Format {
    init?(compressing bits: Int32) {
        switch bits {
        case -15 ... -9: self.init(bits: -bits, Self.deflate)
        case 8...15: self.init(bits: max(bits, 9), Self.zlib)
        case 25...31: self.init(bits: bits - 16, Self.gzip)
        default: return nil
        }
    }

    init?(decompressing bits: Int32) {
        switch bits {
        case -15 ... -8: self.init(bits: -bits, Self.deflate)
        case 0, 8...15: self.init(bits: bits, Self.zlib)
        case 16, 24...31: self.init(bits: bits - 16, Self.gzip)
        case 32, 40...47: self.init(bits: bits - 32, Self.either)
        default: return nil
        }
    }

    private init?(bits: Int32, _ format: (IETF.RFC.`1951`.Window) -> Self) {
        do throws(IETF.RFC.`1951`.Error) {
            self = format(try IETF.RFC.`1951`.Window(bits: bits == 0 ? 15 : UInt8(bits)))
        } catch {
            return nil
        }
    }
}

extension Format {
    func compress(_ input: [Byte], level: IETF.RFC.`1951`.Level) -> [Byte] {
        switch self {
        case .deflate(let window): IETF.RFC.`1951`.compress(input, level: level, window: window)
        case .zlib(let window): IETF.RFC.`1950`.compress(input, level: level, window: window)

        case .gzip(let window), .either(let window):
            IETF.RFC.`1952`.compress(input, level: level, window: window)
        }
    }

    func decompress(_ input: inout ArraySlice<Byte>, into output: inout [Byte]) throws(GzipError) {
        switch self {
        case .deflate:
            var decompressor = IETF.RFC.`1951`.Decompressor()
            do throws(IETF.RFC.`1951`.Error) {
                input = input[try decompressor.update(input, into: &output)...]
                try decompressor.finish()
            } catch {
                throw GzipError(error)
            }

        case .zlib(let window):
            try Self.readZlib(&input, window: window, into: &output)

        case .either(let window) where !IETF.RFC.`1952`.recognizes(input):
            try Self.readZlib(&input, window: window, into: &output)

        case .gzip, .either:
            guard input.count > 1 else { throw .incomplete }
            do throws(IETF.RFC.`1952`.Error) {
                output.append(contentsOf: try IETF.RFC.`1952`.member(from: &input).content)
            } catch {
                throw GzipError(error)
            }
        }
    }

    private static func readZlib(
        _ input: inout ArraySlice<Byte>,
        window: IETF.RFC.`1951`.Window,
        into output: inout [Byte]
    ) throws(GzipError) {
        guard let first = input.first, let second = input.dropFirst().first else { throw .incomplete }
        guard (Int(first.bitPattern) << 8 | Int(second.bitPattern)).isMultiple(of: 31) else { throw .header }
        var decompressor = IETF.RFC.`1950`.Decompressor(window: window)
        do throws(IETF.RFC.`1950`.Error) {
            input = input[try decompressor.update(input, into: &output)...]
            try decompressor.finish()
        } catch {
            throw GzipError(error)
        }
    }
}
