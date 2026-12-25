import Foundation
import Gzip

Same(
    make: { random in Case(&random) },
    show: { input in input.text },
    causes: Case.causes,
    operations: [
        ("compress", { input in try Operation.compressed(input) }),
        ("read", { input in try Operation.read(input.stream.data, bits: input.reading) }),
        ("recognize", { input in "\(input.plain.isGzipped) \(input.stream.data.isGzipped) \(maxWindowBits)" }),
    ]
).run()
