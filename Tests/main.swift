import Foundation

func expect(_ condition: Bool, _ message: String) {
    guard condition else { fatalError(message) }
}
// Capability scenarios, not claims of physical testing on these machines.
for sdr in [0.0, 1.0, -1.0, Double.nan, Double.infinity] {
    expect(!DisplayPolicy.supportsBoost(potential: sdr), "SDR/invalid capability must be rejected")
    expect(DisplayPolicy.gain(maximum: true, potential: sdr, current: 16) == 1, "No fake HDR gain on SDR")
}
var checked = 0
for potential in [1.01, 1.1, 1.2, 1.5, 1.6, 2, 4, 8, 16] {
    for current in [0.0, 1, 1.1, 1.2, 1.6, 2, 5.333333, 16, Double.nan, Double.infinity] {
        let normal = DisplayPolicy.gain(maximum: false, potential: potential, current: current)
        let maximum = DisplayPolicy.gain(maximum: true, potential: potential, current: current)
        expect(normal.isFinite && maximum.isFinite, "Non-finite output")
        expect(maximum >= normal, "Maximum is dimmer than Moderate")
        expect(maximum <= potential, "Beyond reported physical capability")
        expect(normal > 1, "Eligible screen loses its EDR request")
        checked += 1
    }
}
let mixed = [1.0, 16, 1.0, 2.0].filter { DisplayPolicy.supportsBoost(potential: $0) }
expect(mixed == [16, 2], "SDR laptop must not prevent an external EDR monitor from working")
expect(abs(DisplayPolicy.gain(maximum: true, potential: 16, current: 5.333333) - 4.2666664) < 0.0001, "Comfort reduction changed")
print("PASS: SDR/invalid capabilities, mixed displays and \(checked) EDR/headroom scenarios")
