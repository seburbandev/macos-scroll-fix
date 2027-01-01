import AppKit
import ServiceManagement

final class App: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let defaults = UserDefaults.standard
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private var tap: CFMachPort?
    private var permissionTimer: Timer?

    private var enabled: Bool {
        get { defaults.object(forKey: "enabled") as? Bool ?? true }
        set { defaults.set(newValue, forKey: "enabled") }
    }
    private var naturalScrolling: Bool {
        defaults.object(forKey: "com.apple.swipescrolldirection") as? Bool ?? true
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem.button?.image = NSImage(systemSymbolName: "computermouse", accessibilityDescription: "ScrollFix")
        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu
        _ = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
        startTap()
    }

    // MARK: Event tap

    private func startTap() {
        if tap == nil, AXIsProcessTrusted() {
            tap = CGEvent.tapCreate(
                tap: .cgSessionEventTap, place: .tailAppendEventTap, options: .defaultTap,
                eventsOfInterest: 1 << CGEventType.scrollWheel.rawValue,
                callback: { _, type, event, info in
                    Unmanaged<App>.fromOpaque(info!).takeUnretainedValue().handle(type, event)
                    return Unmanaged.passUnretained(event)
                },
                userInfo: Unmanaged.passUnretained(self).toOpaque())
            if let tap {
                CFRunLoopAddSource(CFRunLoopGetMain(), CFMachPortCreateRunLoopSource(nil, tap, 0), .commonModes)
            }
        }
        permissionTimer?.invalidate()
        permissionTimer = nil
        if tap == nil {  // Keep checking until Accessibility access is granted.
            permissionTimer = .scheduledTimer(withTimeInterval: 2, repeats: false) { [weak self] _ in self?.startTap() }
        }
    }

    private func handle(_ type: CGEventType, _ event: CGEvent) {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            guard let tap else { return }
            if AXIsProcessTrusted() {
                CGEvent.tapEnable(tap: tap, enable: true)
            } else {
                CFMachPortInvalidate(tap)
                self.tap = nil
                startTap()
            }
        } else if type == .scrollWheel, enabled, naturalScrolling, isMouseWheel(event) {
            reverse(event)
        }
    }

    // MARK: Menu

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        if tap == nil {
            add("Grant Accessibility Access…", #selector(openAccessibility), to: menu)
            menu.addItem(.separator())
        } else if !naturalScrolling {
            menu.addItem(withTitle: "Turn on Natural Scrolling in System Settings", action: nil, keyEquivalent: "")
            menu.addItem(.separator())
        }
        add("Reverse Mouse Scrolling", #selector(toggleEnabled), to: menu, on: enabled)
        add("Start at Login", #selector(toggleLogin), to: menu, on: SMAppService.mainApp.status == .enabled)
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit ScrollFix", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
    }

    private func add(_ title: String, _ action: Selector, to menu: NSMenu, on: Bool = false) {
        let item = menu.addItem(withTitle: title, action: action, keyEquivalent: "")
        item.target = self
        item.state = on ? .on : .off
    }

    @objc private func toggleEnabled() { enabled.toggle() }

    @objc private func toggleLogin() {
        do {
            if SMAppService.mainApp.status == .enabled {
                try SMAppService.mainApp.unregister()
            } else {
                try SMAppService.mainApp.register()
            }
        } catch {
            NSApp.activate(ignoringOtherApps: true)
            NSAlert(error: error).runModal()
        }
    }

    @objc private func openAccessibility() {
        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
    }
}

let app = NSApplication.shared
let delegate = App()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
