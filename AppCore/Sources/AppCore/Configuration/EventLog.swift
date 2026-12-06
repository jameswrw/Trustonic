import Foundation
import Observation

public struct LogEvent: Identifiable {
    public enum RejectionReason: Equatable {
        case invalidJSON
        case missingDefaultLanguage
        case invalidConfig
        case requestFailed
    }

    public enum Event: Equatable {
        case refreshApplied(version: Int)
        case refreshIgnored(version: Int)
        case refreshRejected(reason: RejectionReason)
        case tapIgnored
        case appStoreLink
        case appStore
        case phone
        case openInstalledApp
        case openHelpURL
    }

    public let id: UUID
    public let date: Date
    public let outcome: Event

    public init(outcome: Event, date: Date = Date()) {
        self.id = UUID()
        self.date = date
        self.outcome = outcome
    }
}

/// Stores only predefined outcomes and version numbers, never config values or errors.
@MainActor
@Observable
public final class EventLog {
    public private(set) var events: [LogEvent] = []

    public init() {}

    public func record(_ outcome: LogEvent.Event) {
        events.append(LogEvent(outcome: outcome))
    }
}
