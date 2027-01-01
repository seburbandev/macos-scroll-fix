import CoreGraphics
import Foundation

/// UserDefaults keys, shared by the Settings window and the event tap.
enum Key {
    static let enabled = "enabled"
    static let mouseVertical = "mouseVertical"
    static let mouseHorizontal = "mouseHorizontal"
    static let trackpadVertical = "trackpadVertical"
    static let trackpadHorizontal = "trackpadHorizontal"
    static let stepSize = "stepSize"
    static let showMenuBarIcon = "showMenuBarIcon"

    static let defaultValues: [String: Any] = [
        enabled: true,
        mouseVertical: true, mouseHorizontal: true,
        trackpadVertical: false, trackpadHorizontal: false,
        stepSize: 1.0,
        showMenuBarIcon: true,
    ]
}

/// The settings worked out once, when they change, so that handling a scroll event stays cheap.
struct ScrollRules {
    private let mouse: (vertical: Double, horizontal: Double)
    private let trackpad: (vertical: Double, horizontal: Double)

    /// False when no scroll event would be changed, so there is no need to listen for any.
    let isActive: Bool

    init(_ defaults: UserDefaults) {
        let step = min(max(defaults.double(forKey: Key.stepSize), 1), 5)
        func factor(_ key: String, _ size: Double) -> Double { defaults.bool(forKey: key) ? -size : size }
        mouse = (factor(Key.mouseVertical, step), factor(Key.mouseHorizontal, step))
        trackpad = (factor(Key.trackpadVertical, 1), factor(Key.trackpadHorizontal, 1))
        isActive = defaults.bool(forKey: Key.enabled) && (mouse != (1, 1) || trackpad != (1, 1))
    }

    func apply(to event: CGEvent) {
        guard isActive else { return }
        let factors = isMouseWheel(event) ? mouse : trackpad
        scale(event, vertical: factors.vertical, horizontal: factors.horizontal)
    }
}
