//
//  ScreenLayout.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 12/9/26.
//

import SwiftUI

struct ScreenLayoutView<Header: View, Content: View, Footer: View>: View {
    
    private let isScrollable: Bool
    private let showsIndicators: Bool
    private let contentHorizontalPadding: CGFloat
    private let pinHeader: Bool
    private let onRefresh: (() async -> Void)?
    
    @ViewBuilder private let headerView: () -> Header
    @ViewBuilder private let contentView: () -> Content
    @ViewBuilder private let footerView: () -> Footer
    
    init(
        isScrollable: Bool = true,
        showsIndicators: Bool = false,
        contentHorizontalPadding: CGFloat = 16,
        pinHeader: Bool = false,
        onRefresh: (() async -> Void)? = nil,
        @ViewBuilder header: @escaping () -> Header = { EmptyView() },
        @ViewBuilder content: @escaping () -> Content,
        @ViewBuilder footer: @escaping () -> Footer = { EmptyView() }
    ) {
        self.isScrollable = isScrollable
        self.showsIndicators = showsIndicators
        self.contentHorizontalPadding = contentHorizontalPadding
        self.pinHeader = pinHeader
        self.onRefresh = onRefresh
        self.headerView = header
        self.contentView = content
        self.footerView = footer
    }
    
    var body: some View {
        Group {
            if pinHeader {
                mainBody
                    .safeAreaInset(edge: .top, spacing: 0) {
                        headerView()
                    }
            } else {
                mainBody
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            footerView()
        }
    }
    
    @ViewBuilder
    private var mainBody: some View {
        if isScrollable {
            if let onRefresh {
                scrollContainer
                    .refreshable {
                        await onRefresh()
                    }
            } else {
                scrollContainer
            }
        } else {
            VStack(spacing: 0) {
                if !pinHeader { headerView() }
                contentView()
                    .padding(.horizontal, contentHorizontalPadding)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
        }
    }
    
    private var scrollContainer: some View {
        ScrollView(showsIndicators: showsIndicators) {
            VStack(spacing: 0) {
                if !pinHeader {
                    headerView()
                }
                contentView()
                    .padding(.horizontal, contentHorizontalPadding)
                    .frame(maxWidth: .infinity, alignment: .topLeading)
            }
        }
    }
}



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
