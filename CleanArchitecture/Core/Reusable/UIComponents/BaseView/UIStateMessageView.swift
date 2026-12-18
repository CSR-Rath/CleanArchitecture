import SwiftUI

struct UIStateMessageView: View {
    let message: String
    let leftButton: ButtonInfo?
    let rightButton: ButtonInfo?
    var rightButtonAccessibilityIdentifier: String? = nil

    var body: some View {
        VStack(spacing: 12) {
            Text(message)
                .multilineTextAlignment(.center)

            HStack(spacing: 12) {
                if let leftButton {
                    Button(leftButton.title) {
                        leftButton.action?()
                    }
                    .buttonStyle(.bordered)
                }

                if let rightButton {
                    rightActionButton(rightButton)
                }
            }
        }
        .padding()
    }

    @ViewBuilder
    private func rightActionButton(_ button: ButtonInfo) -> some View {
        if let identifier = rightButtonAccessibilityIdentifier {
            Button(button.title) {
                button.action?()
            }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier(identifier)
        } else {
            Button(button.title) {
                button.action?()
            }
            .buttonStyle(.borderedProminent)
        }
    }
}
