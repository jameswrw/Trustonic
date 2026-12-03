//
//  DemoConfig.swift
//  Trustonic
//
//  Created by James Weatherley on 02/12/2026.
//

enum DemoConfig: String, CaseIterable, Identifiable {
    case partnerApp = "Partner app"
    case partnerAppWithoutStoreID = "Partner app, no App Store ID"
    case partnerAppInvalidStoreID = "Partner app, invalid App Store ID"
    case helpPage = "Help page"
    case callSupport = "Call support"
    case noAction = "No action"
    case featureOff = "Feature off"
    case missingTranslation = "Missing translation"
    case invalidConfig = "Invalid config"

    var id: Self { self }
}
