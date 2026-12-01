import AppKit
import MetalKit
import ServiceManagement

// Keep a one-pixel HDR surface alive at 5 fps; no screen capture.
final class LightSurface: MTKView {
    var maximumScale: Double?
    private let queue: MTLCommandQueue
    private(set) var completedFrames = 0
    private(set) var failedFrames = 0
    init?(size: CGSize, gain: Double) {
        guard let gpu = MTLCreateSystemDefaultDevice(), let queue = gpu.makeCommandQueue() else { return nil }
        self.queue = queue
        super.init(frame: CGRect(origin: .zero, size: size), device: gpu)
        colorPixelFormat = .rgba16Float
        colorspace = CGColorSpace(name: CGColorSpace.extendedLinearSRGB)
        autoResizeDrawable = false
        drawableSize = CGSize(width: 1, height: 1)
        preferredFramesPerSecond = 5
        isPaused = false
        enableSetNeedsDisplay = false
        clearColor = MTLClearColorMake(gain, gain, gain, 1)
        guard let metal = layer as? CAMetalLayer else { return nil }
        metal.wantsExtendedDynamicRangeContent = true
        metal.compositingFilter = "multiply"
        metal.isOpaque = false
    }
    required init(coder: NSCoder) { fatalError("Unsupported") }
    override func draw(_ dirtyRect: NSRect) {
        if let scale = maximumScale, let screen = window?.screen {
            // Scale the available EDR ceiling, not the theoretical ceiling:
            // 80% of 16 would still be clipped at the same current limit.
            let ceiling = min(screen.maximumPotentialExtendedDynamicRangeColorComponentValue,
                              screen.maximumExtendedDynamicRangeColorComponentValue)
            let gain = max(1.01, Double(ceiling) * scale)
            clearColor = MTLClearColorMake(gain, gain, gain, 1)
        }
        guard let pass = currentRenderPassDescriptor, let drawable = currentDrawable,
              let command = queue.makeCommandBuffer(), let encoder = command.makeRenderCommandEncoder(descriptor: pass) else { return }
        encoder.endEncoding()
        command.present(drawable)
        command.addCompletedHandler { [weak self] buffer in
            let success = buffer.status == .completed
            DispatchQueue.main.async {
                if success { self?.completedFrames += 1 }
                else { self?.failedFrames += 1 }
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
    private var enabled = true
    private var maximum = false
    private var failure: String?
    private var aboutWindow: NSWindow?
    private var githubURL: URL { URL(string: Bundle.main.object(forInfoDictionaryKey: "LumaGitHubURL") as? String ?? "https://github.com/oleg-titov-ai")! }
    private var supported: [NSScreen] { NSScreen.screens.filter { $0.maximumPotentialExtendedDynamicRangeColorComponentValue > 1 } }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let others = NSRunningApplication.runningApplications(withBundleIdentifier: Bundle.main.bundleIdentifier ?? "local.olegtitov.luma")
        if others.count > 1 { NSApp.terminate(nil); return }
        NSApp.setActivationPolicy(.accessory)
        enabled = prefs.object(forKey: "enabled") as? Bool ?? true
        maximum = prefs.bool(forKey: "maximum")
        if CommandLine.arguments.contains("--maximum") {
            maximum = true; enabled = true
            prefs.set(true, forKey: "maximum"); prefs.set(true, forKey: "enabled")
        }
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        NotificationCenter.default.addObserver(self, selector: #selector(screensChanged), name: NSApplication.didChangeScreenParametersNotification, object: nil)
        NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(woke), name: NSWorkspace.didWakeNotification, object: nil)
        NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(sleeping), name: NSWorkspace.willSleepNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(languageChanged), name: NSLocale.currentLocaleDidChangeNotification, object: nil)
        apply()
        if !prefs.bool(forKey: "configuredLogin") {
            do { try SMAppService.mainApp.register(); prefs.set(true, forKey: "configuredLogin") }
            catch { showError(L.text("loginError"), error: error) }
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
                "menu": item.menu?.items.map { ["title": $0.title, "checked": $0.state == .on] } ?? [],
                "gain": overlays.compactMap { ($0.contentView as? LightSurface)?.clearColor.red },
                "visible": overlays.allSatisfy { $0.isVisible },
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
    }
    private func signature() -> String {
        supported.map { "\($0.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] ?? 0):\($0.frame)" }.joined(separator: ";")
    }
    private func clear() {
        overlays.forEach { ($0.contentView as? LightSurface)?.isPaused = true; $0.orderOut(nil); $0.close() }
        overlays.removeAll()
    }
    private func apply() {
        clear()
        failure = nil
        screenSignature = signature()
        if enabled {
            for screen in supported {
                let potential = Double(screen.maximumPotentialExtendedDynamicRangeColorComponentValue)
                let gain = maximum ? max(1.01, potential * 0.8) : min(1.6, potential)
                guard let surface = LightSurface(size: screen.frame.size, gain: gain) else {
                    failure = L.text("metal"); continue
                }
                surface.maximumScale = maximum ? 0.8 : nil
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
                surface.draw()
                overlays.append(window)
            }
        }
        updateMenu()
    }
    private func updateMenu() {
        let active = !overlays.isEmpty
        item.button?.image = NSImage(systemSymbolName: active ? "sun.max.fill" : "sun.max", accessibilityDescription: "Luma")
        item.button?.image?.isTemplate = true
        item.button?.toolTip = "Luma: " + L.text(active ? (maximum ? "maximum" : "moderate") : "off")
        let menu = NSMenu(); menu.delegate = self
        if let message = failure ?? (supported.isEmpty ? L.text("noDisplay") : nil) {
            menu.addItem(NSMenuItem(title: message, action: nil, keyEquivalent: ""))
            menu.addItem(.separator())
        }
        for (title, useMaximum) in [(L.text("moderate"), false), (L.text("maximum"), true)] {
            let mode = NSMenuItem(title: title, action: #selector(selectMode(_:)), keyEquivalent: "")
            mode.target = self; mode.representedObject = useMaximum
            mode.state = enabled && maximum == useMaximum ? .on : .off
            menu.addItem(mode)
        }
        menu.addItem(.separator())
        let off = NSMenuItem(title: L.text("off"), action: #selector(disableBrightness), keyEquivalent: "")
        off.target = self; off.state = enabled ? .off : .on
        menu.insertItem(off, at: menu.items.count - 1)
        let login = NSMenuItem(title: L.text("login"), action: #selector(toggleLogin), keyEquivalent: "")
        login.target = self; login.state = SMAppService.mainApp.status == .enabled ? .on : .off
        menu.addItem(login)
        if SMAppService.mainApp.status == .requiresApproval {
            let settings = NSMenuItem(title: L.text("approval"), action: #selector(openLoginSettings), keyEquivalent: "")
            settings.target = self; menu.addItem(settings)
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
        let about = NSMenuItem(title: "👉 " + L.text("about"), action: #selector(showAbout), keyEquivalent: "")
        about.target = self; menu.addItem(about)
        menu.addItem(.separator())
        let quit = NSMenuItem(title: L.text("quit"), action: #selector(quitApp), keyEquivalent: "q")
        quit.target = self; menu.addItem(quit)
        item.menu = menu
    }
    func menuWillOpen(_ menu: NSMenu) {
        // Refresh login state after changes made in System Settings.
        for entry in menu.items where entry.action == #selector(toggleLogin) {
            entry.state = SMAppService.mainApp.status == .enabled ? .on : .off
        }
    }
    @objc private func selectMode(_ sender: NSMenuItem) {
        guard let value = sender.representedObject as? Bool else { return }
        maximum = value; enabled = true
        prefs.set(maximum, forKey: "maximum"); prefs.set(true, forKey: "enabled")
        apply()
    }
    @objc private func disableBrightness() {
        enabled = false; prefs.set(false, forKey: "enabled"); apply()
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
    @objc private func toggleLogin() {
        do {
            if SMAppService.mainApp.status == .enabled || SMAppService.mainApp.status == .requiresApproval { try SMAppService.mainApp.unregister() }
            else { try SMAppService.mainApp.register() }
        } catch { showError(L.text("loginError"), error: error) }
        updateMenu()
    }
    @objc private func openLoginSettings() { SMAppService.openSystemSettingsLoginItems() }
    @objc private func screensChanged() { if signature() != screenSignature { apply() } }
    @objc private func sleeping() { clear() }
    @objc private func woke() { apply() }
    @objc private func quitApp() { clear(); NSApp.terminate(nil) }
    func applicationWillTerminate(_ notification: Notification) { clear() }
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
            print("\(screen.localizedName): potential EDR=\(screen.maximumPotentialExtendedDynamicRangeColorComponentValue), current EDR=\(screen.maximumExtendedDynamicRangeColorComponentValue)")
        }
    } else {
        let controller = Controller()
        app.delegate = controller
        withExtendedLifetime(controller) { app.run() }
    }
}
