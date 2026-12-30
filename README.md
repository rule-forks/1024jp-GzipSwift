# 1024jp-GzipSwift

A fork of [1024jp/GzipSwift](https://github.com/1024jp/GzipSwift) 7.0.0: its API over rule.codes' packages. Not affiliated with 1024jp.

The original is the work of 1024jp, under the MIT licence, and is available at the link above. Its code in this fork keeps that licence and its notice (`LICENSE-MIT`). rule.codes' own code is under the AGPL 3.0 only, so the package as a whole is under the AGPL 3.0 (`LICENSE`), or under the [commercial licence](https://rule.codes/licence), which is not on sale yet.

The API of 1024jp's [GzipSwift](https://github.com/1024jp/GzipSwift) 7.0.0, over rule.codes.

Code that is written against the original builds against this package when its manifest changes the lines below. The module is still `Gzip`, and the original's own tests pass against it. It does not use the system's zlib, so Linux needs no `zlib1g-dev`.

| The original's name | What gives it here |
|---|---|
| `Data.gzipped(level:wBits:)`, `Data.gunzipped(wBits:)` | rule.codes' [ietf-rfc-1952](https://github.com/rule-codes/ietf-rfc-1952) (gzip), [ietf-rfc-1950](https://github.com/rule-codes/ietf-rfc-1950) (zlib) and [ietf-rfc-1951](https://github.com/rule-codes/ietf-rfc-1951) (raw DEFLATE), chosen by `wBits` as zlib does |
| `CompressionLevel` | the original's code; each level stands for one of the four levels of ietf-rfc-1951 |
| `GzipError` | the original's code; each fault gets zlib's kind and message |

What no declaration shows:

- The compressed bytes are not zlib's, though zlib reads them. Levels 1 to 3 give one result, and so do 4 to 6 with the default, and 7 to 9.
- A damaged stream can get another of zlib's messages than zlib gives it. A stream that is both damaged and cut short can get `data` where zlib gives `buffer`, because the damage is named as soon as the bytes read prove it.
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

On Apple platforms a mirror helps only where the package that takes the original declares version 27 too: SwiftPM refuses a package that depends on one with a higher minimum version than its own. Most libraries declare a lower one, and such a library needs a fork of its own before it can stand beside this one there. Linux has no such limit.

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4 for Linux and for macOS, iOS, tvOS, watchOS and visionOS 27.

No rule.codes package depends on this one.

## What differs from GzipSwift

- behaviour `Data.gzipped(level:wBits:)`: the compressed bytes are not zlib's, and the ten levels give four results. RFC 1951 leaves the choice of bytes to the compressor, and zlib reads them all.
- behaviour `GzipError.kind`: a stream that is damaged and cut short is `data` as soon as the bytes read prove the damage, where zlib can still answer `buffer`. More input could not repair it.
- behaviour `GzipError.message`: a damaged stream can get another of zlib's messages than zlib gives it.
- behaviour `Data.gunzipped(wBits:)`: a raw or gzip stream that reaches back further than the window in `wBits` is read, since neither format states a window. A block that states 31 or 32 distance codes is read too, since RFC 1951, 3.2.7 allows 1 to 32. zlib refuses the second always, and the first for some streams.

`Tests/Same Input` gives this package and the original the same input from a seed (`rule codes fork input`). It knows these differences by their cause:

- input `a damaged stream cut short`: the damage is named as soon as the bytes read prove it, where zlib still waits for more input and answers `buffer`.
- input `a distance beyond the window`: a raw or gzip stream states no window, so one that reaches back further than `wBits` allows is read.
- input `31 or 32 distance codes`: RFC 1951, 3.2.7 allows them.
- input `another message`: both refuse with the same kind, and the words for the damage differ.

## Notice

The names, the tests in `Tests/GzipTests`, `CHANGELOG.md` and the code marked above as the original's are 1024jp's, under the MIT licence in `LICENSE-MIT`. Each file that comes from the original keeps its header.

## License

- rule.codes' own code: the AGPL 3.0 only (`LICENSE`), or the [commercial licence](https://rule.codes/licence), which is not on sale yet.
- The original's code: the MIT licence (`LICENSE-MIT`).
