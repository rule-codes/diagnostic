# diagnostic

Use this package when a tool needs compiler-style diagnostics as values: to turn the standard-error text of swift build or the Swift compiler into records, or to report its own findings (a linter, a checker) in the same shape so they sort, deduplicate and print alongside the compiler's.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/diagnostic", branch: "main")`
- `.product(name: "Diagnostic", package: "diagnostic")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Path` here has the same name as the one of mxcl/path.swift; to use both, write:

`.product(name: "Path", package: "path.swift", moduleAliases: ["Path": "MXPath"])`

Module `Path` here has the same name as the one of mxcl/swift-sh, and no alias is known to build both into one app.

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Diagnostic` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Diagnostic

- `Diagnostic` (enum)
- `Diagnostic.File` (struct)
- `Diagnostic.Located` (struct)
- `Diagnostic.Parser` (enum)
- `Diagnostic.Record` (struct)
- `Diagnostic.Severity` (enum)
- `Diagnostic.Severity.Wire` (struct)
- `Diagnostic.Style` (enum)
