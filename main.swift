import AppKit
import SwiftUI

final class App: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let defaults = UserDefaults.standard
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private var tap: CFMachPort?
    private var permissionTimer: Timer?
    private lazy var settingsWindow = makeWindow("ScrollFix Settings", SettingsView())
    private lazy var aboutWindow = makeWindow("About ScrollFix", AboutView())

    func applicationDidFinishLaunching(_ notification: Notification) {
        defaults.register(defaults: Key.defaultValues)
        statusItem.button?.image = NSImage(systemSymbolName: "computermouse", accessibilityDescription: "ScrollFix")
        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu
        NSApp.mainMenu = makeMainMenu()
        NotificationCenter.default.addObserver(
            self, selector: #selector(updateIconVisibility), name: UserDefaults.didChangeNotification, object: nil)
        updateIconVisibility()

        _ = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
        startTap()

        // With no icon, opening the app by hand is the only way in.
        if !defaults.bool(forKey: Key.showMenuBarIcon), !launchedAtLogin { showSettings() }
    }

    func applicationShouldHandleReopen(_ app: NSApplication, hasVisibleWindows: Bool) -> Bool {
        showSettings()
        return false
    }

    private var launchedAtLogin: Bool {
        let event = NSAppleEventManager.shared().currentAppleEvent
        return event?.paramDescriptor(forKeyword: AEKeyword(keyAEPropData))?.enumCodeValue
            == OSType(keyAELaunchedAsLogInItem)
    }

    @objc private func updateIconVisibility() {
        let visible = defaults.bool(forKey: Key.showMenuBarIcon)
        DispatchQueue.main.async { [statusItem] in
            if statusItem.isVisible != visible { statusItem.isVisible = visible }
        }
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
        } else if type == .scrollWheel {
            applySettings(defaults, to: event)
        }
    }

    // MARK: Windows

    private func makeWindow(_ title: String, _ view: some View) -> NSWindow {
        let window = NSWindow(contentViewController: NSHostingController(rootView: view))
        window.title = title
        window.styleMask = [.titled, .closable]
        window.isReleasedWhenClosed = false
        window.center()
        return window
    }

    private func show(_ window: NSWindow) {
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    @objc private func showSettings() { show(settingsWindow) }
    @objc private func showAbout() { show(aboutWindow) }

    // MARK: Menus

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        if tap == nil {
            add("Grant Accessibility Access…", #selector(openAccessibility), to: menu)
            menu.addItem(.separator())
        }
        add("Enable ScrollFix", #selector(toggleEnabled), to: menu).state = defaults.bool(forKey: Key.enabled) ? .on : .off
        menu.addItem(.separator())
        addAppItems(to: menu)
    }

    /// Never visible in a menu bar app, but makes ⌘W, ⌘, and ⌘Q work in its windows.
    private func makeMainMenu() -> NSMenu {
        let submenu = NSMenu(title: "ScrollFix")
        submenu.addItem(withTitle: "Close Window", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        addAppItems(to: submenu)
        let menu = NSMenu()
        menu.addItem(withTitle: "ScrollFix", action: nil, keyEquivalent: "").submenu = submenu
        return menu
    }

    private func addAppItems(to menu: NSMenu) {
        add("Settings…", #selector(showSettings), to: menu, key: ",")
        add("About ScrollFix", #selector(showAbout), to: menu)
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit ScrollFix", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
    }

    @discardableResult
    private func add(_ title: String, _ action: Selector, to menu: NSMenu, key: String = "") -> NSMenuItem {
        let item = menu.addItem(withTitle: title, action: action, keyEquivalent: key)
        item.target = self
        return item
    }

    @objc private func toggleEnabled() {
        defaults.set(!defaults.bool(forKey: Key.enabled), forKey: Key.enabled)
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
