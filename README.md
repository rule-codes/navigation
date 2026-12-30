# navigation

Use this package to model where a user is in an app as plain values, with no UI framework: a back stack of placed screens, the identities that tell two visits to the same screen apart, and how a screen is presented.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/navigation", branch: "main")`
- `.product(name: "Navigation", package: "navigation")`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Navigation` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Navigation

- `Navigation` (enum)
- `Navigation.Destination` (struct)
- `Navigation.Dialog` (struct)
- `Navigation.Dialog.Button` (struct)
- `Navigation.Error` (enum)
- `Navigation.Identity` (typealias)
- `Navigation.Presentation` (struct)
- `Navigation.Presentation.Dismissal` (enum)
- `Navigation.Presentation.Mode` (enum)
- `Navigation.Prompt` (enum)
- `Navigation.Role` (enum)
- `Navigation.Source` (struct)
- `Navigation.Stack` (struct)
- `Navigation.Stack.Change` (struct)
- `Navigation.Stack.Element` (typealias)
- `Navigation.Stack.Index` (typealias)
