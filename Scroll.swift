import CoreGraphics

/// Trackpad scrolls always carry a gesture or momentum phase; mouse wheels never do.
/// This also holds for wheels smoothed by drivers such as Logi Options+.
/// (Apple's Magic Mouse reports phases too, so it is treated as a trackpad.)
func isMouseWheel(_ event: CGEvent) -> Bool {
    event.getIntegerValueField(.scrollWheelEventScrollPhase) == 0
        && event.getIntegerValueField(.scrollWheelEventMomentumPhase) == 0
}

/// Flips both axes, as turning off natural scrolling would.
func reverse(_ event: CGEvent) {
    let axes: [(line: CGEventField, point: CGEventField, fixed: CGEventField)] = [
        (.scrollWheelEventDeltaAxis1, .scrollWheelEventPointDeltaAxis1, .scrollWheelEventFixedPtDeltaAxis1),
        (.scrollWheelEventDeltaAxis2, .scrollWheelEventPointDeltaAxis2, .scrollWheelEventFixedPtDeltaAxis2),
    ]
    for axis in axes {
        // Setting the line delta makes macOS recompute the other two, so read all first
        // and write the line delta first.
        let line = event.getIntegerValueField(axis.line)
        let point = event.getIntegerValueField(axis.point)
        let fixed = event.getDoubleValueField(axis.fixed)
        event.setIntegerValueField(axis.line, value: -line)
        event.setIntegerValueField(axis.point, value: -point)
        event.setDoubleValueField(axis.fixed, value: -fixed)
    }
}
