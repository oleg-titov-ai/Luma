import Foundation

/// Capability-based policy, independent of model names or CPU architecture.
enum DisplayPolicy {
    static func supportsBoost(potential: Double) -> Bool {
        potential.isFinite && potential > 1
    }
    static func gain(maximum: Bool, potential: Double, current: Double) -> Double {
        guard supportsBoost(potential: potential) else { return 1 }
        let moderate = min(1.6, potential)
        guard maximum else { return moderate }
        let available = current.isFinite ? min(potential, max(1, current)) : 1
        // Keep the requested 20% reduction, but never make Maximum dimmer
        // than Moderate on a screen with limited or temporarily low headroom.
        return min(potential, max(moderate, available * 0.8))
    }
}
