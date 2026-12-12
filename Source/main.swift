import AppKit
import MetalKit
import ServiceManagement

private let verifying = CommandLine.arguments.contains("--verify")
// Keep the one-pixel HDR surface alive between transitions.
final class LightSurface: MTKView {
    private var targetGain: Double
    private var lastFrameTime = CACurrentMediaTime()
    private var configuration = 0
    private let queue: MTLCommandQueue
    private(set) var completedFrames = 0
    private(set) var failedFrames = 0
    init?(size: CGSize, gain: Double) {
        guard let gpu = MTLCreateSystemDefaultDevice(), let queue = gpu.makeCommandQueue() else { return nil }
        self.queue = queue
        self.targetGain = gain
        super.init(frame: CGRect(origin: .zero, size: size), device: gpu)
        colorPixelFormat = .rgba16Float
        colorspace = CGColorSpace(name: CGColorSpace.extendedLinearSRGB)
        autoResizeDrawable = false
        drawableSize = CGSize(width: 1, height: 1)
        preferredFramesPerSecond = 2
        isPaused = false
        enableSetNeedsDisplay = false
        clearColor = MTLClearColorMake(gain, gain, gain, 1)
        guard let metal = layer as? CAMetalLayer else { return nil }
        metal.wantsExtendedDynamicRangeContent = true
        metal.compositingFilter = "multiply"
        metal.isOpaque = false
    }
    required init(coder: NSCoder) { fatalError("Unsupported") }
    func configure(maximum: Bool, screen: NSScreen) {
        configuration += 1
        let generation = configuration
        let potential = Double(screen.maximumPotentialExtendedDynamicRangeColorComponentValue)
        func setTarget(_ current: Double) {
            targetGain = DisplayPolicy.gain(maximum: maximum, potential: potential, current: current)
            preferredFramesPerSecond = 30
        }
        setTarget(Double(screen.maximumExtendedDynamicRangeColorComponentValue))
        // EDR may still be engaging on a cold start. Take one settled sample,
        // then keep the multiplier fixed while hardware brightness changes.
        if maximum {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
                guard let self, self.configuration == generation,
                      self.window?.isVisible == true else { return }
                self.targetGain = DisplayPolicy.gain(maximum: true, potential: potential,
                    current: Double(screen.maximumExtendedDynamicRangeColorComponentValue))
                self.preferredFramesPerSecond = 30
            }
        }
    }
    override func draw(_ dirtyRect: NSRect) {
        let now = CACurrentMediaTime()
        let elapsed = min(0.25, max(0, now - lastFrameTime))
        lastFrameTime = now
        // Only explicit mode changes/initial calibration animate. Do not read
        // current EDR here: it moves inversely to the brightness keys.
        let next = clearColor.red + (targetGain - clearColor.red) * (1 - exp(-elapsed / 0.12))
        let settled = abs(targetGain - next) < 0.002
        let gain = settled ? targetGain : next
        clearColor = MTLClearColorMake(gain, gain, gain, 1)
        let frameRate = settled ? 2 : 30
        if preferredFramesPerSecond != frameRate { preferredFramesPerSecond = frameRate }
        guard let pass = currentRenderPassDescriptor, let drawable = currentDrawable,
              let command = queue.makeCommandBuffer(), let encoder = command.makeRenderCommandEncoder(descriptor: pass) else { return }
        encoder.endEncoding()
        command.present(drawable)
        if verifying {
            command.addCompletedHandler { [weak self] buffer in
                let success = buffer.status == .completed
                DispatchQueue.main.async {
                    if success { self?.completedFrames += 1 }
                    else { self?.failedFrames += 1 }
                }
            }
        }
        command.commit()
    }
}

@MainActor
final class Controller: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private var item: NSStatusItem!
    private var overlays: [NSWindow] = []
    private var screenSignature = ""
    private let prefs = UserDefaults.standard
    private var checking = false
    private var shortcutsActive = false
    private var shortcutsFailed = false
    private lazy var shortcuts = Shortcuts { [weak self] id in
        guard let self else { return }
        if id == 0 { self.disableBrightness() }
        else if id == 1 || id == 2 { self.activateMode(id == 2) }
    }
    private var enabled = true
    private var maximum = false
    private var failure: String?
    private var aboutWindow: NSWindow?
    private var githubURL: URL { URL(string: Bundle.main.object(forInfoDictionaryKey: "LumaGitHubURL") as? String ?? "https://github.com/oleg-titov-ai")! }
    // Diagnostic SDR simulation exercises the real menu/window lifecycle without an SDR test machine.
    private func potentialEDR(_ screen: NSScreen) -> Double {
        CommandLine.arguments.contains("--simulate-sdr") ? 1 : Double(screen.maximumPotentialExtendedDynamicRangeColorComponentValue)
    }
    private var supported: [NSScreen] { NSScreen.screens.filter { DisplayPolicy.supportsBoost(potential: potentialEDR($0)) } }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let others = NSRunningApplication.runningApplications(withBundleIdentifier: Bundle.main.bundleIdentifier ?? "local.olegtitov.luma")
        if others.count > 1 { NSApp.terminate(nil); return }
        NSApp.setActivationPolicy(.accessory)
        enabled = prefs.object(forKey: "enabled") as? Bool ?? true
        maximum = prefs.bool(forKey: "maximum")
        if CommandLine.arguments.contains("--maximum") {
            maximum = true; enabled = true
            if !verifying { prefs.set(true, forKey: "maximum"); prefs.set(true, forKey: "enabled") }
        }
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        NotificationCenter.default.addObserver(self, selector: #selector(screensChanged), name: NSApplication.didChangeScreenParametersNotification, object: nil)
        NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(woke), name: NSWorkspace.didWakeNotification, object: nil)
        NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(sleeping), name: NSWorkspace.willSleepNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(languageChanged), name: NSLocale.currentLocaleDidChangeNotification, object: nil)
        apply()
        if !verifying {
            restoreLogin()
            syncShortcuts()
        }
        updateMenu()
        if CommandLine.arguments.contains("--about") { showAbout() }
        if CommandLine.arguments.contains("--show-menu") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) { self.item.button?.performClick(nil) }
        }
        if let index = CommandLine.arguments.firstIndex(of: "--verify"), CommandLine.arguments.count > index + 1 {
            verify(to: CommandLine.arguments[index + 1])
        }
    }
    private func verify(to path: String) {
        var samples: [[String: Any]] = []
        func record(_ phase: String) {
            samples.append(["phase": phase, "time": Date().timeIntervalSince1970,
                "enabled": enabled, "maximum": maximum, "windows": overlays.count,
                "language": L.resolved.rawValue,
                "menu": item.menu?.items.map { ["title": $0.title, "checked": $0.state == .on, "available": $0.isEnabled] } ?? [],
                "windowIDs": overlays.map { $0.windowNumber },
                "gain": overlays.compactMap { ($0.contentView as? LightSurface)?.clearColor.red },
                "visible": !overlays.isEmpty && overlays.allSatisfy { $0.isVisible },
                "frames": overlays.compactMap { ($0.contentView as? LightSurface)?.completedFrames }.reduce(0, +),
                "errors": overlays.compactMap { ($0.contentView as? LightSurface)?.failedFrames }.reduce(0, +),
                "edr": supported.map { $0.maximumExtendedDynamicRangeColorComponentValue }])
            if let data = try? JSONSerialization.data(withJSONObject: samples, options: [.prettyPrinted, .sortedKeys]) {
                try? data.write(to: URL(fileURLWithPath: path), options: .atomic)
            }
        }
        enabled = true; apply()
        for second in [2, 5, 10, 20, 30] {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(second)) { record("on-\(second)s") }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 31) {
            self.disableBrightness(); record("off")
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 33) {
            let mode = NSMenuItem(); mode.representedObject = self.maximum
            self.selectMode(mode)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 38) { record("on-again") }
        DispatchQueue.main.asyncAfter(deadline: .now() + 40) {
            let mode = NSMenuItem(); mode.representedObject = false; self.selectMode(mode)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 42) {
            record("moderate-same-window")
            let mode = NSMenuItem(); mode.representedObject = true; self.selectMode(mode)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 45) { record("maximum-same-window"); NSApp.terminate(nil) }
    }
    private func signature() -> String {
        NSScreen.screens.map { "\($0.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] ?? 0):\($0.frame):\(potentialEDR($0))" }.joined(separator: ";")
    }
    private func clear() {
        overlays.forEach { ($0.contentView as? LightSurface)?.isPaused = true; $0.orderOut(nil); $0.close() }
        overlays.removeAll()
    }
    private func apply() {
        let nextSignature = signature()
        if enabled && nextSignature == screenSignature && !overlays.isEmpty
            && overlays.count == supported.count {
            for (window, screen) in zip(overlays, supported) {
                (window.contentView as? LightSurface)?.configure(maximum: maximum, screen: screen)
            }
            updateMenu()
            return
        }
        clear()
        failure = nil
        screenSignature = nextSignature
        if enabled {
            for screen in supported {
                let potential = potentialEDR(screen)
                let gain = DisplayPolicy.gain(maximum: maximum, potential: potential,
                    current: Double(screen.maximumExtendedDynamicRangeColorComponentValue))
                guard let surface = LightSurface(size: screen.frame.size, gain: gain) else {
                    failure = L.text("metal"); continue
                }
                let window = NSWindow(contentRect: screen.frame, styleMask: [.borderless, .fullSizeContentView], backing: .buffered, defer: false)
                window.isReleasedWhenClosed = false
                window.isOpaque = false
                window.backgroundColor = .clear
                window.hasShadow = false
                window.ignoresMouseEvents = true
                window.hidesOnDeactivate = false
                window.animationBehavior = .none
                window.level = NSWindow.Level(rawValue: Int(CGShieldingWindowLevel()))
                window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenAuxiliary]
                surface.autoresizingMask = [.width, .height]
                window.contentView = surface
                window.setFrame(screen.frame, display: true)
                window.orderFrontRegardless()
                surface.configure(maximum: maximum, screen: screen)
                surface.draw()
                overlays.append(window)
            }
        }
        updateMenu()
    }
    private func updateMenu() {
        let active = !overlays.isEmpty
        let canBoost = !supported.isEmpty && MTLCreateSystemDefaultDevice() != nil
        item.button?.image = NSImage(systemSymbolName: active ? "sun.max.fill" : "sun.max", accessibilityDescription: "Luma")
        item.button?.image?.isTemplate = true
        item.button?.toolTip = "Luma: " + L.text(active ? (maximum ? "maximum" : "moderate") : "off")
        let menu = NSMenu(); menu.delegate = self; menu.autoenablesItems = false
        if let message = failure ?? (supported.isEmpty ? L.text("noDisplay") : nil) {
            let notice = NSMenuItem(title: message, action: nil, keyEquivalent: "")
            notice.isEnabled = false; menu.addItem(notice)
            menu.addItem(.separator())
        }
        for (title, useMaximum) in [(L.text("moderate"), false), (L.text("maximum"), true)] {
            let mode = NSMenuItem(title: title, action: #selector(selectMode(_:)), keyEquivalent: "")
            mode.target = self; mode.representedObject = useMaximum
            mode.state = active && maximum == useMaximum ? .on : .off
            mode.isEnabled = canBoost
            if shortcutsActive { mode.title += useMaximum ? "    ⌃⌥⌘2" : "    ⌃⌥⌘1" }
            menu.addItem(mode)
        }
        menu.addItem(.separator())
        let off = NSMenuItem(title: L.text("off"), action: #selector(disableBrightness), keyEquivalent: "")
        if shortcutsActive { off.title += "    ⌃⌥⌘0" }
        off.target = self; off.state = active ? .off : .on
        menu.insertItem(off, at: menu.items.count - 1)
        let login = NSMenuItem(title: L.text("login"), action: #selector(toggleLogin), keyEquivalent: "")
        login.target = self
        menu.addItem(login)
        let settings = NSMenuItem(title: L.text("approval"), action: #selector(openLoginSettings), keyEquivalent: "")
        settings.target = self
        menu.addItem(settings)
        refreshLogin(menu)
        let hot = NSMenuItem(title: L.text("shortcuts"), action: #selector(toggleShortcuts), keyEquivalent: "")
        hot.target = self
        hot.state = shortcutsActive ? .on : .off
        hot.isEnabled = canBoost
        menu.addItem(hot)
        if shortcutsFailed {
            let notice = NSMenuItem(title: L.text("keyError"), action: nil, keyEquivalent: "")
            notice.isEnabled = false
            menu.addItem(notice)
        }
        menu.addItem(.separator())
        let languageMenu = NSMenu()
        for language in AppLanguage.allCases {
            let option = NSMenuItem(title: language.name, action: #selector(selectLanguage(_:)), keyEquivalent: "")
            option.target = self; option.representedObject = language.rawValue
            option.state = L.selection == language ? .on : .off
            languageMenu.addItem(option)
        }
        let languageItem = NSMenuItem(title: L.text("language"), action: nil, keyEquivalent: "")
        languageItem.submenu = languageMenu; menu.addItem(languageItem)
        menu.addItem(.separator())
        let compatibility = NSMenuItem(title: L.text("compatibility"), action: #selector(showCompatibility), keyEquivalent: "")
        compatibility.target = self; menu.addItem(compatibility)
        let update = NSMenuItem(title: L.text(checking ? "checking" : "updates"), action: #selector(checkUpdates), keyEquivalent: "")
        update.target = self
        update.isEnabled = !checking
        menu.addItem(update)
        let about = NSMenuItem(title: "👉 " + L.text("about"), action: #selector(showAbout), keyEquivalent: "")
        about.target = self; menu.addItem(about)
        menu.addItem(.separator())
        let quit = NSMenuItem(title: L.text("quit"), action: #selector(quitApp), keyEquivalent: "q")
        quit.target = self; menu.addItem(quit)
        item.menu = menu
    }
    func menuWillOpen(_ menu: NSMenu) { refreshLogin(menu) }

    private func refreshLogin(_ menu: NSMenu) {
        let status = SMAppService.mainApp.status
        for entry in menu.items {
            if entry.action == #selector(toggleLogin) {
                entry.state = status == .enabled ? .on : (status == .requiresApproval ? .mixed : .off)
            } else if entry.action == #selector(openLoginSettings) {
                entry.isHidden = status != .requiresApproval
            }
        }
    }

    private func syncShortcuts() {
        let wanted = prefs.object(forKey: "shortcuts") as? Bool ?? true
        if wanted && !supported.isEmpty && MTLCreateSystemDefaultDevice() != nil {
            if !shortcutsActive { shortcutsActive = shortcuts.start() }
            shortcutsFailed = !shortcutsActive
        } else {
            shortcuts.stop()
            shortcutsActive = false
            shortcutsFailed = false
        }
    }

    @objc private func toggleShortcuts() {
        prefs.set(!shortcutsActive, forKey: "shortcuts")
        syncShortcuts()
        updateMenu()
    }

    @objc private func checkUpdates() {
        guard !checking else { return }
        checking = true
        updateMenu()
        Task { @MainActor in
            let alert = NSAlert()
            var newer = false
            do {
                let release = try await Release.latest()
                let installed = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
                newer = try release.newer(than: installed)
                alert.messageText = L.text(newer ? "available" : "current")
                alert.informativeText = newer ? "Luma " + installed + " → " + release.tag_name : "Luma " + installed
            } catch {
                alert.messageText = L.text("updateError")
                alert.informativeText = error.localizedDescription
            }
            checking = false
            updateMenu()
            if newer { alert.addButton(withTitle: L.text("release")) }
            alert.addButton(withTitle: L.text("close"))
            NSApp.activate(ignoringOtherApps: true)
            if alert.runModal() == .alertFirstButtonReturn && newer {
                NSWorkspace.shared.open(URL(string: "https://github.com/oleg-titov-ai/Luma/releases/latest")!)
            }
        }
    }

    @objc private func selectMode(_ sender: NSMenuItem) {
        if let value = sender.representedObject as? Bool { activateMode(value) }
    }
    private func activateMode(_ value: Bool) {
        guard !supported.isEmpty, MTLCreateSystemDefaultDevice() != nil else { return }
        maximum = value; enabled = true
        if !verifying { prefs.set(maximum, forKey: "maximum"); prefs.set(true, forKey: "enabled") }
        apply()
    }
    @objc private func showCompatibility() {
        let report = NSScreen.screens.map { screen in
            let potential = potentialEDR(screen)
            let state = DisplayPolicy.supportsBoost(potential: potential) ? L.text("boostSupported") : L.text("boostUnavailable")
            return "\(screen.localizedName): \(state)\nEDR: \(String(format: "%.2f", potential))"
        }.joined(separator: "\n\n")
        let alert = NSAlert()
        alert.messageText = L.text("compatibility")
        alert.informativeText = report + "\n\n" + L.text("compatibilityHelp")
        NSApp.activate(ignoringOtherApps: true)
        alert.runModal()
    }
    @objc private func disableBrightness() {
        enabled = false
        if !verifying { prefs.set(false, forKey: "enabled") }
        apply()
    }
    @objc private func selectLanguage(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String, AppLanguage(rawValue: raw) != nil else { return }
        prefs.set(raw, forKey: "language"); languageChanged()
    }
    @objc private func languageChanged() {
        let visible = aboutWindow?.isVisible == true
        aboutWindow?.close(); aboutWindow = nil
        updateMenu()
        if visible { showAbout() }
    }
    private let donationAddress = "TXY5EkZb6KJMwwAPo1B7CxbcmP6mvu6KFf"
    @objc private func copyDonationAddress(_ sender: NSButton) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(donationAddress, forType: .string)
        sender.title = L.text("copied")
    }
    @objc private func showAbout() {
        if let window = aboutWindow {
            window.makeKeyAndOrderFront(nil); NSApp.activate(ignoringOtherApps: true); return
        }
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 410, height: 550),
                              styleMask: [.titled, .closable], backing: .buffered, defer: false)
        window.title = L.text("aboutTitle")
        window.isReleasedWhenClosed = false
        let stack = NSStackView()
        stack.orientation = .vertical; stack.alignment = .centerX; stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        let image = NSImageView(image: NSImage(systemSymbolName: "sun.max.fill", accessibilityDescription: nil)!)
        image.symbolConfiguration = NSImage.SymbolConfiguration(pointSize: 30, weight: .regular)
        image.contentTintColor = .systemTeal; stack.addArrangedSubview(image)
        let title = NSTextField(labelWithString: "Luma")
        title.font = .systemFont(ofSize: 25, weight: .semibold); stack.addArrangedSubview(title)
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—"
        let versionLabel = NSTextField(labelWithString: L.text("version") + " " + version)
        versionLabel.textColor = .secondaryLabelColor; stack.addArrangedSubview(versionLabel)
        let subtitle = NSTextField(labelWithString: L.text("subtitle"))
        subtitle.font = .systemFont(ofSize: 13); stack.addArrangedSubview(subtitle)
        let github = NSButton(title: L.text("author"), target: self, action: #selector(openGitHub))
        github.bezelStyle = .rounded; stack.addArrangedSubview(github)
        let donation = NSTextField(wrappingLabelWithString: L.text("donate"))
        donation.alignment = .center; donation.font = .systemFont(ofSize: 13)
        stack.addArrangedSubview(donation)
        let network = NSTextField(labelWithString: L.text("network"))
        network.font = .systemFont(ofSize: 12, weight: .semibold); stack.addArrangedSubview(network)
        if let qrURL = Bundle.main.url(forResource: "donate-tron", withExtension: "png"), let qr = NSImage(contentsOf: qrURL) {
            let qrView = NSImageView(image: qr)
            qrView.imageScaling = .scaleProportionallyUpOrDown
            qrView.setAccessibilityLabel(L.text("network"))
            qrView.widthAnchor.constraint(equalToConstant: 144).isActive = true
            qrView.heightAnchor.constraint(equalToConstant: 144).isActive = true
            stack.addArrangedSubview(qrView)
        }
        let address = NSTextField(labelWithString: donationAddress)
        address.font = .monospacedSystemFont(ofSize: 11, weight: .regular)
        address.isSelectable = true; stack.addArrangedSubview(address)
        let copy = NSButton(title: L.text("copy"), target: self, action: #selector(copyDonationAddress(_:)))
        copy.bezelStyle = .rounded; stack.addArrangedSubview(copy)
        let credit = NSTextField(labelWithString: L.text("credit"))
        credit.font = .systemFont(ofSize: 10); credit.textColor = .secondaryLabelColor
        stack.addArrangedSubview(credit)
        window.contentView!.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: window.contentView!.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: window.contentView!.centerYAnchor),
            stack.widthAnchor.constraint(equalToConstant: 370)
        ])
        aboutWindow = window
        window.center(); window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
    @objc private func openGitHub() { NSWorkspace.shared.open(githubURL) }
    private func restoreLogin() {
        let state: LoginState
        switch SMAppService.mainApp.status {
        case .enabled: state = .active
        case .requiresApproval: state = .approval
        case .notFound: state = .missing
        case .notRegistered: state = .unregistered
        @unknown default: state = .unknown
        }
        let wanted = prefs.object(forKey: "loginWanted") as? Bool
        if state == .active {
            prefs.set(true, forKey: "loginWanted")
        } else if state.shouldRegister(wanted: wanted, legacyConfigured: prefs.bool(forKey: "configuredLogin")) {
            setLogin(true)
        }
    }

    private func setLogin(_ enabled: Bool) {
        do {
            if enabled { try SMAppService.mainApp.register() }
            else { try SMAppService.mainApp.unregister() }
            prefs.set(enabled, forKey: "loginWanted")
        } catch { showError(L.text("loginError"), error: error) }
    }

    @objc private func toggleLogin() {
        let status = SMAppService.mainApp.status
        setLogin(status != .enabled && status != .requiresApproval)
        updateMenu()
    }
    @objc private func openLoginSettings() { SMAppService.openSystemSettingsLoginItems() }
    @objc private func screensChanged() { if signature() != screenSignature { if !verifying { syncShortcuts() }; apply() } }
    @objc private func sleeping() { clear() }
    @objc private func woke() { apply() }
    @objc private func quitApp() { clear(); NSApp.terminate(nil) }
    func applicationWillTerminate(_ notification: Notification) { shortcuts.stop(); clear() }
    private func showError(_ title: String, error: Error) {
        let alert = NSAlert(); alert.messageText = title; alert.informativeText = error.localizedDescription
        alert.runModal()
    }
}

MainActor.assumeIsolated {
    let app = NSApplication.shared
    if CommandLine.arguments.contains("--check") {
        print("Metal: \(MTLCreateSystemDefaultDevice() != nil)")
        print("Login item status: \(SMAppService.mainApp.status.rawValue) (1 = enabled)")
        for screen in NSScreen.screens {
            print("\(screen.localizedName): potential EDR=\(screen.maximumPotentialExtendedDynamicRangeColorComponentValue), current EDR=\(screen.maximumExtendedDynamicRangeColorComponentValue), boost supported=\(DisplayPolicy.supportsBoost(potential: Double(screen.maximumPotentialExtendedDynamicRangeColorComponentValue)))")
        }
    } else {
        let controller = Controller()
        app.delegate = controller
        withExtendedLifetime(controller) { app.run() }
    }
}
