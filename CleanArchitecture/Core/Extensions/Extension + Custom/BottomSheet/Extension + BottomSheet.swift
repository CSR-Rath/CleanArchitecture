//
//  Extension + BottomSheet.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 10/6/26.
//

import SwiftUI

extension View {

    func customSheet<Content: View>(
        isPresented: Binding<Bool>,
        type: SheetType = .present,
        backgoundColor: Color = .backgroundColor,
        dismissible: Bool = true,
        isCloseButtonHidden: Bool = true,
        isCapsuleHidden: Bool = false,
        onDismissCompleted: (() -> Void)? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {

        modifier(
            SheetModifier(
                isPresented: isPresented,
                sheetType: type,
                backgoundColor: backgoundColor,
                dismissible: dismissible,
                isCloseButtonHidden: isCloseButtonHidden,
                isCapsuleHidden: isCapsuleHidden,
                onDismissCompleted: onDismissCompleted,
                builder: content
            )
        )
    }
}

struct BottomSheetDemoView: View {

    @State private var selectedType: SheetType?
    @State private var isPresented = false

    var body: some View {
        VStack {

            // MARK: Present

            Button {
                show(.present)
            } label: {
                demoRow(
                    title: ".present",
                    subtitle: "50% screen height"
                )
            }

            // MARK: Fixed

            Button {
                show(.fixed(.sheetHalf))
            } label: {
                demoRow(
                    title: ".fixed(.sheetHalf)",
                    subtitle: "Fixed half screen height"
                )
            }

            Button {
                show(.fixed(.sheetTop))
            } label: {
                demoRow(
                    title: ".fixed(.sheetTop)",
                    subtitle: "Fixed height (screenHeight - 120pt)"
                )
            }

            // MARK: Fractions

            Button {
                show(.fractions(.sheetHalfTop))
            } label: {
                demoRow(
                    title: ".fractions(.sheetHalf80)",
                    subtitle: "50% → 80% (drag up/down to snap)"
                )
            }

            Button {
                show(.fractions(.sheetHalfFull))
            } label: {
                demoRow(
                    title: ".fractions(.sheetHalfFull)",
                    subtitle: "50% → 100% (drag up/down to full screen)"
                )
            }

            // MARK: Full Screen

            Button {
                show(.fullScreen)
            } label: {
                demoRow(
                    title: ".fullScreen",
                    subtitle: "100% screen height"
                )
            }

            // MARK: Auto

            Button {
                show(.auto)
            } label: {
                demoRow(
                    title: ".auto",
                    subtitle: "Height based on content"
                )
            }
        }
        .navigationTitle("Bottom Sheet")
        .customSheet(
            isPresented: $isPresented,
            type: selectedType ?? .present,
            dismissible: true,
        ) {
            sheetContent
        }
    }

    // MARK: - Show

    private func show(_ type: SheetType) {
        selectedType = type
        isPresented = true
    }

    // MARK: - Row

    private func demoRow(
        title: String,
        subtitle: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.headline)

            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
        Spacer()
        }
        .padding(.vertical, 8)
    }

    // MARK: - Sheet Content

    private var sheetContent: some View {
        VStack(spacing: 20) {

            Text("Bottom Sheet")
                .font(.title2.bold())

            Text("This sheet uses 50% of the screen height.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)

            Divider()

            Button("Action 1") {
                debugLog("Action 1")
            }
            .buttonStyle(.borderedProminent)

            Button("Action 2") {
                debugLog("Action 2")
            }
            .buttonStyle(.bordered)

            Button("Close") {
                isPresented = false
            }
            .foregroundStyle(.red)

//            if isFullScreen {
//                Spacer()
//            }
            
            Spacer()
        }
        .padding(24)
        .frame(maxWidth: .infinity)
    }

    // MARK: - Description

    private var descriptionForSelectedType: String {
        guard let selectedType else {
            return ""
        }

        switch selectedType {

        case .present:
            return "This sheet uses 50% of the screen height."

        case .fixed(let fixed):
            return "This sheet has a fixed height of \(Int(fixed.height))pt."

        case .fractions(_):
         
            return "This sheet supports multiple snap points:"

        case .fullScreen:
            return "This sheet uses the full screen."

        case .auto:
            return "This sheet automatically calculates its height from the content."
        }
    }

    private var isFullScreen: Bool {
        if case .fullScreen = selectedType {
            return true
        }
        return false
    }
}

