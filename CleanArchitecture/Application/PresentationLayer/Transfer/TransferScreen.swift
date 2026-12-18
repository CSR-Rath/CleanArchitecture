//
//  TransferScreen.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 12/18/26.
//

import SwiftUI

@MainActor
struct TransferScreen: View {
    @StateObject private var viewModel = TransferViewModel()

    var body: some View {
        BaseView(title: "Transfer Demo", state: $viewModel.state) {
            ScreenLayoutView(
                header: {
                    HStack {
                        Text("Demo recipient: \(viewModel.recipientName)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("Demo")
                            .font(.caption.bold())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.green.opacity(0.15))
                            .foregroundColor(.green)
                            .cornerRadius(6)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color(.systemGray6))
                },
                content: {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Demo only - no money will be moved.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)

                        Text("Amount (USD)")
                            .font(.headline)

                        TextField("0.00", text: $viewModel.amount)
                            .keyboardType(.decimalPad)
                            .accessibilityIdentifier("transfer_amount_field")
                            .font(.system(size: 32, weight: .bold))
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                    }
                    .padding(.top, 16)
                    .redacted(reason: viewModel.state.isShimmer ? .placeholder : [])
                    .background(Color(.systemBackground))
                },
                footer: {
                    Button {
                        viewModel.submitTransfer()
                    } label: {
                        Text("Continue")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(12)
                    }
                    .accessibilityIdentifier("transfer_continue_button")
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                }
            )
        }
    }
}
