//
//  DualSIMScreen.swift
//  CleanArchitecture
//

import SwiftUI

struct DualSIMScreen: View {
    @State private var activeRadioServices: [CellularRadioService] = []
    @State private var isDemoModeEnabled = false
    @State private var selectedServiceIdentifier: String?

    private var displayedServices: [CellularRadioService] {
        isDemoModeEnabled ? Self.demoServices : activeRadioServices
    }

    private var selectedService: CellularRadioService? {
        displayedServices.first { $0.serviceIdentifier == selectedServiceIdentifier }
            ?? displayedServices.first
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
        NavigationSplitView {
            List(selection: $selectedServiceIdentifier) {
                Section("Testing") {
                    Toggle("Use two-SIM demo data", isOn: $isDemoModeEnabled)
                        .accessibilityIdentifier("dual_sim_demo_toggle")
                    Text("Demo data is for preview only. iOS exposes active radio services, not complete SIM inventory.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("Device Status") {
                    Label(
                        displayedServices.count > 1 ? "Multiple active services" : "Multiple services not confirmed",
                        systemImage: displayedServices.count > 1 ? "checkmark.circle.fill" : "questionmark.circle"
                    )
                    .foregroundStyle(displayedServices.count > 1 ? Color.green : Color.secondary)

                    Label(
                        "\(displayedServices.count) active radio services",
                        systemImage: "simcard"
                    )

                    if isDemoModeEnabled {
                        Label("Demo data", systemImage: "testtube.2")
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }
                }

                Section("Active Radio Services") {
                    if displayedServices.isEmpty {
                        Text("No active radio services reported")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(displayedServices, id: \.serviceIdentifier) { service in
                            Label(
                                serviceTitle(for: service),
                                systemImage: "simcard"
                            )
                            .tag(service.serviceIdentifier)
                            .accessibilityIdentifier("dual_sim_service_\(service.serviceIdentifier)")
                        }
                    }
                }
            }
            .listStyle(.sidebar)
            .navigationTitle("Dual SIM")
            .toolbar {
                Button(action: refreshServices) {
                    Label("Refresh", systemImage: "arrow.clockwise")
                }
            }
        } detail: {
            serviceDetail
        }
        .navigationSplitViewStyle(.balanced)
        .onAppear(perform: refreshServices)
    }

    @ViewBuilder
    private var serviceDetail: some View {
        if let service = selectedService {
            Form {
                Section("Service") {
                    LabeledContent("Name", value: serviceTitle(for: service))
                    LabeledContent("Service ID", value: service.serviceIdentifier)
                    LabeledContent("Radio technology", value: service.radioAccessTechnology)
                }

                Section {
                    Text("This reports an active cellular radio service, not the complete list of SIMs installed on the device.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle(serviceTitle(for: service))
            .accessibilityIdentifier("dual_sim_service_detail")
        } else {
            VStack(spacing: 12) {
                Image(systemName: "simcard")
                    .font(.largeTitle)
                    .foregroundStyle(.secondary)
                Text("No active radio services")
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .navigationTitle("Service Details")
        }
    }

    private func serviceTitle(for service: CellularRadioService) -> String {
        guard let index = displayedServices.firstIndex(where: { $0.serviceIdentifier == service.serviceIdentifier }) else {
            return "Cellular Service"
        }
        return "SIM \(index + 1)"
    }

    private func refreshServices() {
        activeRadioServices = DualSIMManager.shared.activeRadioServices
    }
}
