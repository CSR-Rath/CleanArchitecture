//
//  DeviceInformation.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 12/23/26.
//

import SwiftUI

enum DeviceInformation {
    static var modelName: String {
        // The Simulator provides the simulated model here
        if let id = ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"] {
            return id
        }
        var info = utsname()
        uname(&info)
        return withUnsafeBytes(of: &info.machine) { buffer in
            String(decoding: buffer.prefix { $0 != 0 }, as: UTF8.self)
        }
    }
}

let isIPhoneDuo: Bool = DeviceInformation.modelName == "iPhone19,4"
