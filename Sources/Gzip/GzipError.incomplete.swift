internal import IETF_RFC_1950
internal import IETF_RFC_1951
internal import IETF_RFC_1952

extension GzipError {
    static var incomplete: Self { Self(code: -5, msg: nil) }

    static var header: Self { data("incorrect header check") }

    private static func data(_ message: String) -> Self { Self(kind: .data, message: message) }

    init(_ error: IETF.RFC.`1951`.Error) {
        self =
            switch error {
            case .empty, .unexpectedEndOfInput: .incomplete
            case .invalidBlockType: .data("invalid block type")
            case .invalidStoredBlockLength: .data("invalid stored block lengths")
            case .invalidCodeLengthCodes: .data("invalid code lengths set")
            case .invalidLiteralLengthTree: .data("invalid literal/lengths set")
            case .invalidDistanceTree: .data("invalid distances set")
            case .invalidHuffmanCode, .invalidLengthCode: .data("invalid literal/length code")
            case .invalidDistanceCode: .data("invalid distance code")
            case .invalidDistance, .distanceTooFar, .distanceBeyondWindow: .data("invalid distance too far back")
            case .invalidWindow: .data("invalid window size")
            }
    }

    init(_ error: IETF.RFC.`1950`.Error) {
        self =
            switch error {
            case .empty, .tooShort: .incomplete
            case .invalidCompressionMethod: .data("unknown compression method")
            case .invalidWindowSize, .windowTooLarge: .data("invalid window size")
            case .invalidHeaderChecksum: .header
            case .presetDictionaryRequired, .dictionaryMismatch: Self(code: 2, msg: nil)
            case .checksumMismatch, .trailingBytes: .data("incorrect data check")
            case .deflateError(let error): Self(error)
            }
    }

    init(_ error: IETF.RFC.`1952`.Error) {
        self =
            switch error {
            case .truncated: .incomplete
            case .magic, .trailing: .header
            case .method: .data("unknown compression method")
            case .flags: .data("unknown header flags set")
            case .headerChecksum: .data("header crc mismatch")
            case .checksum: .data("incorrect data check")
            case .length, .oversized: .data("incorrect length check")
            case .deflate(let error): Self(error)
            }
    }
}
