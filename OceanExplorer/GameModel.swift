import Foundation
import SwiftUI

enum DivePhase {
    case station
    case diving
    case debrief
}

enum Equipment: String, CaseIterable, Identifiable {
    case oxygen
    case sonar
    case hull

    var id: String { rawValue }

    var title: String {
        switch self {
        case .oxygen: "Oxygen reserve"
        case .sonar: "Sonar array"
        case .hull: "Pressure hull"
        }
    }

    var subtitle: String {
        switch self {
        case .oxygen: "More air for longer expeditions"
        case .sonar: "Better returns from every scan"
        case .hull: "Unlock deeper water"
        }
    }

    var symbol: String {
        switch self {
        case .oxygen: "wind"
        case .sonar: "dot.radiowaves.left.and.right"
        case .hull: "shield.lefthalf.filled"
        }
    }
}

@MainActor
final class GameModel: ObservableObject {
    @Published var phase: DivePhase = .station
    @Published var depth = 0
    @Published var oxygen = 100
    @Published var credits = 0
    @Published var deepest = 0
    @Published var dives = 0
    @Published var finds = 0
    @Published var scannedIDs: Set<String> = []
    @Published var availableDiscovery: Discovery?
    @Published var lastDiscovery: Discovery?
    @Published var message = ""
    @Published var seconds = 0

    @Published private(set) var oxygenLevel: Int
    @Published private(set) var sonarLevel: Int
    @Published private(set) var hullLevel: Int

    private let defaults = UserDefaults.standard

    init() {
        oxygenLevel = defaults.integer(forKey: "upgrade.oxygen")
        sonarLevel = defaults.integer(forKey: "upgrade.sonar")
        hullLevel = defaults.integer(forKey: "upgrade.hull")
        credits = defaults.integer(forKey: "credits")
        deepest = defaults.integer(forKey: "deepest")
        dives = defaults.integer(forKey: "dives")
        finds = defaults.integer(forKey: "finds")
        scannedIDs = Set(defaults.stringArray(forKey: "scanned") ?? [])
    }

    var oxygenCapacity: Int { 100 + oxygenLevel * 25 }
    var pressureLimit: Int { 500 + hullLevel * 500 }
    var depthLabel: String { depth.formatted(.number.grouping(.never)) }
    var pressureLabel: String { pressureLimit.formatted(.number.grouping(.never)) }

    func level(for equipment: Equipment) -> Int {
        switch equipment {
        case .oxygen: oxygenLevel
        case .sonar: sonarLevel
        case .hull: hullLevel
        }
    }

    func cost(for equipment: Equipment) -> Int {
        let level = level(for: equipment)
        switch equipment {
        case .oxygen: return 18 + level * 14
        case .sonar: return 22 + level * 18
        case .hull: return 28 + level * 22
        }
    }

    func purchase(_ equipment: Equipment) {
        guard level(for: equipment) < 3, credits >= cost(for: equipment) else { return }
        credits -= cost(for: equipment)
        switch equipment {
        case .oxygen: oxygenLevel += 1
        case .sonar: sonarLevel += 1
        case .hull: hullLevel += 1
        }
        defaults.set(credits, forKey: "credits")
        defaults.set(oxygenLevel, forKey: "upgrade.oxygen")
        defaults.set(sonarLevel, forKey: "upgrade.sonar")
        defaults.set(hullLevel, forKey: "upgrade.hull")
    }

    func startDive() {
        guard phase == .station else { return }
        phase = .diving
        depth = 0
        oxygen = oxygenCapacity
        availableDiscovery = nil
        lastDiscovery = nil
        message = ""
        seconds = 0
        dives += 1
        defaults.set(dives, forKey: "dives")
    }

    func descend() {
        guard phase == .diving, oxygen > 2 else { return }
        let previousDepth = depth
        availableDiscovery = nil
        depth = min(depth + 25, pressureLimit)
        oxygen = max(0, oxygen - 2)
        deepest = max(deepest, depth)
        defaults.set(deepest, forKey: "deepest")

        if let discovery = Discovery.catalog.first(where: {
            $0.depth > previousDepth && $0.depth <= depth && !scannedIDs.contains($0.id)
        }) {
            availableDiscovery = discovery
            message = "SONAR CONTACT — HOLD POSITION"
        } else if depth >= pressureLimit {
            message = "PRESSURE LIMIT — HULL UPGRADE REQUIRED"
        } else {
            message = "DESCENDING"
        }
        if oxygen == 0 { finishDive(reason: "OXYGEN DEPLETED") }
    }

    func scan() {
        guard phase == .diving, let discovery = availableDiscovery, oxygen > 3 else { return }
        oxygen -= 3
        credits += discovery.reward + sonarLevel * 5
        finds += 1
        scannedIDs.insert(discovery.id)
        lastDiscovery = discovery
        availableDiscovery = nil
        message = "SPECIMEN LOGGED"
        defaults.set(credits, forKey: "credits")
        defaults.set(finds, forKey: "finds")
        defaults.set(Array(scannedIDs), forKey: "scanned")
        if oxygen == 0 { finishDive(reason: "OXYGEN DEPLETED") }
    }

    func tick() {
        guard phase == .diving else { return }
        seconds += 1
        if seconds.isMultiple(of: 5) {
            oxygen = max(0, oxygen - 1)
            if oxygen == 0 { finishDive(reason: "OXYGEN DEPLETED") }
        }
    }

    func surface() {
        guard phase == .diving else { return }
        finishDive(reason: "SAFE RETURN")
    }

    func returnToStation() {
        guard phase == .debrief else { return }
        phase = .station
    }

    private func finishDive(reason: String) {
        message = reason
        phase = .debrief
        defaults.set(credits, forKey: "credits")
        defaults.set(deepest, forKey: "deepest")
    }
}
