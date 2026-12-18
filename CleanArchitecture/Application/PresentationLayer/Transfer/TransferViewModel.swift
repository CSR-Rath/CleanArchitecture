//
//  TransferViewModel.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 12/18/26.
//

import Foundation
import Combine

@MainActor
final class TransferViewModel: ObservableObject {
    @Published var state: UIState = .idle
    @Published var amount: String = ""
    let recipientName = "Demo Recipient"

    func submitTransfer() {
        guard let value = Double(amount), value.isFinite, value > 0 else {
            state = .failed(message: "Please enter a valid transfer amount.")
            return
        }

        state = .info(
            message: "Send $\(String(format: "%.2f", value)) to \(recipientName)?",
            leftBtn: ButtonInfo(title: "Cancel"),
            rightBtn: ButtonInfo(title: "Confirm") { [weak self] in
                self?.confirmDemoTransfer()
            }
        )
    }

    private func confirmDemoTransfer() {
        state = .info(
            message: "Demo only. No money was moved.",
            rightBtn: ButtonInfo(title: "Done")
        )
    }
}
