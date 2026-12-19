//
//  DualSIMManager.swift
//  CleanArchitecture
//

import CoreTelephony
import Foundation

struct CellularSubscription: Equatable {
    let serviceIdentifier: String
    let carrierName: String?
    let mobileCountryCode: String?
    let mobileNetworkCode: String?
    let isoCountryCode: String?
    let allowsVOIP: Bool
}

@MainActor
final class DualSIMManager {
    static let shared = DualSIMManager()

    private let networkInfo = CTTelephonyNetworkInfo()
    private var observers: [UUID: ([CellularSubscription]) -> Void] = [:]
    private var observerNotifier: (([String: CTCarrier]) -> Void)?

    private init() {}

    var subscriptions: [CellularSubscription] {
        guard let providers = networkInfo.serviceSubscriberCellularProviders else {
            return []
        }

        return providers
            .sorted { $0.key < $1.key }
            .map { identifier, carrier in
                CellularSubscription(
                    serviceIdentifier: identifier,
                    carrierName: carrier.carrierName,
                    mobileCountryCode: carrier.mobileCountryCode,
                    mobileNetworkCode: carrier.mobileNetworkCode,
                    isoCountryCode: carrier.isoCountryCode,
                    allowsVOIP: carrier.allowsVOIP
                )
            }
    }

    var isDualSIM: Bool {
        subscriptions.count > 1
    }

    func observeSubscriptions(_ handler: @escaping ([CellularSubscription]) -> Void) -> UUID {
        let token = UUID()
        observers[token] = handler

        if observerNotifier == nil {
            observerNotifier = { [weak self] _ in
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    self.notifyObservers()
                }
            }
            networkInfo.serviceSubscriberCellularProvidersDidUpdateNotifier = observerNotifier
        }

        handler(subscriptions)
        return token
    }

    func stopObserving(_ token: UUID) {
        observers.removeValue(forKey: token)
        if observers.isEmpty {
            stopAllObserving()
        }
    }

    func stopAllObserving() {
        observers.removeAll()
        observerNotifier = nil
        networkInfo.serviceSubscriberCellularProvidersDidUpdateNotifier = nil
    }

    private func notifyObservers() {
        let currentSubscriptions = subscriptions
        for handler in Array(observers.values) {
            handler(currentSubscriptions)
        }
    }
}
