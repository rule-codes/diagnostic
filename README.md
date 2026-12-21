# diagnostic

Use this package when a tool needs compiler-style diagnostics as values: to turn the standard-error text of swift build or the Swift compiler into records, or to report its own findings (a linter, a checker) in the same shape so they sort, deduplicate and print alongside the compiler's.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/diagnostic", branch: "main")`
- `.product(name: "Diagnostic", package: "diagnostic")`
- `.product(name: "Diagnostic Standard Library Integration", package: "diagnostic")`

## Products

- `Diagnostic` (library)
- `Diagnostic Standard Library Integration` (library)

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
