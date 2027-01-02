# ecma-376-2

An independent implementation of ECMA 376-2. Not affiliated with, endorsed by or certified by Ecma International.

Use this package when you need the parts and relationships of an Office Open XML package, as ECMA-376 Part 2 defines them.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

Only this package's own tests cover it: no public test program and no public test data does.

## Install

- `.package(url: "https://github.com/rule-codes/ecma-376-2", branch: "main")`
- `.product(name: "ECMA 376-2", package: "ecma-376-2")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `ECMA 376-2` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### ECMA_376_2

- `ECMA.376.2` (enum)
- `ECMA.376.2.Package` (struct)
- `ECMA.376.2.Package.Error` (enum)
- `ECMA.376.2.Part` (enum)
- `ECMA.376.2.Part.Name` (struct)
- `ECMA.376.2.Relationship` (struct)
- `ECMA.376.2.Relationship.Kind` (struct)
- `ECMA.376.2.Relationship.Mode` (enum)

## Notice

The notices of third-party material are in [NOTICE.md](NOTICE.md).
