extension Navigation.Dialog {

    @frozen public struct Button {

        public var label: Label

        public var role: Navigation.Role?

        public var answer: Answer?

        public init(_ label: Label, role: Navigation.Role? = nil, answer: Answer? = nil) {
            self.label = label
            self.role = role
            self.answer = answer
        }
    }
}

extension Navigation.Dialog.Button {

    public func map<Other, Failure: Swift.Error>(
        _ transform: (Answer) throws(Failure) -> Other
    ) throws(Failure) -> Navigation.Dialog<Label, Other>.Button {
        Navigation.Dialog<Label, Other>.Button(label, role: role, answer: try answer.map(transform))
    }
}

extension Navigation.Dialog.Button: Swift.Sendable where Label: Swift.Sendable, Answer: Swift.Sendable {}

extension Navigation.Dialog.Button: Swift.Equatable where Label: Swift.Equatable, Answer: Swift.Equatable {}

extension Navigation.Dialog.Button: Swift.Hashable where Label: Swift.Hashable, Answer: Swift.Hashable {}
