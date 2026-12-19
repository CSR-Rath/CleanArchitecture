//
//  BaseViewDemoScreen.swift
//  CleanArchitecture
//

import SwiftUI

struct BaseViewDemoScreen: View {
    @State private var state: UIState = .idle
    @State private var lastAction = "No alert action selected"

    var body: some View {
        NavigationStack {
            BaseView(
                title: "BaseView Demo",
                showBack: false,
                titleDisplayMode: .large,
                state: $state,
                loadingAccessibilityIdentifier: "baseview_demo_loading"
            ) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Exercise BaseView's loading overlay and alert states.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        Button("Show loading overlay") {
                            showTemporaryLoading()
                        }
                        .accessibilityIdentifier("baseview_demo_loading_button")

                        Button("Show notice") {
                            state = .info(
                                message: "This is an informational alert.",
                                leftBtn: ButtonInfo(title: "Cancel") {
                                    lastAction = "Notice cancelled"
                                },
                                rightBtn: ButtonInfo(title: "Continue") {
                                    lastAction = "Notice continued"
                                }
                            )
                        }
                        .accessibilityIdentifier("baseview_demo_info_button")

                        Button("Show error") {
                            state = .failed(message: "This is a sample error.")
                        }
                        .accessibilityIdentifier("baseview_demo_error_button")

                        Button("Show action required") {
                            state = .failedAction(
                                message: "Choose whether to retry this sample action.",
                                leftBtn: ButtonInfo(title: "Cancel") {
                                    lastAction = "Action cancelled"
                                },
                                rightBtn: ButtonInfo(title: "Retry") {
                                    lastAction = "Action retried"
                                }
                            )
                        }
                        .accessibilityIdentifier("baseview_demo_action_button")

                        Divider()

                        Text("Last action: \(lastAction)")
                            .accessibilityIdentifier("baseview_demo_last_action")
                    }
                    .buttonStyle(.borderedProminent)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }

    private func showTemporaryLoading() {
        state = .loading
        Task { @MainActor in
            do {
                try await Task.sleep(nanoseconds: 1_500_000_000)
                if state == .loading {
                    state = .idle
                }
            } catch {
                return
            }
        }
    }
}
