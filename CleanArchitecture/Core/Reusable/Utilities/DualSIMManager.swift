//
//  DualSIMManager.swift
//  CleanArchitecture
//

import CoreTelephony
import Foundation

struct CellularRadioService: Equatable {
    let serviceIdentifier: String
    let radioAccessTechnology: String
}

@MainActor
final class DualSIMManager {
    static let shared = DualSIMManager()

    private let networkInfo = CTTelephonyNetworkInfo()

    private init() {}

    var activeRadioServices: [CellularRadioService] {
        guard let technologies = networkInfo.serviceCurrentRadioAccessTechnology else {
            return []
        }

        return technologies
            .sorted { $0.key < $1.key }
            .map { identifier, technology in
                CellularRadioService(
                    serviceIdentifier: identifier,
                    radioAccessTechnology: technology
                )
            }
    }
}
