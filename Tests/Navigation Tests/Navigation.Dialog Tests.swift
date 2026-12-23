import Navigation
import Testing

@Suite struct `Navigation.Dialog Tests` {
    typealias Dialog = Navigation.Dialog<String, Int>

    static func deletion(_ prompt: Navigation.Prompt = .alert) throws(Navigation.Error) -> Dialog {
        try Dialog(
            prompt,
            title: "Delete?",
            message: "This cannot be undone.",
            buttons: [
                Dialog.Button("Delete", role: .destructive, answer: 1),
                Dialog.Button("Archive", answer: 2),
                Dialog.Button("Keep", role: .cancel),
            ]
        )
    }
}

extension `Navigation.Dialog Tests` {
    @Test func `a dialog keeps its title its message and the order of its buttons`() throws {
        let dialog = try Self.deletion()

        #expect(dialog.title == "Delete?")
        #expect(dialog.message == "This cannot be undone.")
        #expect(dialog.buttons.map(\.label) == ["Delete", "Archive", "Keep"])
    }

    @Test func `a message is optional and so is every button`() throws {
        let notice = try Dialog(.alert, title: "Saved")

        #expect(notice.message == nil)
        #expect(notice.buttons.isEmpty)
        #expect(notice.map { $0 + 1 } == notice)
    }

    @Test func `a button has a label a role and the value it answers with`() throws {
        let buttons = try Self.deletion().buttons

        #expect(buttons.map(\.role) == [.destructive, nil, .cancel])
        #expect(buttons.map(\.answer) == [1, 2, nil])
    }

    @Test func `a button without an answer only closes and stays so when mapped`() {
        let close = Dialog.Button("OK")

        #expect(close.answer == nil)
        #expect(close.role == nil)

        var calls = 0
        let mapped = close.map { answer in
            calls += 1
            return "\(answer)"
        }

        #expect(mapped.answer == nil)
        #expect(mapped.label == "OK")
        #expect(calls == 0)
    }

    @Test func `an alert and a choice with the same words are different dialogs`() throws {
        let alert = try Self.deletion(.alert)
        let choice = try Self.deletion(.choice)

        #expect(alert.prompt == .alert)
        #expect(choice.prompt == .choice)
        #expect(alert != choice)
        #expect(Navigation.Prompt.allCases == [.alert, .choice])
    }

    @Test(arguments: Navigation.Prompt.allCases)
    func `a second cancel button is refused wherever it stands`(prompt: Navigation.Prompt) {
        #expect(throws: Navigation.Error.repeated(.cancel)) {
            try Dialog(
                prompt,
                title: "Leave?",
                buttons: [
                    Dialog.Button("Stay", role: .cancel),
                    Dialog.Button("Leave", answer: 1),
                    Dialog.Button("Back", role: .cancel, answer: 2),
                ]
            )
        }
    }

    @Test func `several destructive buttons are allowed`() throws {
        let dialog = try Dialog(
            .choice,
            title: "Remove",
            buttons: [
                Dialog.Button("This one", role: .destructive, answer: 1),
                Dialog.Button("All", role: .destructive, answer: 2),
            ]
        )

        #expect(dialog.buttons.count == 2)
    }
}

extension `Navigation.Dialog Tests` {
    enum Parent: Hashable {
        case child(Int)
    }

    enum Refusal: Swift.Error, Equatable {
        case answer(Int)
    }

    @Test func `mapping by the identity changes nothing`() throws {
        for prompt in Navigation.Prompt.allCases {
            let dialog = try Self.deletion(prompt)
            #expect(dialog.map { $0 } == dialog)
        }
    }

    @Test func `mapping twice is mapping by both at once`() throws {
        let dialog = try Self.deletion()

        #expect(dialog.map { $0 + 1 }.map { $0 * 3 } == dialog.map { ($0 + 1) * 3 })
    }

    @Test func `a parent holds the dialog of a child`() throws {
        let child = try Self.deletion()
        let parent: Navigation.Dialog<String, Parent> = child.map(Parent.child)

        #expect(parent.prompt == child.prompt)
        #expect(parent.title == child.title)
        #expect(parent.message == child.message)
        #expect(parent.buttons.map(\.label) == child.buttons.map(\.label))
        #expect(parent.buttons.map(\.role) == child.buttons.map(\.role))
        #expect(parent.buttons.map(\.answer) == [.child(1), .child(2), nil])
    }

    @Test func `a mapping that fails gives its own error`() throws {
        let dialog = try Self.deletion()

        #expect(throws: Refusal.answer(2)) {
            try dialog.map { (answer: Int) throws(Refusal) -> Int in
                guard answer != 2 else { throw Refusal.answer(answer) }
                return answer
            }
        }
    }
}

extension `Navigation.Dialog Tests` {
    struct Opaque {}

    @concurrent static func returned<Value: Sendable>(_ value: Value) async -> Value { value }

    @Test func `equal dialogs hash alike and each part tells dialogs apart`() throws {
        let dialog = try Self.deletion()
        let again = try Self.deletion()
        #expect(dialog == again)
        #expect(Set([dialog, again]).count == 1)

        var titled = dialog
        titled.title = "Remove?"
        var silent = dialog
        silent.message = nil
        #expect(Set([dialog, titled, silent, dialog.map { $0 + 1 }]).count == 4)
    }

    @Test func `a dialog crosses to another task when its answer can`() async throws {
        let dialog = try Self.deletion()
        let button = Dialog.Button("OK")

        #expect(await Self.returned(dialog) == dialog)
        #expect(await Self.returned(button) == button)
    }

    @Test func `an answer without equality still makes a dialog`() throws {
        typealias Loose = Navigation.Dialog<String, Opaque>
        let dialog = try Loose(.alert, title: "Go on?", buttons: [Loose.Button("Yes", answer: Opaque())])

        #expect(dialog.buttons.first?.answer != nil)
    }
}
