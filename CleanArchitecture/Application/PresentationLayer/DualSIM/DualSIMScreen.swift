//
//  DualSIMScreen.swift
//  CleanArchitecture
//

import SwiftUI

struct DualSIMScreen: View {
    @State private var subscriptions: [CellularSubscription] = []
    @State private var observationToken: UUID?
    @State private var isDemoModeEnabled = false

    private var displayedSubscriptions: [CellularSubscription] {
        isDemoModeEnabled ? Self.demoSubscriptions : subscriptions
    }

    private static let demoSubscriptions = [
        CellularSubscription(
            serviceIdentifier: "demo-sim-1",
            carrierName: "Demo Carrier One",
            mobileCountryCode: "310",
            mobileNetworkCode: "260",
            isoCountryCode: "us",
            allowsVOIP: true
        ),
        CellularSubscription(
            serviceIdentifier: "demo-sim-2",
            carrierName: "Demo Carrier Two",
            mobileCountryCode: "234",
            mobileNetworkCode: "15",
            isoCountryCode: "gb",
            allowsVOIP: true
        )
    ]

    var body: some View {
        NavigationStack {
            List {
                Section("Testing") {
                    Toggle("Use two-SIM demo data", isOn: $isDemoModeEnabled)
                        .accessibilityIdentifier("dual_sim_demo_toggle")
                    Text("Demo data is for previewing this screen only. It does not represent your device's SIM configuration.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("Device Status") {
                    statusRow(
                        title: "Dual SIM",
                        value: displayedSubscriptions.count > 1 ? "Detected" : "Not detected",
                        systemImage: displayedSubscriptions.count > 1 ? "checkmark.circle.fill" : "xmark.circle.fill",
                        tint: displayedSubscriptions.count > 1 ? .green : .orange
                    )

                    statusRow(
                        title: "Active subscriptions",
                        value: "\(displayedSubscriptions.count)",
                        systemImage: "simcard",
                        tint: .blue
                    )

                    if isDemoModeEnabled {
                        Label("Demo data", systemImage: "testtube.2")
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }
                }

                Section("Subscriptions") {
                    if displayedSubscriptions.isEmpty {
                        HStack(spacing: 12) {
                            Image(systemName: "antenna.radiowaves.left.and.right.slash")
                                .foregroundStyle(.secondary)
                            Text("No active carrier subscription found")
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                    } else {
                        ForEach(Array(displayedSubscriptions.enumerated()), id: \.element.serviceIdentifier) { index, subscription in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Label(subscription.carrierName ?? "Unknown carrier", systemImage: "simcard")
                                        .font(.headline)
                                    Spacer()
                                    Text("SIM \(index + 1)")
                                        .font(.caption.bold())
                                        .foregroundStyle(.secondary)
                                }

                                detailRow(title: "Service ID", value: subscription.serviceIdentifier)
                                detailRow(title: "Country", value: subscription.isoCountryCode)
                                detailRow(title: "MCC", value: subscription.mobileCountryCode)
                                detailRow(title: "MNC", value: subscription.mobileNetworkCode)
                                detailRow(title: "VOIP", value: subscription.allowsVOIP ? "Supported" : "Not supported")
                            }
                            .padding(.vertical, 6)
                        }
                    }
                }
            }
            .navigationTitle("Dual SIM")
            .toolbar {
                Button {
                    subscriptions = DualSIMManager.shared.subscriptions
                } label: {
                    Label("Refresh", systemImage: "arrow.clockwise")
                }
            }
        }
        .onAppear {
            subscriptions = DualSIMManager.shared.subscriptions
            observationToken = DualSIMManager.shared.observeSubscriptions { updatedSubscriptions in
                subscriptions = updatedSubscriptions
            }
        }
        .onDisappear {
            if let observationToken {
                DualSIMManager.shared.stopObserving(observationToken)
            }
        }
    }

    private func statusRow(title: String, value: String, systemImage: String, tint: Color) -> some View {
        HStack {
            Label(title, systemImage: systemImage)
                .foregroundStyle(tint)
            Spacer()
            Text(value)
                .foregroundStyle(.secondary)
        }
    }

    private func detailRow(title: String, value: String?) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value.flatMap { $0.isEmpty ? nil : $0 } ?? "Unavailable")
                .multilineTextAlignment(.trailing)
        }
        .font(.caption)
    }
}
