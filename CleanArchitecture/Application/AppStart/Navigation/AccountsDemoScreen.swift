//
//  AccountsDemoScreen.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 12/23/26.
//


import SwiftUI

struct AccountsDemoScreen: View {
    @EnvironmentObject private var navigation: AppNavigation
    private let accounts = ["Savings", "Current", "Junior"]

    var body: some View {
        List(accounts, id: \.self) { name in
            Button {
                navigation.push(.accountDetail(name: name))
            } label: {
                Label("\(name) Account", systemImage: "banknote")
            }
        }
        .navigationTitle("Accounts")
    }
}

struct AccountDetailDemoScreen: View {
    @EnvironmentObject private var navigation: AppNavigation
    let name: String

    var body: some View {
        List {
            Section("Recent activity") {
                ForEach(["Coffee", "Electricity bill", "Salary"], id: \.self) {
                    Text($0)
                }
            }
            Button("Make a Transfer") {
                navigation.push(.transferDemo)
            }
        }
        .navigationTitle("\(name) Account")
    }
}

struct CardsDemoScreen: View {
    @State private var isLocked = false

    var body: some View {
        Form {
            Label("Debit card •••• 1234", systemImage: "creditcard")
            Toggle("Lock card", isOn: $isLocked)
            Text(isLocked ? "Card is locked" : "Card is active")
                .foregroundStyle(isLocked ? .red : .green)
        }
        .navigationTitle("Cards")
    }
}

struct NotificationsDemoScreen: View {
    @State private var items = ["Transfer completed", "New login", "Bill due soon"]

    var body: some View {
        List {
            ForEach(items, id: \.self) { Label($0, systemImage: "bell") }
                .onDelete { items.remove(atOffsets: $0) }
        }
        .navigationTitle("Notifications")
    }
}