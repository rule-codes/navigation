extension Navigation {

    @frozen public struct Dialog<Label, Answer> {

        public var prompt: Navigation.Prompt

        public var title: Label

        public var message: Label?

        public private(set) var buttons: [Button]

        init(prompt: Navigation.Prompt, title: Label, message: Label?, checked buttons: [Button]) {
            self.prompt = prompt
            self.title = title
            self.message = message
            self.buttons = buttons
        }
    }
}

extension Navigation.Dialog {

    public init(
        _ prompt: Navigation.Prompt,
        title: Label,
        message: Label? = nil,
        buttons: [Button] = []
    ) throws(Navigation.Error) {
        var cancels = false
        for button in buttons where button.role == .cancel {
            guard !cancels else { throw Navigation.Error.repeated(.cancel) }
            cancels = true
        }
        self.init(prompt: prompt, title: title, message: message, checked: buttons)
    }
}

extension Navigation.Dialog {

    public func map<Other, Failure: Swift.Error>(
        _ transform: (Answer) throws(Failure) -> Other
    ) throws(Failure) -> Navigation.Dialog<Label, Other> {
        var mapped: [Navigation.Dialog<Label, Other>.Button] = []
        mapped.reserveCapacity(buttons.count)
        for button in buttons { mapped.append(try button.map(transform)) }
        return Navigation.Dialog<Label, Other>(prompt: prompt, title: title, message: message, checked: mapped)
    }
}

extension Navigation.Dialog: Swift.Sendable where Label: Swift.Sendable, Answer: Swift.Sendable {}

extension Navigation.Dialog: Swift.Equatable where Label: Swift.Equatable, Answer: Swift.Equatable {}

extension Navigation.Dialog: Swift.Hashable where Label: Swift.Hashable, Answer: Swift.Hashable {}
