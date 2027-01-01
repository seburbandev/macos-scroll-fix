import ServiceManagement
import SwiftUI

struct SettingsView: View {
    @AppStorage(Key.enabled) private var enabled = true
    @AppStorage(Key.mouseVertical) private var mouseVertical = true
    @AppStorage(Key.mouseHorizontal) private var mouseHorizontal = true
    @AppStorage(Key.trackpadVertical) private var trackpadVertical = false
    @AppStorage(Key.trackpadHorizontal) private var trackpadHorizontal = false
    @AppStorage(Key.stepSize) private var stepSize = 1.0
    @AppStorage(Key.showMenuBarIcon) private var showMenuBarIcon = true
    @State private var startAtLogin = SMAppService.mainApp.status == .enabled
    @State private var loginError: String?

    var body: some View {
        Form {
            Section {
                Toggle(isOn: $enabled) { Text("Enable ScrollFix").bold() }
            }
            Section("Reverse scrolling") {
                row("") {
                    Text("Vertical").frame(width: 80)
                    Text("Horizontal").frame(width: 80)
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
                row("Mouse") {
                    checkbox("Reverse mouse vertically", $mouseVertical)
                    checkbox("Reverse mouse horizontally", $mouseHorizontal)
                }
                row("Trackpad") {
                    checkbox("Reverse trackpad vertically", $trackpadVertical)
                    checkbox("Reverse trackpad horizontally", $trackpadHorizontal)
                }
            }
            .disabled(!enabled)
            Section("Mouse wheel") {
                HStack {
                    label("Step size", "How far each notch of the wheel scrolls")
                    Spacer()
                    VStack(spacing: 2) {
                        Slider(value: $stepSize, in: 1...5) { Text("Step size") }.labelsHidden()
                        HStack {
                            Text("Default")
                            Spacer()
                            Text("Large")
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)
                    }
                    .frame(width: 190)
                }
            }
            .disabled(!enabled)
            Section("App") {
                Toggle("Start at login", isOn: Binding(get: { startAtLogin }, set: setStartAtLogin))
                Toggle(isOn: $showMenuBarIcon) {
                    label("Show icon in menu bar", "If hidden, open ScrollFix again to get back to Settings")
                }
            }
        }
        .formStyle(.grouped)
        .scrollDisabled(true)
        .frame(width: 480)
        .fixedSize()
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            startAtLogin = SMAppService.mainApp.status == .enabled
        }
        .alert("Couldn't change Start at login", isPresented: .constant(loginError != nil)) {
            Button("OK") { loginError = nil }
        } message: {
            Text(loginError ?? "")
        }
    }

    private func row(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        HStack(spacing: 8) {
            Text(title)
            Spacer()
            content()
        }
    }

    private func checkbox(_ name: String, _ value: Binding<Bool>) -> some View {
        Toggle(name, isOn: value).toggleStyle(.checkbox).labelsHidden().frame(width: 80)
    }

    private func label(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
            Text(detail).font(.caption).foregroundStyle(.secondary)
        }
    }

    private func setStartAtLogin(_ on: Bool) {
        do {
            if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
        } catch {
            loginError = error.localizedDescription
        }
        startAtLogin = SMAppService.mainApp.status == .enabled
    }
}

struct AboutView: View {
    private let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    private let icon: NSImage = {
        // Keep only the largest version; the automatic choice looks soft at this size.
        let icon = NSImage(named: "AppIcon") ?? NSApp.applicationIconImage!
        let largest = icon.representations.max { $0.pixelsWide < $1.pixelsWide }
        let result = NSImage(size: NSSize(width: 84, height: 84))
        if let largest { result.addRepresentation(largest) }
        return result
    }()

    var body: some View {
        VStack(spacing: 0) {
            Image(nsImage: icon)
                .resizable()
                .interpolation(.high)
                .frame(width: 84, height: 84)
                .accessibilityHidden(true)
            Text("ScrollFix").font(.title2).bold().padding(.top, 4)
            Text("Version \(version)").font(.caption).foregroundStyle(.secondary)
            Text("Free and open source, made by [Seb](https://github.com/seburbandev).").padding(.top, 10)
            Link("View on GitHub", destination: URL(string: "https://github.com/seburbandev/macos-scroll-fix")!)
                .padding(.top, 4)
            Form {
                Section {
                    appLink("Trajecta", "Career achievement tracker", icon: "trajecta", url: "https://trajecta.app")
                    appLink("All Renewals", "Renewal date reminders", icon: "allrenewals", url: "https://allrenewals.com")
                } header: {
                    Text("Also by Seb").font(.caption).foregroundStyle(.secondary)
                }
            }
            .formStyle(.grouped)
            .scrollDisabled(true)
            .fixedSize(horizontal: false, vertical: true)
        }
        .frame(width: 360)
        .fixedSize()
    }

    private func appLink(_ name: String, _ detail: String, icon: String, url: String) -> some View {
        Link(destination: URL(string: url)!) {
            HStack(spacing: 10) {
                if let image = NSImage(named: icon) {
                    Image(nsImage: image).resizable().frame(width: 30, height: 30)
                        .clipShape(RoundedRectangle(cornerRadius: 7))
                }
                VStack(alignment: .leading, spacing: 1) {
                    Text(name).foregroundStyle(Color.primary)
                    Text(detail).font(.caption).foregroundStyle(Color.secondary)
                }
                Spacer()
                Image(systemName: "arrow.up.right").foregroundStyle(Color.secondary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
