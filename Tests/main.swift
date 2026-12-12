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
expect(abs(DisplayPolicy.gain(maximum: true, potential: 16, current: 5.333333) - 5.11999968) < 0.0001, "Maximum calibration changed")
expect(abs(DisplayPolicy.gain(maximum: true, potential: 16, current: 4) - 3.84) < 0.0001, "Maximum at typical headroom")
expect(DisplayPolicy.gain(maximum: false, potential: 16, current: 4) == 1.6, "Moderate must stay unchanged")
print("PASS: SDR/invalid capabilities, mixed displays and \(checked) EDR/headroom scenarios")

for state in [LoginState.active, .approval, .unknown] {
    expect(!state.shouldRegister(wanted: true, legacyConfigured: true), "Do not override system status")
}
for state in [LoginState.missing, .unregistered] {
    expect(!state.shouldRegister(wanted: false, legacyConfigured: true), "Respect explicit opt-out")
    expect(state.shouldRegister(wanted: true, legacyConfigured: true), "Recover lost registration")
    expect(state.shouldRegister(wanted: nil, legacyConfigured: false), "First launch")
}
expect(LoginState.missing.shouldRegister(wanted: nil, legacyConfigured: true), "Recover missing legacy service")
expect(!LoginState.unregistered.shouldRegister(wanted: nil, legacyConfigured: true), "Preserve legacy opt-out")

func release(_ tag: String, zip: Bool = true) -> Release {
    Release(tag_name: tag, draft: false, prerelease: false,
            assets: zip ? [.init(name: "Luma.zip", state: "uploaded")] : [])
}
expect(try release("v1.10.0").newer(than: "1.7.0"), "Compare numbers, not strings")
expect(try !release("v1.7.0").newer(than: "1.7.0"), "Current version")
expect(try !release("v1.6.1").newer(than: "1.7.0"), "No downgrade")
for invalid in [release("1.2"), release("v1.8.0-beta"), release("2.0.0", zip: false), release("v1..2")] {
    expect((try? invalid.newer(than: "1.7.0")) == nil, "Reject invalid versions or missing ZIP")
}
print("PASS: login migration, recovery, opt-out and update version checks")
