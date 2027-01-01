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

/// Applies the user's settings to a scroll event.
func applySettings(_ defaults: UserDefaults, to event: CGEvent) {
    guard defaults.bool(forKey: Key.enabled) else { return }
    let mouse = isMouseWheel(event)
    let step = mouse ? min(max(defaults.double(forKey: Key.stepSize), 1), 5) : 1
    let vertical = defaults.bool(forKey: mouse ? Key.mouseVertical : Key.trackpadVertical)
    let horizontal = defaults.bool(forKey: mouse ? Key.mouseHorizontal : Key.trackpadHorizontal)
    scale(event, vertical: vertical ? -step : step, horizontal: horizontal ? -step : step)
}
