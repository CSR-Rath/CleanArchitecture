//
//  DualSIMScreen.swift
//  CleanArchitecture
//

import SwiftUI

struct DualSIMScreen: View {
    @State private var activeRadioServices: [CellularRadioService] = []
    @State private var isDemoModeEnabled = false

    private var displayedServices: [CellularRadioService] {
        isDemoModeEnabled ? Self.demoServices : activeRadioServices
    }

    private static let demoServices = [
        CellularRadioService(
            serviceIdentifier: "demo-sim-1",
            radioAccessTechnology: "LTE (demo)"
        ),
        CellularRadioService(
            serviceIdentifier: "demo-sim-2",
            radioAccessTechnology: "5G (demo)"
        )
    ]

    var body: some View {
        NavigationStack {
            List {
                Section("Testing") {
                    Toggle("Use two-SIM demo data", isOn: $isDemoModeEnabled)
                        .accessibilityIdentifier("dual_sim_demo_toggle")
                    Text("Demo data is for previewing this screen only. iOS exposes active radio services here, not the device's carrier or complete SIM inventory.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("Device Status") {
                    statusRow(
                        title: "Multiple active services",
                        value: displayedServices.count > 1 ? "Detected" : "Not confirmed",
                        systemImage: displayedServices.count > 1 ? "checkmark.circle.fill" : "questionmark.circle.fill",
                        tint: displayedServices.count > 1 ? .green : .orange
                    )

                    statusRow(
                        title: "Active radio services",
                        value: "\(displayedServices.count)",
                        systemImage: "simcard",
                        tint: .blue
                    )

                    if isDemoModeEnabled {
                        Label("Demo data", systemImage: "testtube.2")
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }
                }

                Section("Active Radio Services") {
                    if displayedServices.isEmpty {
                        HStack(spacing: 12) {
                            Image(systemName: "antenna.radiowaves.left.and.right.slash")
                                .foregroundStyle(.secondary)
                            Text("No active radio services reported")
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                    } else {
                        ForEach(Array(displayedServices.enumerated()), id: \.element.serviceIdentifier) { index, service in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Label("Cellular service \(index + 1)", systemImage: "simcard")
                                        .font(.headline)
                                    Spacer()
                                    Text("Active")
                                        .font(.caption.bold())
                                        .foregroundStyle(.secondary)
                                }

                                detailRow(title: "Service ID", value: service.serviceIdentifier)
                                detailRow(title: "Radio technology", value: service.radioAccessTechnology)
                            }
                            .padding(.vertical, 6)
                        }
                    }
                }
            }
            .navigationTitle("Dual SIM")
            .toolbar {
                Button {
                    refreshServices()
                } label: {
                    Label("Refresh", systemImage: "arrow.clockwise")
                }
            }
        }
        .onAppear {
            refreshServices()
        }
    }

    private func refreshServices() {
        activeRadioServices = DualSIMManager.shared.activeRadioServices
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
