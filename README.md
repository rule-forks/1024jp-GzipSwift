# 1024jp-GzipSwift

Building this package gives a work under the AGPL 3.0 (`LICENSE`) or under rule.codes' commercial licence, sold at https://rule.codes.

A fork of `1024jp/GzipSwift`. Not affiliated with `1024jp`.

The API of 1024jp's [GzipSwift](https://github.com/1024jp/GzipSwift) 7.0.0, over rule.codes.

Code that is written against the original builds against this package when its manifest changes the lines below. The module is still `Gzip`, and the original's own tests pass against it. It does not use the system's zlib, so Linux needs no `zlib1g-dev`.

| The original's name | What gives it here |
|---|---|
| `Data.gzipped(level:wBits:)`, `Data.gunzipped(wBits:)` | rule.codes' [ietf-rfc-1952](https://github.com/rule-codes/ietf-rfc-1952) (gzip), [ietf-rfc-1950](https://github.com/rule-codes/ietf-rfc-1950) (zlib) and [ietf-rfc-1951](https://github.com/rule-codes/ietf-rfc-1951) (raw DEFLATE), chosen by `wBits` as zlib does |
| `CompressionLevel` | the original's code; each level stands for one of the four levels of ietf-rfc-1951 |
| `GzipError` | the original's code; each fault gets zlib's kind and message |

What no declaration shows:

- The compressed bytes are not zlib's, though zlib reads them. Levels 1 to 3 give one result, and so do 4 to 6 with the default, and 7 to 9.
- A damaged stream can get another of zlib's messages than zlib gives it, or `buffer` for `data`, where the header of a block is what is damaged.
- A raw or gzip stream that reaches back further than the window in `wBits` is read. zlib refuses some of these.

```swift
// The original
.package(url: "https://github.com/1024jp/GzipSwift", from: "7.0.0")
.product(name: "Gzip", package: "GzipSwift")

// This fork
.package(url: "https://github.com/rule-forks/1024jp-GzipSwift", branch: "main")
.product(name: "Gzip", package: "1024jp-GzipSwift")
```

On Apple platforms the manifest also declares at least version 27 for each platform it builds for, because this package does:

```swift
platforms: [.macOS("27.0"), .iOS("27.0")]
```

SwiftPM names a package by the last part of its URL, so the `package:` name changes in every product the manifest takes from it.

Where another dependency still takes the original, the root package also sets a mirror, with the original's URL exactly as that dependency writes it, `.git` included where it has that:

```sh
swift package config set-mirror --original https://github.com/1024jp/GzipSwift --mirror https://github.com/rule-forks/1024jp-GzipSwift
```

That works once this package and the rule.codes packages beneath it have version tags. Until then SwiftPM finds no version for a dependency that asks for one, and refuses two packages with the same module.

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4 for Linux and for macOS, iOS, tvOS, watchOS and visionOS 27.

No rule.codes package depends on this one.

## License

This package's own code is under AGPL 3.0 only, in `LICENSE`. rule.codes sells a commercial licence for it at https://rule.codes. The names, the tests in `Tests/GzipTests`, `CHANGELOG.md` and the code marked above as the original's are 1024jp's, under the MIT licence in `LICENSE-MIT`. Each file that comes from the original keeps its header.
